-- Synthetic local fixture only. Never execute against a hosted database.
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000002',false);
CREATE FUNCTION pg_temp.dg02_save(so text, expected bigint DEFAULT NULL, label_changes jsonb DEFAULT '[]') RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE j jsonb; h jsonb;
BEGIN
 j:=public.dg_get_native_job('d0610000-0000-4000-8000-000000000001',false);
 h:=jsonb_build_object('biztrack_sales_order',so,'customer','TEST Vectis','lifecycle_stage','Confirmed Job','shop_hours',8.25,'shop_hours_source','Manual','po_numbers','["21904"]'::jsonb,'fulfillment_plan','Delivery','delivery_date','2027-01-07','shop_date',j->'job'->>'shop_date');
 RETURN public.dg_update_native_job_with_labels('d0610000-0000-4000-8000-000000000001',COALESCE(expected,(j->'job'->>'revision')::bigint),h,
 '[{"line_id":"d0620000-0000-4000-8000-000000000001","line_index":1,"line_status":"Active","mode":"Interior","config":"D","width":"30","height":"80","qty":2,"door_type":"TEST Smooth flush"}]',label_changes);
END;$$;
SET ROLE authenticated;
SELECT pg_temp.dg02_save('21904');
RESET ROLE;
-- Synthetic saved price, completed production history and existing audit event.
UPDATE public.dg_native_job_lines SET glass_calc=glass_calc||'{"sellingPrice":"125.50"}' WHERE line_id='d0620000-0000-4000-8000-000000000001';
UPDATE public.dg_native_jobs SET shop_date='2027-01-05' WHERE internal_job_id='d0610000-0000-4000-8000-000000000001';
UPDATE public.dg_production_bookings SET completed_at='2027-01-05 20:00:00+00' WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001';
CREATE TEMP TABLE dg02_before AS SELECT
 (SELECT jsonb_agg(to_jsonb(i) ORDER BY item_id) FROM public.dg_calendar_items i WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001') AS items,
 (SELECT jsonb_agg(to_jsonb(b) ORDER BY booking_id) FROM public.dg_production_bookings b WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001') AS bookings,
 (SELECT jsonb_agg(to_jsonb(e) ORDER BY command_id) FROM public.dg_calendar_edit_events e) AS events;
GRANT SELECT ON dg02_before TO authenticated;
SET ROLE authenticated;
DO $test$
DECLARE j jsonb; rev bigint; snap jsonb;
BEGIN
 j:=pg_temp.dg02_save('2044820');
 IF j->'job'->>'biztrack_sales_order'<>'2044820' OR j->'job'->'po_numbers'<>'["21904"]'::jsonb THEN RAISE EXCEPTION 'SO/PO'; END IF;
 IF j->'lines'->0->'glass_calc'->>'sellingPrice'<>'125.50' THEN RAISE EXCEPTION 'price lost by legacy-shaped renumber'; END IF;
 IF j->'lines'->0->>'line_id'<>'d0620000-0000-4000-8000-000000000001' OR j->'lines'->0->>'qty'<>'2'
   OR j->'lines'->0->'glass_calc'->>'labelProductCode'<>'TEST-PRODUCT' OR j->'lines'->0->'glass_calc'->>'labelSlabSku'<>'TEST-SLAB'
   OR j->'lines'->0->'glass_calc'->'labelIndividualDoorIds'<>'["TEST Room A","TEST Room B"]'::jsonb THEN RAISE EXCEPTION 'line metadata changed';END IF;
 snap:=j;rev:=(j->'job'->>'revision')::bigint;
 BEGIN PERFORM pg_temp.dg02_save('2044830',rev-1);RAISE EXCEPTION 'stale accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'native_job.stale_revision' THEN RAISE;END IF;END;
 BEGIN PERFORM pg_temp.dg02_save('2044830',rev,'[{"lineId":"d0620000-0000-4000-8000-000000000001","changes":{"productCode":{"expected":"WRONG","value":"TEST NEW"}}}]');RAISE EXCEPTION 'CAS accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'native_job.stale_labels' THEN RAISE;END IF;END;
 IF public.dg_get_native_job('d0610000-0000-4000-8000-000000000001',false) IS DISTINCT FROM snap THEN RAISE EXCEPTION 'failed save partial';END IF;
END;$test$;
RESET ROLE;
DO $test$
DECLARE old_i jsonb; old_b jsonb; n integer;
BEGIN
 SELECT items->0,bookings->0 INTO old_i,old_b FROM dg02_before;
 IF NOT EXISTS(SELECT 1 FROM public.dg_calendar_items WHERE item_id=(old_i->>'item_id')::uuid AND current_portion_id=(old_i->>'current_portion_id')::uuid
   AND scheduled_date='2027-01-07' AND sales_order='2044820' AND order_family_key='2044820' AND completed_at IS NULL) THEN RAISE EXCEPTION 'delivery identity/date changed';END IF;
 IF NOT EXISTS(SELECT 1 FROM public.dg_fulfillment_order_portions WHERE portion_id=(old_i->>'current_portion_id')::uuid AND sales_order='2044820' AND family_key='2044820') THEN RAISE EXCEPTION 'portion';END IF;
 SELECT count(*) INTO n FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001';
 IF n<>1 OR NOT EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE booking_id=old_b->>'booking_id' AND completed_at=(old_b->>'completed_at')::timestamptz AND production_date=old_b->>'production_date' AND job_id='2044820') THEN RAISE EXCEPTION 'completed production recreated';END IF;
 IF EXISTS(SELECT 1 FROM jsonb_array_elements((SELECT events FROM dg02_before)) e WHERE NOT EXISTS(SELECT 1 FROM public.dg_calendar_edit_events a WHERE to_jsonb(a)=e)) THEN RAISE EXCEPTION 'history rewritten';END IF;
 IF NOT EXISTS(SELECT 1 FROM public.dg_calendar_edit_events WHERE item_key='job:d0610000-0000-4000-8000-000000000001' AND before_values->>'salesOrder'='21904' AND after_values->>'salesOrder'='2044820') THEN RAISE EXCEPTION 'rename audit missing';END IF;
 IF EXISTS(SELECT 1 FROM public.dg_calendar_edit_events WHERE after_values->>'salesOrder'='2044830') THEN RAISE EXCEPTION 'failed rename audit leaked';END IF;
END;$test$;
-- Conflict with a standalone Calendar identity must not claim or change that item.
INSERT INTO public.dg_calendar_items(item_type,sales_order,customer_name,day_order,created_by_user_id,updated_by_user_id) VALUES('delivery','2044840','TEST Other order',2048,'d0600000-0000-4000-8000-000000000002','d0600000-0000-4000-8000-000000000002');
SET ROLE authenticated;
DO $$BEGIN
 BEGIN PERFORM pg_temp.dg02_save('2044840');RAISE EXCEPTION 'conflict accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'native_job.renumber_conflict' THEN RAISE;END IF;END;
 BEGIN PERFORM pg_temp.dg02_save(NULL);RAISE EXCEPTION 'clear accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'native_job.renumber_link_review' THEN RAISE;END IF;END;
END;$$;
RESET ROLE;
-- Completed fulfillment identity is also preserved, with no replacement appointment.
UPDATE public.dg_calendar_items SET completed_at='2027-01-07 20:00:00+00' WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001';
SET ROLE authenticated;
SELECT pg_temp.dg02_save('2044850');
RESET ROLE;
DO $$BEGIN
 IF (SELECT count(*) FROM public.dg_calendar_items WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001')<>1 OR NOT EXISTS(SELECT 1 FROM public.dg_calendar_items WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND sales_order='2044850' AND completed_at IS NOT NULL) THEN RAISE EXCEPTION 'completed delivery recreated';END IF;
END;$$;
-- An additional established backorder prevents a guessed cross-family renumber.
INSERT INTO public.dg_fulfillment_order_portions(linked_internal_job_id,family_key,sales_order,customer_name,created_by_user_id) VALUES('d0610000-0000-4000-8000-000000000001','2044850','2044851','TEST Vectis','d0600000-0000-4000-8000-000000000002');
SET ROLE authenticated;
DO $$BEGIN
 BEGIN PERFORM pg_temp.dg02_save('2044860');RAISE EXCEPTION 'family change accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'native_job.renumber_family_review' THEN RAISE;END IF;END;
END;$$;
RESET ROLE;
-- A completed primary plus a same-family backorder can be renumbered without guessing that backorder's number.
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000002',false);
SET ROLE authenticated;
SELECT pg_temp.dg02_save('2044852');
RESET ROLE;
DO $$BEGIN
 IF NOT EXISTS(SELECT 1 FROM public.dg_fulfillment_order_portions WHERE sales_order='2044851' AND family_key='2044850') THEN RAISE EXCEPTION 'backorder identity rewritten';END IF;
END;$$;
-- Another job and one of its backorders are both protected target identities.
INSERT INTO public.dg_native_jobs(internal_job_id,door_go_reference,biztrack_sales_order,visible_identifier,visible_identifier_kind,origin,customer,created_by_user_id,updated_by_user_id)
VALUES('d0610000-0000-4000-8000-000000000002','DG-000002','2044870','2044870','biztrack_sales_order','native','TEST Other job','d0600000-0000-4000-8000-000000000002','d0600000-0000-4000-8000-000000000002');
INSERT INTO public.dg_fulfillment_order_portions(linked_internal_job_id,family_key,sales_order,customer_name,created_by_user_id)
VALUES('d0610000-0000-4000-8000-000000000002','2044850','2044853','TEST Other job','d0600000-0000-4000-8000-000000000002');
SET ROLE authenticated;
DO $$BEGIN
 BEGIN PERFORM pg_temp.dg02_save('2044870');RAISE EXCEPTION 'job conflict accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'native_job.duplicate_sales_order' THEN RAISE;END IF;END;
 BEGIN PERFORM pg_temp.dg02_save('2044853');RAISE EXCEPTION 'portion conflict accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'native_job.renumber_conflict' THEN RAISE;END IF;END;
 BEGIN PERFORM pg_temp.dg02_save('NOT-A-NUMBER');RAISE EXCEPTION 'invalid SO accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'native_job.renumber_invalid' THEN RAISE;END IF;END;
END;$$;
RESET ROLE;
INSERT INTO public.dg_native_jobs(internal_job_id,door_go_reference,biztrack_sales_order,visible_identifier,visible_identifier_kind,origin,customer,created_by_user_id,updated_by_user_id) VALUES('d0610000-0000-4000-8000-000000000003','DG-000003','2044880','2044880','biztrack_sales_order','native','TEST No portion','d0600000-0000-4000-8000-000000000002','d0600000-0000-4000-8000-000000000002');
DO $$BEGIN
 -- A production-only Job has no authoritative fulfillment portion; NULL must not bypass target conflict checks.
 BEGIN UPDATE public.dg_native_jobs SET biztrack_sales_order='2044840' WHERE internal_job_id='d0610000-0000-4000-8000-000000000003';RAISE EXCEPTION 'unportioned conflict accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'native_job.renumber_conflict' THEN RAISE;END IF;END;
END;$$;
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000004',false);
SET ROLE authenticated;
DO $$BEGIN
 BEGIN PERFORM pg_temp.dg02_save('2044852');RAISE EXCEPTION 'viewer accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'native_job.permission_required' THEN RAISE;END IF;END;
 IF has_function_privilege('authenticated','public.dg_renumber_native_job_links()','EXECUTE') THEN RAISE EXCEPTION 'private trigger exposed';END IF;
END;$$;
RESET ROLE;
