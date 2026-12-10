// Generate synthetic RPC inputs through the actual feature adapter. No network.
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {mkdtempSync,rmSync,writeFileSync,mkdirSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join,resolve} from 'node:path';
import {createRequire} from 'node:module';
import {randomUUID} from 'node:crypto';
const out=mkdtempSync(join(tmpdir(),'doorgo-dg02-hosted-input-'));let captured;
try {
 const build=spawnSync(process.execPath,[resolve('node_modules/typescript/bin/tsc'),'--target','es2022','--module','commonjs','--moduleResolution','node','--esModuleInterop','--skipLibCheck','--rootDir','.', '--outDir',out,'lib/jobs/hosted-job-intake-repository.ts','lib/jobs/door-line-contract.ts'],{stdio:'inherit'});assert.equal(build.status,0);
 const require=createRequire(import.meta.url);const {defaultDoorLine}=require(join(out,'lib/jobs/door-line-contract.js'));const {createHostedJobIntakeRepository}=require(join(out,'lib/jobs/hosted-job-intake-repository.js'));
 const ids=[randomUUID(),randomUUID(),randomUUID()];const command=randomUUID();
 const lines=ids.map((lineId,i)=>({...defaultDoorLine('Interior'),lineId,lineIndex:i+1,lineStatus:'Active',doorType:i===2?'Frame Only':'Madison',prep:i===2?'NO':'YES',qty:i===0?2:1,doorId:'TEST DG02 '+(i+1),individualDoorIds:i===0?['TEST DG02 A','TEST DG02 B','TEST DG02 Retained']:[],productCode:'TEST-DG02-PRODUCT',doorSlabSku:'TEST-DG02-SLAB',sellingPrice:i===0?'125.50':null}));
 const repo=createHostedJobIntakeRepository({client:{rpc:async(name,args)=>{if(name==='dg_selling_price_contract')return{data:1,error:null};assert.equal(name,'dg_create_native_job');captured=args;return{data:null,error:{message:'STOP_SYNTHETIC_CAPTURE'}};}}});
 try{await repo.create({commandId:command,actorUserId:'d0600000-0000-4000-8000-000000000002',defaultSalesperson:'TEST Editor A',input:{customer:'TEST DG02 Vectis - Synthetic',bizTrackSalesOrder:'21904',poNumbers:['21904'],lifecycleStage:'Confirmed Job',fulfillmentPlan:'Delivery',deliveryDate:'2027-01-07',shopDate:'2027-01-05',shopDateSource:'Manual',shopHours:4,shopHoursSource:'Manual',notes:'SYNTHETIC DG02 ACCEPTANCE '+command+' - DO NOT BUILD OR SCHEDULE'},lines});}catch(error){if(!captured)throw error;}
 mkdirSync('output',{recursive:true});writeFileSync('output/dg02-hosted-input.json',JSON.stringify(captured,null,2));console.log('Synthetic fixture prepared via actual adapter; no network or database writes.');
} finally{rmSync(out,{recursive:true,force:true});}
