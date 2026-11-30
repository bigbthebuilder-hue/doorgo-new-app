import assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, readFileSync, writeFileSync, copyFileSync, rmSync, readdirSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { createRequire } from 'node:module';
import ts from 'typescript';
const require=createRequire(import.meta.url);const Module=require('node:module');
const root=mkdtempSync(path.join(tmpdir(),'doorgo-provider-'));let constructed=0;
const original=Module._load;
try {
 const walk = d => readdirSync(d,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(path.join(d,e.name)):path.join(d,e.name).endsWith('.ts')&&!e.name.endsWith('.test.ts')?[path.join(d,e.name)]:[]);
 for(const f of walk('lib')) {
  const dest=path.join(root,f.replace(/\.ts$/,'.js'));mkdirSync(path.dirname(dest),{recursive:true});
  writeFileSync(dest,ts.transpileModule(readFileSync(f,'utf8'),{compilerOptions:{module:ts.ModuleKind.CommonJS,target:ts.ScriptTarget.ES2022}}).outputText);
 }
 copyFileSync('lib/environment/contract.mjs',path.join(root,'lib/environment/contract.mjs'));
 Module._load=function(name,...args) {if(name==='server-only')return {};if(name==='resend')return {Resend:class {constructor(){constructed++;}}};return original.call(this,name,...args);};
 const env={DOORGO_LOCAL_TEST:'1',NEXT_PUBLIC_DOORGO_ENVIRONMENT:'test',SUPABASE_URL:'https://pxklvpkngpyglrgiwmwy.supabase.co',NEXT_PUBLIC_SUPABASE_URL:'https://pxklvpkngpyglrgiwmwy.supabase.co',SUPABASE_SERVICE_ROLE_KEY:'sb_secret_fixture',NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY:'sb_publishable_fixture'};
 Object.assign(process.env,env);
 const {createResendWorkOrderEmailProvider}=require(path.join(root,'lib/jobs/work-order-email-provider.js'));
 assert.throws(()=>createResendWorkOrderEmailProvider({RESEND_API_KEY:'fixture',DOORGO_EMAIL_FROM:'test@example.invalid'}),/external sending disabled/);
 assert.equal(constructed,0);console.log('PASS: actual email provider factory rejects Test before constructing Resend.');
} finally {Module._load=original;rmSync(root,{recursive:true,force:true});}
