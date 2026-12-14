-- Synthetic isolated scenarios; never execute against hosted records.
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000002',false);
CREATE FUNCTION pg_temp.alloc(op text,payload jsonb DEFAULT '{}') RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE j jsonb; rev bigint; b jsonb;
BEGIN
 j:=public.dg_get_native_job('d0610000-0000-4000-8000-000000000001',false);
 SELECT revision INTO rev FROM public.dg_production_plans WHERE job_id='d0610000-0000-4000-8000-000000000001';
 SELECT to_jsonb(x) INTO b FROM public.dg_production_bookings x WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND deleted_at IS NULL ORDER BY created_at LIMIT 1;
 RETURN public.dg_change_production_allocation(extensions.gen_random_uuid(),'d0610000-0000-4000-8000-000000000001',COALESCE(rev,0),op,
 jsonb_build_object('jobRevision',(j->'job'->>'revision')::bigint,'bookingId',b->>'booking_id','updatedAt',b->>'updated_at')||payload);
END;$$;
-- Calendar permission fixture mirrors existing Calendar operational authorization.
INSERT INTO public.dg_user_permissions(user_id,permission_key,access_level) VALUES('d0600000-0000-4000-8000-000000000002','calendar','use') ON CONFLICT(user_id,permission_key) DO UPDATE SET access_level='use';
UPDATE public.dg_production_bookings SET production_date='2026-12-07' WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001';
SELECT pg_temp.alloc('reopen','{"reason":"TEST start synthetic allocation scenarios"}');
SELECT pg_temp.alloc('start');
SELECT pg_temp.alloc('partial','{"hours":7,"date":"2026-12-08"}');
DO $$DECLARE remaining public.dg_production_bookings%ROWTYPE; jrev bigint; rev bigint; r jsonb;
BEGIN
 IF (SELECT sum(shop_hours) FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND deleted_at IS NULL)<>11 THEN RAISE EXCEPTION 'partial inflated total';END IF;
 IF NOT EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND shop_hours=7 AND completed_at IS NOT NULL AND production_date='2026-12-07') THEN RAISE EXCEPTION 'completed history';END IF;
 SELECT * INTO remaining FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND completed_at IS NULL AND deleted_at IS NULL;
 SELECT revision INTO rev FROM public.dg_production_plans WHERE job_id=remaining.linked_internal_job_id;
 SELECT revision INTO jrev FROM public.dg_native_jobs WHERE internal_job_id=remaining.linked_internal_job_id;
 r:=public.dg_change_production_allocation(extensions.gen_random_uuid(),remaining.linked_internal_job_id,rev,'move',jsonb_build_object('jobRevision',jrev,'bookingId',remaining.booking_id,'updatedAt',remaining.updated_at,'date','2026-12-10'));
 IF (SELECT production_date FROM public.dg_production_bookings WHERE booking_id=remaining.booking_id)<>'2026-12-10' THEN RAISE EXCEPTION 'independent movement';END IF;
 BEGIN PERFORM public.dg_change_production_allocation(extensions.gen_random_uuid(),remaining.linked_internal_job_id,rev,'move',jsonb_build_object('jobRevision',jrev,'bookingId',remaining.booking_id,'updatedAt',remaining.updated_at,'date','2026-12-11'));RAISE EXCEPTION 'stale accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.stale_revision' THEN RAISE; END IF;END;
 SELECT * INTO remaining FROM public.dg_production_bookings WHERE booking_id=remaining.booking_id;
 PERFORM public.dg_change_production_allocation(extensions.gen_random_uuid(),remaining.linked_internal_job_id,rev+1,'split',jsonb_build_object('jobRevision',jrev,'bookingId',remaining.booking_id,'updatedAt',remaining.updated_at,'hours',2,'date','2026-12-14'));
 IF (SELECT sum(shop_hours) FROM public.dg_production_bookings WHERE linked_internal_job_id=remaining.linked_internal_job_id AND deleted_at IS NULL)<>11 THEN RAISE EXCEPTION 'repeat split inflation';END IF;
 IF (SELECT started_at FROM public.dg_production_plans WHERE job_id=remaining.linked_internal_job_id) IS NULL THEN RAISE EXCEPTION 'started lost';END IF;
END;$$;
SELECT pg_temp.save_completed_test();
DO $$BEGIN
 IF (SELECT count(*) FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND deleted_at IS NULL)<>3 THEN RAISE EXCEPTION 'ordinary Save added or removed allocations';END IF;
 IF NOT EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND shop_hours=7 AND completed_at IS NOT NULL) THEN RAISE EXCEPTION 'save changed completed';END IF;
END;$$;
