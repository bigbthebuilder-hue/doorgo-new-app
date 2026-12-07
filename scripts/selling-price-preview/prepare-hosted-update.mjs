// Actual adapter/line operations against a locally captured synthetic RPC result.
import {readFileSync,writeFileSync,mkdtempSync,rmSync} from 'node:fs';import {spawnSync} from 'node:child_process';import {tmpdir} from 'node:os';import {join,resolve} from 'node:path';import {createRequire} from 'node:module';import assert from 'node:assert/strict';
const out=mkdtempSync(join(tmpdir(),'doorgo-price-update-'));const raw=JSON.parse(readFileSync('output/selling-price-hosted-state.json','utf8'));
try{const built=spawnSync(process.execPath,[resolve('node_modules/typescript/bin/tsc'),'--target','es2022','--module','commonjs','--moduleResolution','node','--esModuleInterop','--skipLibCheck','--rootDir','.', '--outDir',out,'lib/jobs/hosted-job-intake-repository.ts','lib/jobs/door-entry-consolidation.ts','lib/jobs/door-label-save-contract.ts'],{stdio:'inherit'});assert.equal(built.status,0);
const require=createRequire(import.meta.url),{createHostedJobIntakeRepository}=require(join(out,'lib/jobs/hosted-job-intake-repository.js')),{changeDoorCopy,editOrConsolidateDoor}=require(join(out,'lib/jobs/door-entry-consolidation.js')),{pendingDoorLabelSaves}=require(join(out,'lib/jobs/door-label-save-contract.js'));let captured;
const repo=createHostedJobIntakeRepository({client:{rpc:async(name,args)=>{if(name==='dg_selling_price_contract')return{data:1,error:null};if(name==='dg_get_native_job')return{data:raw,error:null};captured={name,args};return{data:null,error:{message:'STOP_CAPTURE'}};}}});
const job=await repo.findById(raw.job.internal_job_id);let lines=job.lines;
if(process.argv[2]==='split'){const result=changeDoorCopy(lines[0],'split',1,'','9d42b65f-7ba5-4355-8451-bbb4e3a8b700');lines=[result.line,...lines.slice(1),{...result.separated,lineIndex:4,hand:'RH'}];}
else if(process.argv[2]==='merge'){const last=lines.find(l=>l.lineId==='9d42b65f-7ba5-4355-8451-bbb4e3a8b700');lines=editOrConsolidateDoor(lines,last.lineId,{...last,hand:'LH'}).lines;}
else if(process.argv[2]==='clear')lines=lines.map((line,i)=>i?line:{...line,sellingPrice:null});
else throw new Error('Unsupported operation');
try{await repo.update({internalJobId:job.internalJobId,expectedRevision:job.revision,actorUserId:'d0600000-0000-4000-8000-000000000002',input:job,lines,labelChanges:pendingDoorLabelSaves(job,lines).map(({lineId,changes})=>({lineId,changes}))});}catch(e){if(!captured)throw e;}
writeFileSync('output/selling-price-hosted-update.json',JSON.stringify(captured,null,2));console.log('Prepared '+process.argv[2]+' through actual adapter/editor contracts.');
}finally{rmSync(out,{recursive:true,force:true});}
