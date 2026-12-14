-- First attempted operation must not leave a half-adopted plan on carry conflict.
DO $$DECLARE j jsonb; b public.dg_production_bookings%ROWTYPE; id uuid; rev bigint;
BEGIN
 j:=public.dg_create_native_job(extensions.gen_random_uuid(),'native',NULL,NULL,
 '{"customer":"TEST Failed Adoption","biztrack_sales_order":"9999761","lifecycle_stage":"Confirmed Job","shop_hours":11,"shop_hours_source":"Manual","shop_date":"2026-12-07"}',
 '[{"line_id":"d0620000-0000-4000-8000-000000000099","line_index":1,"line_status":"Active","mode":"Interior","config":"D","width":"30","height":"80","qty":1,"door_type":"TEST"}]');
 id:=(j->'job'->>'internal_job_id')::uuid;
 SELECT revision INTO rev FROM public.dg_native_jobs WHERE internal_job_id=id;
 SELECT * INTO b FROM public.dg_production_bookings WHERE linked_internal_job_id=id AND deleted_at IS NULL;
 BEGIN PERFORM public.dg_change_production_allocation(extensions.gen_random_uuid(),id,0,'split',jsonb_build_object('jobRevision',rev,'bookingId',b.booking_id,'updatedAt',b.updated_at,'hours',7,'date','2026-12-17'));RAISE EXCEPTION 'unacknowledged adoption accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.potential_carry_overlap' THEN RAISE;END IF;END;
 IF EXISTS(SELECT 1 FROM public.dg_production_plans WHERE job_id=id) OR EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=id AND allocation_managed) THEN RAISE EXCEPTION 'failed adoption left partial state';END IF;
 IF (SELECT count(*) FROM public.dg_production_bookings WHERE linked_internal_job_id=id)<>1 OR NOT EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE booking_id=b.booking_id AND shop_hours=11 AND production_date='2026-12-07') THEN RAISE EXCEPTION 'failed adoption changed obligation';END IF;
END;$$;
