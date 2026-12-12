import assert from 'node:assert/strict';
import {readProductionJobMetadata} from './job-metadata-read';
const id='d0610000-0000-4000-8000-000000000001';
const row={internal_job_id:id,revision:16,shop_hours:'11',production_calculated_hours:10,production_adjustment:1,production_rate_revision:0,lines:null};
async function run(){
 let request:unknown;
 const db={rpc:async(name:string,args:Record<string,unknown>)=>{request={name,args};return {data:[row],error:null};}};
 assert.deepEqual((await readProductionJobMetadata(db,[id]))[0],{...row,shop_hours:11});
 assert.deepEqual(request,{name:'dg_read_production_job_metadata',args:{p_job_ids:[id],p_include_lines:false}});
 assert.deepEqual(await readProductionJobMetadata(db,[]),[]);
 await assert.rejects(()=>readProductionJobMetadata(db,['bad']),/Invalid/);
 await assert.rejects(()=>readProductionJobMetadata(db,Array(101).fill(id)),/Invalid/);
 await assert.rejects(()=>readProductionJobMetadata(db,[id,id],true),/Invalid/);
 await assert.rejects(()=>readProductionJobMetadata({rpc:async()=>({data:null,error:{message:'denied'}})},[id]),/could not be loaded/);
 await assert.rejects(()=>readProductionJobMetadata({rpc:async()=>({data:[{...row,production_calculated_hours:'unknown'}],error:null})},[id]),/Invalid/);
 await assert.rejects(()=>readProductionJobMetadata({rpc:async()=>({data:[{...row,internal_job_id:'not-requested'}],error:null})},[id]),/Invalid/);
 assert.deepEqual((await readProductionJobMetadata({rpc:async()=>({data:[{...row,production_calculated_hours:null,production_adjustment:null,lines:[{line_id:'line'}]}],error:null})},[id],true))[0].lines,[{line_id:'line'}]);
 console.log('PASS metadata adapter batching/limits, null legacy values, numeric conversion, adoption lines, denial, malformed values and no direct-table fallback.');
}
void run();
