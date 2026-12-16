-- Execute only through the dg_acceptance remapper, on the isolated Test project. All fixtures roll back.
BEGIN;
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000002',true);
DO $test$
DECLARE c uuid; j jsonb; h jsonb; ls jsonb; booking text; stamp timestamptz; result jsonb; repeated jsonb;
 choice text; target numeric; i int:=0; input jsonb; revision bigint; before_booking jsonb;
BEGIN
 ls:='[{"line_index":1,"line_status":"Active","mode":"Interior","config":"D","width":"2''6\"","height":"6''8\"","qty":1,"door_type":"TEST v114 Door","custom_slab":"No","hand":"LH","prep":"YES","jamb_width":"4-9/16\"","jamb_type":"Primed","sill":"NONE","weatherstrip":"","hinge_type":"REG","material":"wood"}]';
 FOREACH choice IN ARRAY ARRAY['scheduled','calculated','agree'] LOOP
  i:=i+1;c:=extensions.gen_random_uuid();
  result:=public.create_calendar_item(extensions.gen_random_uuid(),'production','2027-01-12',NULL,'TEST v114 Association','991140'||i,'TEST scheduled salesperson',CASE WHEN choice='agree' THEN 1 ELSE 2 END,NULL,NULL,NULL,NULL);
  booking:=result->>'id';SELECT updated_at,to_jsonb(b) INTO stamp,before_booking FROM public.dg_production_bookings b WHERE booking_id=booking;
  h:=jsonb_build_object('customer','TEST v114 Association','lifecycle_stage','Confirmed Job','salesperson','TEST Job salesperson','shop_hours',1,'shop_hours_source','Estimated','po_numbers','[]'::jsonb,'production_model',jsonb_build_object('calculated',1));
  j:=public.dg_create_native_job(extensions.gen_random_uuid(),'native',NULL,NULL,h,ls);
  h:=h||jsonb_build_object('biztrack_sales_order','991140'||i,'production_model',jsonb_build_object('calculated',1,'association',jsonb_build_object('commandId',c,'bookingId',booking,'updatedAt',stamp,'hoursChoice',choice)));
  result:=public.dg_save_native_job_association(c,(j->'job'->>'internal_job_id')::uuid,(j->'job'->>'revision')::bigint,h,ls,'[]');
  repeated:=public.dg_save_native_job_association(c,(j->'job'->>'internal_job_id')::uuid,(j->'job'->>'revision')::bigint,h,ls,'[]');
  IF result IS DISTINCT FROM repeated THEN RAISE EXCEPTION 'v114.retry_result_changed';END IF;
  target:=CASE WHEN choice='scheduled' THEN 2 ELSE 1 END;
  IF (result->'job'->>'shop_hours')::numeric<>target OR (SELECT sum(shop_hours) FROM public.dg_production_bookings WHERE linked_internal_job_id=(j->'job'->>'internal_job_id')::uuid AND deleted_at IS NULL)<>target THEN RAISE EXCEPTION 'v114.association_unbalanced';END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE booking_id=booking AND production_date='2027-01-12' AND salesperson='TEST scheduled salesperson' AND allocation_managed AND deleted_at IS NULL) THEN RAISE EXCEPTION 'v114.booking_identity_date_salesperson_lost';END IF;
  BEGIN PERFORM public.dg_save_native_job_association(c,(j->'job'->>'internal_job_id')::uuid,(j->'job'->>'revision')::bigint,h||'{"notes":"different command"}',ls,'[]');RAISE EXCEPTION 'v114.conflicting_retry_accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_association.command_conflict' THEN RAISE;END IF;END;
  SELECT p.revision INTO revision FROM public.dg_production_plans p WHERE job_id=(j->'job'->>'internal_job_id')::uuid;
  SELECT updated_at INTO stamp FROM public.dg_production_bookings WHERE booking_id=booking;
  input:=jsonb_build_object('jobRevision',(result->'job'->>'revision')::bigint,'date','2027-01-13','hours',target+1,'model',jsonb_build_object('calculated',1,'planRevision',revision,'confirmed',true,'changes',jsonb_build_array(jsonb_build_object('id',booking,'updatedAt',stamp,'hours',target+1))));
  c:=extensions.gen_random_uuid();repeated:=public.dg_schedule_native_production(c,(j->'job'->>'internal_job_id')::uuid,input);
  IF repeated IS DISTINCT FROM public.dg_schedule_native_production(c,(j->'job'->>'internal_job_id')::uuid,input) THEN RAISE EXCEPTION 'v114.schedule_retry_changed';END IF;
  IF NOT EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE booking_id=booking AND shop_hours=target+1 AND production_date='2027-01-13') THEN RAISE EXCEPTION 'v114.positive_hours_or_move_failed';END IF;
  BEGIN PERFORM public.dg_schedule_native_production(extensions.gen_random_uuid(),(j->'job'->>'internal_job_id')::uuid,input);RAISE EXCEPTION 'v114.stale_schedule_accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'calendar_item.stale_job' THEN RAISE;END IF;END;
 END LOOP;
END;$test$;
SET CONSTRAINTS ALL IMMEDIATE;
ROLLBACK;
SELECT 'v114 association choices, identity, balance, Calendar positive save, retries and stale-write checks: PASS' result;
