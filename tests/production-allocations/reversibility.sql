-- Disposable local fixture only. Every mutation is rolled back after assertions.
BEGIN;
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000002',false);
DO $$DECLARE jid uuid:='d0610000-0000-4000-8000-000000000001'; b record; v_source text; target text; extra text; total numeric; model jsonb; fulfillment jsonb; done numeric; payload jsonb; rev bigint; cmd uuid; result jsonb; stamp timestamptz;
BEGIN
 SELECT to_jsonb(j) INTO model FROM public.dg_native_jobs j WHERE internal_job_id=jid;
 total:=(model->>'shop_hours')::numeric;
 SELECT jsonb_agg(to_jsonb(i) ORDER BY item_id) INTO fulfillment FROM public.dg_calendar_items i WHERE linked_internal_job_id=jid;
 -- Reopen every completed allocation explicitly, without combining or clearing Started.
 FOR b IN SELECT * FROM public.dg_production_bookings WHERE linked_internal_job_id=jid AND deleted_at IS NULL AND cancelled_at IS NULL AND (completed_at IS NOT NULL OR legacy_assumed_completed) LOOP
  PERFORM pg_temp.act(b.booking_id,'reopen','{"reason":"TEST reversibility"}');
 END LOOP;
 IF (SELECT started_at FROM public.dg_production_plans WHERE job_id=jid) IS NULL THEN RAISE EXCEPTION 'Reopen cleared Started';END IF;
 SELECT booking_id INTO target FROM public.dg_production_bookings WHERE linked_internal_job_id=jid AND deleted_at IS NULL AND cancelled_at IS NULL ORDER BY booking_id LIMIT 1;
 FOR b IN SELECT * FROM public.dg_production_bookings WHERE linked_internal_job_id=jid AND deleted_at IS NULL AND cancelled_at IS NULL AND booking_id<>target LOOP
  SELECT updated_at INTO stamp FROM public.dg_production_bookings WHERE booking_id=target;
  PERFORM pg_temp.act(b.booking_id,'combine',jsonb_build_object('destinationId',target,'destinationUpdatedAt',stamp));
 END LOOP;
 IF (SELECT shop_hours FROM public.dg_production_bookings WHERE booking_id=target)<>total THEN RAISE EXCEPTION 'Restoration lost hours';END IF;
 PERFORM pg_temp.act(target,'edit',jsonb_build_object('hours',total+2,'hoursConfirmed',true));
 SELECT to_jsonb(j) INTO model FROM public.dg_native_jobs j WHERE internal_job_id=jid;total:=(model->>'shop_hours')::numeric;
 IF (model->>'production_adjustment')::numeric=0 THEN RAISE EXCEPTION 'Manual adjustment fixture missing';END IF;
 PERFORM pg_temp.act(target,'unstart');
 IF (SELECT started_at FROM public.dg_production_plans WHERE job_id=jid) IS NOT NULL THEN RAISE EXCEPTION 'Unstart failed';END IF;
 -- Split to three allocations including same-day and undated destinations.
 PERFORM pg_temp.act(target,'split',jsonb_build_object('hours',total-2,'date','2026-12-10'));
 SELECT booking_id INTO v_source FROM public.dg_production_bookings WHERE linked_internal_job_id=jid AND deleted_at IS NULL AND cancelled_at IS NULL AND booking_id<>target;
 PERFORM pg_temp.act(v_source,'split','{"hours":1,"date":null}');
 SELECT booking_id INTO extra FROM public.dg_production_bookings WHERE linked_internal_job_id=jid AND deleted_at IS NULL AND cancelled_at IS NULL AND booking_id NOT IN(target,v_source);
 -- Rejection leaves every identity, total and audit unchanged.
 SELECT revision INTO rev FROM public.dg_production_plans WHERE job_id=jid;
 SELECT updated_at INTO stamp FROM public.dg_production_bookings WHERE booking_id=target;
 BEGIN PERFORM pg_temp.act(v_source,'combine',jsonb_build_object('destinationId',target,'destinationUpdatedAt',stamp-interval '1 second'));RAISE EXCEPTION 'Stale destination accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.stale_booking' THEN RAISE;END IF;END;
 BEGIN PERFORM pg_temp.act(v_source,'combine',jsonb_build_object('destinationId',v_source,'destinationUpdatedAt',stamp));RAISE EXCEPTION 'Self combine accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.ineligible_destination' THEN RAISE;END IF;END;
 BEGIN PERFORM pg_temp.act(v_source,'retire');RAISE EXCEPTION 'Retire lost hours';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.delete_protected' THEN RAISE;END IF;END;
 BEGIN PERFORM public.delete_calendar_production_booking(extensions.gen_random_uuid(),v_source,'2026-12-10',(SELECT updated_at FROM public.dg_production_bookings WHERE booking_id=v_source));RAISE EXCEPTION 'Delete accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_booking_delete.linked_production_protected' THEN RAISE;END IF;END;
 IF (SELECT revision FROM public.dg_production_plans WHERE job_id=jid)<>rev THEN RAISE EXCEPTION 'Failed transaction changed revision';END IF;
 -- Completed production cannot receive a combine or permit Unstart.
 PERFORM pg_temp.act(v_source,'complete');
 BEGIN PERFORM pg_temp.act(extra,'combine',jsonb_build_object('destinationId',v_source,'destinationUpdatedAt',(SELECT updated_at FROM public.dg_production_bookings WHERE booking_id=v_source)));RAISE EXCEPTION 'Completed destination accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.ineligible_destination' THEN RAISE;END IF;END;
 BEGIN PERFORM pg_temp.act(target,'unstart');RAISE EXCEPTION 'Unstart while completed';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.completed_remains' THEN RAISE;END IF;END;
 SELECT shop_hours INTO done FROM public.dg_production_bookings WHERE booking_id=v_source;
 PERFORM pg_temp.act(extra,'combine',jsonb_build_object('destinationId',target,'destinationUpdatedAt',(SELECT updated_at FROM public.dg_production_bookings WHERE booking_id=target)));
 IF (SELECT shop_hours FROM public.dg_production_bookings WHERE booking_id=v_source)<>done THEN RAISE EXCEPTION 'Completed work changed';END IF;
 PERFORM pg_temp.act(v_source,'reopen','{"reason":"TEST reopen"}');
 -- Bind an exact reviewed request for retry and conflict assertions.
 SELECT revision INTO rev FROM public.dg_production_plans WHERE job_id=jid;
 payload:=jsonb_build_object('jobRevision',(SELECT revision FROM public.dg_native_jobs WHERE internal_job_id=jid),'bookingId',v_source,'updatedAt',(SELECT updated_at FROM public.dg_production_bookings WHERE booking_id=v_source),'destinationId',target,'destinationUpdatedAt',(SELECT updated_at FROM public.dg_production_bookings WHERE booking_id=target));cmd:=extensions.gen_random_uuid();
 result:=public.dg_change_production_allocation(cmd,jid,rev,'combine',payload);
 IF result IS DISTINCT FROM public.dg_change_production_allocation(cmd,jid,rev,'combine',payload) THEN RAISE EXCEPTION 'Retry not identical';END IF;
 BEGIN PERFORM public.dg_change_production_allocation(cmd,jid,rev,'combine',payload||'{"destinationId":"wrong"}');RAISE EXCEPTION 'Changed retry accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.command_conflict' THEN RAISE;END IF;END;
 BEGIN PERFORM public.dg_change_production_allocation(extensions.gen_random_uuid(),jid,rev,'combine',payload);RAISE EXCEPTION 'Stale plan accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.stale_revision' THEN RAISE;END IF;END;
 -- Partial completion, reopen and Combine restore original workload and retain Started.
 PERFORM pg_temp.act(target,'partial',jsonb_build_object('hours',1,'date','2026-12-11'));
 PERFORM pg_temp.act(target,'reopen','{"reason":"TEST reverse partial"}');
 SELECT booking_id INTO v_source FROM public.dg_production_bookings WHERE linked_internal_job_id=jid AND deleted_at IS NULL AND cancelled_at IS NULL AND booking_id<>target;
 PERFORM pg_temp.act(v_source,'combine',jsonb_build_object('destinationId',target,'destinationUpdatedAt',(SELECT updated_at FROM public.dg_production_bookings WHERE booking_id=target)));
 IF (SELECT started_at FROM public.dg_production_plans WHERE job_id=jid) IS NULL THEN RAISE EXCEPTION 'Combine cleared Started';END IF;
 IF (SELECT count(*) FROM public.dg_production_bookings WHERE linked_internal_job_id=jid AND deleted_at IS NULL AND cancelled_at IS NULL)<>1 OR (SELECT shop_hours FROM public.dg_production_bookings WHERE booking_id=target)<>total THEN RAISE EXCEPTION 'Single allocation not restored';END IF;
 IF model IS DISTINCT FROM (SELECT to_jsonb(j) FROM public.dg_native_jobs j WHERE internal_job_id=jid) THEN RAISE EXCEPTION 'Calculated/adjustment/job metadata changed';END IF;
 IF fulfillment IS DISTINCT FROM (SELECT jsonb_agg(to_jsonb(i) ORDER BY item_id) FROM public.dg_calendar_items i WHERE linked_internal_job_id=jid) THEN RAISE EXCEPTION 'Linked fulfillment changed';END IF;
 SET CONSTRAINTS ALL IMMEDIATE;
END;$$;

SET CONSTRAINTS ALL DEFERRED;
-- Exercise a real linked Pickup through the unchanged native writer, independently of Delivery.
DO $$DECLARE result jsonb; jid uuid; target text; child text; pickup jsonb; portions jsonb;
BEGIN
 result:=public.dg_create_native_job(extensions.gen_random_uuid(),'native',NULL,NULL,
 '{"customer":"TEST v112 Pickup Preservation","lifecycle_stage":"Confirmed Job","shop_hours":6,"shop_hours_source":"Manual","production_model":{"calculated":5},"shop_date":"2027-01-19","fulfillment_plan":"Customer Pickup","customer_pickup_date":"2027-01-20"}',
 '[{"line_id":"d0640000-0000-4000-8000-000000000112","line_index":1,"line_status":"Active","mode":"Interior","config":"D","width":"30","height":"80","qty":1,"door_type":"TEST Door"}]');
 jid:=(result->'job'->>'internal_job_id')::uuid;
 SELECT booking_id INTO target FROM public.dg_production_bookings WHERE linked_internal_job_id=jid AND deleted_at IS NULL AND cancelled_at IS NULL;
 SELECT jsonb_agg(to_jsonb(i) ORDER BY item_id) INTO pickup FROM public.dg_calendar_items i WHERE linked_internal_job_id=jid;
 IF pickup IS NULL OR NOT EXISTS(SELECT 1 FROM public.dg_calendar_items WHERE linked_internal_job_id=jid AND item_type='customer_pickup') THEN RAISE EXCEPTION 'Pickup fixture missing';END IF;
 SELECT jsonb_agg(to_jsonb(p) ORDER BY portion_id) INTO portions FROM public.dg_fulfillment_order_portions p WHERE linked_internal_job_id=jid;
 PERFORM public.dg_change_production_allocation(extensions.gen_random_uuid(),jid,0,'start',jsonb_build_object('jobRevision',(result->'job'->>'revision')::bigint));
 PERFORM pg_temp.act(target,'split','{"hours":2,"date":"2027-01-21"}');
 SELECT booking_id INTO child FROM public.dg_production_bookings WHERE linked_internal_job_id=jid AND booking_id<>target AND deleted_at IS NULL AND cancelled_at IS NULL;
 PERFORM pg_temp.act(child,'combine',jsonb_build_object('destinationId',target,'destinationUpdatedAt',(SELECT updated_at FROM public.dg_production_bookings WHERE booking_id=target)));
 IF pickup IS DISTINCT FROM (SELECT jsonb_agg(to_jsonb(i) ORDER BY item_id) FROM public.dg_calendar_items i WHERE linked_internal_job_id=jid) OR portions IS DISTINCT FROM (SELECT jsonb_agg(to_jsonb(p) ORDER BY portion_id) FROM public.dg_fulfillment_order_portions p WHERE linked_internal_job_id=jid) THEN RAISE EXCEPTION 'Pickup/portion changed';END IF;
 IF (SELECT shop_hours FROM public.dg_native_jobs WHERE internal_job_id=jid)<>6 OR (SELECT production_adjustment FROM public.dg_native_jobs WHERE internal_job_id=jid)<>1 THEN RAISE EXCEPTION 'Pickup job accounting changed';END IF;
END;$$;
ROLLBACK;
