import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const schema = 'dg_blank_pilot';
export const sources = [
  "96db41fccc777f436fc0b10bcfc7baf84efd64d1:supabase/development/baseline.sql",
  "b0c010c14ea90cd92b803a306b1cdd328721f993:supabase/migrations/20261129000000_atomic_native_job_labels.sql",
  "b0c010c14ea90cd92b803a306b1cdd328721f993:supabase/migrations/20261204000000_shop_time_rates.sql",
  "b0c010c14ea90cd92b803a306b1cdd328721f993:supabase/migrations/20261204010000_resolve_missing_daily_capacity.sql",
  "b0c010c14ea90cd92b803a306b1cdd328721f993:supabase/migrations/20261204020000_capacity_staff_sales_eligibility.sql",
  "b0c010c14ea90cd92b803a306b1cdd328721f993:supabase/migrations/20261204030000_slab_only_shop_time_rates.sql",
  "b0c010c14ea90cd92b803a306b1cdd328721f993:supabase/migrations/20261204040000_parse_completed_shop_hours_booking_dates.sql",
  "b0c010c14ea90cd92b803a306b1cdd328721f993:supabase/migrations/20261204050000_configure_sales_roster_location_aliases.sql",
  "b0c010c14ea90cd92b803a306b1cdd328721f993:supabase/migrations/20261204060000_share_shop_time_across_roster_alias.sql",
  "b0c010c14ea90cd92b803a306b1cdd328721f993:supabase/migrations/20261210000000_eight_foot_shop_time.sql",
  "b0c010c14ea90cd92b803a306b1cdd328721f993:supabase/migrations/20261207000000_protect_optional_selling_prices.sql",
  "b0c010c14ea90cd92b803a306b1cdd328721f993:supabase/migrations/20261208000000_atomic_sales_order_renumbering.sql",
  "96db41fccc777f436fc0b10bcfc7baf84efd64d1:supabase/development/stable-v113-released-package.sql",
  "b0c010c14ea90cd92b803a306b1cdd328721f993:supabase/migrations/20261216003905_v114_production_association.sql"
];

function remap(sql) {
  return sql.replace(/\bpublic(?=\.)/g, schema)
    .replace(/'public'/g, "'" + schema + "'")
    .replace(/\bIN SCHEMA public\b/gi, 'IN SCHEMA ' + schema)
    .replace(/(search_path\s*(?:=|TO)\s*pg_catalog,\s*)public\b/gi, '$1' + schema);
}

const sharedPilotGuard = `DO $pilot_target$
BEGIN
  IF current_user <> 'postgres'
    OR current_setting('doorgo.blank_pilot_target', true) IS DISTINCT FROM 'pxklvpkngpyglrgiwmwy'
    OR NOT EXISTS (
      SELECT FROM pg_constraint
      WHERE conrelid = to_regclass('public.dg_user_profiles')
        AND conname = 'dg_user_profiles_test_accounts'
    )
  THEN
    RAISE EXCEPTION 'blank_pilot.verified_test_target_required';
  END IF;
END
$pilot_target$;
`;

export function buildBlankPilotSql(readSource, targetGuardSql = sharedPilotGuard) {
  const [baseline, ...deltas] = sources.map(readSource);
  assert.equal(createHash('sha256').update(baseline).digest('hex'),
    '1c804f9dbf7df6a2fd3219e1b5f19bd69a49cc8dc8a99aa49007ffeb884a162c');
  const fixtureConstraints = /^ALTER TABLE public\."dg_[a-z_]+" ADD CONSTRAINT "dg_[a-z_]+_test_accounts" CHECK .*;$/gm;
  assert.equal([...baseline.matchAll(fixtureConstraints)].length, 5);
  const targetGuard = /^DO \$guard\$.*test_setup\.target_required.*$/gm;
  assert.equal([...baseline.matchAll(targetGuard)].length, 1);
  const source = [baseline.replace(fixtureConstraints, '').replace(targetGuard, ''), ...deltas]
    .map(sql => remap(sql.replace(/^(?:BEGIN|COMMIT);\s*$/gmi, ''))).join('\n');
  assert.doesNotMatch(source, /\bpublic\s*\.|\bd0600000-|\bDOORGO TEST\b/i);

  return `BEGIN;
SET LOCAL lock_timeout = '5s';
${targetGuardSql}
CREATE SCHEMA dg_blank_pilot AUTHORIZATION postgres;
REVOKE ALL ON SCHEMA dg_blank_pilot FROM PUBLIC, anon, authenticated, service_role;
SET LOCAL search_path = pg_catalog, dg_blank_pilot, extensions;

${source}

REVOKE ALL ON SCHEMA dg_blank_pilot FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA dg_blank_pilot FROM PUBLIC, anon;
REVOKE ALL ON ALL TABLES IN SCHEMA dg_blank_pilot FROM PUBLIC, anon;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA dg_blank_pilot FROM PUBLIC, anon;

DO $pilot_empty$
DECLARE
  pilot_table record;
  has_rows boolean;
BEGIN
  FOR pilot_table IN SELECT tablename FROM pg_tables WHERE schemaname = 'dg_blank_pilot'
  LOOP
    EXECUTE format('SELECT EXISTS (SELECT FROM dg_blank_pilot.%I)', pilot_table.tablename) INTO has_rows;
    IF has_rows THEN
      RAISE EXCEPTION 'blank_pilot.nonempty_table: %', pilot_table.tablename;
    END IF;
  END LOOP;
END
$pilot_empty$;
COMMIT;
`;
}

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  assert.equal(process.argv.length, 3, 'Usage: node scripts/pilot/prepare-blank-schema.mjs <output.sql>');
  const sql = buildBlankPilotSql(ref => execFileSync('git', ['show', ref], { encoding: 'utf8', maxBuffer: 8e6 }));
  writeFileSync(process.argv[2], sql, { flag: 'wx', mode: 0o600 });
  console.log('Wrote blank pilot SQL. No database connection was opened.');
}
