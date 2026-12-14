import assert from 'node:assert/strict';
import {createHostedJobIntakeRepository} from './hosted-job-intake-repository';
import {defaultDoorLine} from './door-line-contract';

async function run(){
 const cases=[
  ['renumber_conflict','duplicate_biztrack_sales_order','another order'],
  ['renumber_family_review','validation_failed','order portions'],
  ['renumber_link_review','validation_failed','linked order identity'],
  ['renumber_invalid','validation_failed','numeric'],
 ] as const;
 for(const [token,code,text] of cases){
  const calls:string[]=[];
  const repo=createHostedJobIntakeRepository({client:{rpc:async(name,args)=>{
   calls.push(name);assert.equal(name,'dg_update_native_job');
   assert.equal((args.p_header as Record<string,unknown>).biztrack_sales_order,'2044820');
   assert.deepEqual((args.p_header as Record<string,unknown>).po_numbers,['21904']);
   return {data:null,error:{message:`native_job.${token}`}};
  }}});
  await assert.rejects(repo.update({internalJobId:'11111111-1111-4111-8111-111111111111',expectedRevision:3,actorUserId:'33333333-3333-4333-8333-333333333333',input:{customer:'TEST Vectis',bizTrackSalesOrder:'2044820',poNumbers:['21904']},lines:[{...defaultDoorLine('Interior'),lineId:'22222222-2222-4222-8222-222222222222'}]}),(error:unknown)=>{
   const e=error as {code:string;message:string};assert.equal(e.code,code);assert.ok(e.message.includes(text));return true;
  });
  assert.deepEqual(calls,['dg_update_native_job'],'Existing Save protocol only; no separate renumber endpoint');
 }
 console.log('DG-02 adapter: unchanged Save protocol, corrected SO/retained PO, safe conflict and review messages passed.');
}
run().catch(error=>{console.error(error);process.exitCode=1;});
