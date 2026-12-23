-- Run in the intended Supabase project before any DoorGo setup SQL.
-- Check the project reference in the dashboard separately before proceeding.
WITH checks AS (
  SELECT
    (SELECT count(*) FROM auth.users) AS auth_users,
    (SELECT count(*) FROM pg_class c
      JOIN pg_namespace n ON n.oid = c.relnamespace
      WHERE n.nspname = 'public' AND c.relkind IN ('r', 'p')
        AND NOT EXISTS (
          SELECT 1 FROM pg_depend d
          WHERE d.classid = 'pg_class'::regclass AND d.objid = c.oid
            AND d.objsubid = 0 AND d.deptype = 'e'
        )) AS public_app_tables,
    (SELECT count(*) FROM pg_namespace
      WHERE nspname ~ '^dg_') AS doorgo_schemas
)
SELECT *, CASE WHEN auth_users = 0 AND public_app_tables = 0 AND doorgo_schemas = 0
  THEN 'EMPTY_CANDIDATE'
  ELSE 'STOP_OCCUPIED'
END AS preflight_status
FROM checks;
