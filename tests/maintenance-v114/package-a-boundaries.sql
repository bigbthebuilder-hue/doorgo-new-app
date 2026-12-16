BEGIN;
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000002',true);
DO $test$
DECLARE j jsonb; h jsonb; ls jsonb; result jsonb; booking text; stamp timestamptz; c uuid; input jsonb; id uuid; n int;
BEGIN
 ls:='[{"line_index":1,"line_status":"Active","mode":"Interior","config":"D","width":"2''6\"","height":"6''8\"","qty":1,"door_type":"TEST v114 Boundary"}]';
 -- New Job association is one atomic operation and a retry cannot create a second Job.
 result:=public.create_calendar_item(extensions.gen_random_uuid(),'production','2027-01-12',NULL,'TEST v114 New association','9911410','TEST scheduled',2,NULL,NULL,NULL,NULL);
 booking:=result->>'id';SELECT updated_at INTO stamp FROM public.dg_production_bookings WHERE booking_id=booking;c:=extensions.gen_random_uuid();
 h:=jsonb_build_object('customer','TEST v114 New association','lifecycle_stage','Confirmed Job','salesperson','TEST Job','biztrack_sales_order','9911410','shop_hours',1,'shop_hours_source','Estimated','po_numbers','[]'::jsonb,'production_model',jsonb_build_object('calculated',1,'association',jsonb_build_object('commandId',c,'bookingId',booking,'updatedAt',stamp,'hoursChoice','scheduled')));
 result:=public.dg_save_native_job_association(c,NULL,NULL,h,ls,'[]');
 IF result IS DISTINCT FROM public.dg_save_native_job_association(c,NULL,NULL,h,ls,'[]') THEN RAISE EXCEPTION 'v114.new_association_retry';END IF;
 -- Known zero is preserved, not interpreted as unknown or a default value.
 h:='{"customer":"TEST v114 Zero","lifecycle_stage":"Confirmed Job","salesperson":"TEST Job","shop_hours":0,"shop_hours_source":"Manual","po_numbers":[],"production_model":{"calculated":1}}';
 j:=public.dg_create_native_job(extensions.gen_random_uuid(),'native',NULL,NULL,h,ls);id:=(j->'job'->>'internal_job_id')::uuid;
 result:=public.dg_schedule_native_production(extensions.gen_random_uuid(),id,jsonb_build_object('jobRevision',(j->'job'->>'revision')::bigint,'date','2027-01-12','hours',0,'model',jsonb_build_object('calculated',1)));
 IF NOT EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE booking_id=result->>'id' AND shop_hours=0 AND production_date='2027-01-12' AND allocation_managed) THEN RAISE EXCEPTION 'v114.zero_lost';END IF;
 -- Unknown stays NULL and unmanaged rather than creating a fabricated zero-hour plan.
 h:='{"customer":"TEST v114 Unknown","lifecycle_stage":"Confirmed Job","salesperson":"TEST Job","shop_hours":null,"po_numbers":[]}';
 j:=public.dg_create_native_job(extensions.gen_random_uuid(),'native',NULL,NULL,h,ls);id:=(j->'job'->>'internal_job_id')::uuid;
 result:=public.dg_schedule_native_production(extensions.gen_random_uuid(),id,jsonb_build_object('jobRevision',(j->'job'->>'revision')::bigint,'date','2027-01-12','hours',NULL,'model',jsonb_build_object('calculated',NULL)));
 IF NOT EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE booking_id=result->>'id' AND shop_hours IS NULL AND NOT allocation_managed) THEN RAISE EXCEPTION 'v114.unknown_coerced';END IF;
 -- Failed blank attempt leaves the previous positive/zero total and revision unchanged.
 SELECT to_jsonb(x) INTO j FROM public.dg_native_jobs x WHERE internal_job_id=id;
 BEGIN PERFORM public.dg_schedule_native_production(extensions.gen_random_uuid(),id,jsonb_build_object('jobRevision',(j->>'revision')::bigint,'date','2027-01-13','hours',1,'model',jsonb_build_object('planRevision',0,'calculated',NULL)));RAISE EXCEPTION 'v114.unknown_estimate_accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_hours.reliable_estimate_required' THEN RAISE;END IF;END;
 IF j IS DISTINCT FROM (SELECT to_jsonb(x) FROM public.dg_native_jobs x WHERE internal_job_id=id) THEN RAISE EXCEPTION 'v114.failed_save_mutated_job';END IF;
 -- Multiple standalone matches remain protected; native duplicate protection is never weakened.
 FOR n IN 1..2 LOOP PERFORM public.create_calendar_item(extensions.gen_random_uuid(),'production','2027-01-12',NULL,'TEST v114 Ambiguous','9911411','TEST scheduled',2,NULL,NULL,NULL,NULL);END LOOP;
 SELECT booking_id,updated_at INTO booking,stamp FROM public.dg_production_bookings WHERE job_id='9911411' AND deleted_at IS NULL LIMIT 1;
 c:=extensions.gen_random_uuid();h:=jsonb_build_object('customer','TEST v114 Ambiguous','lifecycle_stage','Confirmed Job','salesperson','TEST Job','biztrack_sales_order','9911411','shop_hours',1,'po_numbers','[]'::jsonb,'production_model',jsonb_build_object('calculated',1,'association',jsonb_build_object('commandId',c,'bookingId',booking,'updatedAt',stamp,'hoursChoice','scheduled')));
 BEGIN PERFORM public.dg_save_native_job_association(c,NULL,NULL,h,ls,'[]');RAISE EXCEPTION 'v114.ambiguous_accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_association.ambiguous_or_ineligible' THEN RAISE;END IF;END;
 IF EXISTS(SELECT 1 FROM public.dg_native_jobs WHERE biztrack_sales_order='9911411') THEN RAISE EXCEPTION 'v114.failed_create_not_rolled_back';END IF;
END;$test$;
SET CONSTRAINTS ALL IMMEDIATE;
ROLLBACK;
SELECT 'v114 new Job association, zero, unknown, atomic failure, ambiguous-match rejection: PASS' result;
