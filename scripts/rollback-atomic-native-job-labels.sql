-- First revert/disable application callers of the optional atomic wrapper.
-- Do not revert user data. Old RPCs and their existing metadata protection remain.
BEGIN;
SET LOCAL lock_timeout = '5s';
DROP FUNCTION public.dg_update_native_job_with_labels(uuid,bigint,jsonb,jsonb,jsonb);
COMMIT;
