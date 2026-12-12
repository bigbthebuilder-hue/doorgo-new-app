// Runs the real server proposal preview with in-memory read adapters. No network.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import ts from 'typescript';
let rows=[];
const job='d0610000-0000-4000-8000-000000000001';
const db={from(table){let selected='',data=[];const q={select(s){selected=s;data=rows.filter(r=>table==='dg_production_bookings');return q;},eq(k,v){data=data.filter(r=>r[k]===v);return q;},is(k,v){data=data.filter(r=>r[k]===v);return q;},in(k,values){data=data.filter(r=>values.includes(r[k]));return q;},order(){return q;},or(){return q;},maybeSingle(){return Promise.resolve({data:{revision:2},error:null});},then(resolve){return Promise.resolve({data:data.map(r=>Object.fromEntries(selected.split(',').map(k=>[k,r[k]]))),error:null}).then(resolve);}};return q;}};
const mocks={
 './job-metadata-read':{readProductionJobMetadata:async()=>[{internal_job_id:job,shop_hours:11,revision:3,production_calculated_hours:10,production_adjustment:1}]},
 '@/lib/auth/current-access':{getCurrentDoorGoAccess:async()=>({})},'@/lib/auth/access':{canUse:()=>true},
 '@/lib/supabase/trusted-read-server':{createTrustedReadOnlySupabaseClient:()=>db},
 '@/lib/production-board/capacity-queries':{loadDailyCapacityReadOnly:async()=>[{isClosed:false,source:'known',availableHours:12}]},
 '@/lib/production-board/date-utils':{addDaysToDateOnly:date=>date},
};
const module={exports:{}};
const code=ts.transpileModule(readFileSync('lib/production-bookings/hour-review-actions.ts','utf8'),{compilerOptions:{target:ts.ScriptTarget.ES2022,module:ts.ModuleKind.CommonJS,esModuleInterop:true}}).outputText;
new Function('require','module','exports',code)(key=>{assert.ok(mocks[key],key);return mocks[key];},module,module.exports);
const make=(id,date,hours,completed=false)=>({booking_id:id,linked_internal_job_id:job,booking_kind:'production',production_date:date,shop_hours:hours,completed_at:completed?'2026-12-01':null,legacy_assumed_completed:false,deleted_at:null,cancelled_at:null,status:'active',schedule_status:'confirmed',board_visible:true,locked:false,day_order:0,updated_at:'stamp'});
rows=[make('source','2026-12-08',4),make('target','2026-12-09',7),make('done','2026-12-09',3,true)];
let result=await module.exports.loadHourProposalCapacity(job,[{id:'source',hours:0},{id:'target',hours:11}]);
assert.deepEqual(result.map(r=>[r.date,r.before,r.projected]),[['2026-12-08',4,0],['2026-12-09',10,14]]);
assert.ok(result[1].projected>result[1].available);
rows[0].production_date='2026-12-09';result=await module.exports.loadHourProposalCapacity(job,[{id:'source',hours:0},{id:'target',hours:11}]);assert.equal(result.length,1);assert.equal(result[0].before,result[0].projected);
rows[0].production_date=null;result=await module.exports.loadHourProposalCapacity(job,[{id:'source',hours:0},{id:'target',hours:11}]);assert.deepEqual(result.map(r=>r.projected),[14]);
rows[1].production_date=null;result=await module.exports.loadHourProposalCapacity(job,[{id:'source',hours:0},{id:'target',hours:11}]);assert.deepEqual(result,[]);
rows[0].production_date='2026-12-08';rows.push(make('unknown','2026-12-08',null));result=await module.exports.loadHourProposalCapacity(job,[{id:'source',hours:0},{id:'target',hours:11}]);assert.equal(result[0].projected,null);
console.log('PASS actual hour-preview service: cross-day, same-day, undated, completed load, overload and unknown-hour capacity.');
