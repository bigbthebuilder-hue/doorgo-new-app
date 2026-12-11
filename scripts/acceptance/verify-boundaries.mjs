import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
for (const name of ['users-server','deactivation-server','password-reset-server','reactivation-server','require-password-change-server']) {
 const s=readFileSync('lib/admin/'+name+'.ts','utf8');
 assert.ok(!/auth\.admin|updateUser|createUser|deleteUser|\.rpc\(/.test(s),name+' must not mutate shared accounts');
}
assert.ok(!/updateUser|\.rpc\(/.test(readFileSync('lib/auth/employee-password-server.ts','utf8')));
assert.ok(!/new Resend|emails\.send/.test(readFileSync('lib/jobs/work-order-email-provider.ts','utf8')));
for(const file of ['client','server','proxy','trusted-read-server'])assert.ok(readFileSync('lib/supabase/'+file+'.ts','utf8').includes('acceptanceDatabaseOptions()'),file+' explicit isolated routing');
assert.ok(readFileSync('lib/supabase/client.ts','utf8').startsWith("'use client';"));
const m=JSON.parse(readFileSync('app/manifest.webmanifest','utf8'));
assert.equal(m.id,'/doorgo-v110-acceptance');
assert.equal(JSON.parse(readFileSync('vercel.json','utf8')).git.deploymentEnabled,false);
console.log('PASS acceptance Auth/mail denial, all four client routing boundaries, client directive, separate PWA identity and automatic-deployment hold.');
