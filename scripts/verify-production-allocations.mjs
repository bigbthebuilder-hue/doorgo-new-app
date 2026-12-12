// Local in-process PostgreSQL. Uses the preserved Test baseline as an external fixture,
// not as part of the production feature. Never accepts a hosted URL/credential.
import assert from 'node:assert/strict';
import {execFileSync} from 'node:child_process';
import {readFileSync,writeFileSync,mkdirSync} from 'node:fs';
import {pathToFileURL} from 'node:url';
const modulePath=process.env.DOORGO_LOCAL_PGLITE_MODULE;
assert.ok(modulePath?.startsWith('/'),'Set DOORGO_LOCAL_PGLITE_MODULE to an installed local PGlite module');
const {PGlite}=await import(pathToFileURL(modulePath).href);
const db=new PGlite();
const fixture=path=>execFileSync('git',['show',`c31fa773d3f12c58833fea4dab4cdf0767cf1191:${path}`],{encoding:'utf8',maxBuffer:8e6});
const sql=file=>fixture('supabase/development/'+file);
const one=async(text,args=[])=>Object.values((await db.query(text,args)).rows[0])[0];
try {
 await db.exec(`CREATE ROLE anon;CREATE ROLE authenticated;CREATE ROLE service_role BYPASSRLS;
 CREATE SCHEMA auth;CREATE SCHEMA extensions;CREATE TABLE auth.users(id uuid PRIMARY KEY,email text);
 CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS $$SELECT nullif(current_setting('request.jwt.claim.sub',true),'')::uuid$$;
 CREATE FUNCTION auth.role() RETURNS text LANGUAGE sql STABLE AS $$SELECT current_user::text$$;
 CREATE FUNCTION extensions.digest(value bytea, algorithm text) RETURNS bytea LANGUAGE sql IMMUTABLE STRICT AS $$SELECT CASE WHEN algorithm='sha256' THEN pg_catalog.sha256(value) ELSE NULL END$$;
 CREATE FUNCTION extensions.gen_random_uuid() RETURNS uuid LANGUAGE sql AS $$SELECT pg_catalog.gen_random_uuid()$$;
 GRANT USAGE ON SCHEMA auth TO authenticated;
 ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO anon,authenticated,service_role;
 ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON FUNCTIONS TO anon,authenticated,service_role;
 ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO anon,authenticated,service_role;`);
 await one("SELECT set_config('doorgo.setup_target','pxklvpkngpyglrgiwmwy',false)");
 await db.exec(sql('baseline.sql'));
 for(const f of JSON.parse(sql('source-catalog.json')).functions)await db.exec(f.definition);
 for(const u of JSON.parse(sql('test-accounts.json')))await db.query('INSERT INTO auth.users VALUES($1,$2)',[u.id,u.email]);
 await db.exec(sql('fixtures.sql'));
 await db.exec(readFileSync('supabase/migrations/20261129000000_atomic_native_job_labels.sql','utf8'));
 const watched = async()=> (await db.query("SELECT oid::regprocedure::text AS name,pg_get_functiondef(oid) AS definition,proacl::text AS acl FROM pg_proc WHERE oid IN('public.dg_update_native_job(uuid,bigint,jsonb,jsonb)'::regprocedure,'public.dg_selling_price_contract()'::regprocedure,'public.enforce_current_fulfillment_portion()'::regprocedure,'public.sync_native_job_calendar_obligations()'::regprocedure,'public.sync_native_job_fulfillment_obligation()'::regprocedure)")).rows;
 for(const name of ['20261204000000_shop_time_rates.sql','20261204030000_slab_only_shop_time_rates.sql','20261204040000_parse_completed_shop_hours_booking_dates.sql','20261204050000_configure_sales_roster_location_aliases.sql','20261204060000_share_shop_time_across_roster_alias.sql','20261210000000_eight_foot_shop_time.sql'])await db.exec(readFileSync('supabase/migrations/'+name,'utf8'));
 await db.exec(readFileSync('supabase/migrations/20261207000000_protect_optional_selling_prices.sql','utf8'));
 await db.exec(readFileSync('supabase/migrations/20261208000000_atomic_sales_order_renumbering.sql','utf8'));
 const rollbackFunctions=(await db.query("SELECT pg_get_functiondef(oid) AS definition FROM pg_proc WHERE oid IN('public.sync_native_job_calendar_obligations()'::regprocedure,'public.sync_native_job_shop_date_to_production()'::regprocedure,'public.dg_preserve_completed_job_shop_hours()'::regprocedure,'public.dg_job_production_is_complete(uuid)'::regprocedure) ORDER BY oid::regprocedure::text")).rows;
 const rollbackIndex=await one("SELECT pg_get_indexdef('public.dg_production_one_current_linked_job_idx'::regclass)");
 const before=await watched();
 await db.exec(readFileSync('supabase/migrations/20261210010000_prevent_completed_production_resurrection.sql','utf8'));
 for(const f of await watched()){const old=before.find(x=>x.name===f.name);assert.equal(f.acl,old.acl);if(!f.name.startsWith('sync_native_job_calendar_obligations'))assert.equal(f.definition,old.definition);}
 await db.exec(readFileSync('tests/production-allocations/completed-save.sql','utf8'));
 const oldData=(await db.query("SELECT to_jsonb(b) AS value FROM public.dg_production_bookings b ORDER BY booking_id")).rows;
 const preservedJobs=(await db.query("SELECT to_jsonb(j) AS value FROM public.dg_native_jobs j ORDER BY internal_job_id")).rows;
 const priorContracts=await watched();
 await db.exec(readFileSync('supabase/migrations/20261210020000_managed_production_allocations.sql','utf8'));
 assert.deepEqual((await db.query("SELECT to_jsonb(b)-ARRAY['allocation_managed','allocation_origin_date','allocation_carry_receipts'] AS value FROM public.dg_production_bookings b ORDER BY booking_id")).rows,oldData,'No historical booking rewrite');
 assert.deepEqual((await db.query("SELECT to_jsonb(j) AS value FROM public.dg_native_jobs j ORDER BY internal_job_id")).rows,preservedJobs,'No job rewrite');
 for(const f of await watched()){const old=priorContracts.find(x=>x.name===f.name);assert.equal(f.acl,old.acl);if(!f.name.startsWith('sync_native_job_calendar_obligations'))assert.equal(f.definition,old.definition,'Price/DG02/identity/fulfillment contracts preserved');}
 const rollback=`-- Local reviewed schema rollback candidate; capture/compare hosted definitions before any authorized application.
-- Refuses once any managed plan/audit exists. Use compatible application rollback then.
BEGIN;
DO $$BEGIN IF EXISTS(SELECT 1 FROM public.dg_production_plans) OR EXISTS(SELECT 1 FROM public.dg_production_allocation_events) OR EXISTS(SELECT 1 FROM public.dg_production_allocation_context) THEN RAISE EXCEPTION 'allocations.rollback_requires_compatible_schema_retention'; END IF;END;$$;
DROP TRIGGER zz_dg_guard_managed_production_allocation ON public.dg_production_bookings;
DROP TRIGGER dg_sync_production_plan_total ON public.dg_native_jobs;
DROP FUNCTION public.dg_change_production_allocation(uuid,uuid,bigint,text,jsonb);
DROP FUNCTION public.dg_guard_managed_production_allocation();
DROP FUNCTION public.dg_sync_production_plan_total();
${rollbackFunctions.map(x=>x.definition.trimEnd()+';').join('\n')}
DROP INDEX public.dg_production_one_current_linked_job_idx;
DROP INDEX public.dg_production_current_linked_job_idx;
${rollbackIndex};
ALTER TABLE public.dg_production_bookings DROP COLUMN allocation_managed,DROP COLUMN allocation_origin_date,DROP COLUMN allocation_carry_receipts;
DROP TABLE public.dg_production_allocation_context,public.dg_production_allocation_events,public.dg_production_plans;
COMMIT;
`;
 mkdirSync('supabase/rollback',{recursive:true});writeFileSync('supabase/rollback/20261210020000_managed_production_allocations_rollback.sql',rollback);
 await db.exec('BEGIN');await db.exec(rollback.replace(/^.*?BEGIN;/s,'').replace(/COMMIT;\s*$/,''));await db.exec('ROLLBACK');

 await db.exec(readFileSync('tests/production-allocations/managed.sql','utf8'));
 await db.exec(readFileSync('tests/production-allocations/carry.sql','utf8'));
 await db.exec(readFileSync('tests/production-allocations/checkpoint-revision.sql','utf8'));
 await db.exec(readFileSync('tests/production-allocations/integrity.sql','utf8'));
 await db.exec(readFileSync('tests/production-allocations/permissions.sql','utf8'));
 await db.exec(readFileSync('tests/production-allocations/failed-adoption.sql','utf8'));
 await db.exec(readFileSync('tests/production-allocations/recovery.sql','utf8'));
 await assert.rejects(()=>db.exec(rollback),/rollback_requires_compatible_schema_retention/);await db.exec('ROLLBACK');
 if(process.env.DOORGO_VERIFY_CONSOLIDATED==='1'){
  const functions=(await db.query("SELECT oid,pg_get_functiondef(oid) AS definition,oid::regprocedure::text AS signature FROM pg_proc WHERE pronamespace='public'::regnamespace AND (proname IN('dg_update_native_job','dg_create_native_job','dg_create_transferred_native_job','dg_change_production_allocation','sync_native_job_calendar_obligations','sync_native_job_shop_date_to_production','dg_job_production_is_complete','create_production_flow_checkpoint','revise_production_flow_checkpoint','void_production_flow_checkpoint') OR proname LIKE 'dg_load_shop_time_rates%') ORDER BY oid")).rows;
  for(const f of functions)f.grants=(await db.query("SELECT CASE WHEN a.grantee=0 THEN 'PUBLIC' ELSE quote_ident(pg_get_userbyid(a.grantee)) END AS grantee,a.is_grantable FROM pg_proc p CROSS JOIN LATERAL aclexplode(COALESCE(p.proacl,acldefault('f',p.proowner))) a WHERE p.oid=$1",[f.oid])).rows;
  await db.exec(readFileSync('supabase/migrations/20261210030000_consolidated_production_hours.sql','utf8'));
  const down=`-- Local tested predecessor restoration. Compare hosted definitions before any future authorized use.
BEGIN;
DO $$BEGIN IF EXISTS(SELECT 1 FROM public.dg_native_jobs WHERE production_calculated_hours IS NOT NULL) OR EXISTS(SELECT 1 FROM public.dg_production_hour_events) THEN RAISE EXCEPTION 'production_hours.rollback_requires_schema_retention';END IF;END;$$;
DROP TRIGGER dg_audit_production_hours ON public.dg_native_jobs;
DROP TRIGGER dg_check_job_production_balance ON public.dg_native_jobs;
DROP TRIGGER dg_check_production_balance ON public.dg_production_bookings;
DROP FUNCTION public.dg_update_native_job(uuid,bigint,jsonb,jsonb);
ALTER FUNCTION public.dg_update_native_job_before_hour_model(uuid,bigint,jsonb,jsonb) RENAME TO dg_update_native_job;
DROP FUNCTION public.dg_create_native_job(uuid,text,text,text,jsonb,jsonb);
ALTER FUNCTION public.dg_create_native_job_before_hour_model(uuid,text,text,text,jsonb,jsonb) RENAME TO dg_create_native_job;
DROP FUNCTION public.dg_create_transferred_native_job(uuid,jsonb,jsonb,jsonb);
ALTER FUNCTION public.dg_create_transferred_native_job_before_hour_model(uuid,jsonb,jsonb,jsonb) RENAME TO dg_create_transferred_native_job;
${functions.map(f=>f.definition.trimEnd()+';\nREVOKE ALL ON FUNCTION '+f.signature+' FROM PUBLIC,anon,authenticated,service_role;\n'+f.grants.map(g=>'GRANT EXECUTE ON FUNCTION '+f.signature+' TO '+g.grantee+(g.is_grantable?' WITH GRANT OPTION':'')+';').join('\n')).join('\n')}
DROP FUNCTION public.dg_apply_production_hours(uuid,numeric,numeric,jsonb,boolean),public.dg_check_production_balance(),public.dg_audit_production_hours();
DROP TABLE public.dg_production_hour_events;
ALTER TABLE public.dg_native_jobs DROP CONSTRAINT dg_production_hour_model,DROP COLUMN production_calculated_hours,DROP COLUMN production_adjustment,DROP COLUMN production_rate_revision;
ALTER TABLE public.dg_production_bookings DROP COLUMN legacy_assumed_completed;
COMMIT;
`;
  writeFileSync('supabase/rollback/20261210030000_consolidated_production_hours_rollback.sql',down);
  await db.exec('BEGIN');await db.exec(down.replace(/^.*?BEGIN;/s,'').replace(/COMMIT;\s*$/,''));await db.exec('ROLLBACK');
  await db.exec(readFileSync('tests/production-allocations/consolidated.sql','utf8'));
  await assert.rejects(()=>db.exec(down),/rollback_requires_schema_retention/);await db.exec('ROLLBACK');
  if(process.env.DOORGO_VERIFY_REVERSIBILITY==='1'){await db.exec(readFileSync('supabase/migrations/20261212061658_optional_production_reopen_reason.sql','utf8'));await db.exec(readFileSync('supabase/migrations/20261212010000_production_allocation_reversibility.sql','utf8'));await db.exec(readFileSync('tests/production-allocations/reversibility.sql','utf8'));console.log('PASS v1.1.2 reversibility, protection, revision and retry scenarios.');}
  console.log('Consolidated schema, signed Job/Calendar adjustments, confirmation, repeat save, quotation, additional scheduling, balanced rollback and schema retention checks passed locally.');
 }
 console.log('PASS DG01/DG03 managed split/partial/move/start/reopen, carry receipts, estimate/manual reconciliation, permission and synthetic recovery tests; DG03 local save guard: completed production not recreated, IDs/hours/completion preserved, linked delivery and DG02/price contracts preserved. No hosted writes.');
} catch(error){console.error('ALLOCATION LOCAL DB CHECK FAILED:',error.message,error.where??'');process.exitCode=1;}finally{await db.close();}
