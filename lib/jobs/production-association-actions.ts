'use server';
import {getCurrentDoorGoAccess} from '@/lib/auth/current-access';
import {canUse} from '@/lib/auth/access';
import {createTrustedReadOnlySupabaseClient} from '@/lib/supabase/trusted-read-server';
export type ProductionAssociationCandidate={bookingId:string;updatedAt:string;date:string|null;salesperson:string|null;hours:number|null};
export async function reviewProductionAssociation(salesOrder:string,jobId?:string):Promise<{ok:true;candidate:ProductionAssociationCandidate|null}|{ok:false;message:string}>{
 const access=await getCurrentDoorGoAccess();
 if(!canUse(access,'jobs'))return {ok:false,message:'Jobs and Calendar use permissions are required to associate production.'};
 if(!/^[0-9]+$/.test(salesOrder))return {ok:true,candidate:null};
 const db=createTrustedReadOnlySupabaseClient();
 const {data,error}=await db.from('dg_production_bookings').select('booking_id,updated_at,production_date,salesperson,shop_hours,linked_internal_job_id,allocation_managed,completed_at,legacy_assumed_completed,locked,status,schedule_status,board_visible').eq('job_id',salesOrder).eq('booking_kind','production').is('deleted_at',null).is('cancelled_at',null).limit(3);
 if(error)return {ok:false,message:'Existing production could not be reviewed. Your edits have been kept.'};
 const candidates=(data??[]).filter(b=>!b.linked_internal_job_id||b.linked_internal_job_id===jobId&&!b.allocation_managed);
 if(!candidates.length)return {ok:true,candidate:null};
 if(!canUse(access,'calendar'))return {ok:false,message:'Calendar use permission is required to associate existing production.'};
 const b=candidates[0];
 if(data?.length!==1||b.completed_at||b.legacy_assumed_completed||b.locked||b.status!=='active'||b.schedule_status!=='confirmed'||b.board_visible===false)return {ok:false,message:'Existing production is ambiguous, completed or locked. Review it before associating this Sales Order.'};
 return {ok:true,candidate:{bookingId:b.booking_id,updatedAt:b.updated_at,date:b.production_date,salesperson:b.salesperson,hours:b.shop_hours===null?null:Number(b.shop_hours)}};
}
