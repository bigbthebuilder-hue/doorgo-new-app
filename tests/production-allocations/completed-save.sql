-- Disposable synthetic local database only. Never run against hosted/customer records.
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000002',false);
CREATE FUNCTION pg_temp.save_completed_test() RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE j jsonb;
BEGIN
 j:=public.dg_get_native_job('d0610000-0000-4000-8000-000000000001',false);
 RETURN public.dg_update_native_job_with_labels('d0610000-0000-4000-8000-000000000001',(j->'job'->>'revision')::bigint,
 '{"biztrack_sales_order":"21904","customer":"TEST Allocation Save Guard","lifecycle_stage":"Confirmed Job","shop_hours":11,"shop_hours_source":"Manual","po_numbers":["21904"],"fulfillment_plan":"Delivery","delivery_date":"2027-01-07","shop_date":"2027-01-05"}',
 '[{"line_id":"d0620000-0000-4000-8000-000000000001","line_index":1,"line_status":"Active","mode":"Interior","config":"D","width":"30","height":"80","qty":1,"door_type":"TEST Door"}]','[]');
END;$$;
SET ROLE authenticated;
SELECT pg_temp.save_completed_test();
RESET ROLE;
UPDATE public.dg_production_bookings SET completed_at='2027-01-05T20:00:00Z'
WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001';
CREATE TEMP TABLE allocation_before AS SELECT
 (SELECT jsonb_agg(to_jsonb(b) ORDER BY booking_id) FROM public.dg_production_bookings b WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001') AS bookings,
 (SELECT jsonb_agg(to_jsonb(i) ORDER BY item_id) FROM public.dg_calendar_items i WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001') AS delivery;
SET ROLE authenticated;
SELECT pg_temp.save_completed_test();
SELECT pg_temp.save_completed_test();
RESET ROLE;
DO $$BEGIN
 IF (SELECT jsonb_agg(to_jsonb(b) ORDER BY booking_id) FROM public.dg_production_bookings b WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001') IS DISTINCT FROM (SELECT bookings FROM allocation_before)
 THEN RAISE EXCEPTION 'completed history changed or production recreated'; END IF;
 IF (SELECT count(*) FROM public.dg_calendar_items WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001')<>jsonb_array_length((SELECT delivery FROM allocation_before))
 THEN RAISE EXCEPTION 'fulfillment duplicated'; END IF;
 IF NOT EXISTS(SELECT 1 FROM public.dg_calendar_items WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND scheduled_date='2027-01-07') THEN RAISE EXCEPTION 'delivery moved'; END IF;
END;$$;
