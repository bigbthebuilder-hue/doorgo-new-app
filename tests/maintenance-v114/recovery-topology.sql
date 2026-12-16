-- Synthetic mirror of the relevant relationship structure only. No actual customer identifier/data.
BEGIN;
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000002',true);
DO $test$
DECLARE j jsonb; h jsonb; ls jsonb; old_id text; new_id text; old_row jsonb; id uuid; result jsonb; stamp timestamptz;
BEGIN
 ls:='[{"line_index":1,"line_status":"Active","mode":"Interior","config":"D","width":"2''6\"","height":"6''8\"","qty":1,"door_type":"TEST recovery topology"}]';
 h:='{"biztrack_sales_order":"9911498","customer":"TEST v114 recovery topology","lifecycle_stage":"Confirmed Job","salesperson":"TEST original salesperson","shop_hours":1,"shop_hours_source":"Estimated","po_numbers":[],"shop_date":null,"production_model":{"calculated":1}}';
 j:=public.dg_create_native_job(extensions.gen_random_uuid(),'native',NULL,NULL,h,ls);id:=(j->'job'->>'internal_job_id')::uuid;
 result:=public.create_calendar_item(extensions.gen_random_uuid(),'production',NULL,NULL,'TEST v114 original standalone','9911498','TEST original salesperson',2,NULL,NULL,NULL,NULL);old_id:=result->>'id';
 UPDATE public.dg_production_bookings SET deleted_at=clock_timestamp() WHERE booking_id=old_id;
 SELECT to_jsonb(b) INTO old_row FROM public.dg_production_bookings b WHERE booking_id=old_id;
 result:=public.create_calendar_item(extensions.gen_random_uuid(),'production','2027-01-12',NULL,'TEST v114 later standalone','9911498','TEST creator',NULL,NULL,NULL,NULL,NULL);new_id:=result->>'id';
 -- Saving a modeled Job with no plan can attach the later standalone row through retained synchronization.
 result:=public.dg_update_native_job(id,(j->'job'->>'revision')::bigint,h||'{"shop_hours":0,"shop_hours_source":"Manual","production_model":{"calculated":1}}',ls);
 IF NOT EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE booking_id=new_id AND linked_internal_job_id=id AND NOT allocation_managed AND production_date IS NULL AND shop_hours=0) THEN RAISE EXCEPTION 'v114.reference_topology_not_reproduced';END IF;
 SELECT updated_at INTO stamp FROM public.dg_production_bookings WHERE booking_id=new_id;
 result:=public.dg_schedule_native_production(extensions.gen_random_uuid(),id,jsonb_build_object('jobRevision',(result->'job'->>'revision')::bigint,'date','2027-01-12','hours',1,'model',jsonb_build_object('calculated',1,'planRevision',0,'confirmed',true,'changes',jsonb_build_array(jsonb_build_object('id',new_id,'updatedAt',stamp,'hours',1)))));
 IF NOT EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE booking_id=new_id AND linked_internal_job_id=id AND allocation_managed AND production_date='2027-01-12' AND shop_hours=1) THEN RAISE EXCEPTION 'v114.reference_recovery_failed';END IF;
 IF old_row IS DISTINCT FROM (SELECT to_jsonb(b) FROM public.dg_production_bookings b WHERE booking_id=old_id) THEN RAISE EXCEPTION 'v114.old_deleted_history_changed';END IF;
 IF (SELECT sum(shop_hours) FROM public.dg_production_bookings WHERE linked_internal_job_id=id AND deleted_at IS NULL AND cancelled_at IS NULL)<>1 THEN RAISE EXCEPTION 'v114.reference_recovery_duplicate_capacity';END IF;
END;$test$;
SET CONSTRAINTS ALL IMMEDIATE;
ROLLBACK;
SELECT 'v114 reference relationship topology reproduced and atomic recovery rehearsed without altering old deleted booking: PASS' result;
