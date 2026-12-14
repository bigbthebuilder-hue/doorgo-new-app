// Local in-process PostgreSQL. Uses the preserved Test baseline as an external fixture,
// not as part of the production feature. Never accepts a hosted URL/credential.
import assert from 'node:assert/strict';
import {execFileSync} from 'node:child_process';
import {readFileSync} from 'node:fs';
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
 const before=await db.query("SELECT oid::regprocedure::text AS name,pg_get_functiondef(oid) AS definition,proacl::text AS acl FROM pg_proc WHERE oid IN('public.dg_update_native_job(uuid,bigint,jsonb,jsonb)'::regprocedure,'public.dg_create_native_job(uuid,text,text,text,jsonb,jsonb)'::regprocedure)");
 const existingRows=await db.query('SELECT to_jsonb(l) AS row FROM public.dg_native_job_lines l ORDER BY line_id');
 const existingColumns=await db.query("SELECT table_name,column_name FROM information_schema.columns WHERE table_schema='public' ORDER BY table_name,ordinal_position");
 await db.exec(readFileSync('supabase/migrations/20261207000000_protect_optional_selling_prices.sql','utf8'));
 assert.deepEqual((await db.query('SELECT to_jsonb(l) AS row FROM public.dg_native_job_lines l ORDER BY line_id')).rows,existingRows.rows,'Migration does not rewrite lines');
 assert.deepEqual((await db.query("SELECT table_name,column_name FROM information_schema.columns WHERE table_schema='public' ORDER BY table_name,ordinal_position")).rows,existingColumns.rows,'No tables/columns added');
 await db.exec(readFileSync('tests/selling-price/database.sql','utf8'));
 for(const f of before.rows) assert.equal(await one('SELECT proacl::text FROM pg_proc WHERE oid=$1::regprocedure',[f.name]),f.acl,'Original routine ACL unchanged');
 // App rollback means the old payload remains safe WITH database protection retained.
 // SQL restoration is tested only after the synthetic price is explicitly removed.
 for(const f of before.rows)await db.exec(f.definition);
 await db.exec('DROP FUNCTION public.dg_selling_price_contract()');
 for(const f of before.rows)assert.equal(await one('SELECT pg_get_functiondef($1::regprocedure)',[f.name]),f.definition);
 console.log('PASS: legacy omissions, explicit clear, prices/quantities/split/merge, different-price rejection, stale revision/price, late-CAS rollback, original ACLs, no column/row migration, viewer denial and unscheduled priced quote.');
 console.log('PASS: original definitions/ACLs restored locally after explicit price removal; no hosted changes.');
 console.log('LIMITATION: disposable PostgreSQL with local Auth stand-ins; no hosted browser/Auth or true concurrent PostgreSQL sessions.');
} catch(error) { console.error('DATABASE VERIFICATION FAILED:',error.message, error.where ?? ''); process.exitCode=1; } finally {await db.close();}
