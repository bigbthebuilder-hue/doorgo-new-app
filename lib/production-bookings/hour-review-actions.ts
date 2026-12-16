'use server';
import {readProductionJobMetadata} from './job-metadata-read';
import {getCurrentDoorGoAccess} from '@/lib/auth/current-access';
import {canUse} from '@/lib/auth/access';
import {createTrustedReadOnlySupabaseClient} from '@/lib/supabase/trusted-read-server';
export async function loadProductionHourReview(jobId:string){
 const access=await getCurrentDoorGoAccess();if(!canUse(access,'calendar')&&!canUse(access,'jobs')&&!canUse(access,'production'))return null;
 if(!/^[0-9a-f-]{36}$/i.test(jobId))return null;
 const db=createTrustedReadOnlySupabaseClient();
 const [job,plan,items]=await Promise.all([
 readProductionJobMetadata(db,[jobId]),
 db.from('dg_production_plans').select('revision').eq('job_id',jobId).maybeSingle(),
 db.from('dg_production_bookings').select('booking_id,production_date,shop_hours,completed_at,legacy_assumed_completed,day_order,updated_at,locked,status,schedule_status,board_visible').eq('linked_internal_job_id',jobId).eq('booking_kind','production').is('deleted_at',null).is('cancelled_at',null).order('production_date',{ascending:false,nullsFirst:false}).order('day_order',{ascending:false})]);
 if(plan.error||items.error||!job[0])return null; const current=job[0];
 return{total:Number(current.shop_hours??0),calculated:current.production_calculated_hours===null?null:Number(current.production_calculated_hours),adjustment:current.production_adjustment===null?null:Number(current.production_adjustment),jobRevision:Number(current.revision),planRevision:plan.data?Number(plan.data.revision):(items.data?.length?0:null),items:(items.data??[]).map(r=>({id:r.booking_id,date:r.production_date,hours:Number(r.shop_hours),known:r.shop_hours!==null,completed:Boolean(r.completed_at||r.legacy_assumed_completed),legacyAssumed:Boolean(r.legacy_assumed_completed),position:Number(r.day_order),updatedAt:r.updated_at,eligible:r.shop_hours!==null&&Number(r.shop_hours)>0&&!r.locked&&r.status==='active'&&r.schedule_status==='confirmed'&&r.board_visible!==false}))};
}

export async function loadHourProposalCapacity(jobId:string,changes:{id:string;hours:number;date?:string}[]){
 const review=await loadProductionHourReview(jobId);if(!review||!Array.isArray(changes)||changes.length>30)return null;
 const deltas=new Map<string,number>();
 for(const change of changes){
  if(!Number.isFinite(change.hours)||change.hours<0)return null;
  const item=review.items.find(r=>r.id===change.id);
  if(change.id!=='new'&&(!item||item.completed))return null;
  const date=change.id==='new'?change.date:item?.date;
  if(!date)continue;if(!/^20\d{2}-\d{2}-\d{2}$/.test(date))return null;
  deltas.set(date,(deltas.get(date)??0)+change.hours-(item?.hours??0));
 }
 const dates=[...deltas.keys()];if(!dates.length)return[];
 const db=createTrustedReadOnlySupabaseClient();
 const booked=await db.from('dg_production_bookings').select('production_date,shop_hours').in('production_date',dates).eq('booking_kind','production').eq('status','active').eq('schedule_status','confirmed').is('deleted_at',null).is('cancelled_at',null).or('board_visible.is.null,board_visible.eq.true');
 if(booked.error)return null;
 const {loadDailyCapacityReadOnly}=await import('@/lib/production-board/capacity-queries');
 const {addDaysToDateOnly}=await import('@/lib/production-board/date-utils');
 return Promise.all(dates.map(async date=>{
  const capacity=(await loadDailyCapacityReadOnly({startDate:date,endDateExclusive:addDaysToDateOnly(date,1)}))[0];
  const rows=(booked.data??[]).filter(r=>r.production_date===date);
  const known=rows.every(r=>r.shop_hours!==null);
  const projected=known?Math.round((rows.reduce((n,r)=>n+Number(r.shop_hours),0)+(deltas.get(date)??0))*100)/100:null;
  return{date,before:known?Math.round(rows.reduce((n,r)=>n+Number(r.shop_hours),0)*100)/100:null,projected,available:capacity?.isClosed?0:capacity?.source==='unknown'?null:capacity?.availableHours??null,closed:Boolean(capacity?.isClosed)};
 }));
}
