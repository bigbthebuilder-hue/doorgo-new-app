-- v1.1.2: preserve the established transaction, authorization, retry and audit envelope.
BEGIN;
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
