// Disposable PGlite PostgreSQL only. No URL, keys or hosted data are accepted.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
const { PGlite } = await import(pathToFileURL(process.argv[2] || '/tmp/doorgo-atomic-test/node_modules/@electric-sql/pglite/dist/index.js').href);
const db = new PGlite();
const sql = name => readFileSync('supabase/migrations/' + name, 'utf8');
const writer='10000000-0000-4000-8000-000000000001', viewer='10000000-0000-4000-8000-000000000002';
const id='20000000-0000-4000-8000-000000000001', first='30000000-0000-4000-8000-000000000001', second='30000000-0000-4000-8000-000000000002';
const one = async (query, params=[]) => Object.values((await db.query(query,params)).rows[0])[0];
const actor = async user => { await db.exec('RESET ROLE'); await one("SELECT set_config('request.jwt.claim.sub',$1,false)",[user]); await db.exec('SET ROLE authenticated'); };
const snapshot=()=>one("SELECT public.dg_get_native_job($1,false)",[id]);
const header={customer:'Synthetic atomic fixture',lifecycle_stage:'Draft'};
const line=(qty=2, extra={})=>({line_id:first,line_index:1,line_status:'Active',mode:'Interior',config:'D',width:`2'6"`,height:`6'8"`,qty,glass_calc:{labelDoorId:'Shared',labelProductCode:'PRODUCT',labelSlabSku:'SLAB',labelIndividualDoorIds:['A','B','Retained']},...extra});
const ids=(expected,value)=>({lineId:first,changes:{individualDoorIds:{expected,value}}});
const save=(revision, lines, changes)=>one('SELECT public.dg_update_native_job_with_labels($1,$2,$3::jsonb,$4::jsonb,$5::jsonb)',[id,revision,JSON.stringify(header),JSON.stringify(lines),JSON.stringify(changes)]);
const failUnchanged=async (operation,pattern)=>{const before=await snapshot(); await assert.rejects(operation,pattern); assert.deepEqual(await snapshot(),before,'A failed transaction must leave no partial job/line/identifier updates');};
try {
 await db.exec(`CREATE ROLE anon; CREATE ROLE authenticated; CREATE ROLE service_role;
 CREATE SCHEMA auth; CREATE SCHEMA extensions;
 CREATE TABLE auth.users(id uuid PRIMARY KEY);
 CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS $$SELECT nullif(current_setting('request.jwt.claim.sub',true),'')::uuid$$;
 CREATE FUNCTION extensions.gen_random_uuid() RETURNS uuid LANGUAGE sql AS $$SELECT pg_catalog.gen_random_uuid()$$;
 CREATE TABLE public.dg_user_profiles(user_id uuid PRIMARY KEY,active boolean NOT NULL,must_change_password boolean NOT NULL DEFAULT false);
 CREATE TABLE public.dg_user_permissions(user_id uuid,permission_key text,access_level text);
 GRANT USAGE ON SCHEMA auth TO authenticated;`);
 await db.exec(sql('20260728000000_create_native_job_persistence.sql'));
 await db.exec(sql('20260729000000_harden_native_job_service_role_grants.sql'));
 const glass=sql('20260805000000_add_direct_dimension_glass_sources.sql');
 await db.exec(glass.slice(glass.indexOf('CREATE OR REPLACE FUNCTION public.dg_validate_direct_dimension_glass_source'),glass.indexOf('CREATE OR REPLACE FUNCTION public.dg_create_native_job')));
 const fix=sql('20260805010000_fix_direct_dimension_update_rpc_allowlist.sql');
 const start=fix.indexOf('CREATE OR REPLACE FUNCTION public.dg_update_native_job');
 await db.exec(fix.slice(start,fix.indexOf('$function$;',start)+12));
 const business=sql('20261027120000_business_access_requirement.sql');
 await db.exec(business.slice(business.indexOf('CREATE FUNCTION public.dg_business_eligible'),business.indexOf('-- Wrap the EFFECTIVE')));
 // Reproduce the deployed business gate on the extracted effective update/get bodies.
 for (const signature of ['public.dg_update_native_job(uuid,bigint,jsonb,jsonb)','public.dg_get_native_job(uuid,boolean)']) {
   const definition=await one('SELECT pg_get_functiondef($1::regprocedure)',[signature]);
   await db.exec(definition.replace(/BEGIN\n/, 'BEGIN\n  PERFORM public.dg_require_business_access();\n'));
 }
 for (const name of ['20261111020255_save_native_door_labels.sql','20261111142016_persist_individual_door_ids.sql','20261116200927_door_slab_sku.sql']) await db.exec(sql(name));
 await db.exec(`INSERT INTO auth.users VALUES ('${writer}'),('${viewer}');
 INSERT INTO public.dg_user_profiles VALUES ('${writer}',true,false),('${viewer}',true,false);
 INSERT INTO public.dg_user_permissions VALUES ('${writer}','jobs','use'),('${viewer}','jobs','view');
 INSERT INTO public.dg_native_jobs(internal_job_id,door_go_reference,visible_identifier,visible_identifier_kind,origin,customer,created_by_user_id,updated_by_user_id)
 VALUES ('${id}','DG-000100','DG-000100','door_go_reference','native','Synthetic atomic fixture','${writer}','${writer}');
 INSERT INTO public.dg_native_job_lines(line_id,internal_job_id,line_index,mode,config,width,height,qty,glass_calc,created_by_user_id,updated_by_user_id)
 VALUES ('${first}','${id}',1,'Interior','D','30','80',2,'{"labelDoorId":"Shared","labelProductCode":"PRODUCT","labelSlabSku":"SLAB","labelIndividualDoorIds":["A","B","Retained"]}','${writer}','${writer}');`);
 const beforeFunctions = await db.query("SELECT proname,pg_get_functiondef(oid) AS definition FROM pg_proc WHERE oid IN ('public.dg_update_native_job(uuid,bigint,jsonb,jsonb)'::regprocedure,'public.dg_update_native_door_labels(uuid,uuid,jsonb)'::regprocedure,'public.dg_get_native_job(uuid,boolean)'::regprocedure) ORDER BY proname");
 await db.exec(sql('20261129000000_atomic_native_job_labels.sql'));
 assert.deepEqual((await db.query("SELECT proname,pg_get_functiondef(oid) AS definition FROM pg_proc WHERE oid IN ('public.dg_update_native_job(uuid,bigint,jsonb,jsonb)'::regprocedure,'public.dg_update_native_door_labels(uuid,uuid,jsonb)'::regprocedure,'public.dg_get_native_job(uuid,boolean)'::regprocedure) ORDER BY proname")).rows,beforeFunctions.rows);
 assert.equal(await one("SELECT has_function_privilege('anon','public.dg_update_native_job_with_labels(uuid,bigint,jsonb,jsonb,jsonb)','EXECUTE')"),false);
 assert.equal(await one("SELECT has_function_privilege('service_role','public.dg_update_native_job_with_labels(uuid,bigint,jsonb,jsonb,jsonb)','EXECUTE')"),false);
 await actor(writer);
 let result=await save(1,[line(3)],[ids(['A','B','Retained'],['A','B','C','Retained'])]);
 assert.equal(result.job.revision,2); assert.equal(result.lines[0].qty,3);
 assert.deepEqual(result.lines[0].glass_calc.labelIndividualDoorIds,['A','B','C','Retained']);
 assert.equal(result.lines[0].glass_calc.labelProductCode,'PRODUCT'); assert.equal(result.lines[0].glass_calc.labelSlabSku,'SLAB');
 await failUnchanged(()=>save(1,[line(4)],[ids(['A','B','C','Retained'],['A','B','C','D','Retained'])]),/stale_revision/);
 await failUnchanged(()=>save(2,[line(2)],[ids(['outdated'],['A','C','B','Retained'])]),/stale_labels/);
 await failUnchanged(()=>save(2,[line(0)],[ids(['A','B','C','Retained'],['A'])]),/validation_failed/);
 // Trigger failure after the aggregate write and after one successful label change.
 await db.exec('RESET ROLE');
 await db.exec(`CREATE FUNCTION public.fixture_fail_label() RETURNS trigger LANGUAGE plpgsql AS $$BEGIN IF NEW.glass_calc->>'labelDoorId'='FAIL' THEN RAISE EXCEPTION 'fixture.label_failure'; END IF; RETURN NEW; END$$;
 CREATE TRIGGER fixture_fail_label BEFORE UPDATE ON public.dg_native_job_lines FOR EACH ROW EXECUTE FUNCTION public.fixture_fail_label();`);
 await actor(writer);
 await failUnchanged(()=>save(2,[line(2)],[{lineId:first,changes:{individualDoorIds:{expected:['A','B','C','Retained'],value:['A','C','Retained','B']},doorId:{expected:'Shared',value:'FAIL'}}}]),/fixture.label_failure/);
 result=await save(2,[line(2)],[ids(['A','B','C','Retained'],['A','C','Retained','B'])]);
 assert.equal(result.job.revision,3); assert.equal(result.lines[0].qty,2);
 assert.deepEqual(result.lines[0].glass_calc.labelIndividualDoorIds,['A','C','Retained','B']);
 // Separate a selected copy and edit its configuration atomically with source quantity.
 result=await save(3,[line(1),line(1,{line_id:second,line_index:2,config:'DD',prep:'NO',glass_calc:{labelIndividualDoorIds:['C'],labelProductCode:'PRODUCT',labelSlabSku:'SLAB'}})],[ids(['A','C','Retained','B'],['A','Retained','B','C'])]);
 assert.equal(result.lines.length,2); assert.equal(result.lines[1].config,'DD'); assert.equal(result.lines[0].qty,1);
 // A later label failure must also undo an earlier label write in the same wrapper.
 await failUnchanged(()=>save(4,[line(1),line(1,{line_id:second,line_index:2,config:'DD',prep:'NO'})],[
   ids(['A','Retained','B','C'],['Temporary','Retained','B','C']),
   {lineId:second,changes:{doorId:{expected:null,value:'FAIL'}}}
 ]),/fixture.label_failure/);
 // Concurrent label-only edit does not bump job revision, so the CAS must still catch it.
 await one('SELECT public.dg_update_native_door_labels($1,$2,$3::jsonb)',[id,first,JSON.stringify({individualDoorIds:{expected:['A','Retained','B','C'],value:['Elsewhere','Retained','B','C']}})]);
 await failUnchanged(()=>save(4,[line(2),line(1,{line_id:second,line_index:2})],[ids(['A','Retained','B','C'],['A','New'])]),/stale_labels/);
 await actor(viewer); await assert.rejects(()=>save(4,[line(1)],[]),/permission_required/);
 await actor(writer);
 await db.exec('RESET ROLE'); await db.exec(`UPDATE public.dg_user_profiles SET must_change_password=true WHERE user_id='${writer}'`);
 await actor(writer); await assert.rejects(()=>save(4,[line(1)],[]),/business.access_required/);
 await db.exec('RESET ROLE'); await db.exec(`UPDATE public.dg_user_profiles SET must_change_password=false WHERE user_id='${writer}'`);
 await actor(''); await assert.rejects(()=>save(4,[line(1)],[]),/business.access_required|authentication_required/);
 await actor(writer);
 // Two inline label-only changes also use one aggregate+CAS transaction.
 result=await save(4,[line(1),line(1,{line_id:second,line_index:2,config:'DD',prep:'NO'})],[
   {lineId:first,changes:{doorId:{expected:'Shared',value:'Inline A'}}},
   {lineId:second,changes:{doorId:{expected:null,value:'Inline B'}}}
 ]);
 assert.equal(result.job.revision,5);
 assert.equal(result.lines[0].glass_calc.labelDoorId,'Inline A');
 assert.equal(result.lines[1].glass_calc.labelDoorId,'Inline B');
 // Lost acknowledgement: an already committed revision cannot be applied a second time.
 await failUnchanged(()=>save(3,[line(1)],[ids(['Elsewhere'],['Duplicate'])]),/stale_revision/);
 await db.exec('RESET ROLE');
 await db.exec(readFileSync('scripts/rollback-atomic-native-job-labels.sql','utf8'));
 assert.equal(await one("SELECT to_regprocedure('public.dg_update_native_job_with_labels(uuid,bigint,jsonb,jsonb,jsonb)') IS NULL"),true);
 assert.deepEqual((await db.query("SELECT proname,pg_get_functiondef(oid) AS definition FROM pg_proc WHERE oid IN ('public.dg_update_native_job(uuid,bigint,jsonb,jsonb)'::regprocedure,'public.dg_update_native_door_labels(uuid,uuid,jsonb)'::regprocedure,'public.dg_get_native_job(uuid,boolean)'::regprocedure) ORDER BY proname")).rows,beforeFunctions.rows);
 console.log('LOCAL PostgreSQL atomic-save checks passed: aggregate/label rollback, merge/increase/removal/split, product metadata, old RPC compatibility, stale job/label conflicts, permissions/business gate, lost-response retry and rollback migration.');
 console.log('Concurrency limitation: competing revisions and label changes are interleaved; PGlite is single-connection and does not prove two live sessions.');
} finally { await db.close(); }
