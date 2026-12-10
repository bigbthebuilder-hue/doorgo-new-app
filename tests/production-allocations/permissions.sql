-- Existing Production-only completion permission remains supported with revisioned metadata.
INSERT INTO public.dg_user_permissions(user_id,permission_key,access_level) VALUES('d0600000-0000-4000-8000-000000000003','production','use') ON CONFLICT(user_id,permission_key) DO UPDATE SET access_level='use';
DELETE FROM public.dg_user_permissions WHERE user_id='d0600000-0000-4000-8000-000000000003' AND permission_key='calendar';
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000003',false);
DO $$DECLARE id text; BEGIN
 SELECT booking_id INTO id FROM public.dg_production_bookings WHERE linked_internal_job_id='d0610000-0000-4000-8000-000000000001' AND completed_at IS NULL AND deleted_at IS NULL AND production_date IS NOT NULL LIMIT 1;
 PERFORM pg_temp.act(id,'complete');
 PERFORM pg_temp.act(id,'reopen','{"reason":"TEST existing Production permission"}');
 BEGIN PERFORM pg_temp.act(id,'split','{"hours":0.5}');RAISE EXCEPTION 'production role gained Calendar split access';EXCEPTION WHEN raise_exception THEN IF SQLERRM<>'production_allocations.permission_required' THEN RAISE;END IF;END;
END;$$;
SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000002',false);
