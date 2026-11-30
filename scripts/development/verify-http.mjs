// Run after a local Test build. No valid keys or external network are required.
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
const env={...process.env,DOORGO_LOCAL_TEST:'1',SUPABASE_URL:'https://pxklvpkngpyglrgiwmwy.supabase.co',NEXT_PUBLIC_SUPABASE_URL:'https://pxklvpkngpyglrgiwmwy.supabase.co',SUPABASE_SERVICE_ROLE_KEY:'sb_secret_local_fixture',NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY:'sb_publishable_local_fixture'};
const server=spawn(process.execPath,['node_modules/next/dist/bin/next','start','--hostname','127.0.0.1','--port','3139'],{env,stdio:['ignore','pipe','pipe']});
let output='';server.stdout.on('data',d=>output+=d);server.stderr.on('data',d=>output+=d);
try {
 for(let n=0;n<100&&!output.includes('Ready');n++)await new Promise(r=>setTimeout(r,100));
 assert.match(output,/Ready/);
 const login=await fetch('http://127.0.0.1:3139/login');assert.equal(login.status,200);const html=await login.text();assert.match(html,/TEST ENVIRONMENT/);assert.match(html,/<title>DoorGo Test<\/title>/);
 const manifest=await (await fetch('http://127.0.0.1:3139/manifest.webmanifest')).json();assert.equal(manifest.name,'DoorGo Test');assert.equal(manifest.id,'/doorgo-test');assert.equal(manifest.theme_color,'#F6C453');
 console.log('PASS: actual built HTTP login, persistent Test banner, title and separate PWA manifest.');
} finally {server.kill('SIGTERM');}
