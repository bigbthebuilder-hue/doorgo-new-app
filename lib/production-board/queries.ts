import { loadCalendarSalesRoster } from '@/lib/manager/sales-staff-server';
import {readProductionJobMetadata} from '@/lib/production-bookings/job-metadata-read';
import { createTrustedReadOnlySupabaseClient } from '@/lib/supabase/trusted-read-server';
import { enrichCalendarLinkedFulfillmentNotes } from '@/lib/calendar/linked-fulfillment-notes';
import { createJobIntakeRepository } from '@/lib/jobs/job-intake-repository';
import {getCurrentDateInTimeZone} from './date-utils';
import { loadDailyCapacityReadOnly } from './capacity-queries';
import { normalizeProductionBoard } from './normalize';
import type { DoorGoJobRow, ProductionBookingRow, ProductionBoardViewModel } from './types';
import { loadCalendarNativeJobLinks } from './native-job-links';
import { calendarItemCard, mergeCalendarItems, type CalendarItemRow } from '@/lib/calendar/calendar-items';
import {loadStaffAwayRange} from '@/lib/calendar/staff-away-queries';
import {mergeStaffAway} from '@/lib/calendar/staff-away';
import{loadCalendarCapacityExceptions}from'@/lib/calendar/capacity-exception-queries';
import{mergeCapacityExceptions}from'@/lib/calendar/capacity-exceptions';

export async function loadProductionBoardReadOnly(params: {
  boardStart: string;
  boardEndExclusive: string;
  weeks: number;
  today?: string;
  includeNativeJobLinks?: boolean;
  includeOperationalCalendarItems?: boolean;
  includeCalendarSalesRoster?: boolean;
  includeStaffAway?: boolean;
  includeCapacityExceptions?:boolean;
}): Promise<ProductionBoardViewModel> {
  const supabase = createTrustedReadOnlySupabaseClient();
  const calculationStart=params.boardStart;
  const [bookingResult, needsAttentionResult, calendarItemsResult, staffAwayPayload, capacityExceptionPayload, capacityRows, checkpoints, calendarSalesRoster] = await Promise.all([
    supabase
      .from('dg_production_bookings')
      .select<string, ProductionBookingRow>(`
        booking_id,linked_internal_job_id,
        job_id,
        calendar_id,
        calendar_event_id,
        title,
        production_date,
        day_order,
        shop_hours,
        salesperson,
        ${params.includeCalendarSalesRoster ? 'salesperson_staff_id,' : ''}
        status,
        schedule_status,
        booking_kind,
        board_visible,
        all_day,
        calendar_sync_state,
        source,
        source_system,
        locked,
        legacy_assumed_completed,completed_at,
        cancelled_at,
        deleted_at,
        created_at,
        updated_at,
        mirrored_at
      `)
      .gte('production_date', calculationStart)
      .lt('production_date', params.boardEndExclusive)
      .is('deleted_at', null)
      .is('cancelled_at', null)
      .eq('status', 'active')
      .eq('schedule_status', 'confirmed')
      .neq('board_visible', false)
      .order('production_date', { ascending: true })
      .order('day_order', { ascending: true })
      .order('title', { ascending: true }),
    supabase
      .from('dg_production_bookings')
      .select<string, ProductionBookingRow>(`
        booking_id,linked_internal_job_id, job_id, calendar_id, calendar_event_id, title, production_date,
        linked_internal_job_id,day_order, shop_hours, salesperson, ${params.includeCalendarSalesRoster ? 'salesperson_staff_id,' : ''} status, schedule_status, booking_kind,
        board_visible, all_day, calendar_sync_state, source, source_system, locked,
        legacy_assumed_completed,completed_at, cancelled_at, deleted_at, created_at, updated_at, mirrored_at
      `)
      .or(`production_date.is.null,production_date.lt.${params.today??getCurrentDateInTimeZone('America/Vancouver')}`)
      .is('completed_at',null).eq('legacy_assumed_completed',false)
      .is('deleted_at', null)
      .is('cancelled_at', null)
      .eq('status', 'active')
      .eq('schedule_status', 'confirmed')
      .eq('booking_kind', 'production')
      .neq('board_visible', false)
      .order('day_order', { ascending: true })
      .order('title', { ascending: true }),
    params.includeOperationalCalendarItems?supabase.from('dg_calendar_items').select('item_id,item_type,scheduled_date,linked_internal_job_id,current_portion_id,order_family_key,customer_name,sales_order,salesperson,timing,fulfillment_note,title,details,day_order,completed_at,revision')
      .or(`scheduled_date.is.null,and(scheduled_date.gte.${calculationStart},scheduled_date.lt.${params.boardEndExclusive})`)
      .is('deleted_at',null).order('day_order',{ascending:true}):Promise.resolve({data:[],error:null}),
    params.includeStaffAway?loadStaffAwayRange(params.boardStart,params.boardEndExclusive):Promise.resolve({activeStaff:[],periods:[]}),
    params.includeCapacityExceptions?loadCalendarCapacityExceptions(params.boardStart,params.boardEndExclusive):Promise.resolve({records:[],exceptionalDates:[]}),
    loadDailyCapacityReadOnly({
      startDate: calculationStart,
      endDateExclusive: params.boardEndExclusive,
    }),
    Promise.resolve([]),
    params.includeCalendarSalesRoster ? loadCalendarSalesRoster() : Promise.resolve(undefined),
  ]);

  if (bookingResult.error) {
    throw new Error(
      `Failed to load production bookings: ${bookingResult.error.message}`,
    );
  }
  if (needsAttentionResult.error) {
    throw new Error(`Failed to load Needs Attention production: ${needsAttentionResult.error.message}`);
  }
  if(calendarItemsResult.error) throw new Error(`Failed to load Calendar items: ${calendarItemsResult.error.message}`);

  const bookingRows = Array.from(new Map([
    ...((bookingResult.data ?? []) as ProductionBookingRow[]),
    ...((needsAttentionResult.data ?? []) as ProductionBookingRow[]),
  ].map(row=>[row.booking_id,row])).values());
  const jobIds = Array.from(
    new Set(bookingRows.map((row) => row.job_id).filter(Boolean)),
  ) as string[];
  const itemRows=(calendarItemsResult.data??[]) as CalendarItemRow[];
  const itemNativeJobIds=Array.from(new Set(itemRows.map((row)=>row.linked_internal_job_id).filter((value):value is string=>Boolean(value))));

  let jobRows: DoorGoJobRow[] = [];
  const [nativeLinks,legacyResult]=await Promise.all([
    params.includeNativeJobLinks?loadCalendarNativeJobLinks(jobIds,itemNativeJobIds,createJobIntakeRepository()):Promise.resolve({byVisibleIdentifier:new Map(),byInternalJobId:new Map()}),
    jobIds.length?supabase.from('dg_jobs').select(`job_id,customer,site_address,salesperson,status,active,shop_hours,job_stage`).in('job_id',jobIds):Promise.resolve({data:[],error:null}),
  ]);

  if (jobIds.length) {
    if (legacyResult.error) {
      throw new Error(`Failed to load DoorGo jobs: ${legacyResult.error.message}`);
    }
    const legacyJobs = (legacyResult.data ?? []) as DoorGoJobRow[];
    const jobsById = new Map(legacyJobs.map((job) => [job.job_id, job]));

    jobRows = jobIds.map((jobId) => {
      const legacy = jobsById.get(jobId);
      const native = nativeLinks.byVisibleIdentifier.get(jobId);
      return {
        job_id: jobId,
        customer: legacy?.customer ?? null,
        site_address: native?.siteAddress ?? legacy?.site_address ?? null,
        salesperson: legacy?.salesperson ?? null,
        status: legacy?.status ?? null,
        active: legacy?.active ?? null,
        shop_hours: legacy?.shop_hours ?? null,
        job_stage: legacy?.job_stage ?? null,
        internal_job_id: native?.internalJobId ?? null,
        native_sales_order: native?.salesOrder ?? null,
        native_customer: native?.customer ?? null,
      };
    });
  }

  const allocationJobIds=[...new Set(bookingRows.map(row=>row.linked_internal_job_id).filter((v):v is string=>Boolean(v)))];
  for(let offset=0;offset<allocationJobIds.length;offset+=100){
    const ids=allocationJobIds.slice(offset,offset+100);
    const [plans,jobs,allocations]=await Promise.all([
      supabase.from('dg_production_plans').select('job_id,revision,total_hours,started_at').in('job_id',ids),
      readProductionJobMetadata(supabase,ids),
      supabase.from('dg_production_bookings').select('booking_id,linked_internal_job_id,shop_hours,completed_at,legacy_assumed_completed,locked').in('linked_internal_job_id',ids).is('deleted_at',null).is('cancelled_at',null).eq('booking_kind','production').eq('status','active').eq('schedule_status','confirmed').or('board_visible.is.null,board_visible.eq.true'),
    ]);
    if(plans.error||allocations.error)throw new Error('Production allocation metadata could not be loaded.');
    for(const row of bookingRows.filter(row=>ids.includes(row.linked_internal_job_id??''))){
      const job=jobs.find(j=>j.internal_job_id===row.linked_internal_job_id);if(!job)continue;
      const plan=(plans.data??[]).find(p=>p.job_id===row.linked_internal_job_id);
      const siblings=(allocations.data??[]).filter(b=>b.linked_internal_job_id===row.linked_internal_job_id);
      const completedHours=Math.round(siblings.filter(b=>b.completed_at||b.legacy_assumed_completed).reduce((n,b)=>n+Number(b.shop_hours??0),0)*100)/100;
      const outstandingHours=Math.round(siblings.filter(b=>!b.completed_at&&!b.legacy_assumed_completed).reduce((n,b)=>n+Number(b.shop_hours??0),0)*100)/100;
      const totalHours=Number(job.shop_hours??0);
      row.allocation={calculatedHours:job.production_calculated_hours===null?null:Number(job.production_calculated_hours),manualAdjustment:job.production_adjustment===null?null:Number(job.production_adjustment),managed:Boolean(plan),allocationCount:siblings.length,combineEligible:row.shop_hours!==null&&Number(row.shop_hours)>0&&!row.completed_at&&!row.legacy_assumed_completed&&!row.locked&&siblings.some(b=>b.booking_id!==row.booking_id&&!b.completed_at&&!b.legacy_assumed_completed&&!b.locked&&b.shop_hours!==null&&Number(b.shop_hours)>0),planRevision:Number(plan?.revision??0),jobRevision:Number(job.revision),totalHours,completedHours,outstandingHours,differenceHours:Math.round((totalHours-completedHours-outstandingHours)*100)/100,startedAt:plan?.started_at??null};
    }
  }
  const productionBoard=normalizeProductionBoard(bookingRows, jobRows, capacityRows, {
    startDate: params.boardStart,
    endDateExclusive: params.boardEndExclusive,
    weeks: params.weeks,
    calculationStartDate: calculationStart,
    checkpoints,
    today: params.today,
    // Calendar-only absence dates may use a different location's weekend/workweek.
    // This affects rendered dates only; capacity/flow inputs and calculators stay unchanged.
    exceptionalVisibleDates:[...new Set([...capacityExceptionPayload.exceptionalDates,...staffAwayPayload.periods.flatMap(period=>period.occurrences.map(occurrence=>occurrence.date))])],
  });
  // Optional Job-owned projection; all Calendar loading paths use this reader.
  await enrichCalendarLinkedFulfillmentNotes(itemRows);
  const withItems=mergeCalendarItems(productionBoard,itemRows.map((row)=>{const native=row.linked_internal_job_id?nativeLinks.byInternalJobId.get(row.linked_internal_job_id):undefined;const job=native?{internalJobId:native.internalJobId,customer:native.customer,salesOrder:native.salesOrder,salesperson:row.salesperson}:undefined;return {...calendarItemCard(row,job,{included:row.sales_order?[row.sales_order]:[],available:[]}),siteAddress:native?.siteAddress ?? null};}));
  return { ...mergeCapacityExceptions(mergeStaffAway(withItems,staffAwayPayload),capacityExceptionPayload), calendarSalesRoster };
}
