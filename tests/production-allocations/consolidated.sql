-- Runs only after the preserved candidate scenarios in the disposable database.
BEGIN;
INSERT INTO public.dg_production_allocation_context VALUES(txid_current(),'d0610000-0000-4000-8000-000000000001');
UPDATE public.dg_native_jobs SET production_calculated_hours=10,production_adjustment=1 WHERE internal_job_id='d0610000-0000-4000-8000-000000000001';
DELETE FROM public.dg_production_allocation_context WHERE tx=txid_current();
COMMIT;
BEGIN;
DO $$DECLARE id text; original_date text; BEGIN
 SELECT booking_id,production_date INTO id,original_date FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND deleted_at IS NULL AND cancelled_at IS NULL AND completed_at IS NULL LIMIT 1;
 PERFORM pg_temp.act(id,'partial','{"hours":4,"date":"2026-12-10"}');
 SELECT booking_id INTO id FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND deleted_at IS NULL AND cancelled_at IS NULL AND completed_at IS NULL LIMIT 1;
 PERFORM pg_temp.act(id,'edit','{"hours":8,"hoursConfirmed":true}');
 IF (SELECT shop_hours FROM public.dg_native_jobs WHERE internal_job_id='d0610000-0000-4000-8000-000000000001')<>12 THEN RAISE EXCEPTION 'Calendar delta did not adjust total';END IF;
 IF (SELECT production_adjustment FROM public.dg_native_jobs WHERE internal_job_id='d0610000-0000-4000-8000-000000000001')<>2 THEN RAISE EXCEPTION 'Signed adjustment not stored';END IF;
 IF (SELECT sum(shop_hours) FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND deleted_at IS NULL AND cancelled_at IS NULL AND completed_at IS NOT NULL)<>4 THEN RAISE EXCEPTION 'Completed history changed';END IF;
 BEGIN PERFORM pg_temp.act(id,'edit','{"hours":9}');RAISE EXCEPTION 'Unconfirmed hours accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_hours.confirmation_required' THEN RAISE;END IF;END;
 IF EXISTS(SELECT 1 FROM pg_proc WHERE oid='public.dg_change_production_allocation(uuid,uuid,bigint,text,jsonb)'::regprocedure AND pg_get_functiondef(oid) LIKE '%FOR cp IN%') THEN RAISE EXCEPTION 'Carry prompt retained'; END IF;
END;$$;
COMMIT;
-- Check the deferred invariant rolls back a partial mutation.
BEGIN;
INSERT INTO public.dg_production_allocation_context VALUES(txid_current(),'d0610000-0000-4000-8000-000000000001');
DO $$DECLARE before_total numeric; BEGIN
 SELECT shop_hours INTO before_total FROM public.dg_native_jobs WHERE internal_job_id='d0610000-0000-4000-8000-000000000001';
 BEGIN
 UPDATE public.dg_native_jobs SET shop_hours=shop_hours+1,production_adjustment=production_adjustment+1 WHERE internal_job_id='d0610000-0000-4000-8000-000000000001';
 SET CONSTRAINTS dg_check_job_production_balance IMMEDIATE;
 RAISE EXCEPTION 'Unbalanced transaction accepted';
 EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_hours.unbalanced_plan' THEN RAISE;END IF;END;
 IF (SELECT shop_hours FROM public.dg_native_jobs WHERE internal_job_id='d0610000-0000-4000-8000-000000000001')<>before_total THEN RAISE EXCEPTION 'Partial job change retained';END IF;
END;$$;
ROLLBACK;
-- Full Job + labels save uses the same hour proposal, preserving delivery, lines and price protection.
DO $$DECLARE j jsonb; h jsonb; lines jsonb; old_delivery jsonb; id text; stamp timestamptz; rev bigint; result jsonb;
BEGIN
 j:=public.dg_get_native_job('d0610000-0000-4000-8000-000000000001',false);SELECT jsonb_agg(value-ARRAY['internal_job_id','created_at','updated_at','created_by_user_id','updated_by_user_id']) INTO lines FROM jsonb_array_elements(j->'lines');
 SELECT jsonb_object_agg(k,v) INTO h FROM jsonb_each(j->'job') x(k,v) WHERE k=ANY(ARRAY['biztrack_sales_order','lifecycle_stage','customer','site_address','phone','email','salesperson','notes','hinge_color','shop_hours','shop_hours_source','po_numbers','fulfillment_plan','delivery_date','customer_pickup_date','shop_date','shop_date_source']);
 SELECT jsonb_agg(to_jsonb(i)) INTO old_delivery FROM public.dg_calendar_items i WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001';
 SELECT booking_id,updated_at INTO id,stamp FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND deleted_at IS NULL AND cancelled_at IS NULL AND completed_at IS NULL LIMIT 1;
 SELECT revision INTO rev FROM public.dg_production_plans WHERE job_id='d0610000-0000-4000-8000-000000000001';
 h:=h||jsonb_build_object('shop_hours',13,'production_model',jsonb_build_object('calculated',11,'planRevision',rev,'confirmed',true,'changes',jsonb_build_array(jsonb_build_object('id',id,'updatedAt',stamp,'hours',9))));
 result:=public.dg_update_native_job_with_labels('d0610000-0000-4000-8000-000000000001',(j->'job'->>'revision')::bigint,h,lines,'[]');
 IF (result->'job'->>'production_adjustment')::numeric<>2 OR (result->'job'->>'shop_hours')::numeric<>13 THEN RAISE EXCEPTION 'Job save lost adjustment';END IF;
 IF old_delivery IS DISTINCT FROM (SELECT jsonb_agg(to_jsonb(i)) FROM public.dg_calendar_items i WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001') THEN RAISE EXCEPTION 'Hour adjustment changed fulfillment';END IF;
 BEGIN PERFORM public.dg_update_native_job('d0610000-0000-4000-8000-000000000001',(j->'job'->>'revision')::bigint,h,lines);RAISE EXCEPTION 'Stale full save accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'native_job.stale_revision' THEN RAISE;END IF;END;
 -- Entering the calculated total removes the adjustment and reduces only the outstanding item.
 j:=result;
 SELECT revision INTO rev FROM public.dg_production_plans WHERE job_id='d0610000-0000-4000-8000-000000000001';
 SELECT updated_at INTO stamp FROM public.dg_production_bookings WHERE booking_id=id;
 h:=h||jsonb_build_object('shop_hours',11,'production_model',jsonb_build_object('calculated',11,'planRevision',rev,'confirmed',true,'changes',jsonb_build_array(jsonb_build_object('id',id,'updatedAt',stamp,'hours',7))));
 result:=public.dg_update_native_job_with_labels('d0610000-0000-4000-8000-000000000001',(j->'job'->>'revision')::bigint,h,lines,'[]');
 IF (result->'job'->>'production_adjustment')::numeric<>0 THEN RAISE EXCEPTION 'Calculated total did not clear adjustment';END IF;
 -- A second save has no allocation/quantity side effects.
 SELECT revision INTO rev FROM public.dg_production_plans WHERE job_id='d0610000-0000-4000-8000-000000000001';
 h:=jsonb_set(h,'{production_model,planRevision}',to_jsonb(rev));
 PERFORM public.dg_update_native_job_with_labels('d0610000-0000-4000-8000-000000000001',(result->'job'->>'revision')::bigint,h,lines,'[]');
 IF (SELECT sum(shop_hours) FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND deleted_at IS NULL AND cancelled_at IS NULL)<>11 THEN RAISE EXCEPTION 'Repeat save inflated production';END IF;
END;$$;
-- Unscheduled stock quotation: atomic create persists the model without a production obligation.
DO $$DECLARE result jsonb; repeat jsonb; id uuid; cmd uuid:=extensions.gen_random_uuid(); h jsonb:='{"customer":"TEST Unscheduled Stock","lifecycle_stage":"Draft","shop_hours":4,"shop_hours_source":"Manual","production_model":{"calculated":3}}';lines jsonb:='[{"line_id":"d0640000-0000-4000-8000-000000000001","line_index":1,"line_status":"Active","mode":"Interior","config":"D","width":"30","height":"80","qty":1,"door_type":"TEST Door"}]'; BEGIN
 h:=jsonb_set(h,'{production_model,rateRevision}',public.dg_load_shop_time_rates_with_height()->'revision');
 result:=public.dg_create_native_job(cmd,'native',NULL,NULL,h,lines);id:=(result->'job'->>'internal_job_id')::uuid;
 IF result->'job'->'production_rate_revision' IS DISTINCT FROM h->'production_model'->'rateRevision' THEN RAISE EXCEPTION 'Calculation settings revision lost';END IF;
 IF (result->'job'->>'production_adjustment')::numeric<>1 THEN RAISE EXCEPTION 'Quote adjustment lost';END IF;
 IF EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=id AND deleted_at IS NULL) THEN RAISE EXCEPTION 'Unscheduled quote consumed production';END IF;
 repeat:=public.dg_create_native_job(cmd,'native',NULL,NULL,h,lines);
 IF (repeat->'job'->>'internal_job_id')::uuid<>id THEN RAISE EXCEPTION 'Create retry duplicated quote';END IF;
 IF repeat->'job'->'production_calculated_hours' IS DISTINCT FROM result->'job'->'production_calculated_hours' THEN RAISE EXCEPTION 'Create retry lost calculation metadata';END IF;
END;$$;
-- No outstanding items: a confirmed new dated item is required and keeps completed history unchanged.
BEGIN;
DO $$DECLARE id text; j jsonb; h jsonb; lines jsonb; rev bigint; total numeric; done numeric;
BEGIN
 SELECT booking_id INTO id FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND completed_at IS NULL AND deleted_at IS NULL AND cancelled_at IS NULL;
 PERFORM pg_temp.act(id,'complete');
 j:=public.dg_get_native_job('d0610000-0000-4000-8000-000000000001',false);total:=(j->'job'->>'shop_hours')::numeric;
 SELECT sum(shop_hours) INTO done FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND deleted_at IS NULL AND cancelled_at IS NULL AND completed_at IS NOT NULL;
 SELECT jsonb_agg(value-ARRAY['internal_job_id','created_at','updated_at','created_by_user_id','updated_by_user_id']) INTO lines FROM jsonb_array_elements(j->'lines');
 SELECT jsonb_object_agg(k,v) INTO h FROM jsonb_each(j->'job') x(k,v) WHERE k=ANY(ARRAY['biztrack_sales_order','lifecycle_stage','customer','site_address','phone','email','salesperson','notes','hinge_color','shop_hours','shop_hours_source','po_numbers','fulfillment_plan','delivery_date','customer_pickup_date','shop_date','shop_date_source']);
 SELECT revision INTO rev FROM public.dg_production_plans WHERE job_id='d0610000-0000-4000-8000-000000000001';
 h:=h||jsonb_build_object('shop_hours',total+1,'production_model',jsonb_build_object('calculated',11,'planRevision',rev,'confirmed',true,'changes','[{"id":"new","hours":1,"date":"2027-01-05"}]'::jsonb));
 PERFORM public.dg_update_native_job_with_labels('d0610000-0000-4000-8000-000000000001',(j->'job'->>'revision')::bigint,h,lines,'[]');
 IF (SELECT sum(shop_hours) FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND deleted_at IS NULL AND cancelled_at IS NULL AND completed_at IS NOT NULL)<>done THEN RAISE EXCEPTION 'New production changed completed history';END IF;
END;$$;
COMMIT;
-- Settings revision protection is independent of whether rounded hours changed.
DO $$DECLARE j jsonb; h jsonb; lines jsonb; rate bigint; BEGIN
 j:=public.dg_get_native_job('d0610000-0000-4000-8000-000000000001',false);
 rate:=(public.dg_load_shop_time_rates_with_height()->>'revision')::bigint;
 SELECT jsonb_agg(value-ARRAY['internal_job_id','created_at','updated_at','created_by_user_id','updated_by_user_id']) INTO lines FROM jsonb_array_elements(j->'lines');
 h:=jsonb_build_object('shop_hours',j->'job'->'shop_hours','production_model',jsonb_build_object('calculated',j->'job'->'production_calculated_hours','rateRevision',rate+1,'planRevision',(SELECT revision FROM public.dg_production_plans WHERE job_id='d0610000-0000-4000-8000-000000000001')));
 BEGIN
  PERFORM public.dg_update_native_job('d0610000-0000-4000-8000-000000000001',(j->'job'->>'revision')::bigint,h,lines);
  RAISE EXCEPTION 'Stale Shop Time revision accepted';
 EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_hours.stale_rates' THEN RAISE;END IF;END;
 IF public.dg_get_native_job('d0610000-0000-4000-8000-000000000001',false) IS DISTINCT FROM j THEN RAISE EXCEPTION 'Stale settings changed job';END IF;
END;$$;
-- A committed allocation retry ignores changed server-derived adoption metadata only.
BEGIN;
DO $$DECLARE b public.dg_production_bookings%ROWTYPE; rev bigint; cmd uuid:=extensions.gen_random_uuid(); payload jsonb; result jsonb; retry jsonb; BEGIN
 SELECT * INTO b FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND completed_at IS NULL AND deleted_at IS NULL AND cancelled_at IS NULL LIMIT 1;
 SELECT revision INTO rev FROM public.dg_production_plans WHERE job_id=b.linked_internal_job_id;
 payload:=jsonb_build_object('bookingId',b.booking_id,'updatedAt',b.updated_at,'jobRevision',(SELECT revision FROM public.dg_native_jobs WHERE internal_job_id=b.linked_internal_job_id),'hours',b.shop_hours+1,'hoursConfirmed',true,'initialCalculatedHours',11,'initialRateRevision',0);
 result:=public.dg_change_production_allocation(cmd,b.linked_internal_job_id,rev,'edit',payload);
 retry:=public.dg_change_production_allocation(cmd,b.linked_internal_job_id,rev,'edit',payload||'{"initialCalculatedHours":12,"initialRateRevision":999}');
 IF result IS DISTINCT FROM retry THEN RAISE EXCEPTION 'Committed allocation retry changed result';END IF;
 BEGIN
  PERFORM public.dg_change_production_allocation(cmd,b.linked_internal_job_id,rev,'edit',payload||'{"hours":99}');
  RAISE EXCEPTION 'Changed user command accepted';
 EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.command_conflict' THEN RAISE;END IF;END;
 IF (SELECT count(*) FROM public.dg_production_allocation_events WHERE command_id=cmd)<>1 THEN RAISE EXCEPTION 'Retry duplicated audit';END IF;
END;$$;
ROLLBACK;
