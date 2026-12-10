-- Local reviewed schema rollback candidate; capture/compare hosted definitions before any authorized application.
-- Refuses once any managed plan/audit exists. Use compatible application rollback then.
BEGIN;
DO $$BEGIN IF EXISTS(SELECT 1 FROM public.dg_production_plans) OR EXISTS(SELECT 1 FROM public.dg_production_allocation_events) OR EXISTS(SELECT 1 FROM public.dg_production_allocation_context) THEN RAISE EXCEPTION 'allocations.rollback_requires_compatible_schema_retention'; END IF;END;$$;
DROP TRIGGER zz_dg_guard_managed_production_allocation ON public.dg_production_bookings;
DROP TRIGGER dg_sync_production_plan_total ON public.dg_native_jobs;
DROP FUNCTION public.dg_change_production_allocation(uuid,uuid,bigint,text,jsonb);
DROP FUNCTION public.dg_guard_managed_production_allocation();
DROP FUNCTION public.dg_sync_production_plan_total();
CREATE OR REPLACE FUNCTION public.dg_job_production_is_complete(p_job_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  SELECT j.lifecycle_stage = 'Confirmed Job' AND COALESCE((
    SELECT bool_and(b.completed_at IS NOT NULL)
    FROM public.dg_production_bookings b
    WHERE (b.linked_internal_job_id = j.internal_job_id
      OR (b.linked_internal_job_id IS NULL AND b.job_id = j.visible_identifier))
      AND b.booking_kind = 'production' AND b.deleted_at IS NULL AND b.cancelled_at IS NULL
  ), false)
  FROM public.dg_native_jobs j
  WHERE j.internal_job_id = p_job_id AND j.archived_at IS NULL;
$function$;
CREATE OR REPLACE FUNCTION public.dg_preserve_completed_job_shop_hours()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
  all_complete boolean;
begin
  if old.lifecycle_stage = 'Confirmed Job' then
    select bool_and(b.completed_at is not null or coalesce(
      public.parse_production_booking_date(b.production_date) < (statement_timestamp() at time zone 'America/Vancouver')::date, false))
    into all_complete
    from public.dg_production_bookings b
    where (b.linked_internal_job_id = old.internal_job_id
      or (b.linked_internal_job_id is null and b.job_id = old.visible_identifier))
      and b.booking_kind = 'production' and b.deleted_at is null and b.cancelled_at is null;
    if all_complete then
      new.shop_hours := old.shop_hours;
      new.shop_hours_source := old.shop_hours_source;
    end if;
  end if;
  return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.sync_native_job_calendar_obligations()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_actor uuid:=COALESCE(auth.uid(),NEW.updated_by_user_id);v_now timestamptz:=pg_catalog.clock_timestamp();v_order bigint;v_booking public.dg_production_bookings%ROWTYPE;
  v_item public.dg_calendar_items%ROWTYPE;v_date date;v_type text;v_event uuid;
BEGIN
  -- A positive-hours Job first becomes a Production obligation when Shop Date is set. Once present, clearing the date keeps it in Needs Attention.
  SELECT * INTO v_booking FROM public.dg_production_bookings b WHERE b.linked_internal_job_id=NEW.internal_job_id AND b.booking_kind='production'
    AND b.deleted_at IS NULL AND b.cancelled_at IS NULL AND b.completed_at IS NULL AND b.status='active' AND b.schedule_status='confirmed'
    AND b.board_visible IS DISTINCT FROM false ORDER BY b.updated_at DESC NULLS LAST LIMIT 1 FOR UPDATE;
  IF NOT FOUND THEN
    SELECT * INTO v_booking FROM public.dg_production_bookings b WHERE b.job_id=NEW.visible_identifier AND b.booking_kind='production'
      AND b.deleted_at IS NULL AND b.cancelled_at IS NULL AND b.completed_at IS NULL AND b.status='active' AND b.schedule_status='confirmed'
      AND b.board_visible IS DISTINCT FROM false ORDER BY b.updated_at DESC NULLS LAST LIMIT 1 FOR UPDATE;
    IF FOUND THEN UPDATE public.dg_production_bookings SET linked_internal_job_id=NEW.internal_job_id WHERE booking_id=v_booking.booking_id;END IF;
  END IF;
  IF FOUND THEN
    IF public.parse_production_booking_date(v_booking.production_date) IS DISTINCT FROM NEW.shop_date THEN
      PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(NEW.shop_date::text,'needs_attention'),0));
      SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM(SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM NEW.shop_date AND b.booking_id<>v_booking.booking_id UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM NEW.shop_date AND i.deleted_at IS NULL)x;
      v_event:=extensions.gen_random_uuid();
      UPDATE public.dg_production_bookings SET job_id=NEW.visible_identifier,title=COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),title),production_date=NEW.shop_date::text,
        shop_hours=NEW.shop_hours,salesperson=NEW.salesperson,day_order=v_order,updated_at=v_now,updated_by=v_actor::text WHERE booking_id=v_booking.booking_id;
      INSERT INTO public.dg_production_booking_moves(move_id,command_id,booking_id,from_production_date,to_production_date,shop_hours_snapshot,actor_user_id,actor_display_name_snapshot,moved_at,original_updated_at_snapshot,wholly_unstarted_acknowledged,source_system,created_at,action_type,reason,destination_was_closed,closed_date_override_acknowledged)
      VALUES(v_event,v_event,v_booking.booking_id,public.parse_production_booking_date(v_booking.production_date),NEW.shop_date,NEW.shop_hours,v_actor,'DoorGo Jobs',v_now,v_booking.updated_at,true,'doorgo_native',v_now,CASE WHEN NEW.shop_date IS NULL THEN 'unschedule' WHEN v_booking.production_date IS NULL THEN 'schedule' ELSE 'reschedule' END,NULL,false,false);
    ELSE UPDATE public.dg_production_bookings SET job_id=NEW.visible_identifier,title=COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),title),shop_hours=NEW.shop_hours,salesperson=NEW.salesperson,updated_at=v_now,updated_by=v_actor::text WHERE booking_id=v_booking.booking_id;END IF;
  ELSIF NEW.shop_date IS NOT NULL AND COALESCE(NEW.shop_hours,0)>0 THEN

    -- dg02_renumber: preserve completed appointments on an unchanged Shop Date.
    IF TG_OP='UPDATE' AND OLD.biztrack_sales_order IS NOT NULL AND OLD.biztrack_sales_order IS DISTINCT FROM NEW.biztrack_sales_order
      AND OLD.shop_date IS NOT DISTINCT FROM NEW.shop_date THEN RETURN NEW; END IF;
    INSERT INTO public.dg_production_bookings(booking_id,job_id,title,production_date,shop_hours,salesperson,status,source,created_at,updated_at,raw_booking,schedule_status,booking_kind,board_visible,all_day,calendar_sync_state,locked,created_by,updated_by,source_system,linked_internal_job_id)
    VALUES('native-'||extensions.gen_random_uuid()::text,NEW.visible_identifier,COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),NEW.visible_identifier),NEW.shop_date::text,NEW.shop_hours,NEW.salesperson,'active','DoorGo Jobs',v_now,v_now,'{}'::jsonb,'confirmed','production',true,true,'native',false,v_actor::text,v_actor::text,'doorgo_native',NEW.internal_job_id);
  END IF;

  IF NEW.fulfillment_plan IN ('Delivery','Customer Pickup') THEN
    v_type:=CASE NEW.fulfillment_plan WHEN 'Delivery' THEN 'delivery' ELSE 'customer_pickup' END;
    v_date:=CASE NEW.fulfillment_plan WHEN 'Delivery' THEN NEW.delivery_date ELSE NEW.customer_pickup_date END;
    SELECT * INTO v_item FROM public.dg_calendar_items i WHERE i.linked_internal_job_id=NEW.internal_job_id AND i.item_type IN('delivery','customer_pickup') AND i.deleted_at IS NULL AND i.completed_at IS NULL ORDER BY i.updated_at DESC LIMIT 1 FOR UPDATE;
    IF FOUND THEN
      IF v_item.scheduled_date IS DISTINCT FROM v_date THEN
        PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(v_date::text,'needs_attention'),0));
        SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM(SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM v_date UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM v_date AND i.deleted_at IS NULL AND i.item_id<>v_item.item_id)x;
      ELSE v_order:=v_item.day_order;END IF;
      IF v_item.item_type IS DISTINCT FROM v_type OR v_item.scheduled_date IS DISTINCT FROM v_date OR v_item.customer_name IS DISTINCT FROM COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),v_item.customer_name) OR v_item.sales_order IS DISTINCT FROM NEW.biztrack_sales_order OR v_item.salesperson IS DISTINCT FROM NEW.salesperson THEN
        UPDATE public.dg_calendar_items SET item_type=v_type,scheduled_date=v_date,day_order=v_order,customer_name=COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),customer_name),sales_order=NEW.biztrack_sales_order,salesperson=NEW.salesperson,revision=revision+1,updated_at=v_now,updated_by_user_id=v_actor WHERE item_id=v_item.item_id;
      END IF;
      IF v_item.item_type IS DISTINCT FROM v_type OR v_item.scheduled_date IS DISTINCT FROM v_date THEN v_event:=extensions.gen_random_uuid();INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,from_scheduled_date,to_scheduled_date,from_day_order,to_day_order,actor_user_id,occurred_at,detail) VALUES(v_event,v_item.item_id,CASE WHEN v_date IS NULL THEN 'unschedule' WHEN v_item.scheduled_date IS NULL THEN 'schedule' ELSE 'reschedule' END,v_item.scheduled_date,v_date,v_item.day_order,v_order,v_actor,v_now,pg_catalog.jsonb_build_object('from_type',v_item.item_type,'to_type',v_type,'source','native_job'));END IF;
    ELSE
      PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(v_date::text,'needs_attention'),0));
      SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM(SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM v_date UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM v_date AND i.deleted_at IS NULL)x;
  
    -- dg02_renumber: do not resurrect unchanged fulfillment appointments.
    IF TG_OP='UPDATE' AND OLD.biztrack_sales_order IS NOT NULL AND OLD.biztrack_sales_order IS DISTINCT FROM NEW.biztrack_sales_order
      AND ROW(OLD.fulfillment_plan,OLD.delivery_date,OLD.customer_pickup_date) IS NOT DISTINCT FROM ROW(NEW.fulfillment_plan,NEW.delivery_date,NEW.customer_pickup_date)
    THEN RETURN NEW; END IF;
    INSERT INTO public.dg_calendar_items(item_type,scheduled_date,linked_internal_job_id,order_family_key,customer_name,sales_order,salesperson,day_order,created_at,updated_at,created_by_user_id,updated_by_user_id)
      VALUES(v_type,v_date,NEW.internal_job_id,COALESCE(NEW.biztrack_sales_order,NEW.visible_identifier),COALESCE(NULLIF(pg_catalog.btrim(NEW.customer),''),NEW.visible_identifier),NEW.biztrack_sales_order,NEW.salesperson,v_order,v_now,v_now,v_actor,v_actor) RETURNING * INTO v_item;
      v_event:=extensions.gen_random_uuid();INSERT INTO public.dg_calendar_item_events(command_id,item_id,action_type,to_scheduled_date,to_day_order,actor_user_id,occurred_at,detail) VALUES(v_event,v_item.item_id,'create',v_date,v_order,v_actor,v_now,'{"source":"native_job"}'::jsonb);
    END IF;
  END IF;
  RETURN NEW;
END;$function$;
CREATE OR REPLACE FUNCTION public.sync_native_job_shop_date_to_production()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_booking public.dg_production_bookings%ROWTYPE;v_actor uuid:=auth.uid();v_now timestamptz:=pg_catalog.clock_timestamp();v_order bigint;v_move uuid:=extensions.gen_random_uuid();v_name text;
BEGIN
  IF NEW.shop_date IS NOT DISTINCT FROM OLD.shop_date THEN RETURN NEW;END IF;
  SELECT * INTO v_booking FROM public.dg_production_bookings b WHERE b.job_id IN(OLD.visible_identifier,NEW.visible_identifier) AND b.booking_kind='production' AND b.deleted_at IS NULL AND b.cancelled_at IS NULL ORDER BY b.updated_at DESC NULLS LAST LIMIT 1 FOR UPDATE;
  IF NOT FOUND OR public.parse_production_booking_date(v_booking.production_date) IS NOT DISTINCT FROM NEW.shop_date THEN RETURN NEW;END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('dg_calendar_order:'||COALESCE(NEW.shop_date::text,'needs_attention'),0));
  SELECT COALESCE(pg_catalog.max(x.day_order),0)+1024 INTO v_order FROM(SELECT b.day_order FROM public.dg_production_bookings b WHERE public.parse_production_booking_date(b.production_date) IS NOT DISTINCT FROM NEW.shop_date AND b.booking_id<>v_booking.booking_id UNION ALL SELECT i.day_order FROM public.dg_calendar_items i WHERE i.scheduled_date IS NOT DISTINCT FROM NEW.shop_date AND i.deleted_at IS NULL)x;
  SELECT COALESCE(NULLIF(pg_catalog.btrim(p.display_name),''),'DoorGo') INTO v_name FROM public.dg_user_profiles p WHERE p.user_id=v_actor;
  UPDATE public.dg_production_bookings SET job_id=NEW.visible_identifier,production_date=CASE WHEN NEW.shop_date IS NULL THEN NULL ELSE NEW.shop_date::text END,day_order=v_order,updated_at=v_now,updated_by=v_actor::text WHERE booking_id=v_booking.booking_id;
  INSERT INTO public.dg_production_booking_moves(move_id,command_id,booking_id,from_production_date,to_production_date,shop_hours_snapshot,actor_user_id,actor_display_name_snapshot,moved_at,original_updated_at_snapshot,wholly_unstarted_acknowledged,source_system,created_at,action_type,reason,destination_was_closed,closed_date_override_acknowledged)
  VALUES(v_move,v_move,v_booking.booking_id,public.parse_production_booking_date(v_booking.production_date),NEW.shop_date,v_booking.shop_hours,v_actor,COALESCE(v_name,'DoorGo'),v_now,v_booking.updated_at,true,'doorgo_native',v_now,CASE WHEN NEW.shop_date IS NULL THEN 'unschedule' WHEN v_booking.production_date IS NULL THEN 'schedule' ELSE 'reschedule' END,NULL,false,false);
  RETURN NEW;
END; $function$;
DROP INDEX public.dg_production_one_current_linked_job_idx;
DROP INDEX public.dg_production_current_linked_job_idx;
CREATE UNIQUE INDEX dg_production_one_current_linked_job_idx ON public.dg_production_bookings USING btree (linked_internal_job_id) WHERE ((linked_internal_job_id IS NOT NULL) AND (booking_kind = 'production'::text) AND (deleted_at IS NULL) AND (cancelled_at IS NULL) AND (completed_at IS NULL) AND (status = 'active'::text) AND (schedule_status = 'confirmed'::text) AND (board_visible IS DISTINCT FROM false));
ALTER TABLE public.dg_production_bookings DROP COLUMN allocation_managed,DROP COLUMN allocation_origin_date,DROP COLUMN allocation_carry_receipts;
DROP TABLE public.dg_production_allocation_context,public.dg_production_allocation_events,public.dg_production_plans;
COMMIT;
