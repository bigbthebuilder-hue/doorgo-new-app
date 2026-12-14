// Read-only/offline compatibility probe against the unchanged production adapter.
// No database connection, operational records, credentials or hosted writes.
import assert from 'node:assert/strict';
import { execFileSync, spawnSync } from 'node:child_process';
import { mkdtempSync, rmSync, symlinkSync, mkdirSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { createRequire } from 'node:module';
const out=mkdtempSync(join(tmpdir(),'doorgo-price-legacy-'));
try {
 const source=join(out,'source');mkdirSync(source);
 execFileSync('tar',['-x','-C',source],{input:execFileSync('git',['archive','d5b32a95ee41a38075ab0f3d2e5e12ab3839601b','lib','door-label-preview'],{maxBuffer:16e6})});
 symlinkSync(resolve('node_modules'),join(source,'node_modules'),'dir');
 const compiled=spawnSync(process.execPath,[resolve('node_modules/typescript/bin/tsc'),'--target','es2022','--module','commonjs','--moduleResolution','node','--esModuleInterop','--skipLibCheck','--outDir',out,'lib/jobs/hosted-job-intake-repository.ts','door-label-preview/samples.ts','lib/jobs/door-line-contract.ts'],{stdio:'inherit',cwd:source});
 assert.equal(compiled.status,0);
 const require=createRequire(import.meta.url);
 const {createHostedJobIntakeRepository}=require(join(out,'lib/jobs/hosted-job-intake-repository.js'));
 const {defaultDoorLine}=require(join(out,'lib/jobs/door-line-contract.js'));
 const {samples}=require(join(out,'door-label-preview/samples.js'));
 const snake=value=>value==='bizTrackSalesOrder'?'biztrack_sales_order':value.replace(/[A-Z]/g,c=>'_'+c.toLowerCase());
 const toRow=value=>Object.fromEntries(Object.entries(value).map(([k,v])=>[snake(k),v]));
 const job=toRow({...samples[0].job,internalJobId:'11111111-1111-4111-8111-111111111111',customer:'TEST Stock Doors',lifecycleStage:'Draft',revision:1});delete job.lines;
 for (const mode of ['Interior','Exterior']) {
  for (const supply of ['prehung','slab-only']) {
   const row=toRow({...samples[0].job.lines[0],...defaultDoorLine(mode),lineId:'22222222-2222-4222-8222-222222222222',qty:1,notes:'TEST legacy edit'});
   row.glass_calc={sellingPrice:'125.50',labelProductCode:'TEST-PRODUCT',labelSlabSku:'TEST-SLAB',...(supply==='slab-only'?{slabSupply:'slab-only'}:{})};
   let payload;
   const client={rpc:async(name,args)=>{
    if (name==='dg_update_native_job') payload=args;
    return {data:{job,lines:[row]},error:null};
   }};
   const old=createHostedJobIntakeRepository({client});
   const opened=await old.findById(job.internal_job_id);
   await old.update({internalJobId:job.internal_job_id,expectedRevision:1,actorUserId:'33333333-3333-4333-8333-333333333333',input:{customer:'TEST Stock Doors'},lines:opened.lines.map(line=>({...line,notes:'TEST edited notes'}))});
   const submitted=payload.p_lines[0].glass_calc;
   assert.equal(submitted?.sellingPrice,undefined,'Probe must reproduce the legacy metadata loss');
   assert.equal(submitted?.labelProductCode,'TEST-PRODUCT');
   assert.equal(submitted?.labelSlabSku,'TEST-SLAB');
   console.log(`CONFIRMED INCOMPATIBILITY: d5b32a9 ${mode} ${supply} full save omits existing sellingPrice=125.50; both barcode fields remain.`);
  }
 }
 console.log('Offline probe passed: JSON-only selling prices are NOT safe for legacy edits/rollback without a server-side preservation contract. No hosted writes.');
} finally {rmSync(out,{recursive:true,force:true});}
