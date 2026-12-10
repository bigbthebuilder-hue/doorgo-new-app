-- Scoped local assertions. No customer records or hosted database.
DO $$DECLARE b public.dg_production_bookings%ROWTYPE; j public.dg_native_jobs%ROWTYPE; p public.dg_production_plans%ROWTYPE; cmd uuid:=extensions.gen_random_uuid(); payload jsonb; result jsonb; result2 jsonb; count_before bigint;
BEGIN
 SELECT * INTO b FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND completed_at IS NULL AND deleted_at IS NULL ORDER BY created_at LIMIT 1;
 SELECT * INTO j FROM public.dg_native_jobs WHERE internal_job_id=b.linked_internal_job_id;
 SELECT * INTO p FROM public.dg_production_plans WHERE job_id=b.linked_internal_job_id;
 payload:=jsonb_build_object('jobRevision',j.revision,'bookingId',b.booking_id,'updatedAt',b.updated_at,'date',b.production_date);
 SELECT count(*) INTO count_before FROM public.dg_production_allocation_events;
 result:=public.dg_change_production_allocation(cmd,j.internal_job_id,p.revision,'move',payload);
 result2:=public.dg_change_production_allocation(cmd,j.internal_job_id,p.revision,'move',payload);
 IF result<>result2 OR (SELECT count(*) FROM public.dg_production_allocation_events)<>count_before+1 THEN RAISE EXCEPTION 'retry duplicated mutation';END IF;
 BEGIN PERFORM public.dg_change_production_allocation(cmd,j.internal_job_id,p.revision,'move',payload||'{"date":"2027-01-15"}');RAISE EXCEPTION 'command collision accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.command_conflict' THEN RAISE;END IF;END;
 -- Old writers cannot create a hidden unmanaged sibling by omitting linked_internal_job_id.
 BEGIN INSERT INTO public.dg_production_bookings(booking_id,job_id,title,production_date,shop_hours,status,schedule_status,booking_kind,board_visible)
 VALUES('TEST bypass',j.visible_identifier,'TEST bypass','2027-01-15',11,'active','confirmed','production',true);RAISE EXCEPTION 'old writer inserted sibling';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.managed_plan' THEN RAISE;END IF;END;
 BEGIN UPDATE public.dg_production_bookings SET shop_hours=11 WHERE booking_id=b.booking_id;RAISE EXCEPTION 'old writer overwrote hours';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.managed_plan' THEN RAISE;END IF;END;
 -- Estimate change preserves completed/outstanding allocations and dates.
 UPDATE public.dg_native_jobs SET shop_hours=13,shop_hours_source='Estimated',revision=revision+1 WHERE internal_job_id=j.internal_job_id;
 IF (SELECT sum(shop_hours) FROM public.dg_production_bookings WHERE linked_internal_job_id=j.internal_job_id AND deleted_at IS NULL)<>11 THEN RAISE EXCEPTION 'estimate redistributed work';END IF;
 IF (SELECT total_hours FROM public.dg_production_plans WHERE job_id=j.internal_job_id)<>13 THEN RAISE EXCEPTION 'estimate difference not projected';END IF;
 -- Manual override remains authoritative and does not redistribute existing dates/hours.
 UPDATE public.dg_native_jobs SET shop_hours=9,shop_hours_source='Manual',revision=revision+1 WHERE internal_job_id=j.internal_job_id;
 IF (SELECT sum(shop_hours) FROM public.dg_production_bookings WHERE linked_internal_job_id=j.internal_job_id AND deleted_at IS NULL)<>11 THEN RAISE EXCEPTION 'manual total redistributed work';END IF;
 -- DG02 renumber must change every sibling identifier without moving it.
 UPDATE public.dg_native_jobs SET biztrack_sales_order='1819575',revision=revision+1 WHERE internal_job_id=j.internal_job_id;
 IF EXISTS(SELECT 1 FROM public.dg_production_bookings WHERE linked_internal_job_id=j.internal_job_id AND job_id<>'1819575') THEN RAISE EXCEPTION 'DG02 failed across allocations';END IF;
 IF (SELECT count(*) FROM public.dg_fulfillment_order_portions WHERE linked_internal_job_id=j.internal_job_id)<>1 THEN RAISE EXCEPTION 'production split created a backorder';END IF;
 IF NOT EXISTS(SELECT 1 FROM public.dg_calendar_items WHERE linked_internal_job_id=j.internal_job_id AND sales_order='1819575' AND scheduled_date='2027-01-07') THEN RAISE EXCEPTION 'fulfillment moved or renumber failed';END IF;
END;$$;
-- Reopen safely with an already outstanding sibling, then complete again.
DO $$DECLARE id text; hours_before numeric;
BEGIN
 SELECT booking_id INTO id FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND completed_at IS NOT NULL AND deleted_at IS NULL LIMIT 1;
 SELECT sum(shop_hours) INTO hours_before FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND deleted_at IS NULL;
 PERFORM pg_temp.act(id,'reopen','{"reason":"TEST safe reopen with outstanding sibling"}');
 PERFORM pg_temp.act(id,'complete');
 IF (SELECT sum(shop_hours) FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND deleted_at IS NULL)<>hours_before THEN RAISE EXCEPTION 'reopen duplicated hours';END IF;
END;$$;
-- Permission and direct context/audit denial under real database role boundaries.
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000004',false);
SET ROLE authenticated;
DO $$BEGIN
 BEGIN PERFORM public.dg_change_production_allocation(gen_random_uuid(),'d0610000-0000-4000-8000-000000000001',0,'start','{}');RAISE EXCEPTION 'viewer wrote';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.permission_required' THEN RAISE;END IF;END;
 IF has_table_privilege('authenticated','public.dg_production_allocation_context','INSERT') OR has_table_privilege('authenticated','public.dg_production_allocation_events','UPDATE') THEN RAISE EXCEPTION 'private context/audit exposed';END IF;
END;$$;
RESET ROLE;
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000002',false);
