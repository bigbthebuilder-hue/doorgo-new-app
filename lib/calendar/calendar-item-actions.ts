'use server';

import { revalidatePath } from 'next/cache';

import { canMutateCalendar } from './permissions';
import { getCurrentDoorGoAccess } from '@/lib/auth/current-access';
import { getPermissionAccess } from '@/lib/auth/access';
import { createAuthenticatedSupabaseServerClient } from '@/lib/supabase/server';
import {createTrustedReadOnlySupabaseClient} from '@/lib/supabase/trusted-read-server';
import {createJobIntakeRepository} from '@/lib/jobs/job-intake-repository';
import type {JobHeaderInput} from '@/lib/jobs/job-intake-types';
import {loadProductionHourReview} from '@/lib/production-bookings/hour-review-actions';
import {loadProductionBoardReadOnly} from '@/lib/production-board/queries';
import {loadCalendarNativeJobLinks} from '@/lib/production-board/native-job-links';
import type {ProductionBoardCard} from '@/lib/production-board/types';
import {calendarJobEligible,type CalendarJobOption,type CalendarLinkItemType} from './calendar-job-linking';

export type CalendarCreateInput={commandId:string;itemType:'production'|'delivery'|'customer_pickup'|'note';scheduledDate:string|null;linkedInternalJobId:string|null;
  name:string;salesOrder:string;salesperson:string;shopHours:number|null;timing:string;fulfillmentNote:string;title:string;details:string;
  expectedJobRevision?:number;productionModel?:JobHeaderInput['productionModel'];closedAcknowledged?:boolean;boardStart:string;boardEndExclusive:string;weeks:number;today:string};
export type CalendarMutationResult={ok:true;data:Record<string,unknown>}|{ok:false;message:string;code:string};
export type CalendarCreateResult={ok:true;data:Record<string,unknown>;card:ProductionBoardCard}|{ok:false;message:string;code:string};
export type CalendarNoteEditInput={commandId:string;itemId:string;expectedRevision:number;title:string;details:string;linkedInternalJobId:string|null;salesperson:string;scheduledDate:string|null;boardStart:string;boardEndExclusive:string;weeks:number;today:string};
export type CalendarNoteConvertInput={commandId:string;itemId:string;expectedRevision:number;destination:'production'|'delivery'|'customer_pickup'|'staff_away';scheduledDate:string|null;linkedInternalJobId:string|null;name:string;salesOrder:string;salesperson:string;shopHours:number|null;timing:string;staffId:string|null;endDate:string|null;awayMode:'full_day'|'partial';partialDragHours:number|null;reason:string};
export type CalendarSearchTarget={bookingId:string;productionDate:string;customer:string;jobId:string|null;calendarItemType:'production'|'delivery'|'customer_pickup'|'note'};

const failure=(error:unknown):{ok:false;message:string;code:string}=>{const raw=error&&typeof error==='object'&&'message'in error?String(error.message):'';const production=raw.match(/^(production_hours|production_allocations|production_association)\.(.+)$/);if(production){const key=production[2];const messages:Record<string,string>={stale_plan:'Production changed. Review the current allocations and try again.',confirmation_required:'Review and confirm the production hours before saving.',updated_client_required:'Reload the current DoorGo version before scheduling this Job.',reliable_estimate_required:'A reliable manufacturing estimate is required. Saved hours have been kept.',closed_date:'Confirm scheduling on this closed date.',ambiguous_or_ineligible:'Existing production needs association review before scheduling.',command_conflict:'The saved command differs from these edits. Reload and review.',below_completed:'The total cannot be below completed production.'};return {ok:false,code:key,message:messages[key]??'Production could not be reconciled safely. Your entered information has been kept.'};}const code=raw.startsWith('calendar_item.')?raw.slice(14):raw.startsWith('calendar_edit.')?raw.slice(14):'unavailable';
  const messages:Record<string,string>={stale_job:'The linked Job changed. Reopen Edit and try again.',completed:'Reopen this item before editing it.',completed_or_locked:'This item is completed or locked. Reopen it or resolve the lock before editing.',closed_acknowledgement_required:'Confirm scheduling on this closed date.',order_identity_read_only:'This established order identity cannot be changed here.',permission_required:'Calendar use permission is required.',production_permission_required:'Production use permission is required.',production_already_scheduled:'This job already has a current Production booking.',jobs_permission_required:'Jobs use permission is required to link this item.',name_required:'Name is required.',salesperson_required:'Salesperson is required for Production.',job_not_found:'The selected DoorGo job is unavailable.',not_found:'This Calendar item is no longer available.',stale_item:'This item changed after Calendar loaded. Reopen its details and try again.',completed_item:'Reopen this Calendar item before deleting it.',backorder_delete_required:'Use Delete Backorder so its Sales Order is released safely.',fulfillment_portion_missing:'This fulfillment item has lost its authoritative order link.',fulfillment_mismatch:'This Job has a different fulfillment type.',duplicate_fulfillment:'This order already has an active fulfillment appointment.',closed_date_override_required:'Confirm scheduling on this closed date.',stale_order:'Calendar ordering changed elsewhere. Try again.',invalid_order:'The requested Calendar order is invalid.',invalid_request:'The Calendar request is invalid.'};
  return {ok:false,code,message:messages[code]??'Calendar could not save this change. Please try again.'};};
async function calendarUse(){const access=await getCurrentDoorGoAccess();return canMutateCalendar(access);}
async function rpc(name:string,args:Record<string,unknown>):Promise<CalendarMutationResult>{if(!await calendarUse())return failure({message:'calendar_item.permission_required'});const result=await (await createAuthenticatedSupabaseServerClient()).rpc(name,args);if(result.error)return failure(result.error);if((name==='create_calendar_item'&&args.p_item_type==='production')||(name==='convert_calendar_note'&&args.p_destination==='production'))revalidatePath('/jobs');return {ok:true,data:(result.data??{}) as Record<string,unknown>};}

export async function searchCalendarLinkableJobs(input:{query:string;itemType:CalendarLinkItemType}):Promise<{ok:true;options:CalendarJobOption[]}|{ok:false;message:string}>{
  const query=input.query.trim();if(!query)return {ok:true,options:[]};const access=await getCurrentDoorGoAccess();if(!canMutateCalendar(access)&&getPermissionAccess(access,'jobs')==='none')return {ok:false,message:'Jobs view permission is required.'};
  try{const result=await (await createAuthenticatedSupabaseServerClient()).rpc('search_calendar_linkable_jobs',{p_query:query,p_item_type:input.itemType,p_limit:20});
    if(result.error)throw result.error;const rows=Array.isArray(result.data)?result.data:[];
    const {readProductionJobMetadata}=await import('@/lib/production-bookings/job-metadata-read');
    const metadata=await readProductionJobMetadata(createTrustedReadOnlySupabaseClient(),rows.map(row=>String((row as Record<string,unknown>).internal_job_id)));
    const options=rows.map((row)=>{const value=row as Record<string,unknown>;const saved=metadata.find(job=>job.internal_job_id===String(value.internal_job_id));return {internalJobId:String(value.internal_job_id),customer:String(value.customer??''),salesOrder:String(value.biztrack_sales_order??value.visible_identifier??''),doorGoReference:typeof value.door_go_reference==='string'?value.door_go_reference:null,salesperson:typeof value.salesperson==='string'?value.salesperson:null,fulfillmentPlan:typeof value.fulfillment_plan==='string'?value.fulfillment_plan:null,revision:Number(value.revision),shopHours:saved?.shop_hours??null};});return {ok:true,options};
  }catch{return {ok:false,message:'DoorGo jobs could not be searched. Please try again.'};}
}

export async function searchScheduledCalendar(input:{query:string}):Promise<{ok:true;targets:CalendarSearchTarget[]}|{ok:false}>{
  const query=input.query.trim();if(!query)return {ok:true,targets:[]};const access=await getCurrentDoorGoAccess();if(getPermissionAccess(access,'calendar')==='none')return {ok:false};
  try{const client=createTrustedReadOnlySupabaseClient();const pattern=`%${query.replaceAll('%','\\%').replaceAll('_','\\_')}%`;
    const [productionTitle,productionJob,itemCustomer,itemSales,itemTitle,itemDetails]=await Promise.all([
      client.from('dg_production_bookings').select('booking_id,production_date,title,job_id').ilike('title',pattern).not('production_date','is',null).is('deleted_at',null).is('cancelled_at',null).eq('status','active').eq('schedule_status','confirmed').neq('board_visible',false).limit(20),
      client.from('dg_production_bookings').select('booking_id,production_date,title,job_id').ilike('job_id',pattern).not('production_date','is',null).is('deleted_at',null).is('cancelled_at',null).eq('status','active').eq('schedule_status','confirmed').neq('board_visible',false).limit(20),
      client.from('dg_calendar_items').select('item_id,item_type,scheduled_date,linked_internal_job_id,customer_name,sales_order,title').ilike('customer_name',pattern).not('scheduled_date','is',null).is('deleted_at',null).limit(20),
      client.from('dg_calendar_items').select('item_id,item_type,scheduled_date,linked_internal_job_id,customer_name,sales_order,title').ilike('sales_order',pattern).not('scheduled_date','is',null).is('deleted_at',null).limit(20),
      client.from('dg_calendar_items').select('item_id,item_type,scheduled_date,linked_internal_job_id,customer_name,sales_order,title').ilike('title',pattern).not('scheduled_date','is',null).is('deleted_at',null).limit(20),
      client.from('dg_calendar_items').select('item_id,item_type,scheduled_date,linked_internal_job_id,customer_name,sales_order,title').ilike('details',pattern).not('scheduled_date','is',null).is('deleted_at',null).limit(20),
    ]);if([productionTitle,productionJob,itemCustomer,itemSales,itemTitle,itemDetails].some((result)=>result.error))return {ok:false};const portionMatches=await client.from('dg_fulfillment_order_portions').select('portion_id,sales_order').ilike('sales_order',pattern).limit(20);if(portionMatches.error)return {ok:false};const portionIds=(portionMatches.data??[]).map((row)=>row.portion_id);const membershipMatches=portionIds.length?await client.from('dg_calendar_item_orders').select('item_id,portion_id').in('portion_id',portionIds):{data:[],error:null};if(membershipMatches.error)return {ok:false};const matchedItemIds=Array.from(new Set((membershipMatches.data??[]).map((row)=>row.item_id)));const includedItemMatches=matchedItemIds.length?await client.from('dg_calendar_items').select('item_id,item_type,scheduled_date,linked_internal_job_id,customer_name,sales_order,title').in('item_id',matchedItemIds).not('scheduled_date','is',null).is('deleted_at',null):{data:[],error:null};if(includedItemMatches.error)return {ok:false};const targets=new Map<string,CalendarSearchTarget>();
    const productionRows=[...(productionTitle.data??[]),...(productionJob.data??[])];const itemRows=[...(itemCustomer.data??[]),...(itemSales.data??[]),...(itemTitle.data??[]),...(itemDetails.data??[]),...(includedItemMatches.data??[])];
    const visibleIds=Array.from(new Set(productionRows.map((row)=>row.job_id).filter((value):value is string=>Boolean(value))));const internalIds=Array.from(new Set(itemRows.map((row)=>row.linked_internal_job_id).filter((value):value is string=>Boolean(value))));const nativeLinks=getPermissionAccess(access,'jobs')!=='none'?await loadCalendarNativeJobLinks(visibleIds,internalIds,createJobIntakeRepository()):{byVisibleIdentifier:new Map(),byInternalJobId:new Map()};
    for(const row of productionRows)if(row.production_date){const native=row.job_id?nativeLinks.byVisibleIdentifier.get(row.job_id):undefined;targets.set(row.booking_id,{bookingId:row.booking_id,productionDate:row.production_date,customer:native?.customer?.trim()||row.title||'Untitled',jobId:native?.salesOrder?.trim()||row.job_id,calendarItemType:'production'});}
    for(const row of itemRows)if(row.scheduled_date){const native=row.linked_internal_job_id?nativeLinks.byInternalJobId.get(row.linked_internal_job_id):undefined;targets.set(`item:${row.item_id}`,{bookingId:`item:${row.item_id}`,productionDate:row.scheduled_date,customer:native?.customer?.trim()||row.customer_name||row.title||'Untitled',jobId:row.sales_order?.trim()||native?.salesOrder?.trim()||null,calendarItemType:row.item_type});}
    const typeOrder={production:0,delivery:1,customer_pickup:2,note:3};return {ok:true,targets:[...targets.values()].sort((a,b)=>a.productionDate.localeCompare(b.productionDate)||typeOrder[a.calendarItemType]-typeOrder[b.calendarItemType]||a.bookingId.localeCompare(b.bookingId)).slice(0,20)};
  }catch{return {ok:false};}
}

export async function createCalendarItem(input:CalendarCreateInput):Promise<CalendarCreateResult>{
  const access=await getCurrentDoorGoAccess();if(!canMutateCalendar(access))return failure({message:'calendar_item.permission_required'});
  let authoritativeJob=null;
  if(input.linkedInternalJobId){try{const repository=createJobIntakeRepository();authoritativeJob=await repository.findById(input.linkedInternalJobId);if(!authoritativeJob)return failure({message:'calendar_item.job_not_found'});
    if(!calendarJobEligible(authoritativeJob.fulfillmentPlan,input.itemType))return {ok:false,code:'fulfillment_mismatch',message:`This Job is already marked ${authoritativeJob.fulfillmentPlan} and cannot be linked to this appointment type.`};
    const desired=input.itemType==='delivery'?'Delivery':input.itemType==='customer_pickup'?'Customer Pickup':null;
    if(desired){const scheduled=await rpc('schedule_linked_fulfillment',{p_command_id:input.commandId,p_linked_internal_job_id:authoritativeJob.internalJobId,p_item_type:input.itemType,p_scheduled_date:input.scheduledDate,p_timing:input.timing,p_fulfillment_note:input.fulfillmentNote});if(!scheduled.ok)return scheduled;
      const board=await loadProductionBoardReadOnly({boardStart:input.boardStart,boardEndExclusive:input.boardEndExclusive,weeks:input.weeks,today:input.today,includeNativeJobLinks:true,includeOperationalCalendarItems:true,includeCalendarSalesRoster:true});const expectedId=`item:${String(scheduled.data.item_id)}`;const card=[...board.needsAttentionCards,...board.days.flatMap((day)=>day.cards)].find((item)=>item.bookingId===expectedId);return card?{ok:true,data:scheduled.data,card}:{ok:false,code:'authoritative_read_failed',message:'The fulfillment appointment was saved but could not be loaded into Calendar. Reopen Calendar to reconcile it.'};}
    else if(input.itemType==='production'){
      const calculated=authoritativeJob.productionCalculatedHours??input.productionModel?.calculated??null;
      const result=await rpc('dg_schedule_native_production',{p_command_id:input.commandId,p_job_id:authoritativeJob.internalJobId,p_input:{jobRevision:input.expectedJobRevision,date:input.scheduledDate,hours:input.shopHours,closedAcknowledged:input.closedAcknowledged??false,model:{...input.productionModel,calculated}}});
      if(!result.ok)return result;
      for(const path of ['/jobs','/calendar','/production-board','/production-schedule'])revalidatePath(path);
      const board=await loadProductionBoardReadOnly({boardStart:input.boardStart,boardEndExclusive:input.boardEndExclusive,weeks:input.weeks,today:input.today,includeNativeJobLinks:true,includeOperationalCalendarItems:true,includeCalendarSalesRoster:true});
      const card=[...board.needsAttentionCards,...board.days.flatMap(day=>day.cards)].find(item=>item.bookingId===result.data.id);
      return card?{ok:true,data:result.data,card}:{ok:false,code:'authoritative_read_failed',message:'Production saved but could not be loaded. Reopen Calendar to reconcile it.'};
    }
  }catch(error){console.warn('DoorGo Calendar linked save failed',{commandId:input.commandId,code:error&&typeof error==='object'&&'code'in error?String(error.code):'unavailable'});return {ok:false,code:'jobs_update_failed',message:error instanceof Error?error.message:'The linked Job could not be updated. Your entered information has been kept.'};}}
  if(authoritativeJob&&input.itemType!=='note'){
    const board=await loadProductionBoardReadOnly({boardStart:input.boardStart,boardEndExclusive:input.boardEndExclusive,weeks:input.weeks,today:input.today,includeNativeJobLinks:true,includeOperationalCalendarItems:true,includeCalendarSalesRoster:true});
    const card=[...board.needsAttentionCards,...board.days.flatMap((day)=>day.cards)].find((item)=>item.internalJobId===authoritativeJob.internalJobId&&!item.completedAt&&(input.itemType==='production'?item.recordKind!=='calendar_item':item.recordKind==='calendar_item'&&item.calendarItemType===input.itemType));
    if(card)return {ok:true,data:{record_kind:card.recordKind==='calendar_item'?'calendar_item':'production',id:card.recordKind==='calendar_item'?card.bookingId.slice(5):card.bookingId,scheduled_date:card.productionDate,day_order:card.dayOrder},card};
    if(input.itemType!=='production')return {ok:false,code:'authoritative_read_failed',message:'The fulfillment appointment was synchronized but could not be loaded into Calendar. Reopen Calendar to reconcile it.'};
  }
  const result=await rpc('create_calendar_item',{p_command_id:input.commandId,p_item_type:input.itemType,p_scheduled_date:input.scheduledDate,p_linked_internal_job_id:input.linkedInternalJobId,
    p_customer_name:input.name,p_sales_order:input.salesOrder,p_salesperson:input.salesperson,p_shop_hours:input.shopHours,p_timing:input.timing,p_fulfillment_note:input.fulfillmentNote,p_title:input.title,p_details:input.details});
  if(!result.ok)return result;
  const id=String(result.data.id??'');const board=await loadProductionBoardReadOnly({boardStart:input.boardStart,boardEndExclusive:input.boardEndExclusive,weeks:input.weeks,today:input.today,
    includeNativeJobLinks:getPermissionAccess(access,'jobs')!=='none',includeOperationalCalendarItems:true,includeCalendarSalesRoster:true});
  const expectedId=result.data.record_kind==='calendar_item'?`item:${id}`:id;const card=[...board.needsAttentionCards,...board.days.flatMap((day)=>day.cards)].find((item)=>item.bookingId===expectedId);
  return card?{ok:true,data:result.data,card}:{ok:false,code:'authoritative_read_failed',message:'The item was saved but could not be loaded into Calendar. Reopen Calendar to reconcile it.'};
}
export async function moveCalendarItem(input:{commandId:string;itemId:string;expectedRevision:number;destinationDate:string|null;closedAcknowledged:boolean}){return rpc('move_calendar_item',{p_command_id:input.commandId,p_item_id:input.itemId,p_expected_revision:input.expectedRevision,p_destination_date:input.destinationDate,p_closed_acknowledged:input.closedAcknowledged});}
export async function setCalendarItemCompletion(input:{commandId:string;itemId:string;expectedRevision:number;completed:boolean}){return rpc('set_calendar_item_completion',{p_command_id:input.commandId,p_item_id:input.itemId,p_expected_revision:input.expectedRevision,p_completed:input.completed});}
export async function deleteCalendarItem(input:{commandId:string;itemId:string;expectedRevision:number}){return rpc('delete_calendar_item',{p_command_id:input.commandId,p_item_id:input.itemId,p_expected_revision:input.expectedRevision});}
export async function reorderCalendarItems(input:{scheduledDate:string|null;expectedKeys:string[];orderedKeys:string[]}){return rpc('reorder_calendar_items',{p_scheduled_date:input.scheduledDate,p_expected_keys:input.expectedKeys,p_ordered_keys:input.orderedKeys});}

export async function updateCalendarNote(input:CalendarNoteEditInput):Promise<CalendarCreateResult>{
  const result=await rpc('update_calendar_note',{p_command_id:input.commandId,p_item_id:input.itemId,p_expected_revision:input.expectedRevision,p_title:input.title,p_details:input.details,p_linked_internal_job_id:input.linkedInternalJobId,p_salesperson:input.salesperson,p_scheduled_date:input.scheduledDate});if(!result.ok)return result;
  const access=await getCurrentDoorGoAccess();const board=await loadProductionBoardReadOnly({boardStart:input.boardStart,boardEndExclusive:input.boardEndExclusive,weeks:input.weeks,today:input.today,includeNativeJobLinks:getPermissionAccess(access,'jobs')!=='none',includeOperationalCalendarItems:true,includeCalendarSalesRoster:true});
  const card=[...board.needsAttentionCards,...board.days.flatMap((day)=>day.cards)].find((value)=>value.bookingId===`item:${input.itemId}`);return card?{ok:true,data:result.data,card}:{ok:false,code:'authoritative_read_failed',message:'The Note was saved but could not be reloaded. Reopen Calendar to reconcile it.'};
}

export async function convertCalendarNote(input:CalendarNoteConvertInput):Promise<CalendarMutationResult>{return rpc('convert_calendar_note',{p_command_id:input.commandId,p_item_id:input.itemId,p_expected_revision:input.expectedRevision,p_destination:input.destination,p_scheduled_date:input.scheduledDate,p_linked_internal_job_id:input.linkedInternalJobId,p_name:input.name,p_sales_order:input.salesOrder,p_salesperson:input.salesperson,p_shop_hours:input.shopHours,p_timing:input.timing,p_staff_id:input.staffId,p_end_date:input.endDate,p_away_mode:input.awayMode,p_partial_drag_hours:input.partialDragHours,p_reason:input.reason});}

export type CalendarEditSnapshot = { key:string; kind:'production'|'delivery'|'customer_pickup'; revision?:number; dayOrder?:number; updatedAt?:string; linkedJobId?:string; jobRevision?:number; name:string; salesOrder:string|null; salesperson:string|null; shopHours?:number|null; date:string|null; timing?:string|null; fulfillmentNote?:string|null; identityReadOnly:boolean; completed:boolean };
export type CalendarEditValues = Pick<CalendarEditSnapshot,'name'|'salesOrder'|'salesperson'|'shopHours'|'date'|'timing'|'fulfillmentNote'>;
export async function loadCalendarEdit(key:string) {
  const result=await rpc('calendar_item_edit_snapshot',{p_key:key});
  return result.ok ? {ok:true as const,snapshot:result.data as CalendarEditSnapshot} : result;
}
export async function saveCalendarEdit(expected:CalendarEditSnapshot,values:CalendarEditValues,closedAcknowledged:boolean) {
  const result=await rpc('save_calendar_item_edit',{p_command_id:crypto.randomUUID(),p_expected:expected,p_values:values,p_closed_acknowledged:closedAcknowledged});
  return result.ok ? {ok:true as const,snapshot:result.data as CalendarEditSnapshot} : result;
}

/** Day-level advisory only. The existing edit RPC authorizes the booking before exclusion. */
export async function loadCalendarDateAvailability(month:string,key:string,estimatedHours:number|null) {
  if (!/^[1-9]\d{3}-(0[1-9]|1[0-2])$/.test(month) || typeof key !== 'string' || key.length > 160) return null;
  if (estimatedHours !== null && (!Number.isFinite(estimatedHours) || estimatedHours < 0 || !Number.isSafeInteger(Math.round(estimatedHours*100)))) return null;
  try {
    const access = await getCurrentDoorGoAccess();
    if (!canMutateCalendar(access)) return null;
    const result = await loadCalendarEdit(key);
    if (!result.ok || result.snapshot.kind !== 'production' || result.snapshot.completed || result.snapshot.key !== key) return null;
    const { loadShopDateIndicators } = await import('@/lib/jobs/shop-date-capacity-queries');
    return await loadShopDateIndicators(month,null,estimatedHours,result.snapshot.key);
  } catch { return null; }
}

export async function prepareLinkedProduction(jobId:string){
 const access=await getCurrentDoorGoAccess();
 if(!canMutateCalendar(access)||getPermissionAccess(access,'jobs')!=='use')return {ok:false as const,message:'Jobs and Calendar use permissions are required.'};
 try{
  const job=await createJobIntakeRepository().findById(jobId),review=await loadProductionHourReview(jobId);
  if(!job||!review)return {ok:false as const,message:'The Job could not be reviewed. Your edits have been kept.'};
  const {loadPublishedShopTime}=await import('@/lib/jobs/shop-time-server');
  const {calculateShopTimeBreakdown}=await import('@/lib/jobs/door-line-contract');
  const published=await loadPublishedShopTime();
  const calculated=job.productionCalculatedHours??calculateShopTimeBreakdown(job.lines,published.rates).shopHours;
  return {ok:true as const,review,calculated,rateRevision:job.productionRateRevision??published.revision};
 }catch{return {ok:false as const,message:'Production review is unavailable. Your edits have been kept.'};}
}
