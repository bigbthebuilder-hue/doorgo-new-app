'use server';
import {revalidatePath} from 'next/cache';
import {getCurrentDoorGoAccess} from '@/lib/auth/current-access';
import {canMutateCalendar} from '@/lib/calendar/permissions';
import {createAuthenticatedSupabaseServerClient} from '@/lib/supabase/server';
export type AllocationRequest={commandId:string;jobId:string;expectedRevision:number;operation:'start'|'split'|'partial'|'complete'|'reopen'|'edit'|'move'|'add'|'retire';input:Record<string,unknown>};
export type AllocationResult={ok:true;data:Record<string,unknown>}|{ok:false;code:string;message:string;checkpoints?:string[]};
export async function changeProductionAllocation(request:AllocationRequest):Promise<AllocationResult>{
 if(!canMutateCalendar(await getCurrentDoorGoAccess()))return{ok:false,code:'permission_required',message:'Calendar use permission is required.'};
 try{
  const client=await createAuthenticatedSupabaseServerClient();
  const {data,error}=await client.rpc('dg_change_production_allocation',{p_command_id:request.commandId,p_job_id:request.jobId,p_expected_revision:request.expectedRevision,p_operation:request.operation,p_input:request.input});
  if(error){const code=String(error.message).startsWith('production_allocations.')?String(error.message).slice('production_allocations.'.length):'unavailable';
   const messages:Record<string,string>={potential_carry_overlap:'Potential overlap with Actual Carry. Confirm these affected hours are not included, or reconcile the checkpoint before continuing.',stale_revision:'Production changed elsewhere. Reload and review before trying again.',stale_job:'The job changed elsewhere. Reload and review before trying again.',stale_booking:'This allocation changed elsewhere. Reload and review before trying again.',managed_plan:'Use Calendar allocation actions for this production item.',closed_date:'Confirm scheduling on the closed day.',invalid_split:'Enter positive hours smaller than this allocation.',invalid_hours:'Enter positive hours with at most two decimal places.',no_unallocated_hours:'These hours exceed the unallocated job hours.',completed:'Reopen this allocation before changing it.',reason_required:'Enter a reason for reopening.',permission_required:'Calendar use permission is required.',ineligible:'This allocation is no longer eligible for that action.',stale_order:'The destination order changed. Reload before retrying.'};
   let checkpoints:string[]|undefined;if(code==='potential_carry_overlap'){try{const v=JSON.parse(error.details||'[]');if(Array.isArray(v)&&v.every(x=>typeof x==='string'))checkpoints=v;}catch{}}
   return{ok:false,code,message:messages[code]??'Production could not be changed. Reload and review before retrying.',checkpoints};
  }
  for(const path of ['/calendar','/production-board','/production-schedule','/production-recovery','/production-checkpoints','/jobs'])revalidatePath(path);
  return{ok:true,data:(data??{}) as Record<string,unknown>};
 }catch{return{ok:false,code:'unavailable',message:'Connection interrupted. Reload to check whether production saved before retrying.'};}
}

/** Shared capacity indicators, with allocation-specific exclusion only after authoritative lookup. */
export async function loadProductionAllocationAvailability(month:string,bookingId:string,operation:'split'|'partial'|'edit'|'add',hours:number){
 if(!canMutateCalendar(await getCurrentDoorGoAccess())||!/^[1-9]\d{3}-(0[1-9]|1[0-2])$/.test(month)||!Number.isFinite(hours)||hours<0||hours>99999999)return null;
 const {loadCalendarEdit}=await import('@/lib/calendar/calendar-item-actions');
 const current=await loadCalendarEdit(bookingId);if(!current.ok||current.snapshot.kind!=='production'||current.snapshot.key!==bookingId)return null;
 const {loadShopDateIndicators}=await import('@/lib/jobs/shop-date-capacity-queries');
 if(operation==='edit')return loadShopDateIndicators(month,null,hours,current.snapshot.key);
 const result=await loadShopDateIndicators(month,null,hours);
 if((operation==='split'||operation==='partial')&&current.snapshot.date){const sameDay=await loadShopDateIndicators(month,null,0);if(sameDay[current.snapshot.date])result[current.snapshot.date]=sameDay[current.snapshot.date];}
 return result;
}
