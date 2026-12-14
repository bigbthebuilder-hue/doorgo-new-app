INSERT INTO public.dg_user_permissions(user_id,permission_key,access_level) VALUES('d0600000-0000-4000-8000-000000000002','production_checkpoints','use') ON CONFLICT(user_id,permission_key) DO UPDATE SET access_level='use';
SELECT public.revise_production_flow_checkpoint('d0630000-0000-4000-8000-000000000002','2026-12-09','d0630000-0000-4000-8000-000000000001',1,4,NULL,NULL,'TEST explicit reviewed checkpoint revision; unchanged aggregate');
DO $$DECLARE id text; token text:='d0630000-0000-4000-8000-000000000002:2';
BEGIN
 SELECT booking_id INTO id FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND completed_at IS NULL AND deleted_at IS NULL AND allocation_carry_receipts ? 'd0630000-0000-4000-8000-000000000001:1' ORDER BY created_at LIMIT 1;
 BEGIN PERFORM pg_temp.act(id,'move','{"date":"2026-12-18"}');RAISE EXCEPTION 'checkpoint revision did not invalidate receipt';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.potential_carry_overlap' THEN RAISE;END IF;END;
 PERFORM pg_temp.act(id,'move',jsonb_build_object('date','2026-12-18','carryAcknowledgements',jsonb_build_array(token)));
 PERFORM pg_temp.act(id,'move','{"date":"2026-12-21"}');
 IF NOT EXISTS(SELECT 1 FROM public.dg_production_flow_checkpoints WHERE checkpoint_id='d0630000-0000-4000-8000-000000000001' AND checkpoint_status='superseded' AND opening_carry_hours=4)
 OR NOT EXISTS(SELECT 1 FROM public.dg_production_flow_checkpoints WHERE checkpoint_id='d0630000-0000-4000-8000-000000000002' AND checkpoint_status='confirmed' AND opening_carry_hours=4) THEN RAISE EXCEPTION 'checkpoint history changed';END IF;
END;$$;
