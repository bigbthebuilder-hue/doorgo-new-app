'use server';
import {revalidatePath} from 'next/cache';
import {getCurrentDoorGoAccess} from '@/lib/auth/current-access';
import {canUse} from '@/lib/auth/access';
import {canMutateCalendar} from '@/lib/calendar/permissions';
import {createAuthenticatedSupabaseServerClient} from '@/lib/supabase/server';
import {createJobIntakeRepository} from '@/lib/jobs/job-intake-repository';
import {loadPublishedShopTime} from '@/lib/jobs/shop-time-server';
import {calculateShopTimeBreakdown} from '@/lib/jobs/door-line-contract';
/** Reviewed admin recovery surface. No record is selected or corrected automatically. */
export async function recoverProductionAllocations(request:{commandId:string;jobId:string;expectedRevision:number;jobRevision:number;canonicalBookingId:string;canonicalUpdatedAt:string;retire:{id:string;updatedAt:string}[];reason:string;expectedEstimatedHours:number;carryAcknowledgements?:string[]}){
 const access=await getCurrentDoorGoAccess();
 if(!canMutateCalendar(access)||!canUse(access,'jobs')||!canUse(access,'administration'))return{ok:false as const,message:'Calendar, Jobs and Administration use permissions are required.'};
 const job=await createJobIntakeRepository().findById(request.jobId);
 if(!job||job.revision!==request.jobRevision)return{ok:false as const,message:'Reload and review the current job before recovery.'};
 const estimate=calculateShopTimeBreakdown(job.lines,(await loadPublishedShopTime()).rates);
 if(estimate.shopHours===null||estimate.shopHours!==request.expectedEstimatedHours)return{ok:false as const,message:'The current manufacturing estimate differs from the reviewed recovery target. No recovery was applied.'};
 const client=await createAuthenticatedSupabaseServerClient();
 const {error}=await client.rpc('dg_change_production_allocation',{p_command_id:request.commandId,p_job_id:request.jobId,p_expected_revision:request.expectedRevision,p_operation:'recover',p_input:{jobRevision:request.jobRevision,bookingId:request.canonicalBookingId,updatedAt:request.canonicalUpdatedAt,retire:request.retire,reason:request.reason,hours:estimate.shopHours,verifiedEstimate:estimate.shopHours,estimateSource:'Estimated',carryAcknowledgements:request.carryAcknowledgements??[]}});
 if(error?.message==='production_allocations.potential_carry_overlap'){let checkpoints:string[]=[];try{checkpoints=JSON.parse(error.details??'[]');}catch{}return{ok:false as const,checkpoints,message:'Potential overlap with Actual Carry. Confirm these affected hours are excluded, or reconcile before recovery.'};}
 if(error)return{ok:false as const,message:'Recovery was rejected or conflicted. Reload and review; no partial recovery is committed.'};
 for(const p of ['/calendar','/jobs','/production-board','/production-schedule','/production-recovery'])revalidatePath(p);
 return{ok:true as const};
}
