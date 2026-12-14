-- Date boundary = potential only. Actual Carry values are never written by allocations.
CREATE FUNCTION pg_temp.act(id text,op text,changes jsonb DEFAULT '{}',cmd uuid DEFAULT extensions.gen_random_uuid()) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE b public.dg_production_bookings%ROWTYPE; rev bigint; jrev bigint;
BEGIN
 SELECT * INTO b FROM public.dg_production_bookings WHERE booking_id=id;
 SELECT revision INTO rev FROM public.dg_production_plans WHERE job_id=b.linked_internal_job_id;
 SELECT revision INTO jrev FROM public.dg_native_jobs WHERE internal_job_id=b.linked_internal_job_id;
 RETURN public.dg_change_production_allocation(cmd,b.linked_internal_job_id,rev,op,jsonb_build_object('bookingId',id,'updatedAt',b.updated_at,'jobRevision',jrev)||changes);
END;$$;
INSERT INTO public.dg_production_flow_checkpoints(checkpoint_id,checkpoint_series_id,production_date,opening_carry_hours,checkpoint_status,revision_number,actor_type,source_system,confirmed_at)
VALUES('d0630000-0000-4000-8000-000000000001','d0630000-0000-4000-8000-000000000001','2026-12-09',4,'confirmed',1,'office_user','TEST',clock_timestamp());
DO $$DECLARE b public.dg_production_bookings%ROWTYPE; snap jsonb; event_count bigint; token text:='d0630000-0000-4000-8000-000000000001:1';
BEGIN
 SELECT * INTO b FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND completed_at IS NULL AND deleted_at IS NULL ORDER BY created_at LIMIT 1;
 -- Same-day move/order never prompts, even with a possible historical checkpoint.
 PERFORM pg_temp.act(b.booking_id,'move',jsonb_build_object('date',b.production_date));
 SELECT jsonb_agg(to_jsonb(x) ORDER BY booking_id) INTO snap FROM public.dg_production_bookings x WHERE linked_internal_job_id=b.linked_internal_job_id;
 SELECT count(*) INTO event_count FROM public.dg_production_allocation_events;
 BEGIN PERFORM pg_temp.act(b.booking_id,'move','{"date":"2026-12-15"}');RAISE EXCEPTION 'overlap accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.potential_carry_overlap' THEN RAISE;END IF;END;
 IF (SELECT jsonb_agg(to_jsonb(x) ORDER BY booking_id) FROM public.dg_production_bookings x WHERE linked_internal_job_id=b.linked_internal_job_id)<>snap OR (SELECT count(*) FROM public.dg_production_allocation_events)<>event_count THEN RAISE EXCEPTION 'warning leaked a mutation';END IF;
 PERFORM pg_temp.act(b.booking_id,'move',jsonb_build_object('date','2026-12-15','carryAcknowledgements',jsonb_build_array(token)));
 -- Split descendant: only the original affected hours are covered, not a second copy of the work.
 PERFORM pg_temp.act(b.booking_id,'split','{"hours":1,"date":"2026-12-16"}');
 IF (SELECT sum((allocation_carry_receipts->>token)::numeric) FROM public.dg_production_bookings WHERE linked_internal_job_id=b.linked_internal_job_id AND allocation_carry_receipts ? token)<>b.shop_hours THEN RAISE EXCEPTION 'acknowledgement hours duplicated'; END IF;
 PERFORM pg_temp.act(b.booking_id,'move','{"date":"2026-12-17"}');
 BEGIN PERFORM pg_temp.act(b.booking_id,'edit','{"hours":1.5,"date":"2026-12-17"}');RAISE EXCEPTION 'material hours change accepted';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.potential_carry_overlap' THEN RAISE; END IF;END;
 IF (SELECT opening_carry_hours FROM public.dg_production_flow_checkpoints WHERE checkpoint_id='d0630000-0000-4000-8000-000000000001')<>4 THEN RAISE EXCEPTION 'actual carry silently changed';END IF;
END;$$;
