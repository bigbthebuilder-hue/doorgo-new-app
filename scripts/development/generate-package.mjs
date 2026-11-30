// Schema-only compiler. No connections, credentials or operational rows.
import { readFileSync, writeFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { TEST_IDS, TEST_REF, LIVE_REF } from '../../lib/environment/contract.mjs';
const root = 'supabase/development/';
const c = JSON.parse(readFileSync(root+'source-catalog.json','utf8'));
const q=s=>'"'+s.replaceAll('"','""')+'"';
const lit=s=>"'"+s.replaceAll("'","''")+"'";
const table=s=>'public.'+q(s.replace(/^public\./,''));
const sig=f=>'public.'+q(f.name)+'('+f.args+')';
const guard=`DO $guard$ BEGIN IF current_user <> 'postgres' OR current_setting('doorgo.setup_target',true) IS DISTINCT FROM '${TEST_REF}' THEN RAISE EXCEPTION 'test_setup.target_required'; END IF; END $guard$;`;
const ids=TEST_IDS.map(lit).join(',');
const names=c.functions.map(x=>lit(x.name)).join(',');
const preflight=`SELECT 'relation' AS kind, c.relname AS name FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname='public' AND starts_with(c.relname,'dg_') UNION ALL SELECT 'type',t.typname FROM pg_type t JOIN pg_namespace n ON n.oid=t.typnamespace WHERE n.nspname='public' AND starts_with(t.typname,'dg_') UNION ALL SELECT 'routine',p.proname FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace WHERE n.nspname='public' AND p.proname IN (${names});\nSELECT count(*) AS reserved_test_account_collisions FROM auth.users WHERE id IN (${ids}) OR email IN ('doorgo-test-admin@example.invalid','doorgo-test-editor-a@example.invalid','doorgo-test-editor-b@example.invalid','doorgo-test-viewer@example.invalid');\n`;
writeFileSync(root+'preflight.sql',preflight);
const out=['-- GENERATED schema only; review manifest and select target independently. No historical migration replay.','BEGIN;',"SET LOCAL search_path=pg_catalog, public, extensions;",'SET LOCAL check_function_bodies=off;',guard,`DO $collision$ BEGIN IF EXISTS (SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname='public' AND starts_with(c.relname,'dg_')) OR EXISTS (SELECT 1 FROM pg_type t JOIN pg_namespace n ON n.oid=t.typnamespace WHERE n.nspname='public' AND starts_with(t.typname,'dg_')) OR EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace WHERE n.nspname='public' AND p.proname IN (${names})) THEN RAISE EXCEPTION 'test_setup.object_collision'; END IF; END $collision$;`];
for(const s of c.sequences) out.push(`CREATE SEQUENCE ${table(s.name)} AS ${s.type} INCREMENT ${s.inc} MINVALUE ${s.min} MAXVALUE ${s.max} START ${s.start} CACHE ${s.cache} ${s.cycle?'CYCLE':'NO CYCLE'};`);
for(const t of c.tables) {
 if(t.owner!=='postgres'||!t.rls||t.columns.some(x=>x.identity||x.generated)) throw Error('unreviewed table feature');
 out.push(`CREATE TABLE ${table(t.name)} (${t.columns.map(x=>q(x.name)+' '+x.type+(x.default?' DEFAULT '+x.default:'')+(x.notnull?' NOT NULL':'')).join(',\n')});`,`ALTER TABLE ${table(t.name)} ENABLE ROW LEVEL SECURITY;`);
 if(t.force)out.push(`ALTER TABLE ${table(t.name)} FORCE ROW LEVEL SECURITY;`);
}
for(const f of c.functions) {if(f.owner!=='postgres')throw Error('unexpected function owner');out.push(f.definition.replace(/\r\n/g,'\n').replace(/^CREATE OR REPLACE FUNCTION/,'CREATE FUNCTION')+';');}
for(const x of [...c.constraints.filter(x=>!['f','t'].includes(x.type)),...c.constraints.filter(x=>x.type==='f')])out.push(`ALTER TABLE ${table(x.table)} ADD CONSTRAINT ${q(x.name)} ${x.definition};`);
for(const x of c.indexes)out.push(x+';');
for(const x of c.policies)out.push(`CREATE POLICY ${q(x.name)} ON ${table(x.table)} AS ${x.permissive} FOR ${x.cmd} TO ${x.roles.map(r=>r==='public'?'PUBLIC':q(r)).join(',')}${x.qual?' USING ('+x.qual+')':''}${x.check?' WITH CHECK ('+x.check+')':''};`);
for(const x of c.triggers) {if(x.enabled!=='O')throw Error('unreviewed trigger mode');out.push(x.definition+';');}
for(const t of [...c.tables,...c.sequences])out.push(`REVOKE ALL ON ${c.sequences.includes(t)?'SEQUENCE':'TABLE'} ${table(t.name)} FROM PUBLIC, anon, authenticated, service_role;`);
for(const f of c.functions)out.push(`REVOKE ALL ON FUNCTION ${sig(f)} FROM PUBLIC, anon, authenticated, service_role;`);
for(const g of c.grants.filter(x=>x.grantee!=='postgres'))out.push(`GRANT ${g.privilege} ON ${c.sequences.some(s=>s.name===g.table)?'SEQUENCE':'TABLE'} ${table(g.table)} TO ${g.grantee==='PUBLIC'?'PUBLIC':q(g.grantee)}${g.grantable?' WITH GRANT OPTION':''};`);
for(const g of c.function_grants.filter(x=>x.grantee!=='postgres'))out.push(`GRANT EXECUTE ON FUNCTION ${sig(g)} TO ${g.grantee==='PUBLIC'?'PUBLIC':q(g.grantee)}${g.grantable?' WITH GRANT OPTION':''};`);
const scoped=['dg_user_profiles','dg_user_permissions','dg_permission_assignments','dg_password_setup_state','dg_password_operations'];
for(const name of scoped)out.push(`ALTER TABLE ${table(name)} ADD CONSTRAINT ${q(name+'_test_accounts')} CHECK (user_id IN (${ids}));`);
out.push('COMMIT;');writeFileSync(root+'baseline.sql',out.join('\n')+'\n');
const rb=['-- No CASCADE; any unexpected dependent object aborts the whole rollback.','BEGIN;',guard,`DO $marker$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='dg_user_profiles_test_accounts') THEN RAISE EXCEPTION 'test_setup.rollback_marker_missing'; END IF; END $marker$;`,'DROP FUNCTION IF EXISTS public.dg_update_native_job_with_labels(uuid,bigint,jsonb,jsonb,jsonb);'];
for(const x of c.triggers)rb.push(`DROP TRIGGER ${q(x.name)} ON ${table(x.table)};`);
for(const x of c.policies)rb.push(`DROP POLICY ${q(x.name)} ON ${table(x.table)};`);
for(const x of [...c.constraints.filter(x=>x.type==='f'),...c.constraints.filter(x=>!['f','t'].includes(x.type))])rb.push(`ALTER TABLE ${table(x.table)} DROP CONSTRAINT ${q(x.name)};`);
for(const f of c.functions)rb.push(`DROP FUNCTION ${sig(f)};`);
for(const t of c.tables)rb.push(`DROP TABLE ${table(t.name)};`);
for(const s of c.sequences)rb.push(`DROP SEQUENCE ${table(s.name)};`);
rb.push('COMMIT;');writeFileSync(root+'rollback.sql',rb.join('\n')+'\n');
writeFileSync(root+'test-accounts.json',JSON.stringify(TEST_IDS.map((id,i)=>({id,email:`doorgo-test-${['admin','editor-a','editor-b','viewer'][i]}@example.invalid`,role:['admin','editor','editor','viewer'][i],app_metadata:{doorgo_test:true},email_confirm:true})),null,2)+'\n');
const files=['source-catalog.json','baseline.sql','rollback.sql','preflight.sql','test-accounts.json','fixtures.sql'];
writeFileSync(root+'manifest.json',JSON.stringify({baseline:'720423ea335c6ad04d09056b2230ba4aad47caf1',source:LIVE_REF,target:TEST_REF,counts:Object.fromEntries(Object.entries(c).map(([k,v])=>[k,v.length])),files:Object.fromEntries(files.map(f=>[f,createHash('sha256').update(readFileSync(root+f)).digest('hex')]))},null,2)+'\n');
console.log('Compiled scoped schema, explicit ACLs, synthetic account definitions, collision preflight and restrictive rollback.');
