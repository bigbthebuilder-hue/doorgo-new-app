-- DG01/DG03 local candidate. No historical adoption, row rewrite or hosted authority.
BEGIN;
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
COMMIT;
