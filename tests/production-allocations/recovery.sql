-- Build a synthetic Crown Isle-like state inside the disposable DB only.
-- The actual DG-000084 UUID is deliberately absent from these files.
INSERT INTO public.dg_user_permissions(user_id,permission_key,access_level) VALUES('d0600000-0000-4000-8000-000000000002','administration','use') ON CONFLICT(user_id,permission_key) DO UPDATE SET access_level='use';
CREATE TEMP TABLE recovery_targets(canonical text,experimental text,delivery jsonb,lines jsonb,history jsonb);
DO $$DECLARE canonical text; experimental text; other text;
BEGIN
 SELECT booking_id INTO experimental FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND completed_at IS NOT NULL AND deleted_at IS NULL LIMIT 1;
 SELECT booking_id INTO canonical FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND completed_at IS NULL AND deleted_at IS NULL ORDER BY created_at LIMIT 1;
 -- Fixture setup, not a supported application mutation. No hosted invocation.
 INSERT INTO public.dg_production_allocation_context VALUES(txid_current(),'d0610000-0000-4000-8000-000000000001');
 UPDATE public.dg_production_bookings SET shop_hours=1 WHERE booking_id=experimental;
 UPDATE public.dg_production_bookings SET shop_hours=9 WHERE booking_id=canonical;
 UPDATE public.dg_production_bookings SET deleted_at=clock_timestamp() WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND booking_id NOT IN(canonical,experimental) AND deleted_at IS NULL;
 DELETE FROM public.dg_production_allocation_context WHERE tx=txid_current();
 INSERT INTO recovery_targets VALUES(canonical,experimental,
 (SELECT jsonb_agg(to_jsonb(i) ORDER BY item_id) FROM public.dg_calendar_items i WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001'),
 (SELECT jsonb_agg(to_jsonb(l) ORDER BY line_id) FROM public.dg_native_job_lines l WHERE internal_job_id='d0610000-0000-4000-8000-000000000001'),
 (SELECT jsonb_agg(to_jsonb(e) ORDER BY event_id) FROM public.dg_production_booking_completion_events e));
END;$$;
DO $$DECLARE canonical public.dg_production_bookings%ROWTYPE; experimental public.dg_production_bookings%ROWTYPE; original_date text; original_order bigint; snapshot jsonb;
BEGIN
 SELECT * INTO canonical FROM public.dg_production_bookings WHERE booking_id=(SELECT r.canonical FROM recovery_targets r);
 SELECT * INTO experimental FROM public.dg_production_bookings WHERE booking_id=(SELECT r.experimental FROM recovery_targets r);
 original_date:=canonical.production_date;original_order:=canonical.day_order;
 PERFORM pg_temp.act(canonical.booking_id,'recover',jsonb_build_object('hours',11,'verifiedEstimate',11,'estimateSource','Estimated','carryAcknowledgements',jsonb_build_array('d0630000-0000-4000-8000-000000000001:1','d0630000-0000-4000-8000-000000000002:2'),'reason','TEST reviewed one-hour experiment retirement; restore computed estimate','retire',jsonb_build_array(jsonb_build_object('id',experimental.booking_id,'updatedAt',experimental.updated_at))));
 IF (SELECT count(*) FROM public.dg_production_bookings WHERE linked_internal_job_id=canonical.linked_internal_job_id AND deleted_at IS NULL AND cancelled_at IS NULL)<>1 THEN RAISE EXCEPTION 'recovery left multiple active allocations';END IF;
 IF NOT EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE booking_id=canonical.booking_id AND shop_hours=11 AND completed_at IS NULL AND production_date=original_date AND day_order=original_order) THEN RAISE EXCEPTION 'recovery target mismatch';END IF;
 IF NOT EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE booking_id=experimental.booking_id AND deleted_at IS NOT NULL AND completed_at=experimental.completed_at AND shop_hours=1) THEN RAISE EXCEPTION 'experimental audit/history destroyed';END IF;
 IF NOT EXISTS(SELECT 1 FROM public.dg_native_jobs WHERE internal_job_id=canonical.linked_internal_job_id AND shop_hours=11 AND shop_hours_source='Estimated') THEN RAISE EXCEPTION 'estimate not restored';END IF;
 IF (SELECT jsonb_agg(to_jsonb(i) ORDER BY item_id) FROM public.dg_calendar_items i WHERE linked_internal_job_id=canonical.linked_internal_job_id) IS DISTINCT FROM (SELECT delivery FROM recovery_targets) THEN RAISE EXCEPTION 'recovery changed delivery';END IF;
 IF (SELECT jsonb_agg(to_jsonb(l) ORDER BY line_id) FROM public.dg_native_job_lines l WHERE internal_job_id=canonical.linked_internal_job_id) IS DISTINCT FROM (SELECT lines FROM recovery_targets) THEN RAISE EXCEPTION 'recovery changed lines or prices';END IF;
 IF (SELECT jsonb_agg(to_jsonb(e) ORDER BY event_id) FROM public.dg_production_booking_completion_events e) IS DISTINCT FROM (SELECT history FROM recovery_targets) THEN RAISE EXCEPTION 'recovery rewrote completion history';END IF;
END;$$;
