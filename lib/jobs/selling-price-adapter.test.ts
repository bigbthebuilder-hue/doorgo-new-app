import assert from 'node:assert/strict';
import {createHostedJobIntakeRepository, type NativeJobRpcClient} from './hosted-job-intake-repository';
import {defaultDoorLine} from './door-line-contract';
import {samples} from '../../door-label-preview/samples';
import {changeDoorCopy} from './door-entry-consolidation';
const snake=(key:string)=>key==='bizTrackSalesOrder'?'biztrack_sales_order':key.replace(/[A-Z]/g,c=>'_'+c.toLowerCase());
const row=(value:object)=>Object.fromEntries(Object.entries(value).map(([key,value])=>[snake(key),value]));
async function run(){
 const job=row({...samples[0].job,internalJobId:'11111111-1111-4111-8111-111111111111',customer:'Stock Doors',lifecycleStage:'Draft'});delete job.lines;
 const base=row({...samples[0].job.lines[0],...defaultDoorLine('Interior'),lineId:'22222222-2222-4222-8222-222222222222',qty:2});
 let state: {job:Record<string,unknown>;lines:(Record<string,unknown>&{glass_calc:Record<string,unknown>})[]}={job,lines:[{...base,glass_calc:{sellingPrice:'125.50',labelProductCode:'TEST-CODE',labelSlabSku:'TEST-SLAB'}}]};
 const calls:string[]=[];let capability=1;let fail=false;let written:Record<string,unknown>[]=[];
 const client:NativeJobRpcClient={rpc:async(name,args)=>{
  calls.push(name);if(name==='dg_selling_price_contract')return {data:capability,error:null};
  if(name==='dg_update_native_job'||name==='dg_update_native_job_with_labels'){
   if(fail)return {data:null,error:{message:'native_job.stale_revision'}};
   written=args.p_lines as Record<string,unknown>[];
   state={job:{...state.job,revision:Number(state.job.revision)+1},lines:written.map(line=>{
    const calc={...((line.glass_calc??{}) as Record<string,unknown>)};const change=calc.sellingPriceChange as {expected:string|null;value:string|null}|undefined;delete calc.sellingPriceChange;
    const old=state.lines.find(candidate=>candidate.line_id===line.line_id)?.glass_calc;
    Object.assign(calc,{labelProductCode:old?.labelProductCode,labelSlabSku:old?.labelSlabSku});
    if(change?.value!=null)calc.sellingPrice=change.value;
    return {...base,...line,glass_calc:calc} as typeof state.lines[number];
   })};
  }
  return {data:structuredClone(state),error:null};
 }};
 const repo=createHostedJobIntakeRepository({client});
 let opened=(await repo.findById(String(job.internal_job_id)))!;
 assert.equal(opened.lines[0].sellingPrice,'125.50');assert.equal(opened.lines[0].sellingPriceExpected,'125.50');assert.equal(opened.lines[0].glassCalc,null);
 const command={internalJobId:opened.internalJobId,expectedRevision:opened.revision,actorUserId:'33333333-3333-4333-8333-333333333333',input:{customer:'Stock Doors'},lines:[{...opened.lines[0],sellingPrice:'99.5'}]};
 opened=await repo.update(command);
 assert.deepEqual((written[0].glass_calc as Record<string,unknown>).sellingPriceChange,{expected:'125.50',value:'99.50'});
 assert.equal(opened.lines[0].sellingPrice,'99.50');
 assert.equal((await createHostedJobIntakeRepository({client}).findById(opened.internalJobId))?.lines[0].sellingPrice,'99.50');
 const split=changeDoorCopy(opened.lines[0],'split',0,'','44444444-4444-4444-8444-444444444444');
 assert.equal(split.separated?.sellingPrice,'99.50');assert.equal(split.separated?.sellingPriceExpected,null);
 const saved=structuredClone(state);fail=true;
 await assert.rejects(repo.update({...command,expectedRevision:opened.revision,lines:[{...opened.lines[0],sellingPrice:'50'}]}));assert.deepEqual(state,saved);fail=false;
 opened=await repo.update({...command,expectedRevision:opened.revision,lines:[{...opened.lines[0],sellingPrice:''}]});
 assert.deepEqual((written[0].glass_calc as Record<string,unknown>).sellingPriceChange,{expected:'99.50',value:null});assert.equal(opened.lines[0].sellingPrice,null);
 capability=0;const count=calls.filter(name=>name.startsWith('dg_update')).length;
 await assert.rejects(repo.update({...command,lines:[{...opened.lines[0],sellingPrice:'50'}]}));
 assert.equal(calls.filter(name=>name.startsWith('dg_update')).length,count,'Missing capability blocks price writes');
 await assert.rejects(repo.create({commandId:'55555555-5555-4555-8555-555555555555',actorUserId:command.actorUserId,defaultSalesperson:'Tester',input:command.input,lines:[{...opened.lines[0],sellingPrice:'50'}]}));
 assert.equal(calls.includes('dg_create_native_job'),false);
 console.log('Price adapter: capability fail-closed, expected/value payload, fresh reopen, split baseline, explicit clear and failed-save preservation passed.');
}
run().catch(error=>{console.error(error);process.exitCode=1;});
