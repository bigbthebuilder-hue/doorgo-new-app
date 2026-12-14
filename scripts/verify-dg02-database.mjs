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
 const watched = async()=> (await db.query("SELECT oid::regprocedure::text AS name,pg_get_functiondef(oid) AS definition,proacl::text AS acl FROM pg_proc WHERE oid IN('public.dg_update_native_job(uuid,bigint,jsonb,jsonb)'::regprocedure,'public.dg_selling_price_contract()'::regprocedure,'public.enforce_current_fulfillment_portion()'::regprocedure,'public.sync_native_job_calendar_obligations()'::regprocedure,'public.sync_native_job_fulfillment_obligation()'::regprocedure)")).rows;
 await db.exec(readFileSync('supabase/migrations/20261207000000_protect_optional_selling_prices.sql','utf8'));
 const before=await watched();
 const data=await db.query('SELECT to_jsonb(j) AS row FROM public.dg_native_jobs j ORDER BY internal_job_id');
 await db.exec(readFileSync('supabase/migrations/20261208000000_atomic_sales_order_renumbering.sql','utf8'));
 assert.deepEqual((await db.query('SELECT to_jsonb(j) AS row FROM public.dg_native_jobs j ORDER BY internal_job_id')).rows,data.rows,'Migration does not rewrite existing jobs');
 for(const f of await watched()) {const old=before.find(x=>x.name===f.name);assert.equal(f.acl,old.acl,'Original routine ACL retained');if(!f.name.startsWith('sync_native_job_'))assert.equal(f.definition,old.definition,'Existing writer, price and identity guards unchanged');}
 await db.exec(readFileSync('tests/dg02/database.sql','utf8'));
 console.log('PASS: DG-02 synthetic atomic renumbering, conflict/permission/revision/CAS rollback, old-client price preservation, IDs/PO/dates/completion/history, completed appointments and guarded backorder cases. No hosted access.');
 console.log('LIMITATION: local disposable PostgreSQL with synthetic Auth; independent concurrent hosted sessions and browser acceptance remain pending approval.');
} catch(error) { console.error('DG02 DATABASE VERIFICATION FAILED:',error.message,error.where??'');process.exitCode=1;} finally {await db.close();}
