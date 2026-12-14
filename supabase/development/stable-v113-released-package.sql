BEGIN;
SET LOCAL lock_timeout='5s';
-- Released source: 20261210010000_prevent_completed_production_resurrection.sql
-- DG-03 local candidate only. Do not apply hosted until the complete allocation package is accepted.
-- Prevent completed production from becoming a new ordinary-Save obligation.
SET LOCAL lock_timeout='5s';
DO $patch$
DECLARE d text; a text := 'ELSIF NEW.shop_date IS NOT NULL AND COALESCE(NEW.shop_hours,0)>0 THEN';
BEGIN
 d:=pg_get_functiondef('public.sync_native_job_calendar_obligations()'::regprocedure);
 IF (length(d)-length(replace(d,a,'')))<>length(a) THEN RAISE EXCEPTION 'allocations.unexpected_sync_contract'; END IF;
 -- Constrain the creation branch only; leave fulfillment synchronization and DG-02 guards intact.
 EXECUTE replace(d,a,$guard$ELSIF NEW.shop_date IS NOT NULL AND COALESCE(NEW.shop_hours,0)>0
   AND NOT EXISTS(SELECT 1 FROM public.dg_production_bookings history
     WHERE (history.linked_internal_job_id=NEW.internal_job_id
       OR (history.linked_internal_job_id IS NULL AND history.job_id=NEW.visible_identifier))
       AND history.booking_kind='production' AND history.completed_at IS NOT NULL
       AND history.deleted_at IS NULL AND history.cancelled_at IS NULL)
   THEN$guard$);
END;$patch$;
-- Released source: 20261210020000_managed_production_allocations.sql
-- DG01/DG03 local candidate. No historical adoption, row rewrite or hosted authority.
SET LOCAL lock_timeout='5s';
CREATE TABLE public.dg_production_plans (
 job_id uuid PRIMARY KEY REFERENCES public.dg_native_jobs(internal_job_id),
 revision bigint NOT NULL DEFAULT 0 CHECK(revision>=0),
 total_hours numeric NOT NULL CHECK(total_hours>=0),
 started_at timestamptz, started_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
 updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE public.dg_production_allocation_events (
 command_id uuid PRIMARY KEY, job_id uuid NOT NULL REFERENCES public.dg_native_jobs(internal_job_id),
 actor_id uuid REFERENCES auth.users(id) ON DELETE SET NULL, request jsonb NOT NULL,
 before_state jsonb NOT NULL, after_state jsonb NOT NULL, result jsonb NOT NULL,
 occurred_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
-- Private transaction ownership, not a client-settable session flag.
CREATE TABLE public.dg_production_allocation_context(tx bigint PRIMARY KEY,job_id uuid NOT NULL);
ALTER TABLE public.dg_production_bookings ADD COLUMN allocation_managed boolean NOT NULL DEFAULT false;
ALTER TABLE public.dg_production_bookings ADD COLUMN allocation_origin_date date;
ALTER TABLE public.dg_production_bookings ADD COLUMN allocation_carry_receipts jsonb NOT NULL DEFAULT '{}';
ALTER TABLE public.dg_production_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dg_production_allocation_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dg_production_allocation_context ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.dg_production_plans,public.dg_production_allocation_events,public.dg_production_allocation_context FROM PUBLIC,anon,authenticated,service_role;
-- Existing trusted read layer may read only plan presentation, never mutation context/audit.
GRANT SELECT ON public.dg_production_plans TO service_role;
DROP INDEX public.dg_production_one_current_linked_job_idx;
CREATE UNIQUE INDEX dg_production_one_current_linked_job_idx ON public.dg_production_bookings(linked_internal_job_id)
 WHERE linked_internal_job_id IS NOT NULL AND booking_kind='production' AND NOT allocation_managed
 AND deleted_at IS NULL AND cancelled_at IS NULL AND completed_at IS NULL AND status='active' AND schedule_status='confirmed' AND board_visible IS DISTINCT FROM false;
CREATE INDEX dg_production_current_linked_job_idx ON public.dg_production_bookings(linked_internal_job_id)
 WHERE linked_internal_job_id IS NOT NULL AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL AND completed_at IS NULL;

CREATE FUNCTION public.dg_guard_managed_production_allocation() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $fn$
DECLARE k uuid:=COALESCE(NEW.linked_internal_job_id,CASE WHEN TG_OP='UPDATE' THEN OLD.linked_internal_job_id END);
BEGIN
 IF k IS NOT NULL THEN PERFORM 1 FROM public.dg_native_jobs WHERE internal_job_id=k FOR UPDATE; END IF;
 IF k IS NULL OR NOT EXISTS(SELECT 1 FROM public.dg_production_plans WHERE job_id=k)
 OR EXISTS(SELECT 1 FROM public.dg_production_allocation_context WHERE tx=txid_current() AND job_id=k) THEN RETURN NEW; END IF;
 -- DG02 may update only the displayed identifier, not allocation state.
 IF TG_OP='UPDATE' AND (to_jsonb(NEW)-ARRAY['job_id','updated_at','updated_by'])=(to_jsonb(OLD)-ARRAY['job_id','updated_at','updated_by'])
 AND NEW.job_id=(SELECT visible_identifier FROM public.dg_native_jobs WHERE internal_job_id=k) THEN RETURN NEW; END IF;
 -- Existing mixed-day reorder RPC retains its full expected-order check. Sequence only.
 IF TG_OP='UPDATE' AND (to_jsonb(NEW)-ARRAY['day_order','updated_at','updated_by'])=(to_jsonb(OLD)-ARRAY['day_order','updated_at','updated_by']) THEN
   UPDATE public.dg_production_plans SET revision=revision+1,updated_at=clock_timestamp() WHERE job_id=k;
   RETURN NEW;
 END IF;
 RAISE EXCEPTION 'production_allocations.managed_plan';
END;$fn$;
CREATE TRIGGER zz_dg_guard_managed_production_allocation BEFORE INSERT OR UPDATE ON public.dg_production_bookings
 FOR EACH ROW EXECUTE FUNCTION public.dg_guard_managed_production_allocation();

-- Isolate production sync, without skipping combined fulfillment logic or DG02 guards.
DO $patch$
DECLARE d text; a text;
BEGIN
 d:=pg_get_functiondef('public.sync_native_job_calendar_obligations()'::regprocedure);
 a:='  -- A positive-hours Job first becomes a Production obligation';
 IF strpos(d,a)=0 THEN RAISE EXCEPTION 'allocations.unexpected_sync_begin'; END IF;
 d:=replace(d,a,'  IF NOT EXISTS(SELECT 1 FROM public.dg_production_plans WHERE job_id=NEW.internal_job_id) AND NOT EXISTS(SELECT 1 FROM public.dg_production_bookings h WHERE h.linked_internal_job_id=NEW.internal_job_id AND h.completed_at IS NOT NULL AND h.deleted_at IS NULL AND h.cancelled_at IS NULL) THEN'||chr(10)||a);
 a:='  IF NEW.fulfillment_plan IN (''Delivery'',''Customer Pickup'') THEN';
 IF strpos(d,a)=0 THEN RAISE EXCEPTION 'allocations.unexpected_sync_end'; END IF;
 d:=replace(d,a,'  END IF; -- managed production is owned by allocation operations'||chr(10)||a); EXECUTE d;
 d:=pg_get_functiondef('public.sync_native_job_shop_date_to_production()'::regprocedure);
 a:='BEGIN';
 d:=replace(d,a,'BEGIN'||chr(10)||'  IF EXISTS(SELECT 1 FROM public.dg_production_plans WHERE job_id=NEW.internal_job_id) THEN RETURN NEW; END IF;');
 d:=replace(d,'  IF NOT FOUND OR public.parse_production_booking_date', '  IF FOUND AND v_booking.completed_at IS NOT NULL THEN RETURN NEW; END IF;'||chr(10)||'  IF NOT FOUND OR public.parse_production_booking_date');EXECUTE d;
 IF to_regprocedure('public.dg_preserve_completed_job_shop_hours()') IS NOT NULL THEN
  d:=pg_get_functiondef('public.dg_preserve_completed_job_shop_hours()'::regprocedure);
  EXECUTE 'CREATE OR REPLACE FUNCTION public.dg_preserve_completed_job_shop_hours() RETURNS trigger LANGUAGE plpgsql SET search_path='''''||' AS $body$ BEGIN RETURN NEW; END; $body$';
 END IF;
END;$patch$;
CREATE OR REPLACE FUNCTION public.dg_job_production_is_complete(p_job_id uuid) RETURNS boolean LANGUAGE sql STABLE SET search_path='' AS $body$
 SELECT j.lifecycle_stage='Confirmed Job' AND COALESCE((SELECT bool_and(b.completed_at IS NOT NULL) FROM public.dg_production_bookings b
 WHERE (b.linked_internal_job_id=j.internal_job_id OR (b.linked_internal_job_id IS NULL AND b.job_id=j.visible_identifier)) AND b.booking_kind='production' AND b.deleted_at IS NULL AND b.cancelled_at IS NULL),false)
 AND (NOT EXISTS(SELECT 1 FROM public.dg_production_plans WHERE job_id=j.internal_job_id) OR COALESCE((SELECT sum(b.shop_hours) FROM public.dg_production_bookings b WHERE b.linked_internal_job_id=j.internal_job_id AND b.booking_kind='production' AND b.deleted_at IS NULL AND b.cancelled_at IS NULL),0)=COALESCE(j.shop_hours,0))
 FROM public.dg_native_jobs j WHERE j.internal_job_id=p_job_id AND j.archived_at IS NULL;
$body$;
CREATE FUNCTION public.dg_sync_production_plan_total() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $fn$
BEGIN
 UPDATE public.dg_production_plans SET total_hours=COALESCE(NEW.shop_hours,0),revision=revision+1,updated_at=clock_timestamp()
 WHERE job_id=NEW.internal_job_id AND total_hours IS DISTINCT FROM COALESCE(NEW.shop_hours,0);
 RETURN NEW;
END;$fn$;
CREATE TRIGGER dg_sync_production_plan_total AFTER UPDATE OF shop_hours ON public.dg_native_jobs FOR EACH ROW EXECUTE FUNCTION public.dg_sync_production_plan_total();

CREATE FUNCTION public.dg_change_production_allocation(p_command_id uuid,p_job_id uuid,p_expected_revision bigint,p_operation text,p_input jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path='' SET lock_timeout='5s' AS $fn$
DECLARE actor uuid:=auth.uid(); j public.dg_native_jobs%ROWTYPE; plan public.dg_production_plans%ROWTYPE;
 b public.dg_production_bookings%ROWTYPE; child public.dg_production_bookings%ROWTYPE;
 event public.dg_production_allocation_events%ROWTYPE; req jsonb; before_rows jsonb; after_rows jsonb; result jsonb;
 hours numeric; dest date; new_id text; order_value bigint; now_at timestamptz:=clock_timestamp();
 cp public.dg_production_flow_checkpoints%ROWTYPE; receipts jsonb; token text; origin date; covered numeric; before_id text; affected_hours numeric; source_receipts jsonb; retired jsonb; public_rows jsonb; original_job jsonb; original_plan jsonb; missing_tokens text[]:='{}';
BEGIN
 PERFORM public.dg_require_business_access();
 IF actor IS NULL OR NOT EXISTS(SELECT 1 FROM public.dg_user_profiles WHERE user_id=actor AND active AND NOT must_change_password)
 THEN RAISE EXCEPTION 'production_allocations.authentication_required'; END IF;
 IF NOT EXISTS(SELECT 1 FROM public.dg_user_permissions WHERE user_id=actor AND ((permission_key='calendar' AND access_level='use') OR (permission_key='production' AND access_level='use' AND p_operation IN('complete','reopen'))))
 THEN RAISE EXCEPTION 'production_allocations.permission_required'; END IF;
 IF p_operation IS NULL OR p_operation NOT IN('start','split','partial','complete','reopen','edit','move','add','retire','recover') OR p_command_id IS NULL OR p_job_id IS NULL OR p_expected_revision IS NULL OR p_expected_revision<0 OR jsonb_typeof(p_input) IS DISTINCT FROM 'object' OR octet_length(p_input::text)>65536
 THEN RAISE EXCEPTION 'production_allocations.invalid_request'; END IF;
 req:=jsonb_build_object('operation',p_operation,'input',p_input,'revision',p_expected_revision);
 PERFORM pg_advisory_xact_lock(hashtextextended('production_allocation_command:'||p_command_id::text,0));
 SELECT * INTO event FROM public.dg_production_allocation_events WHERE command_id=p_command_id;
 IF FOUND THEN
  IF event.job_id IS DISTINCT FROM p_job_id OR event.actor_id IS DISTINCT FROM actor OR event.request IS DISTINCT FROM req
  THEN RAISE EXCEPTION 'production_allocations.command_conflict'; END IF;
  RETURN event.result;
 END IF;
 SELECT * INTO j FROM public.dg_native_jobs WHERE internal_job_id=p_job_id AND archived_at IS NULL FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'production_allocations.not_found'; END IF;
 PERFORM 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job_id ORDER BY booking_id FOR UPDATE;
 SELECT * INTO plan FROM public.dg_production_plans WHERE job_id=p_job_id FOR UPDATE;
 IF NOT FOUND THEN
  IF p_expected_revision<>0 THEN RAISE EXCEPTION 'production_allocations.stale_revision'; END IF;
  INSERT INTO public.dg_production_plans(job_id,total_hours) VALUES(p_job_id,COALESCE(j.shop_hours,0)) RETURNING * INTO plan;
 ELSE
  IF plan.revision<>p_expected_revision THEN RAISE EXCEPTION 'production_allocations.stale_revision'; END IF;
 END IF;
 IF (p_input->>'jobRevision')::bigint IS DISTINCT FROM j.revision THEN RAISE EXCEPTION 'production_allocations.stale_job'; END IF;
 now_at:=clock_timestamp();original_job:=to_jsonb(j);original_plan:=to_jsonb(plan);
 SELECT COALESCE(jsonb_agg(to_jsonb(x) ORDER BY booking_id),'[]') INTO before_rows FROM public.dg_production_bookings x WHERE linked_internal_job_id=p_job_id;
 INSERT INTO public.dg_production_allocation_context VALUES(txid_current(),p_job_id);
 UPDATE public.dg_production_bookings SET allocation_managed=true WHERE linked_internal_job_id=p_job_id AND NOT allocation_managed;
 IF p_operation='start' THEN
  UPDATE public.dg_production_plans SET started_at=COALESCE(started_at,now_at),started_by=COALESCE(started_by,actor) WHERE job_id=p_job_id;
 ELSE
  SELECT * INTO b FROM public.dg_production_bookings WHERE booking_id=p_input->>'bookingId' AND linked_internal_job_id=p_job_id
   AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL AND status='active' AND schedule_status='confirmed' AND board_visible IS DISTINCT FROM false;
  IF NOT FOUND OR b.locked THEN RAISE EXCEPTION 'production_allocations.ineligible'; END IF;
  IF (p_input->>'updatedAt')::timestamptz IS DISTINCT FROM b.updated_at THEN RAISE EXCEPTION 'production_allocations.stale_booking'; END IF;
  IF p_operation IN('partial','complete','reopen') AND public.parse_production_booking_date(b.production_date) IS NULL THEN RAISE EXCEPTION 'production_allocations.ineligible'; END IF;
  IF p_operation NOT IN('split','partial','complete','reopen','edit','move','add','retire','recover') THEN RAISE EXCEPTION 'production_allocations.invalid_operation'; END IF;
  IF b.completed_at IS NOT NULL AND p_operation NOT IN('reopen','add','recover') THEN RAISE EXCEPTION 'production_allocations.completed'; END IF;
  IF p_input ? 'date' AND COALESCE(p_input->>'date','')<>'' AND (p_input->>'date')!~'^[0-9]{4}-[0-9]{2}-[0-9]{2}$' THEN RAISE EXCEPTION 'production_allocations.invalid_date'; END IF;
  dest:=CASE WHEN p_input ? 'date' THEN NULLIF(p_input->>'date','')::date ELSE public.parse_production_booking_date(b.production_date) END;
  hours:=CASE WHEN p_input ? 'hours' THEN (p_input->>'hours')::numeric ELSE b.shop_hours END;
  IF hours IS NULL OR hours<=0 OR hours>99999999 OR round(hours,2)<>hours THEN RAISE EXCEPTION 'production_allocations.invalid_hours'; END IF;
  IF p_operation IN('split','partial') AND hours>=b.shop_hours THEN RAISE EXCEPTION 'production_allocations.invalid_split'; END IF;
  IF p_operation='reopen' AND (b.completed_at IS NULL OR NULLIF(btrim(p_input->>'reason'),'') IS NULL OR length(p_input->>'reason')>500) THEN RAISE EXCEPTION 'production_allocations.reason_required'; END IF;
  IF dest IS NOT NULL AND EXISTS(SELECT 1 FROM public.load_effective_daily_capacity(dest,dest+1) capacity WHERE capacity.is_closed)
   AND (dest IS DISTINCT FROM public.parse_production_booking_date(b.production_date) OR p_operation='add') AND (p_input->>'closedAcknowledged')::boolean IS DISTINCT FROM true
  THEN RAISE EXCEPTION 'production_allocations.closed_date'; END IF;
  -- Potential overlap only when work crosses a positive confirmed Actual Carry boundary.
  -- Receipts are attached to workload and copied proportionally to descendants, never to an extra allocation.
  origin:=COALESCE(b.allocation_origin_date,public.parse_production_booking_date(b.production_date));
  source_receipts:=b.allocation_carry_receipts;
  receipts:=source_receipts;
  affected_hours:=CASE WHEN p_operation IN('split','partial') THEN b.shop_hours-hours WHEN p_operation IN('edit','recover') THEN hours ELSE b.shop_hours END;
  IF p_operation IN('edit','recover') AND hours IS DISTINCT FROM b.shop_hours THEN receipts:='{}';source_receipts:='{}'; END IF;
  IF (dest IS DISTINCT FROM public.parse_production_booking_date(b.production_date) OR (p_operation IN('edit','recover') AND hours IS DISTINCT FROM b.shop_hours)) AND dest IS NOT NULL AND origin IS NOT NULL THEN
   FOR cp IN SELECT * FROM public.dg_production_flow_checkpoints WHERE checkpoint_status='confirmed'
      AND opening_carry_hours>0 AND production_date>origin AND production_date<=dest ORDER BY production_date FOR SHARE LOOP
    token:=cp.checkpoint_id::text||':'||cp.revision_number::text;
    covered:=COALESCE((receipts->>token)::numeric,0);
    IF covered<affected_hours THEN
      IF NOT COALESCE(p_input->'carryAcknowledgements','[]') ? token THEN
        missing_tokens:=array_append(missing_tokens,token);
      END IF;
      receipts:=jsonb_set(receipts,ARRAY[token],to_jsonb(affected_hours));
    END IF;
   END LOOP;
  END IF;
  IF cardinality(missing_tokens)>0 THEN RAISE EXCEPTION USING MESSAGE='production_allocations.potential_carry_overlap',DETAIL=to_jsonb(missing_tokens)::text; END IF;
  -- Changed workload invalidates inherited coverage; same-day order never touches it.

  PERFORM pg_advisory_xact_lock(hashtextextended('dg_calendar_order:'||COALESCE(dest::text,'needs_attention'),0));
  SELECT COALESCE(max(z.day_order),0)+1024 INTO order_value FROM (
   SELECT day_order FROM public.dg_production_bookings WHERE public.parse_production_booking_date(production_date) IS NOT DISTINCT FROM dest
    AND deleted_at IS NULL AND cancelled_at IS NULL AND booking_id<>b.booking_id
   UNION ALL SELECT day_order FROM public.dg_calendar_items WHERE scheduled_date IS NOT DISTINCT FROM dest AND deleted_at IS NULL) z;
  IF dest IS NOT DISTINCT FROM public.parse_production_booking_date(b.production_date) AND p_operation NOT IN('split','partial','add') THEN order_value:=b.day_order; END IF;
  before_id:=NULLIF(p_input->>'beforeId','');
  IF before_id IS NOT NULL THEN
   -- Exact neighbour identity/date is checked, then existing day-order spacing is respected.
   PERFORM pg_advisory_xact_lock(hashtextextended('dg_calendar_order:'||COALESCE(dest::text,'needs_attention'),0));
   SELECT x.day_order INTO order_value FROM (
    SELECT booking_id AS id,day_order FROM public.dg_production_bookings WHERE public.parse_production_booking_date(production_date) IS NOT DISTINCT FROM dest AND deleted_at IS NULL AND cancelled_at IS NULL
    UNION ALL SELECT 'item:'||item_id::text,day_order FROM public.dg_calendar_items WHERE scheduled_date IS NOT DISTINCT FROM dest AND deleted_at IS NULL) x WHERE x.id=before_id;
   IF NOT FOUND THEN RAISE EXCEPTION 'production_allocations.stale_order'; END IF;
   UPDATE public.dg_production_bookings SET day_order=day_order+1024 WHERE public.parse_production_booking_date(production_date) IS NOT DISTINCT FROM dest AND day_order>=order_value AND deleted_at IS NULL;
   UPDATE public.dg_calendar_items SET day_order=day_order+1024 WHERE scheduled_date IS NOT DISTINCT FROM dest AND day_order>=order_value AND deleted_at IS NULL;
  END IF;
  IF p_operation='add' THEN
   IF hours>plan.total_hours-COALESCE((SELECT sum(shop_hours) FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job_id AND deleted_at IS NULL AND cancelled_at IS NULL),0) THEN RAISE EXCEPTION 'production_allocations.no_unallocated_hours'; END IF;
   child:=b;child.booking_id:='allocation-'||extensions.gen_random_uuid()::text;child.shop_hours:=hours;child.production_date:=dest::text;child.day_order:=order_value;child.completed_at:=NULL;child.calendar_id:=NULL;child.calendar_event_id:=NULL;child.mirrored_at:=now_at;child.source_system:='doorgo_native';child.source:='DoorGo Calendar';child.calendar_sync_state:='native';child.last_calendar_sync_at:=NULL;child.raw_booking:=jsonb_build_object('productionAllocationParent',b.booking_id);child.created_by:=actor::text;child.all_day:=true;child.start_time:=NULL;child.end_time:=NULL;child.created_at:=now_at;child.updated_at:=now_at;child.updated_by:=actor::text;child.allocation_origin_date:=dest;child.allocation_carry_receipts:='{}';
   INSERT INTO public.dg_production_bookings SELECT (child).*;
  ELSIF p_operation IN('split','partial') THEN
   new_id:='allocation-'||extensions.gen_random_uuid()::text;
   child:=b;child.booking_id:=new_id;child.shop_hours:=b.shop_hours-hours;child.production_date:=dest::text;
   child.day_order:=order_value;
   child.calendar_id:=NULL;child.calendar_event_id:=NULL;child.mirrored_at:=now_at;child.source_system:='doorgo_native';child.source:='DoorGo Calendar';child.calendar_sync_state:='native';child.last_calendar_sync_at:=NULL;child.raw_booking:=jsonb_build_object('productionAllocationParent',b.booking_id);child.created_by:=actor::text;child.all_day:=true;child.start_time:=NULL;child.end_time:=NULL;
   child.created_at:=now_at;child.updated_at:=now_at;child.updated_by:=actor::text;child.completed_at:=NULL;
   child.allocation_origin_date:=origin;
   SELECT COALESCE(jsonb_object_agg(key,to_jsonb(LEAST(value::text::numeric,child.shop_hours))),'{}') INTO child.allocation_carry_receipts FROM jsonb_each(receipts);
   INSERT INTO public.dg_production_bookings SELECT (child).*;
   SELECT COALESCE(jsonb_object_agg(key,to_jsonb(LEAST(value::text::numeric,hours))),'{}') INTO receipts FROM jsonb_each(source_receipts);
   UPDATE public.dg_production_bookings SET shop_hours=hours,completed_at=CASE WHEN p_operation='partial' THEN now_at ELSE completed_at END,
    allocation_origin_date=origin,allocation_carry_receipts=receipts,updated_at=now_at,updated_by=actor::text WHERE booking_id=b.booking_id;
  ELSIF p_operation IN('complete','reopen') THEN
   UPDATE public.dg_production_bookings SET completed_at=CASE WHEN p_operation='complete' THEN now_at ELSE NULL END,allocation_carry_receipts=CASE WHEN p_operation='reopen' THEN '{}'::jsonb ELSE allocation_carry_receipts END,updated_at=now_at,updated_by=actor::text WHERE booking_id=b.booking_id;
  ELSIF p_operation='retire' THEN
   UPDATE public.dg_production_bookings SET deleted_at=now_at,updated_at=now_at,updated_by=actor::text WHERE booking_id=b.booking_id;
  ELSIF p_operation IN('move','edit') THEN
   UPDATE public.dg_production_bookings SET production_date=dest::text,day_order=order_value,
    shop_hours=CASE WHEN p_operation IN('edit','recover') THEN hours ELSE shop_hours END,allocation_origin_date=origin,allocation_carry_receipts=receipts,
    updated_at=now_at,updated_by=actor::text WHERE booking_id=b.booking_id;
  ELSE
   IF NOT EXISTS(SELECT 1 FROM public.dg_user_permissions WHERE user_id=actor AND permission_key='administration' AND access_level='use')
    OR NOT EXISTS(SELECT 1 FROM public.dg_user_permissions WHERE user_id=actor AND permission_key='jobs' AND access_level='use')
    THEN RAISE EXCEPTION 'production_allocations.permission_required'; END IF;
   IF NULLIF(btrim(p_input->>'reason'),'') IS NULL OR p_input->>'estimateSource'<>'Estimated'
     OR (p_input->>'verifiedEstimate')::numeric IS DISTINCT FROM hours THEN RAISE EXCEPTION 'production_allocations.recovery_review_required'; END IF;
   IF jsonb_typeof(p_input->'retire') IS DISTINCT FROM 'array' THEN RAISE EXCEPTION 'production_allocations.recovery_review_required'; END IF;
   FOR retired IN SELECT value FROM jsonb_array_elements(p_input->'retire') LOOP
     UPDATE public.dg_production_bookings SET deleted_at=now_at,updated_at=now_at,updated_by=actor::text
      WHERE booking_id=retired->>'id' AND booking_id<>b.booking_id AND linked_internal_job_id=p_job_id
      AND updated_at=(retired->>'updatedAt')::timestamptz AND deleted_at IS NULL AND cancelled_at IS NULL;
     IF NOT FOUND THEN RAISE EXCEPTION 'production_allocations.stale_booking'; END IF;
   END LOOP;
   IF EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job_id AND booking_id<>b.booking_id AND deleted_at IS NULL AND cancelled_at IS NULL)
    THEN RAISE EXCEPTION 'production_allocations.recovery_review_required'; END IF;
   UPDATE public.dg_production_bookings SET completed_at=NULL,shop_hours=hours,updated_at=now_at,updated_by=actor::text,
     allocation_carry_receipts='{}' WHERE booking_id=b.booking_id;
   UPDATE public.dg_native_jobs SET shop_hours=hours,shop_hours_source='Estimated',revision=revision+1,
     updated_at=now_at,updated_by_user_id=actor WHERE internal_job_id=p_job_id;
  END IF;
 END IF;
 IF p_operation IN('partial','complete','reopen') THEN
  INSERT INTO public.dg_production_booking_completion_events(event_id,command_id,booking_id,production_date,action_type,actor_user_id,actor_display_name_snapshot,occurred_at,previous_completed_at,resulting_completed_at,reopen_reason)
  VALUES(extensions.gen_random_uuid(),p_command_id,b.booking_id,public.parse_production_booking_date(b.production_date),CASE WHEN p_operation='reopen' THEN 'reopened' ELSE 'completed' END,actor,
   COALESCE((SELECT NULLIF(btrim(display_name),'') FROM public.dg_user_profiles WHERE user_id=actor),'DoorGo'),now_at,b.completed_at,
   CASE WHEN p_operation='reopen' THEN NULL ELSE now_at END,CASE WHEN p_operation='reopen' THEN btrim(p_input->>'reason') ELSE NULL END);
 END IF;
 IF p_operation IN('partial','complete') THEN UPDATE public.dg_production_plans SET started_at=COALESCE(started_at,now_at),started_by=COALESCE(started_by,actor) WHERE job_id=p_job_id; END IF;
 UPDATE public.dg_production_plans SET revision=revision+1,updated_at=now_at WHERE job_id=p_job_id RETURNING * INTO plan;
 SELECT COALESCE(jsonb_agg(to_jsonb(x) ORDER BY booking_id),'[]') INTO after_rows FROM public.dg_production_bookings x WHERE linked_internal_job_id=p_job_id;
 SELECT COALESCE(jsonb_agg(jsonb_build_object('booking_id',x.booking_id,'production_date',x.production_date,'day_order',x.day_order,'shop_hours',x.shop_hours,'completed_at',x.completed_at,'updated_at',x.updated_at,'deleted_at',x.deleted_at) ORDER BY x.booking_id),'[]') INTO public_rows FROM public.dg_production_bookings x WHERE linked_internal_job_id=p_job_id;
 result:=jsonb_build_object('jobId',p_job_id,'revision',plan.revision,'startedAt',plan.started_at,'allocations',public_rows,'completionEvent',(SELECT jsonb_build_object('event_id',e.event_id,'booking_id',e.booking_id,'production_date',e.production_date,'action_type',e.action_type,'occurred_at',e.occurred_at,'previous_completed_at',e.previous_completed_at,'resulting_completed_at',e.resulting_completed_at) FROM public.dg_production_booking_completion_events e WHERE command_id=p_command_id));
 INSERT INTO public.dg_production_allocation_events VALUES(p_command_id,p_job_id,actor,req,jsonb_build_object('job',original_job,'plan',original_plan,'allocations',before_rows),jsonb_build_object('job',(SELECT to_jsonb(x) FROM public.dg_native_jobs x WHERE internal_job_id=p_job_id),'plan',to_jsonb(plan),'allocations',after_rows),result,now_at);
 DELETE FROM public.dg_production_allocation_context WHERE tx=txid_current();
 RETURN result;
END;$fn$;
ALTER FUNCTION public.dg_guard_managed_production_allocation() OWNER TO postgres;
ALTER FUNCTION public.dg_sync_production_plan_total() OWNER TO postgres;
ALTER FUNCTION public.dg_change_production_allocation(uuid,uuid,bigint,text,jsonb) OWNER TO postgres;
REVOKE ALL ON FUNCTION public.dg_guard_managed_production_allocation(),public.dg_sync_production_plan_total() FROM PUBLIC,anon,authenticated,service_role;
REVOKE ALL ON FUNCTION public.dg_change_production_allocation(uuid,uuid,bigint,text,jsonb) FROM PUBLIC,anon,service_role;
GRANT EXECUTE ON FUNCTION public.dg_change_production_allocation(uuid,uuid,bigint,text,jsonb) TO authenticated;
-- Released source: 20261210030000_consolidated_production_hours.sql
-- Local candidate only. Apply after the managed allocation package, never standalone.
SET LOCAL lock_timeout='5s';
ALTER TABLE public.dg_native_jobs ADD COLUMN production_calculated_hours numeric(10,2), ADD COLUMN production_adjustment numeric(10,2), ADD COLUMN production_rate_revision bigint CHECK(production_rate_revision>=0);
ALTER TABLE public.dg_native_jobs ADD CONSTRAINT dg_production_hour_model CHECK (
 (production_calculated_hours IS NULL AND production_adjustment IS NULL) OR
 (production_calculated_hours>=0 AND production_adjustment IS NOT NULL AND shop_hours=production_calculated_hours+production_adjustment));
ALTER TABLE public.dg_production_bookings ADD COLUMN legacy_assumed_completed boolean NOT NULL DEFAULT false;
-- Classification only: no hours, dates, completed_at or source audit records are changed.
UPDATE public.dg_production_bookings SET legacy_assumed_completed=true
 WHERE NOT allocation_managed AND completed_at IS NULL AND booking_kind='production'
 AND deleted_at IS NULL AND cancelled_at IS NULL
 AND public.parse_production_booking_date(production_date)<(statement_timestamp() AT TIME ZONE 'America/Vancouver')::date;
CREATE TABLE public.dg_production_hour_events (
 event_id uuid PRIMARY KEY DEFAULT gen_random_uuid(), job_id uuid NOT NULL REFERENCES public.dg_native_jobs,
 actor_id uuid REFERENCES auth.users ON DELETE SET NULL, before_model jsonb NOT NULL, after_model jsonb NOT NULL,
 occurred_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
ALTER TABLE public.dg_production_hour_events ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.dg_production_hour_events FROM PUBLIC,anon,authenticated,service_role;
CREATE FUNCTION public.dg_audit_production_hours() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $f$
BEGIN
 IF TG_OP='UPDATE' AND NOT EXISTS(SELECT 1 FROM public.dg_production_allocation_context WHERE tx=txid_current() AND job_id=NEW.internal_job_id) AND ROW(NEW.shop_hours,NEW.production_calculated_hours,NEW.production_adjustment) IS DISTINCT FROM ROW(OLD.shop_hours,OLD.production_calculated_hours,OLD.production_adjustment) THEN
 INSERT INTO public.dg_production_hour_events(job_id,actor_id,before_model,after_model) VALUES(NEW.internal_job_id,auth.uid(),jsonb_build_object('total',OLD.shop_hours,'calculated',OLD.production_calculated_hours,'adjustment',OLD.production_adjustment),jsonb_build_object('total',NEW.shop_hours,'calculated',NEW.production_calculated_hours,'adjustment',NEW.production_adjustment));
 END IF; RETURN NEW;
END;$f$;
CREATE TRIGGER dg_audit_production_hours AFTER UPDATE ON public.dg_native_jobs FOR EACH ROW EXECUTE FUNCTION public.dg_audit_production_hours();
REVOKE ALL ON FUNCTION public.dg_audit_production_hours() FROM PUBLIC,anon,authenticated,service_role;

-- Every established plan is balanced at transaction end; completion is explicit or classified legacy.
CREATE FUNCTION public.dg_check_production_balance() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $f$
DECLARE id uuid; expected numeric; actual numeric;
BEGIN
 IF TG_TABLE_NAME='dg_native_jobs' THEN id:=NEW.internal_job_id; ELSE id:=COALESCE(NEW.linked_internal_job_id,OLD.linked_internal_job_id); END IF;
 IF EXISTS(SELECT 1 FROM public.dg_production_plans WHERE job_id=id) THEN
 SELECT shop_hours INTO expected FROM public.dg_native_jobs WHERE internal_job_id=id;
 SELECT COALESCE(sum(shop_hours),0) INTO actual FROM public.dg_production_bookings WHERE linked_internal_job_id=id AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL;
 IF expected IS NULL OR actual<>expected THEN RAISE EXCEPTION 'production_hours.unbalanced_plan'; END IF;
 END IF; RETURN NULL;
END;$f$;
CREATE CONSTRAINT TRIGGER dg_check_production_balance AFTER INSERT OR UPDATE OR DELETE ON public.dg_production_bookings DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.dg_check_production_balance();
CREATE CONSTRAINT TRIGGER dg_check_job_production_balance AFTER UPDATE ON public.dg_native_jobs DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.dg_check_production_balance();
REVOKE ALL ON FUNCTION public.dg_check_production_balance() FROM PUBLIC,anon,authenticated,service_role;

-- One internal hour operation is used by Jobs and allocation editing. Caller already owns job/plan locks.
CREATE FUNCTION public.dg_apply_production_hours(p_job uuid,p_calculated numeric,p_total numeric,p_changes jsonb,p_confirmed boolean) RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $f$
DECLARE j public.dg_native_jobs%ROWTYPE; c numeric; old_total numeric; done numeric; remaining numeric; r record; change jsonb; target text; changed_count int; template public.dg_production_bookings%ROWTYPE; child public.dg_production_bookings%ROWTYPE; new_date date;
BEGIN
 SELECT * INTO j FROM public.dg_native_jobs WHERE internal_job_id=p_job FOR UPDATE;
 IF NOT FOUND OR p_calculated IS NULL OR p_calculated<0 OR p_total IS NULL OR p_total<0 OR p_total>99999999.99 OR p_calculated>99999999.99 OR round(p_calculated,2)<>p_calculated OR round(p_total,2)<>p_total THEN RAISE EXCEPTION 'production_hours.reliable_estimate_required'; END IF;
 PERFORM 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job ORDER BY booking_id FOR UPDATE;
 SELECT COALESCE(sum(shop_hours),0) INTO done FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL AND (completed_at IS NOT NULL OR legacy_assumed_completed);
 IF p_total<done THEN RAISE EXCEPTION 'production_hours.below_completed'; END IF;
 old_total:=COALESCE(j.shop_hours,0);remaining:=p_total-old_total;
 IF EXISTS(SELECT 1 FROM public.dg_production_plans WHERE job_id=p_job) AND remaining<>0 THEN
 IF p_confirmed IS DISTINCT FROM true THEN RAISE EXCEPTION 'production_hours.confirmation_required'; END IF;
 IF jsonb_typeof(p_changes) IS DISTINCT FROM 'array' OR jsonb_array_length(p_changes)=0 THEN RAISE EXCEPTION 'production_hours.explicit_items_required'; END IF;
 IF EXISTS(SELECT 1 FROM jsonb_array_elements(p_changes) x GROUP BY x->>'id' HAVING count(*)>1) THEN RAISE EXCEPTION 'production_hours.invalid_items'; END IF;
 FOR change IN SELECT value FROM jsonb_array_elements(p_changes) LOOP
  target:=change->>'id';c:=(change->>'hours')::numeric;
  IF c<0 OR c>99999999.99 OR c IS NULL OR round(c,2)<>c THEN RAISE EXCEPTION 'production_hours.invalid_hours'; END IF;
  IF target='new' THEN
   new_date:=NULLIF(change->>'date','')::date;
   IF new_date IS NULL OR c<=0 THEN RAISE EXCEPTION 'production_hours.additional_schedule_confirmation_required'; END IF;
   IF EXISTS(SELECT 1 FROM public.load_effective_daily_capacity(new_date,new_date+1) d WHERE d.is_closed) AND (change->>'closedAcknowledged')::boolean IS DISTINCT FROM true THEN RAISE EXCEPTION 'production_allocations.closed_date'; END IF;
   SELECT * INTO template FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job AND booking_kind='production' ORDER BY created_at DESC LIMIT 1;
   IF NOT FOUND THEN RAISE EXCEPTION 'production_hours.missing_plan_template'; END IF;
   child:=template;child.booking_id:='allocation-'||extensions.gen_random_uuid()::text;child.shop_hours:=c;child.production_date:=new_date::text;child.completed_at:=NULL;child.legacy_assumed_completed:=false;child.deleted_at:=NULL;child.cancelled_at:=NULL;child.locked:=false;child.status:='active';child.schedule_status:='confirmed';child.board_visible:=true;child.allocation_managed:=true;child.calendar_id:=NULL;child.calendar_event_id:=NULL;child.all_day:=true;child.start_time:=NULL;child.end_time:=NULL;child.allocation_carry_receipts:='{}';child.allocation_origin_date:=new_date;child.created_at:=clock_timestamp();child.updated_at:=child.created_at;child.created_by:=auth.uid()::text;child.updated_by:=auth.uid()::text;child.raw_booking:='{}';child.source_system:='doorgo_native';child.source:='DoorGo Calendar';child.calendar_sync_state:='native';child.mirrored_at:=child.created_at;child.last_calendar_sync_at:=NULL;
   PERFORM pg_advisory_xact_lock(hashtextextended('dg_calendar_order:'||new_date::text,0));
   SELECT COALESCE(max(day_order),0)+1024 INTO child.day_order FROM public.dg_production_bookings WHERE production_date=new_date::text AND deleted_at IS NULL;
   INSERT INTO public.dg_production_bookings SELECT (child).*;remaining:=remaining-c;CONTINUE;
  END IF;
  SELECT * INTO r FROM public.dg_production_bookings WHERE booking_id=target AND linked_internal_job_id=p_job AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL AND completed_at IS NULL AND NOT legacy_assumed_completed;
  IF NOT FOUND OR r.updated_at IS DISTINCT FROM (change->>'updatedAt')::timestamptz THEN RAISE EXCEPTION 'production_hours.stale_item'; END IF;
  remaining:=remaining-(c-r.shop_hours);
  UPDATE public.dg_production_bookings SET shop_hours=CASE WHEN c=0 THEN shop_hours ELSE c END,deleted_at=CASE WHEN c=0 THEN clock_timestamp() ELSE deleted_at END,updated_at=clock_timestamp(),updated_by=auth.uid()::text WHERE booking_id=target;
 END LOOP;
 IF remaining<>0 THEN RAISE EXCEPTION 'production_hours.unbalanced_proposal'; END IF;
 END IF;
 UPDATE public.dg_native_jobs SET production_calculated_hours=p_calculated,production_adjustment=p_total-p_calculated,shop_hours=p_total,shop_hours_source=CASE WHEN p_total=p_calculated THEN 'Estimated' ELSE 'Manual' END WHERE internal_job_id=p_job;
END;$f$;
REVOKE ALL ON FUNCTION public.dg_apply_production_hours(uuid,numeric,numeric,jsonb,boolean) FROM PUBLIC,anon,authenticated,service_role;

-- Preserve existing identity, labels, price, revision and permission safeguards inside the original writer.
ALTER FUNCTION public.dg_update_native_job(uuid,bigint,jsonb,jsonb) RENAME TO dg_update_native_job_before_hour_model;
REVOKE ALL ON FUNCTION public.dg_update_native_job_before_hour_model(uuid,bigint,jsonb,jsonb) FROM PUBLIC,anon,authenticated,service_role;
CREATE FUNCTION public.dg_update_native_job(p_internal_job_id uuid,p_expected_revision bigint,p_header jsonb,p_lines jsonb) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path='' SET lock_timeout='5s' AS $f$
DECLARE j public.dg_native_jobs%ROWTYPE; result jsonb; model jsonb:=p_header->'production_model'; has_plan boolean;
BEGIN
 PERFORM public.dg_require_business_access();
 IF auth.uid() IS NULL OR NOT EXISTS(SELECT 1 FROM public.dg_user_profiles WHERE user_id=auth.uid() AND active AND NOT must_change_password) OR NOT EXISTS(SELECT 1 FROM public.dg_user_permissions WHERE user_id=auth.uid() AND permission_key='jobs' AND access_level='use') THEN RAISE EXCEPTION 'native_job.permission_required'; END IF;
 SELECT * INTO j FROM public.dg_native_jobs WHERE internal_job_id=p_internal_job_id AND archived_at IS NULL FOR UPDATE;
 IF NOT FOUND OR j.revision<>p_expected_revision THEN RAISE EXCEPTION 'native_job.stale_revision'; END IF;
 PERFORM 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=p_internal_job_id ORDER BY booking_id FOR UPDATE;
 has_plan:=EXISTS(SELECT 1 FROM public.dg_production_plans WHERE job_id=p_internal_job_id);
 IF model IS NULL THEN
  IF j.production_calculated_hours IS NOT NULL THEN RAISE EXCEPTION 'production_hours.updated_client_required'; END IF;
  RETURN public.dg_update_native_job_before_hour_model(p_internal_job_id,p_expected_revision,p_header,p_lines);
 END IF;
 IF has_plan AND (model->>'planRevision')::bigint IS DISTINCT FROM (SELECT revision FROM public.dg_production_plans WHERE job_id=p_internal_job_id) THEN RAISE EXCEPTION 'production_hours.stale_plan'; END IF;
 INSERT INTO public.dg_production_allocation_context VALUES(txid_current(),p_internal_job_id);
 IF NOT has_plan AND EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=p_internal_job_id AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL) THEN
  IF (model->>'planRevision')::bigint IS DISTINCT FROM 0 THEN RAISE EXCEPTION 'production_hours.stale_plan';END IF;
  UPDATE public.dg_production_bookings SET allocation_managed=true WHERE linked_internal_job_id=p_internal_job_id AND NOT allocation_managed;
  INSERT INTO public.dg_production_plans(job_id,total_hours) VALUES(p_internal_job_id,COALESCE(j.shop_hours,0));
  has_plan:=true;
 END IF;
 IF model ? 'rateRevision' AND (model->>'rateRevision')::bigint IS DISTINCT FROM (public.dg_load_shop_time_rates_with_height()->>'revision')::bigint THEN RAISE EXCEPTION 'production_hours.stale_rates';END IF;
 -- Temporarily clear the model while the retained writer updates the legacy header. Full transaction rollback protects failure.
 UPDATE public.dg_native_jobs SET production_calculated_hours=NULL,production_adjustment=NULL WHERE internal_job_id=p_internal_job_id;
 result:=public.dg_update_native_job_before_hour_model(p_internal_job_id,p_expected_revision,p_header-'production_model',p_lines);
 -- Restore original total internally so the shared operation applies the correct difference.
 UPDATE public.dg_native_jobs SET shop_hours=j.shop_hours WHERE internal_job_id=p_internal_job_id;
 PERFORM public.dg_apply_production_hours(p_internal_job_id,(model->>'calculated')::numeric,(p_header->>'shop_hours')::numeric,model->'changes',(model->>'confirmed')::boolean);
 INSERT INTO public.dg_production_hour_events(job_id,actor_id,before_model,after_model) SELECT p_internal_job_id,auth.uid(),jsonb_build_object('total',j.shop_hours,'calculated',j.production_calculated_hours,'adjustment',j.production_adjustment),jsonb_build_object('total',x.shop_hours,'calculated',x.production_calculated_hours,'adjustment',x.production_adjustment) FROM public.dg_native_jobs x WHERE internal_job_id=p_internal_job_id AND ROW(x.shop_hours,x.production_calculated_hours,x.production_adjustment) IS DISTINCT FROM ROW(j.shop_hours,j.production_calculated_hours,j.production_adjustment);
 UPDATE public.dg_native_jobs SET production_rate_revision=(model->>'rateRevision')::bigint WHERE internal_job_id=p_internal_job_id;
 DELETE FROM public.dg_production_allocation_context WHERE tx=txid_current();
 RETURN (SELECT jsonb_build_object('job',to_jsonb(x),'lines',result->'lines') FROM public.dg_native_jobs x WHERE internal_job_id=p_internal_job_id);
END;$f$;
REVOKE ALL ON FUNCTION public.dg_update_native_job(uuid,bigint,jsonb,jsonb) FROM PUBLIC,anon,service_role;
GRANT EXECUTE ON FUNCTION public.dg_update_native_job(uuid,bigint,jsonb,jsonb) TO authenticated;
-- New jobs and transfers persist their calculation/adjustment in the same create transaction.
ALTER FUNCTION public.dg_create_native_job(uuid,text,text,text,jsonb,jsonb) RENAME TO dg_create_native_job_before_hour_model;
REVOKE ALL ON FUNCTION public.dg_create_native_job_before_hour_model(uuid,text,text,text,jsonb,jsonb) FROM PUBLIC,anon,authenticated,service_role;
CREATE FUNCTION public.dg_create_native_job(p_command_id uuid,p_origin text,p_legacy_job_id text,p_legacy_identifier_kind text,p_header jsonb,p_lines jsonb) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $f$
DECLARE result jsonb; id uuid; c numeric;
BEGIN
 result:=public.dg_create_native_job_before_hour_model(p_command_id,p_origin,p_legacy_job_id,p_legacy_identifier_kind,p_header-'production_model',p_lines);
 id:=(result->'job'->>'internal_job_id')::uuid;c:=(p_header->'production_model'->>'calculated')::numeric;
 IF c IS NOT NULL AND (SELECT production_calculated_hours IS NULL FROM public.dg_native_jobs WHERE internal_job_id=id) THEN
 IF (p_header->'production_model') ? 'rateRevision' AND (p_header->'production_model'->>'rateRevision')::bigint IS DISTINCT FROM (public.dg_load_shop_time_rates_with_height()->>'revision')::bigint THEN RAISE EXCEPTION 'production_hours.stale_rates';END IF;
 IF c<0 THEN RAISE EXCEPTION 'production_hours.reliable_estimate_required'; END IF;
 UPDATE public.dg_native_jobs SET production_calculated_hours=c,production_adjustment=shop_hours-c,production_rate_revision=(p_header->'production_model'->>'rateRevision')::bigint WHERE internal_job_id=id AND production_calculated_hours IS NULL;
 UPDATE public.dg_production_bookings SET allocation_managed=true WHERE linked_internal_job_id=id AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL AND NOT allocation_managed;
 INSERT INTO public.dg_production_plans(job_id,total_hours) SELECT id,j.shop_hours FROM public.dg_native_jobs j WHERE internal_job_id=id AND j.shop_hours IS NOT NULL AND EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=id AND deleted_at IS NULL AND cancelled_at IS NULL) ON CONFLICT DO NOTHING;
 result:=jsonb_set(result,'{job}',(SELECT to_jsonb(j) FROM public.dg_native_jobs j WHERE internal_job_id=id));
 END IF;RETURN result;
END;$f$;
REVOKE ALL ON FUNCTION public.dg_create_native_job(uuid,text,text,text,jsonb,jsonb) FROM PUBLIC,anon,service_role;
GRANT EXECUTE ON FUNCTION public.dg_create_native_job(uuid,text,text,text,jsonb,jsonb) TO authenticated;
ALTER FUNCTION public.dg_create_transferred_native_job(uuid,jsonb,jsonb,jsonb) RENAME TO dg_create_transferred_native_job_before_hour_model;
REVOKE ALL ON FUNCTION public.dg_create_transferred_native_job_before_hour_model(uuid,jsonb,jsonb,jsonb) FROM PUBLIC,anon,authenticated,service_role;
CREATE FUNCTION public.dg_create_transferred_native_job(p_command_id uuid,p_provenance jsonb,p_header jsonb,p_lines jsonb) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $f$
DECLARE result jsonb; id uuid; c numeric;
BEGIN
 result:=public.dg_create_transferred_native_job_before_hour_model(p_command_id,p_provenance,p_header-'production_model',p_lines);
 id:=(result->'job'->>'internal_job_id')::uuid;c:=(p_header->'production_model'->>'calculated')::numeric;
 IF c IS NOT NULL AND (SELECT production_calculated_hours IS NULL FROM public.dg_native_jobs WHERE internal_job_id=id) THEN
 IF (p_header->'production_model') ? 'rateRevision' AND (p_header->'production_model'->>'rateRevision')::bigint IS DISTINCT FROM (public.dg_load_shop_time_rates_with_height()->>'revision')::bigint THEN RAISE EXCEPTION 'production_hours.stale_rates';END IF;
 IF c<0 THEN RAISE EXCEPTION 'production_hours.reliable_estimate_required'; END IF;
 UPDATE public.dg_native_jobs SET production_calculated_hours=c,production_adjustment=shop_hours-c,production_rate_revision=(p_header->'production_model'->>'rateRevision')::bigint WHERE internal_job_id=id AND production_calculated_hours IS NULL;
 UPDATE public.dg_production_bookings SET allocation_managed=true WHERE linked_internal_job_id=id AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL AND NOT allocation_managed;
 INSERT INTO public.dg_production_plans(job_id,total_hours) SELECT id,j.shop_hours FROM public.dg_native_jobs j WHERE internal_job_id=id AND j.shop_hours IS NOT NULL AND EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=id AND deleted_at IS NULL AND cancelled_at IS NULL) ON CONFLICT DO NOTHING;
 result:=jsonb_set(result,'{job}',(SELECT to_jsonb(j) FROM public.dg_native_jobs j WHERE internal_job_id=id));
 END IF;RETURN result;
END;$f$;
REVOKE ALL ON FUNCTION public.dg_create_transferred_native_job(uuid,jsonb,jsonb,jsonb) FROM PUBLIC,anon,service_role;
GRANT EXECUTE ON FUNCTION public.dg_create_transferred_native_job(uuid,jsonb,jsonb,jsonb) TO authenticated;

-- Retire carry warnings in the unreleased allocation RPC; historical checkpoint/receipt data stays intact.
DO $patch$
DECLARE d text; a text; z text;
BEGIN
 d:=pg_get_functiondef('public.dg_change_production_allocation(uuid,uuid,bigint,text,jsonb)'::regprocedure);
 -- Server-derived adoption metadata can change after a committed response is lost.
 -- Retry identity remains bound to the user's command, actor, job and reviewed versions.
 d:=replace(d,$old$'input',p_input,'revision'$old$,$new$'input',p_input-ARRAY['initialCalculatedHours','initialRateRevision'],'revision'$new$);
 a:='  -- Potential overlap only when work crosses a positive confirmed Actual Carry boundary.';
 z:='  -- Changed workload invalidates inherited coverage; same-day order never touches it.';
 IF strpos(d,a)=0 OR strpos(d,z)=0 THEN RAISE EXCEPTION 'production_hours.unexpected_allocation_source'; END IF;
 d:=substr(d,1,strpos(d,a)-1)||'  origin:=COALESCE(b.allocation_origin_date,public.parse_production_booking_date(b.production_date)); receipts:=''{}'';source_receipts:=''{}'';'||substr(d,strpos(d,z)+length(z));
 d:=replace(d,'IF b.completed_at IS NOT NULL AND p_operation', 'IF (b.completed_at IS NOT NULL OR b.legacy_assumed_completed) AND p_operation');
 d:=replace(d,$old$b.completed_at IS NULL OR NULLIF(btrim(p_input->>'reason')$old$, $new$(b.completed_at IS NULL AND NOT b.legacy_assumed_completed) OR NULLIF(btrim(p_input->>'reason')$new$);
 d:=replace(d,$old$IF hours>plan.total_hours-COALESCE((SELECT sum(shop_hours) FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job_id AND deleted_at IS NULL AND cancelled_at IS NULL),0) THEN RAISE EXCEPTION 'production_allocations.no_unallocated_hours'; END IF;$old$, $new$IF dest IS NULL OR (p_input->>'hoursConfirmed')::boolean IS DISTINCT FROM true THEN RAISE EXCEPTION 'production_hours.additional_schedule_confirmation_required'; END IF;$new$);
 d:=replace(d,'child:=b;child.booking_id:', 'child:=b;child.legacy_assumed_completed:=false;child.booking_id:');
 d:=replace(d,'child:=b;child.booking_id:=new_id;', 'child:=b;child.legacy_assumed_completed:=false;child.booking_id:=new_id;');
 d:=replace(d,$old$SET completed_at=CASE WHEN p_operation='complete'$old$, $new$SET legacy_assumed_completed=false,completed_at=CASE WHEN p_operation='complete'$new$);
 a:=$str$ IF p_operation IN('partial','complete','reopen') THEN$str$;
 z:=$str$ IF p_operation IN('edit','retire','add') THEN
  IF j.production_calculated_hours IS NULL THEN RAISE EXCEPTION 'production_hours.reliable_estimate_required'; END IF;
  IF p_operation='edit' AND hours IS DISTINCT FROM b.shop_hours AND (p_input->>'hoursConfirmed')::boolean IS DISTINCT FROM true THEN RAISE EXCEPTION 'production_hours.confirmation_required'; END IF;
  hours:=CASE WHEN p_operation='edit' THEN hours-b.shop_hours WHEN p_operation='retire' THEN -b.shop_hours ELSE hours END;
  UPDATE public.dg_native_jobs SET shop_hours=shop_hours+hours,production_adjustment=production_adjustment+hours,revision=revision+1,updated_at=now_at,updated_by_user_id=actor WHERE internal_job_id=p_job_id;
 END IF;
$str$;
 d:=replace(d,a,z||a);
 a:=' IF p_operation=''start'' THEN';
 z:=' IF p_operation IN(''edit'',''add'',''retire'') AND j.production_calculated_hours IS NULL THEN
  IF NOT (p_input ? ''initialCalculatedHours'') OR (p_input->>''initialCalculatedHours'')::numeric<0 OR (p_input->>''initialCalculatedHours'')::numeric>99999999.99 THEN RAISE EXCEPTION ''production_hours.reliable_estimate_required'';END IF;
  IF (p_input->>''initialRateRevision'') IS NOT NULL AND (p_input->>''initialRateRevision'')::bigint IS DISTINCT FROM (public.dg_load_shop_time_rates_with_height()->>''revision'')::bigint THEN RAISE EXCEPTION ''production_hours.stale_rates'';END IF;
  UPDATE public.dg_native_jobs SET production_calculated_hours=(p_input->>''initialCalculatedHours'')::numeric,production_adjustment=shop_hours-(p_input->>''initialCalculatedHours'')::numeric,production_rate_revision=(p_input->>''initialRateRevision'')::bigint WHERE internal_job_id=p_job_id RETURNING * INTO j;
 END IF;
 IF p_operation=''start'' THEN';
 d:=replace(d,a,z);
 -- Calendar edits call exactly the same hour operation as Job saves.
 a:='  ELSIF p_operation IN(''move'',''edit'') THEN';
 z:='  ELSIF p_operation IN(''move'',''edit'') THEN
   IF p_operation=''edit'' AND hours IS DISTINCT FROM b.shop_hours THEN
    IF (p_input->>''hoursConfirmed'')::boolean IS DISTINCT FROM true THEN RAISE EXCEPTION ''production_hours.confirmation_required'';END IF;
    PERFORM public.dg_apply_production_hours(p_job_id,j.production_calculated_hours,j.shop_hours+hours-b.shop_hours,jsonb_build_array(jsonb_build_object(''id'',b.booking_id,''updatedAt'',b.updated_at,''hours'',hours)),true);
    UPDATE public.dg_native_jobs SET revision=revision+1,updated_at=now_at,updated_by_user_id=actor WHERE internal_job_id=p_job_id;
   END IF;';
 d:=replace(d,a,z);
 d:=replace(d,'IF p_operation IN(''edit'',''retire'',''add'') THEN','IF p_operation IN(''retire'',''add'') THEN');
 d:=replace(d,'SET completed_at=NULL,shop_hours=hours','SET legacy_assumed_completed=false,completed_at=NULL,shop_hours=hours');
 d:=replace(d,$text$SET shop_hours=hours,shop_hours_source='Estimated',revision=revision+1$text$,$text$SET production_calculated_hours=hours,production_adjustment=0,shop_hours=hours,shop_hours_source='Estimated',revision=revision+1$text$);
 EXECUTE d;
END;$patch$;
DO $legacy$ DECLARE d text; BEGIN
 d:=pg_get_functiondef('public.sync_native_job_calendar_obligations()'::regprocedure);
 d:=replace(d,'h.completed_at IS NOT NULL','(h.completed_at IS NOT NULL OR h.legacy_assumed_completed)');EXECUTE d;
 d:=pg_get_functiondef('public.sync_native_job_shop_date_to_production()'::regprocedure);
 d:=replace(d,'v_booking.completed_at IS NOT NULL','(v_booking.completed_at IS NOT NULL OR v_booking.legacy_assumed_completed)');EXECUTE d;
 d:=pg_get_functiondef('public.dg_job_production_is_complete(uuid)'::regprocedure);
 d:=replace(d,'bool_and(b.completed_at IS NOT NULL)','bool_and(b.completed_at IS NOT NULL OR b.legacy_assumed_completed)');EXECUTE d;
END;$legacy$;
-- Calendar/Planning need the same read-only published rates for the shared calculation.
-- Publication remains Administration-only; business/profile checks stay inside the retained functions.
DO $rates$ DECLARE r record; d text; BEGIN
 FOR r IN SELECT oid FROM pg_proc WHERE pronamespace='public'::regnamespace AND proname LIKE 'dg_load_shop_time_rates%' LOOP
 d:=pg_get_functiondef(r.oid);
 IF strpos(d,'permission_key in (''jobs'', ''settings'')')>0 THEN d:=replace(d,'permission_key in (''jobs'', ''settings'')','permission_key in (''jobs'', ''settings'', ''calendar'', ''production'')');EXECUTE d;END IF;
 END LOOP;
END;$rates$;
-- No live checkpoint writes after retirement. Preserve definitions/history and unrelated grants.
DO $retire$ DECLARE r record; BEGIN FOR r IN SELECT oid::regprocedure AS signature FROM pg_proc WHERE pronamespace='public'::regnamespace AND proname IN('create_production_flow_checkpoint','revise_production_flow_checkpoint','void_production_flow_checkpoint') LOOP EXECUTE format('REVOKE EXECUTE ON FUNCTION %s FROM PUBLIC,anon,authenticated,service_role',r.signature); END LOOP; END;$retire$;
-- Released source: 20261212020306_production_allocation_metadata_read.sql
-- Bounded trusted server projection. Does not grant access to native-job tables.
CREATE FUNCTION public.dg_read_production_job_metadata(p_job_ids uuid[],p_include_lines boolean DEFAULT false)
RETURNS TABLE(internal_job_id uuid,revision bigint,shop_hours numeric,production_calculated_hours numeric,production_adjustment numeric,production_rate_revision bigint,lines jsonb)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $function$
BEGIN
 IF COALESCE(cardinality(p_job_ids),0) NOT BETWEEN 1 AND 100
    OR array_position(p_job_ids,NULL) IS NOT NULL
    OR (p_include_lines IS TRUE AND cardinality(p_job_ids)<>1)
 THEN RAISE EXCEPTION 'production_hours.invalid_metadata_request' USING ERRCODE='22023'; END IF;
 RETURN QUERY SELECT j.internal_job_id,j.revision::bigint,j.shop_hours::numeric,
 j.production_calculated_hours::numeric,j.production_adjustment::numeric,j.production_rate_revision::bigint,
 CASE WHEN p_include_lines IS TRUE THEN COALESCE((SELECT jsonb_agg(to_jsonb(l) ORDER BY l.line_index,l.line_id)
 FROM public.dg_native_job_lines l WHERE l.internal_job_id=j.internal_job_id),'[]'::jsonb) ELSE NULL::jsonb END
 FROM public.dg_native_jobs j WHERE j.internal_job_id=ANY(p_job_ids) AND j.archived_at IS NULL;
END;$function$;
REVOKE ALL ON FUNCTION public.dg_read_production_job_metadata(uuid[],boolean) FROM PUBLIC,anon,authenticated,service_role;
GRANT EXECUTE ON FUNCTION public.dg_read_production_job_metadata(uuid[],boolean) TO service_role;
-- Released source: 20261212061658_optional_production_reopen_reason.sql
-- Reopening keeps automatic audit history without requiring operator prose.
DO $migration$
DECLARE definition text;
BEGIN
 SELECT pg_get_functiondef('public.dg_change_production_allocation(uuid,uuid,bigint,text,jsonb)'::regprocedure) INTO definition;
 IF position('production_allocations.reason_required' in definition)=0 THEN RAISE EXCEPTION 'Unexpected allocation function version'; END IF;
 definition:=replace(definition,
 $old$IF p_operation='reopen' AND ((b.completed_at IS NULL AND NOT b.legacy_assumed_completed) OR NULLIF(btrim(p_input->>'reason'),'') IS NULL OR length(p_input->>'reason')>500) THEN RAISE EXCEPTION 'production_allocations.reason_required'; END IF;$old$,
 $new$IF p_operation='reopen' AND (b.completed_at IS NULL AND NOT b.legacy_assumed_completed) THEN RAISE EXCEPTION 'production_allocations.ineligible'; END IF;$new$);
 definition:=replace(definition,$old$CASE WHEN p_operation='reopen' THEN btrim(p_input->>'reason') ELSE NULL END$old$,
 $new$CASE WHEN p_operation='reopen' THEN 'Reopened production allocation' ELSE NULL END$new$);
 IF position('production_allocations.reason_required' in definition)>0 OR position('Reopened production allocation' in definition)=0 THEN RAISE EXCEPTION 'Reopen patch mismatch'; END IF;
 EXECUTE definition;
END $migration$;
-- Released source: 20261212010000_production_allocation_reversibility.sql
-- v1.1.2: preserve the established transaction, authorization, retry and audit envelope.
DO $patch$
DECLARE d text; old text;
BEGIN
 d:=pg_get_functiondef('public.dg_change_production_allocation(uuid,uuid,bigint,text,jsonb)'::regprocedure);
 old:=d;
 d:=replace(d,'''start'',''split''','''start'',''unstart'',''combine'',''split''');
 d:=replace(d,'''split'',''partial'',''complete'',''reopen'',''edit'',''move'',''add'',''retire'',''recover''','''combine'',''split'',''partial'',''complete'',''reopen'',''edit'',''move'',''add'',''retire'',''recover''');
 d:=replace(d,$a$ SELECT * INTO j FROM public.dg_native_jobs$a$,$b$ IF p_operation='retire' THEN RAISE EXCEPTION 'production_allocations.delete_protected'; END IF;
 SELECT * INTO j FROM public.dg_native_jobs$b$);
 d:=replace(d,$a$ IF p_operation='start' THEN
  UPDATE$a$,$b$ IF p_operation='unstart' THEN
  IF EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=p_job_id AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL AND (completed_at IS NOT NULL OR legacy_assumed_completed)) THEN RAISE EXCEPTION 'production_allocations.completed_remains'; END IF;
  UPDATE public.dg_production_plans SET started_at=NULL,started_by=NULL WHERE job_id=p_job_id;
 ELSIF p_operation='start' THEN
  UPDATE$b$);
 d:=replace(d,$a$  ELSIF p_operation='retire' THEN$a$,$b$  ELSIF p_operation='combine' THEN
   SELECT * INTO child FROM public.dg_production_bookings WHERE booking_id=p_input->>'destinationId' AND linked_internal_job_id=p_job_id
    AND booking_id<>b.booking_id AND booking_kind='production' AND deleted_at IS NULL AND cancelled_at IS NULL
    AND status='active' AND schedule_status='confirmed' AND board_visible IS DISTINCT FROM false AND NOT locked
    AND completed_at IS NULL AND NOT legacy_assumed_completed;
   IF NOT FOUND THEN RAISE EXCEPTION 'production_allocations.ineligible_destination'; END IF;
   IF (p_input->>'destinationUpdatedAt')::timestamptz IS DISTINCT FROM child.updated_at THEN RAISE EXCEPTION 'production_allocations.stale_booking'; END IF;
   IF p_input ? 'date' OR p_input ? 'hours' OR p_input ? 'beforeId' THEN RAISE EXCEPTION 'production_allocations.invalid_request'; END IF;
   IF child.shop_hours IS NULL OR child.shop_hours<=0 THEN RAISE EXCEPTION 'production_allocations.invalid_hours'; END IF;
   UPDATE public.dg_production_bookings SET shop_hours=child.shop_hours+b.shop_hours,updated_at=now_at,updated_by=actor::text WHERE booking_id=child.booking_id;
   UPDATE public.dg_production_bookings SET deleted_at=now_at,updated_at=now_at,updated_by=actor::text WHERE booking_id=b.booking_id;
  ELSIF p_operation='retire' THEN$b$);
 IF d=old OR strpos(d,'ineligible_destination')=0 OR strpos(d,'completed_remains')=0 THEN RAISE EXCEPTION 'production_allocations.unexpected_reversibility_source'; END IF;
 EXECUTE d;
 -- Whole-booking Delete stays available for standalone production; linked work is protected.
 d:=pg_get_functiondef('public.delete_calendar_production_booking(uuid,text,date,timestamptz)'::regprocedure);
 old:=$a$  UPDATE public.dg_production_bookings SET deleted_at=$a$;
 IF strpos(d,old)=0 THEN RAISE EXCEPTION 'production_allocations.unexpected_delete_source'; END IF;
 d:=replace(d,old,$b$  IF v_booking.linked_internal_job_id IS NOT NULL THEN RAISE EXCEPTION 'production_booking_delete.linked_production_protected'; END IF;
$b$||old);
 EXECUTE d;
END;$patch$;
COMMIT;
