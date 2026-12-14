-- Local candidate only. Apply after the managed allocation package, never standalone.
BEGIN;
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
COMMIT;
