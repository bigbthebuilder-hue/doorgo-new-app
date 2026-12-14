import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import { identity,connections,requestHost,testRequest,guardedFetch,externalSending,TEST_IDS,TEST_REF,LIVE_REF,PROJECT_ID,TEST_BRANCH } from '../../lib/environment/contract.mjs';
const base={VERCEL:'1',VERCEL_ENV:'preview',VERCEL_PROJECT_ID:PROJECT_ID,VERCEL_GIT_COMMIT_REF:TEST_BRANCH,VERCEL_URL:'test-build.vercel.app',VERCEL_BRANCH_URL:'test-branch.vercel.app',SUPABASE_URL:`https://${TEST_REF}.supabase.co`,NEXT_PUBLIC_SUPABASE_URL:`https://${TEST_REF}.supabase.co`,NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY:'sb_publishable_fixture',SUPABASE_SERVICE_ROLE_KEY:'sb_secret_fixture'};
assert.equal(connections(base),'test');
for(const change of [{VERCEL_PROJECT_ID:'wrong'},{VERCEL_GIT_COMMIT_REF:'main'},{VERCEL_ENV:'production'},{SUPABASE_URL:`https://${LIVE_REF}.supabase.co`},{NEXT_PUBLIC_SUPABASE_URL:undefined},{SUPABASE_SERVICE_ROLE_KEY:'sb_publishable_wrong'},{SUPABASE_ANON_KEY:'sb_secret_wrong'},{NEXT_PUBLIC_SUPABASE_URL:`https://${TEST_REF}.supabase.co@evil.invalid`},{NEXT_PUBLIC_SUPABASE_URL:`https://${TEST_REF}.supabase.co?x=1`}])assert.throws(()=>connections({...base,...change}));
assert.throws(()=>connections(base,'live'));assert.throws(()=>identity({}));
const jwt=(ref,role)=>'eyJhbGciOiJIUzI1NiJ9.'+Buffer.from(JSON.stringify({ref,role})).toString('base64url')+'.fixture';
assert.equal(connections({...base,SUPABASE_SERVICE_ROLE_KEY:jwt(TEST_REF,'service_role')}),'test');
assert.throws(()=>connections({...base,SUPABASE_SERVICE_ROLE_KEY:jwt(LIVE_REF,'service_role')}));
const live={...base,VERCEL_ENV:'production',VERCEL_GIT_COMMIT_REF:'main',SUPABASE_URL:`https://${LIVE_REF}.supabase.co`,NEXT_PUBLIC_SUPABASE_URL:`https://${LIVE_REF}.supabase.co`};assert.equal(connections(live),'live');externalSending('live');assert.throws(()=>externalSending('test'));
requestHost(base,'test-build.vercel.app');assert.throws(()=>requestHost(base,'doorgo-new-app.vercel.app'));requestHost(live,'doorgo-new-app.vercel.app');
const rpcs=JSON.parse(readFileSync('lib/environment/test-rpcs.json','utf8'));const origin=base.SUPABASE_URL;
for(const [path,method,body] of [['/auth/v1/admin/users','GET',''],['/auth/v1/admin/users/'+TEST_IDS[0],'DELETE',''],['/auth/v1/admin/users/unrelated','PUT','{}'],['/auth/v1/admin/users/'+TEST_IDS[0],'PUT','{"email":"evil"}'],['/auth/v1/signup','POST','{}'],['/rest/v1/other_app','GET',''],['/rest/v1/rpc/unknown','POST','{}'],['/rest/v1/rpc/dg_admin_set_user_active','POST','{"p_user_id":"unrelated"}'],['/storage/v1/bucket','POST','{}']])assert.throws(()=>testRequest(origin+path,method,body,rpcs));
testRequest(origin+'/auth/v1/admin/users/'+TEST_IDS[0],'PUT','{"password":"fixture"}',rpcs);
testRequest(origin+'/rest/v1/dg_native_jobs','GET','',rpcs);
let calls=0;const transport=async()=>{calls++;return new Response('{}');};
const f=guardedFetch('test',rpcs,transport);await assert.rejects(()=>f(origin+'/rest/v1/unrelated'));assert.equal(calls,0);await f(origin+'/rest/v1/dg_native_jobs');assert.equal(calls,1);await assert.rejects(()=>f(`https://${LIVE_REF}.supabase.co/rest/v1/dg_native_jobs`));assert.equal(calls,1);
assert.equal(JSON.parse(readFileSync('vercel.json')).git.deploymentEnabled[TEST_BRANCH],false);
assert.match(readFileSync('next.config.ts','utf8'),/connections\(process.env\)/);
// Verify real Next build refuses Preview+Live connections before compilation.
const result=spawnSync(process.execPath,['node_modules/next/dist/bin/next','build'],{env:{...process.env,...base,SUPABASE_URL:`https://${LIVE_REF}.supabase.co`},encoding:'utf8',timeout:45000});
assert.notEqual(result.status,0);assert.match(result.stdout+result.stderr,/safeguard/);assert.doesNotMatch(result.stdout,/Creating an optimized|Compiled successfully/);
console.log('PASS: deployment identity, missing/mixed settings, key roles/ref, request hosts, shared Auth/data/RPC restrictions, zero-transport denials, email gate, branch hold and actual early Next build denial.');

// Preserve read-only directory visibility for the existing Test owner, without widening mutations.
testRequest(origin+'/auth/v1/admin/users/5f64b154-3cbc-4e39-a2c1-140ec9e7388c','GET','',rpcs);
assert.throws(()=>testRequest(origin+'/auth/v1/admin/users/5f64b154-3cbc-4e39-a2c1-140ec9e7388c','PUT','{\"password\":\"fixture\"}',rpcs));
