-- DG-02 only. No historical rewrites. Existing Save permissions/revisions remain authoritative.
BEGIN;
SET LOCAL lock_timeout='5s';
SET LOCAL statement_timeout='60s';
CREATE FUNCTION public.dg_renumber_native_job_links() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $function$
DECLARE primary_portion uuid; new_family text; actor uuid:=auth.uid();
BEGIN
  -- This private trigger runs after the checked Job update, before synchronization.
  -- It grants no new API operation and introduces no session-controlled guard bypass.
  IF NEW.biztrack_sales_order IS NOT NULL AND NEW.biztrack_sales_order !~ '^[0-9]+$'
  THEN RAISE EXCEPTION 'native_job.renumber_invalid'; END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_sales_order_identity:'||COALESCE(NEW.biztrack_sales_order,''),0));
  PERFORM 1 FROM public.dg_fulfillment_order_portions WHERE linked_internal_job_id=NEW.internal_job_id ORDER BY portion_id FOR UPDATE;
  SELECT portion_id INTO primary_portion FROM public.dg_fulfillment_order_portions
    WHERE linked_internal_job_id=NEW.internal_job_id AND sales_order=OLD.biztrack_sales_order AND deleted_at IS NULL;
  new_family:=public.dg_sales_order_family(NEW.biztrack_sales_order);
  IF EXISTS(SELECT 1 FROM public.dg_fulfillment_order_portions WHERE linked_internal_job_id=NEW.internal_job_id AND deleted_at IS NULL)
    AND (primary_portion IS NULL OR new_family IS NULL)
  THEN RAISE EXCEPTION 'native_job.renumber_link_review'; END IF;
  -- Never guess replacement SO numbers for other established backorder portions.
  IF EXISTS(SELECT 1 FROM public.dg_fulfillment_order_portions WHERE linked_internal_job_id=NEW.internal_job_id
    AND deleted_at IS NULL AND portion_id IS DISTINCT FROM primary_portion AND family_key IS DISTINCT FROM new_family)
  THEN RAISE EXCEPTION 'native_job.renumber_family_review'; END IF;
  IF NEW.biztrack_sales_order IS NOT NULL AND (
    EXISTS(SELECT 1 FROM public.dg_fulfillment_order_portions WHERE sales_order=NEW.biztrack_sales_order AND deleted_at IS NULL AND portion_id IS DISTINCT FROM primary_portion)
    OR EXISTS(SELECT 1 FROM public.dg_calendar_items WHERE sales_order=NEW.biztrack_sales_order AND deleted_at IS NULL
      AND linked_internal_job_id IS DISTINCT FROM NEW.internal_job_id AND (primary_portion IS NULL OR current_portion_id IS DISTINCT FROM primary_portion))
    OR EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE job_id=NEW.biztrack_sales_order AND deleted_at IS NULL AND cancelled_at IS NULL AND linked_internal_job_id IS DISTINCT FROM NEW.internal_job_id))
  THEN RAISE EXCEPTION 'native_job.renumber_conflict'; END IF;
  IF EXISTS(SELECT 1 FROM public.dg_calendar_items i WHERE i.linked_internal_job_id=NEW.internal_job_id AND i.deleted_at IS NULL
    AND i.item_type IN('delivery','customer_pickup') AND ((OLD.biztrack_sales_order IS NOT NULL AND primary_portion IS NULL) OR i.current_portion_id IS DISTINCT FROM primary_portion OR i.sales_order IS DISTINCT FROM OLD.biztrack_sales_order))
  THEN RAISE EXCEPTION 'native_job.renumber_link_review'; END IF;
  PERFORM 1 FROM public.dg_calendar_items WHERE linked_internal_job_id=NEW.internal_job_id OR current_portion_id=primary_portion ORDER BY item_id FOR UPDATE;
  PERFORM 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=NEW.internal_job_id ORDER BY booking_id FOR UPDATE;
  IF primary_portion IS NOT NULL THEN
    UPDATE public.dg_fulfillment_order_portions SET sales_order=NEW.biztrack_sales_order,family_key=new_family WHERE portion_id=primary_portion;
    -- Identity guards see both the new authoritative portion and the new Job.
    UPDATE public.dg_calendar_items SET sales_order=NEW.biztrack_sales_order,order_family_key=new_family,
      revision=revision+1,updated_at=pg_catalog.clock_timestamp(),updated_by_user_id=COALESCE(actor,NEW.updated_by_user_id)
      WHERE current_portion_id=primary_portion;
  END IF;
  UPDATE public.dg_production_bookings SET job_id=NEW.visible_identifier,
    updated_at=pg_catalog.clock_timestamp(),updated_by=COALESCE(actor,NEW.updated_by_user_id)::text
    WHERE linked_internal_job_id=NEW.internal_job_id AND job_id IS DISTINCT FROM NEW.visible_identifier;
  INSERT INTO public.dg_calendar_edit_events(command_id,item_key,actor_user_id,before_values,after_values)
  VALUES(extensions.gen_random_uuid(),'job:'||NEW.internal_job_id::text,COALESCE(actor,NEW.updated_by_user_id),
    jsonb_build_object('kind','job_identity','salesOrder',OLD.biztrack_sales_order,'family',public.dg_sales_order_family(OLD.biztrack_sales_order),'jobRevision',OLD.revision),
    jsonb_build_object('kind','job_identity','salesOrder',NEW.biztrack_sales_order,'family',new_family,'jobRevision',NEW.revision,'portionId',primary_portion,'source','job_header_save'));
  RETURN NEW;
END;
$function$;
ALTER FUNCTION public.dg_renumber_native_job_links() OWNER TO postgres;
REVOKE ALL ON FUNCTION public.dg_renumber_native_job_links() FROM PUBLIC,anon,authenticated,service_role;
CREATE TRIGGER dg_native_jobs_renumber_sales_order AFTER UPDATE OF biztrack_sales_order ON public.dg_native_jobs
FOR EACH ROW WHEN(OLD.biztrack_sales_order IS DISTINCT FROM NEW.biztrack_sales_order)
EXECUTE FUNCTION public.dg_renumber_native_job_links();

-- A pure renumber must not create another appointment after a completed one.
-- Only the renumber path is affected; ordinary completion/scheduling is unchanged.
DO $patch$
DECLARE definition text; signature text; anchor text; guard text;
BEGIN
  FOREACH signature IN ARRAY ARRAY['public.sync_native_job_calendar_obligations()','public.sync_native_job_fulfillment_obligation()'] LOOP
    IF NOT EXISTS(SELECT 1 FROM pg_proc WHERE oid=to_regprocedure(signature) AND prosecdef AND pg_get_userbyid(proowner)='postgres' AND proconfig=ARRAY['search_path=""'])
    THEN RAISE EXCEPTION 'renumber.unexpected_sync_contract'; END IF;
    definition:=pg_get_functiondef(to_regprocedure(signature));
    IF strpos(definition,'dg02_renumber')>0 THEN RAISE EXCEPTION 'renumber.already_installed'; END IF;
    anchor:='    INSERT INTO public.dg_calendar_items(';
    guard:=$guard$
    -- dg02_renumber: do not resurrect unchanged fulfillment appointments.
    IF TG_OP='UPDATE' AND OLD.biztrack_sales_order IS NOT NULL AND OLD.biztrack_sales_order IS DISTINCT FROM NEW.biztrack_sales_order
      AND ROW(OLD.fulfillment_plan,OLD.delivery_date,OLD.customer_pickup_date) IS NOT DISTINCT FROM ROW(NEW.fulfillment_plan,NEW.delivery_date,NEW.customer_pickup_date)
    THEN RETURN NEW; END IF;
$guard$;
    IF (length(definition)-length(replace(definition,anchor,'')))<>length(anchor) THEN RAISE EXCEPTION 'renumber.unexpected_fulfillment_anchor'; END IF;
    definition:=replace(definition,anchor,guard||anchor);
    IF signature='public.sync_native_job_calendar_obligations()' THEN
      anchor:='    INSERT INTO public.dg_production_bookings(';
      guard:=$guard$
    -- dg02_renumber: preserve completed appointments on an unchanged Shop Date.
    IF TG_OP='UPDATE' AND OLD.biztrack_sales_order IS NOT NULL AND OLD.biztrack_sales_order IS DISTINCT FROM NEW.biztrack_sales_order
      AND OLD.shop_date IS NOT DISTINCT FROM NEW.shop_date THEN RETURN NEW; END IF;
$guard$;
      IF (length(definition)-length(replace(definition,anchor,'')))<>length(anchor) THEN RAISE EXCEPTION 'renumber.unexpected_production_anchor'; END IF;
      definition:=replace(definition,anchor,guard||anchor);
    END IF;
    EXECUTE definition;
  END LOOP;
END;
$patch$;
COMMIT;
