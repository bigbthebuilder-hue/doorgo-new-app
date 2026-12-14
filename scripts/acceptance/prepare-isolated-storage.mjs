// Generates ONLY the established synthetic predecessor in a separate schema.
// No hosted connection; candidate migrations are a later, separately gated step.
import { execFileSync } from 'node:child_process';
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { createHash } from 'node:crypto';
import assert from 'node:assert/strict';
const out = process.argv[2];
assert.ok(out?.startsWith('/'), 'Absolute private output directory required');
const fixture = name => execFileSync('git', ['show', `c31fa773d3f12c58833fea4dab4cdf0767cf1191:supabase/development/${name}`], { encoding: 'utf8', maxBuffer: 8e6 });
export const remap = text => text.replace(/\bpublic(?=\.)/g, 'dg_acceptance')
  .replace(/'public'/g, "'dg_acceptance'")
  .replace(/search_path=pg_catalog, public, extensions/g, 'search_path=pg_catalog, dg_acceptance, extensions')
  .replace(/IN SCHEMA public\b/g, 'IN SCHEMA dg_acceptance');
const baseline = fixture('baseline.sql');
assert.equal(createHash('sha256').update(baseline).digest('hex'), '1c804f9dbf7df6a2fd3219e1b5f19bd69a49cc8dc8a99aa49007ffeb884a162c');
const guard = `DO $acceptance$ BEGIN
IF current_user <> 'postgres' OR EXISTS (SELECT 1 FROM pg_namespace WHERE nspname='dg_acceptance') THEN RAISE EXCEPTION 'acceptance.target_collision'; END IF;
IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='public.dg_user_profiles'::regclass AND conname='dg_user_profiles_test_accounts') THEN RAISE EXCEPTION 'acceptance.personal_test_predecessor_required'; END IF;
END $acceptance$;
CREATE SCHEMA dg_acceptance AUTHORIZATION postgres;
REVOKE ALL ON SCHEMA dg_acceptance FROM PUBLIC,anon,authenticated,service_role;
SET LOCAL check_function_bodies=off;
SET LOCAL search_path=pg_catalog,dg_acceptance,extensions;
SELECT set_config('doorgo.setup_target','pxklvpkngpyglrgiwmwy',true);
`;
const stripTransaction = s => s.replace(/^BEGIN;\s*$/gmi, '').replace(/^COMMIT;\s*$/gmi, '');
// Same remapping and prerequisite sequence as the already-passing reproduction.
const names = ['20261129000000_atomic_native_job_labels.sql','20261204000000_shop_time_rates.sql','20261204020000_capacity_staff_sales_eligibility.sql','20261204030000_slab_only_shop_time_rates.sql','20261204040000_parse_completed_shop_hours_booking_dates.sql','20261204050000_configure_sales_roster_location_aliases.sql','20261204060000_share_shop_time_across_roster_alias.sql','20261210000000_eight_foot_shop_time.sql','20261207000000_protect_optional_selling_prices.sql','20261208000000_atomic_sales_order_renumbering.sql'];
const body = remap(stripTransaction(baseline));
assert.ok(!/\bpublic\./.test(body));
const setup = 'BEGIN;\n' + guard + body + `\nREVOKE ALL ON ALL FUNCTIONS IN SCHEMA dg_acceptance FROM PUBLIC,anon;
REVOKE ALL ON ALL TABLES IN SCHEMA dg_acceptance FROM PUBLIC,anon;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA dg_acceptance FROM PUBLIC,anon;
COMMIT;\n`;
const prereqs = 'BEGIN;\nSET LOCAL search_path=pg_catalog,dg_acceptance,extensions;\n' + names.map(n => remap(stripTransaction(readFileSync('supabase/migrations/'+n,'utf8')))).join('\n') + `\nREVOKE ALL ON ALL FUNCTIONS IN SCHEMA dg_acceptance FROM PUBLIC,anon;
REVOKE ALL ON ALL TABLES IN SCHEMA dg_acceptance FROM PUBLIC,anon;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA dg_acceptance FROM PUBLIC,anon;
COMMIT;\n`;
const fixtures = `BEGIN; SET LOCAL search_path=pg_catalog,dg_acceptance,extensions;
SELECT set_config('doorgo.setup_target','pxklvpkngpyglrgiwmwy',true);
` + remap(stripTransaction(fixture('fixtures.sql'))) + '\nCOMMIT;\n';
mkdirSync(out,{recursive:true});
for (const [name,sql] of Object.entries({'predecessor.sql':setup,'prerequisites.sql':prereqs,'fixtures.sql':fixtures})) {
  assert.ok(!/\bpublic\./.test(sql.replace(guard,'')), 'No public-qualified operational object');
  writeFileSync(out+'/'+name,sql);
  console.log(name,Buffer.byteLength(sql),createHash('sha256').update(sql).digest('hex'));
}
// Schema USAGE remains denied until security checks and fixture installation pass.
