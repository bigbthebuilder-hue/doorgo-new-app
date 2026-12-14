import {allocationSummary,type Allocation} from './allocation-accounting';

function cents(value:number):number {
  const result=Math.round(value*100);
  if(!Number.isFinite(value)||!Number.isSafeInteger(result)||Math.abs(result/100-value)>1e-8)throw new Error('invalid_hours');
  return result;
}
/** Shared proposal arithmetic only. Caller must authorize, confirm and transact the proposal. */
export function productionHourModel(calculated:number,adjustment:number){
  const c=cents(calculated),a=cents(adjustment);
  if(c<0||c+a<0)throw new Error('invalid_hours');
  return{calculatedHours:c/100,manualAdjustment:a/100,effectiveHours:(c+a)/100};
}
export function adjustmentForDesiredTotal(calculated:number,desired:number){
  if(cents(desired)<0)throw new Error('invalid_hours');
  return productionHourModel(calculated,(cents(desired)-cents(calculated))/100);
}
/** A balanced proposal never creates an unallocated pool or modifies completed rows. */
export function proposeProductionHours(jobId:string,calculated:number,desired:number,rows:readonly Allocation[],targets?:readonly string[]){
  const model=adjustmentForDesiredTotal(calculated,desired);
  const currentTotal=rows.filter(r=>r.state!=='retired').reduce((n,r)=>n+cents(r.hours),0)/100;
  const summary=allocationSummary(jobId,currentTotal,rows);
  if(cents(desired)<cents(summary.completedHours))throw new Error('below_completed_hours');
  const difference=cents(desired)-cents(currentTotal);
  if(!difference)return{...model,allocations:rows.map(r=>({...r})),changes:[]};
  const outstanding=rows.filter(r=>r.state==='outstanding');
  if(!outstanding.length)throw new Error('additional_production_schedule_required');
  const latest=[...outstanding].sort((a,b)=>(b.date??'').localeCompare(a.date??'')||b.position-a.position||a.id.localeCompare(b.id))[0];
  const ids=targets??[latest.id];
  if(!ids.length||new Set(ids).size!==ids.length||ids.some(id=>!outstanding.some(r=>r.id===id)))throw new Error('invalid_adjustment_targets');
  let remaining=difference;
  const changes:{id:string;before:number;after:number}[]=[];
  for(const id of ids){
    if(!remaining)break;
    const row=outstanding.find(r=>r.id===id)!;
    const change=remaining>0?remaining:Math.max(remaining,-cents(row.hours));
    changes.push({id,before:row.hours,after:(cents(row.hours)+change)/100});remaining-=change;
  }
  if(remaining)throw new Error('explicit_multi_item_reduction_required');
  const allocations=rows.map(row=>{
    const change=changes.find(c=>c.id===row.id);
    return change?{...row,hours:change.after,state:change.after===0?'retired' as const:row.state}:{...row};
  });
  if(allocationSummary(jobId,desired,allocations).needsReview)throw new Error('unbalanced_proposal');
  return{...model,allocations,changes};
}
