import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { buildBlankPilotSql } from './prepare-blank-schema.mjs';

const [operation, target, localPort, ...extra] = process.argv.slice(2);
if (!['install', 'first-admin'].includes(operation) || extra.length ||
    (target === 'local' ? !/^[1-9][0-9]{3,4}$/.test(localPort ?? '') || Number(localPort) > 65535
      : !/^[a-z]{20}$/.test(target ?? '') || localPort !== undefined ||
        ['pxklvpkngpyglrgiwmwy', 'lwhrhnfnuutpisfpkadb'].includes(target))) {
  throw new Error('Usage: node scripts/pilot/dedicated-v1.mjs install|first-admin <confirmed-project-ref> OR install|first-admin local <port>');
}

const local = target === 'local';
const scope = local ? 'local-' + localPort : target;
const sqlFile = name => readFileSync(new URL('../../supabase/pilot/' + name, import.meta.url), 'utf8');
const env = Object.fromEntries(Object.entries(process.env).filter(([name]) => !/^PG/i.test(name)));
if (!local && (!process.env.PGPASSWORD || !process.env.PGSSLROOTCERT)) {
  throw new Error('Set PGPASSWORD and PGSSLROOTCERT for the selected project. TLS hostname verification is required.');
}
Object.assign(env, {
  PGHOST: local ? '127.0.0.1' : 'db.' + target + '.supabase.co',
  PGPORT: local ? localPort : '5432', PGDATABASE: 'postgres', PGUSER: 'postgres',
  PGSSLMODE: local ? 'disable' : 'verify-full',
  ...(local ? {} : { PGPASSWORD: process.env.PGPASSWORD, PGSSLROOTCERT: process.env.PGSSLROOTCERT }),
  PGCONNECT_TIMEOUT: '10',
});

const guard = `
SELECT pg_advisory_xact_lock(137333481, 1);
DO $empty_target$
BEGIN
  IF current_user <> 'postgres' OR current_database() <> 'postgres'
    OR to_regclass('auth.users') IS NULL
    OR EXISTS (SELECT FROM auth.users)
    OR EXISTS (
      SELECT FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
      WHERE n.nspname NOT IN (
        'pg_catalog','information_schema','auth','storage','extensions','realtime','_realtime',
        'vault','supabase_functions','supabase_migrations','graphql','graphql_public','net','cron'
      ) AND n.nspname NOT LIKE 'pg_%' AND c.relkind IN ('r', 'p', 'f')
        AND NOT EXISTS (SELECT FROM pg_depend d
          WHERE d.classid = 'pg_class'::regclass AND d.objid = c.oid AND d.deptype = 'e')
    )
    OR EXISTS (SELECT FROM pg_namespace WHERE nspname ~ '^dg_')
  THEN RAISE EXCEPTION 'dedicated_setup.target_is_not_empty'; END IF;
END
$empty_target$;`;

const unwrap = sql => sql.replace(/^(?:BEGIN|COMMIT);\s*$/gmi, '');
let sql;
if (operation === 'install') {
  const base = buildBlankPilotSql(ref => execFileSync('git', ['show', ref], { encoding: 'utf8', maxBuffer: 8e6 }), guard);
  sql = 'BEGIN;\n' + unwrap(base) + sqlFile('001-dedicated-capabilities.sql') +
    unwrap(sqlFile('002-order-numbering.sql')) +
    "\nALTER SEQUENCE dg_blank_pilot.dg_native_job_reference_seq START WITH 1 RESTART WITH 1;\nINSERT INTO dg_blank_pilot.dg_settings(key,value,updated_at) VALUES ('dedicated_installation_v1','" + scope + "',now());\nCOMMIT;";
} else {
  const id = process.env.DOORGO_FIRST_ADMIN_ID ?? '';
  const displayName = process.env.DOORGO_FIRST_ADMIN_NAME ?? '';
  const location = process.env.DOORGO_FIRST_ADMIN_LOCATION ?? '';
  if (!/^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i.test(id) ||
      [displayName, location].some(s => !s.trim() || s.length > 80 || /[\u0000-\u001f]/.test(s))) {
    throw new Error('Set DOORGO_FIRST_ADMIN_ID, DOORGO_FIRST_ADMIN_NAME and DOORGO_FIRST_ADMIN_LOCATION.');
  }
  const literal = s => "'" + s.replaceAll("'", "''") + "'";
  sql = `BEGIN;
SET LOCAL standard_conforming_strings = on;
SELECT pg_advisory_xact_lock(137333481, 1);
DO $first_admin$
BEGIN
  IF current_user <> 'postgres'
    OR NOT EXISTS (SELECT FROM dg_blank_pilot.dg_settings WHERE key='dedicated_installation_v1' AND value='${scope}')
    OR (SELECT count(*) FROM auth.users) <> 1
    OR NOT EXISTS (SELECT FROM auth.users WHERE id='${id}' AND email_confirmed_at IS NOT NULL)
    OR EXISTS (SELECT FROM dg_blank_pilot.dg_user_profiles)
    OR EXISTS (SELECT FROM dg_blank_pilot.dg_native_jobs)
  THEN RAISE EXCEPTION 'dedicated_setup.first_admin_target_mismatch'; END IF;
END
$first_admin$;
INSERT INTO dg_blank_pilot.dg_user_profiles(user_id,display_name,company_location,is_manager,must_change_password)
  VALUES ('${id}',${literal(displayName.trim())},${literal(location.trim())},true,false);
SELECT dg_blank_pilot.dg_refresh_effective_module_grants('${id}','{"administration":"use","jobs":"use","calendar":"use"}');
COMMIT;`;
}

execFileSync('psql', ['-X', '-v', 'ON_ERROR_STOP=1', '-q'], { env, input: sql, stdio: ['pipe', 'inherit', 'inherit'] });
console.log('DoorGo dedicated v1 ' + operation + ' completed for ' + scope + '.');
