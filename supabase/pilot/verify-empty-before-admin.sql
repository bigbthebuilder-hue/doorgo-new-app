-- Run on the isolated pilot after schema setup and before first-admin provisioning.
-- This check reads catalog metadata and tests for rows. It does not return row contents.
BEGIN READ ONLY;

DO $verify$
DECLARE
  relation_name text;
  has_rows boolean;
  routine_name text;
BEGIN
  FOREACH relation_name IN ARRAY ARRAY[
    'dg_jobs', 'dg_job_lines', 'dg_native_jobs', 'dg_native_job_lines',
    'dg_calendar_items', 'dg_calendar_links', 'dg_production_bookings',
    'dg_production_plans', 'dg_capacity_staff', 'dg_user_profiles',
    'dg_permission_assignments', 'dg_user_permissions'
  ]
  LOOP
    IF NOT EXISTS (
      SELECT FROM pg_class AS relation
      JOIN pg_namespace AS namespace ON namespace.oid = relation.relnamespace
      WHERE namespace.nspname = 'public'
        AND relation.relname = relation_name
        AND relation.relkind IN ('r', 'p')
        AND relation.relrowsecurity
    ) THEN
      RAISE EXCEPTION 'Pilot verification: public.% is missing or does not have RLS enabled', relation_name;
    END IF;

    EXECUTE format('SELECT EXISTS (SELECT FROM public.%I)', relation_name) INTO has_rows;
    IF has_rows THEN
      RAISE EXCEPTION 'Pilot verification: public.% contains operational or account data', relation_name;
    END IF;
  END LOOP;

  IF EXISTS (SELECT FROM auth.users) THEN
    RAISE EXCEPTION 'Pilot verification: Auth already contains users';
  END IF;

  FOREACH routine_name IN ARRAY ARRAY[
    'dg_refresh_effective_module_grants', 'dg_create_native_job',
    'dg_save_native_job_association', 'dg_schedule_native_production',
    'load_manager_capacity_configuration', 'dg_load_sales_staff',
    'dg_load_shop_time_rates_with_height'
  ]
  LOOP
    IF NOT EXISTS (
      SELECT FROM pg_proc AS routine
      JOIN pg_namespace AS namespace ON namespace.oid = routine.pronamespace
      WHERE namespace.nspname = 'public' AND routine.proname = routine_name
    ) THEN
      RAISE EXCEPTION 'Pilot verification: public.% is missing', routine_name;
    END IF;
  END LOOP;
END
$verify$;

COMMIT;
