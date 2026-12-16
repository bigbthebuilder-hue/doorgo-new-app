-- v1.1.4 Package A. No historical adoption or data rewrite.
-- The selected standalone booking and native Job are saved in one transaction.
BEGIN;
CREATE OR REPLACE FUNCTION public.dg_save_native_job_association(p_command_id uuid,p_internal_job_id uuid,p_expected_revision bigint,p_header jsonb,p_lines jsonb,p_label_changes jsonb DEFAULT '[]')
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path='' SET lock_timeout='5s' AS $fn$
DECLARE actor uuid:=auth.uid(); j public.dg_native_jobs%ROWTYPE; b public.dg_production_bookings%ROWTYPE;
 e public.dg_production_allocation_events%ROWTYPE; association jsonb:=p_header->'production_model'->'association';
 req jsonb; result jsonb; before_state jsonb; target numeric; plan_revision bigint; model jsonb; new_job boolean:=p_internal_job_id IS NULL;
BEGIN
 PERFORM public.dg_require_business_access();
 IF actor IS NULL OR NOT EXISTS(SELECT 1 FROM public.dg_user_profiles WHERE user_id=actor AND active AND NOT must_change_password)
 OR NOT EXISTS(SELECT 1 FROM public.dg_user_permissions WHERE user_id=actor AND permission_key='jobs' AND access_level='use')
 OR NOT EXISTS(SELECT 1 FROM public.dg_user_permissions WHERE user_id=actor AND permission_key='calendar' AND access_level='use')
 THEN RAISE EXCEPTION 'production_association.permission_required'; END IF;
 IF p_command_id IS NULL OR jsonb_typeof(association) IS DISTINCT FROM 'object' OR COALESCE(p_header->>'biztrack_sales_order','')!~'^[0-9]+$'
 OR jsonb_typeof(p_lines) IS DISTINCT FROM 'array' OR octet_length(p_lines::text)>1048576 THEN RAISE EXCEPTION 'production_association.invalid_request'; END IF;
 req:=jsonb_build_object('operation','associate','job',p_internal_job_id,'revision',p_expected_revision,'header',p_header,'lines',p_lines,'labels',p_label_changes);
 PERFORM pg_advisory_xact_lock(hashtextextended('production_allocation_command:'||p_command_id::text,0));
 SELECT * INTO e FROM public.dg_production_allocation_events WHERE command_id=p_command_id;
 IF FOUND THEN
  IF e.actor_id IS DISTINCT FROM actor OR e.request IS DISTINCT FROM req THEN RAISE EXCEPTION 'production_association.command_conflict'; END IF;
  RETURN e.result;
 END IF;
 -- Shared SO lock precedes association inspection; existing native duplicate checks remain in the writer.
 PERFORM pg_advisory_xact_lock(hashtextextended('dg_sales_order_identity:'||(p_header->>'biztrack_sales_order'),0));
 IF new_job THEN
  result:=public.dg_create_native_job(p_command_id,'native',NULL,NULL,jsonb_set(jsonb_set(p_header,'{biztrack_sales_order}','null'),'{shop_date}','null'),p_lines);
  p_internal_job_id:=(result->'job'->>'internal_job_id')::uuid;
  p_expected_revision:=(result->'job'->>'revision')::bigint;
 END IF;
 SELECT * INTO j FROM public.dg_native_jobs WHERE internal_job_id=p_internal_job_id AND archived_at IS NULL FOR UPDATE;
 IF NOT FOUND OR j.revision IS DISTINCT FROM p_expected_revision THEN RAISE EXCEPTION 'production_association.stale_job'; END IF;
 SELECT * INTO b FROM public.dg_production_bookings WHERE booking_id=association->>'bookingId' FOR UPDATE;
 IF NOT FOUND OR b.updated_at IS DISTINCT FROM (association->>'updatedAt')::timestamptz THEN RAISE EXCEPTION 'production_association.stale_booking'; END IF;
 IF b.job_id IS DISTINCT FROM p_header->>'biztrack_sales_order' OR b.booking_kind<>'production' OR b.deleted_at IS NOT NULL OR b.cancelled_at IS NOT NULL
 OR b.completed_at IS NOT NULL OR b.legacy_assumed_completed OR b.locked OR b.status<>'active' OR b.schedule_status<>'confirmed' OR b.board_visible IS FALSE
 OR b.allocation_managed OR (b.linked_internal_job_id IS NOT NULL AND b.linked_internal_job_id<>j.internal_job_id)
 OR EXISTS(SELECT 1 FROM public.dg_production_plans WHERE job_id=j.internal_job_id)
 OR EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=j.internal_job_id AND booking_id<>b.booking_id AND deleted_at IS NULL AND cancelled_at IS NULL)
 OR EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE job_id=b.job_id AND booking_id<>b.booking_id AND deleted_at IS NULL AND cancelled_at IS NULL)
 OR EXISTS(SELECT 1 FROM public.dg_native_jobs WHERE internal_job_id<>j.internal_job_id AND biztrack_sales_order=p_header->>'biztrack_sales_order')
 THEN RAISE EXCEPTION 'production_association.ambiguous_or_ineligible'; END IF;
 IF association->>'hoursChoice'='scheduled' THEN target:=b.shop_hours;
 ELSIF association->>'hoursChoice'='calculated' THEN target:=(p_header->'production_model'->>'calculated')::numeric;
 ELSIF b.shop_hours IS NOT DISTINCT FROM (p_header->'production_model'->>'calculated')::numeric THEN target:=b.shop_hours;
 ELSE RAISE EXCEPTION 'production_association.hours_decision_required'; END IF;
 IF target IS NULL OR target<0 OR round(target,2)<>target THEN RAISE EXCEPTION 'production_association.reliable_hours_required'; END IF;
 before_state:=jsonb_build_object('job',to_jsonb(j),'booking',to_jsonb(b));
 -- Stage a balanced plan under private transaction authority. No transient state can commit or leak.
 INSERT INTO public.dg_production_allocation_context VALUES(txid_current(),j.internal_job_id);
 INSERT INTO public.dg_production_plans(job_id,total_hours) VALUES(j.internal_job_id,target);
 UPDATE public.dg_production_bookings SET linked_internal_job_id=j.internal_job_id,allocation_managed=true,
 shop_hours=target,allocation_origin_date=public.parse_production_booking_date(b.production_date),updated_at=clock_timestamp(),updated_by=actor::text WHERE booking_id=b.booking_id;
 UPDATE public.dg_native_jobs SET shop_hours=target,production_adjustment=CASE WHEN production_calculated_hours IS NULL THEN NULL ELSE target-production_calculated_hours END WHERE internal_job_id=j.internal_job_id;
 DELETE FROM public.dg_production_allocation_context WHERE tx=txid_current();
 SELECT revision INTO plan_revision FROM public.dg_production_plans WHERE job_id=j.internal_job_id;
 model:=((p_header->'production_model')-'association'::text)||jsonb_build_object('planRevision',plan_revision,'confirmed',true,'changes','[]'::jsonb);
 p_header:=p_header||jsonb_build_object('shop_hours',target,'shop_date',public.parse_production_booking_date(b.production_date),'shop_date_source',CASE WHEN b.production_date IS NULL THEN NULL ELSE 'Manual' END,'production_model',model);
 IF jsonb_array_length(p_label_changes)>0 THEN
  result:=public.dg_update_native_job_with_labels(j.internal_job_id,p_expected_revision,p_header,p_lines,p_label_changes);
 ELSE result:=public.dg_update_native_job(j.internal_job_id,p_expected_revision,p_header,p_lines); END IF;
 INSERT INTO public.dg_production_allocation_events(command_id,job_id,actor_id,request,before_state,after_state,result)
 VALUES(p_command_id,j.internal_job_id,actor,req,before_state,jsonb_build_object('job',result->'job','booking',(SELECT to_jsonb(x) FROM public.dg_production_bookings x WHERE booking_id=b.booking_id)),result);
 RETURN result;
END;$fn$;
REVOKE ALL ON FUNCTION public.dg_save_native_job_association(uuid,uuid,bigint,jsonb,jsonb,jsonb) FROM PUBLIC,anon,service_role;
GRANT EXECUTE ON FUNCTION public.dg_save_native_job_association(uuid,uuid,bigint,jsonb,jsonb,jsonb) TO authenticated;
COMMIT;

BEGIN;
CREATE OR REPLACE FUNCTION public.dg_schedule_native_production(p_command_id uuid,p_job_id uuid,p_input jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path='' SET lock_timeout='5s' AS $fn$
DECLARE actor uuid; j public.dg_native_jobs%ROWTYPE; b public.dg_production_bookings%ROWTYPE;
 e public.dg_production_allocation_events%ROWTYPE; req jsonb; before_state jsonb; result jsonb; plan_revision bigint;
 desired numeric:=(p_input->>'hours')::numeric; calculated numeric:=(p_input->'model'->>'calculated')::numeric;
 dest date:=(p_input->>'date')::date; n int; total numeric; has_unknown boolean;
BEGIN
 actor:=public.dg_calendar_require_use(false);
 IF NOT EXISTS(SELECT 1 FROM public.dg_user_permissions WHERE user_id=actor AND permission_key='jobs' AND access_level='use') THEN RAISE EXCEPTION 'calendar_item.jobs_permission_required';END IF;
 IF p_command_id IS NULL OR jsonb_typeof(p_input) IS DISTINCT FROM 'object' OR (desired IS NOT NULL AND (desired<0 OR round(desired,2)<>desired)) THEN RAISE EXCEPTION 'calendar_item.invalid_request';END IF;
 req:=jsonb_build_object('operation','schedule_native','job',p_job_id,'input',p_input);
 PERFORM pg_advisory_xact_lock(hashtextextended('production_allocation_command:'||p_command_id::text,0));
 SELECT * INTO e FROM public.dg_production_allocation_events WHERE command_id=p_command_id;
 IF FOUND THEN
  IF e.actor_id IS DISTINCT FROM actor OR e.request IS DISTINCT FROM req THEN RAISE EXCEPTION 'production_association.command_conflict';END IF;
  RETURN e.result;
 END IF;
 SELECT * INTO j FROM public.dg_native_jobs WHERE internal_job_id=p_job_id AND archived_at IS NULL FOR UPDATE;
 IF NOT FOUND OR j.revision IS DISTINCT FROM (p_input->>'jobRevision')::bigint THEN RAISE EXCEPTION 'calendar_item.stale_job';END IF;
 PERFORM 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job_id ORDER BY booking_id FOR UPDATE;
 SELECT count(*),sum(shop_hours),bool_or(shop_hours IS NULL) INTO n,total,has_unknown FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job_id AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL;
 before_state:=jsonb_build_object('job',to_jsonb(j),'bookings',(SELECT jsonb_agg(to_jsonb(x)) FROM public.dg_production_bookings x WHERE linked_internal_job_id=p_job_id));
 SELECT revision INTO plan_revision FROM public.dg_production_plans WHERE job_id=p_job_id;
 IF (p_input->'model'->>'planRevision')::bigint IS DISTINCT FROM COALESCE(plan_revision,CASE WHEN n>0 THEN 0 ELSE NULL END) THEN RAISE EXCEPTION 'production_hours.stale_plan';END IF;
 IF desired IS NULL THEN
  IF j.shop_hours IS NOT NULL OR plan_revision IS NOT NULL THEN RAISE EXCEPTION 'production_hours.reliable_estimate_required';END IF;
  -- Unknown remains unknown. This is a date-only unmanaged obligation, not a zero-hour plan.
  IF n=0 THEN
   result:=public.create_calendar_item(p_command_id,'production',dest,p_job_id,j.customer,j.biztrack_sales_order,j.salesperson,NULL,NULL,NULL,NULL,NULL);
  ELSE
   IF n<>1 THEN RAISE EXCEPTION 'calendar_item.production_already_scheduled';END IF;
   UPDATE public.dg_native_jobs SET shop_date=dest,shop_date_source=CASE WHEN dest IS NULL THEN NULL ELSE 'Manual' END,revision=revision+1,updated_at=clock_timestamp(),updated_by_user_id=actor WHERE internal_job_id=p_job_id;
  END IF;
 ELSE
  IF calculated IS NULL OR calculated<0 OR (j.production_calculated_hours IS NOT NULL AND calculated<>j.production_calculated_hours) THEN RAISE EXCEPTION 'production_hours.reliable_estimate_required';END IF;
  IF dest IS NOT NULL AND EXISTS(SELECT 1 FROM public.load_effective_daily_capacity(dest,dest+1) WHERE is_closed) AND (p_input->>'closedAcknowledged')::boolean IS DISTINCT FROM true THEN RAISE EXCEPTION 'production_allocations.closed_date';END IF;
  IF plan_revision IS NULL AND n>0 THEN
   IF has_unknown AND (n<>1 OR (p_input->'model'->>'confirmed')::boolean IS DISTINCT FROM true) THEN RAISE EXCEPTION 'production_hours.confirmation_required';END IF;
   IF NOT has_unknown AND total IS DISTINCT FROM j.shop_hours THEN RAISE EXCEPTION 'production_association.ambiguous_or_ineligible';END IF;
  END IF;
  INSERT INTO public.dg_production_allocation_context VALUES(txid_current(),p_job_id);
  IF plan_revision IS NULL AND n>0 THEN
   INSERT INTO public.dg_production_plans(job_id,total_hours) VALUES(p_job_id,COALESCE(j.shop_hours,0));
   UPDATE public.dg_production_bookings SET allocation_managed=true,shop_hours=CASE WHEN shop_hours IS NULL THEN COALESCE(j.shop_hours,0) ELSE shop_hours END WHERE linked_internal_job_id=p_job_id AND deleted_at IS NULL AND cancelled_at IS NULL;
  END IF;
  PERFORM public.dg_apply_production_hours(p_job_id,calculated,desired,p_input->'model'->'changes',(p_input->'model'->>'confirmed')::boolean);
  UPDATE public.dg_native_jobs SET production_rate_revision=COALESCE(j.production_rate_revision,(p_input->'model'->>'rateRevision')::bigint),revision=revision+1,updated_at=clock_timestamp(),updated_by_user_id=actor WHERE internal_job_id=p_job_id;
  DELETE FROM public.dg_production_allocation_context WHERE tx=txid_current();
  SELECT * INTO j FROM public.dg_native_jobs WHERE internal_job_id=p_job_id;
  -- New obligations are created through the existing Calendar writer, including a known zero.
  IF n=0 AND NOT EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job_id AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL) THEN
   result:=public.create_calendar_item(p_command_id,'production',dest,p_job_id,j.customer,j.biztrack_sales_order,j.salesperson,desired,NULL,NULL,NULL,NULL);
  END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_production_plans WHERE job_id=p_job_id) THEN
   INSERT INTO public.dg_production_allocation_context VALUES(txid_current(),p_job_id);
   INSERT INTO public.dg_production_plans(job_id,total_hours) VALUES(p_job_id,desired);
   UPDATE public.dg_production_bookings SET allocation_managed=true,allocation_origin_date=public.parse_production_booking_date(production_date) WHERE linked_internal_job_id=p_job_id AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL;
   DELETE FROM public.dg_production_allocation_context WHERE tx=txid_current();
  END IF;
  SELECT count(*) INTO n FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job_id AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL AND completed_at IS NULL AND NOT legacy_assumed_completed;
  IF n<>1 THEN RAISE EXCEPTION 'calendar_item.production_already_scheduled';END IF;
  SELECT * INTO b FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job_id AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL AND completed_at IS NULL AND NOT legacy_assumed_completed;
  IF public.parse_production_booking_date(b.production_date) IS DISTINCT FROM dest THEN
   SELECT revision INTO plan_revision FROM public.dg_production_plans WHERE job_id=p_job_id;
   PERFORM public.dg_change_production_allocation(extensions.gen_random_uuid(),p_job_id,plan_revision,'move',jsonb_build_object('bookingId',b.booking_id,'jobRevision',j.revision,'updatedAt',b.updated_at,'date',dest,'closedAcknowledged',p_input->'closedAcknowledged'));
  END IF;
 END IF;
 SELECT * INTO b FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job_id AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL AND completed_at IS NULL AND NOT legacy_assumed_completed ORDER BY updated_at DESC LIMIT 1;
 IF NOT FOUND THEN RAISE EXCEPTION 'calendar_item.production_already_scheduled';END IF;
 result:=jsonb_build_object('record_kind','production','id',b.booking_id,'scheduled_date',public.parse_production_booking_date(b.production_date),'day_order',b.day_order);
 INSERT INTO public.dg_production_allocation_events(command_id,job_id,actor_id,request,before_state,after_state,result) VALUES(p_command_id,p_job_id,actor,req,before_state,jsonb_build_object('booking',to_jsonb(b),'job',(SELECT to_jsonb(x) FROM public.dg_native_jobs x WHERE internal_job_id=p_job_id)),result);
 RETURN result;
END;$fn$;
REVOKE ALL ON FUNCTION public.dg_schedule_native_production(uuid,uuid,jsonb) FROM PUBLIC,anon,service_role;
GRANT EXECUTE ON FUNCTION public.dg_schedule_native_production(uuid,uuid,jsonb) TO authenticated;
COMMIT;
