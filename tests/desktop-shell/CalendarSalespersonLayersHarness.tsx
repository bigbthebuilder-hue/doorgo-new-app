import { CalendarWorkspace } from '@/components/CalendarWorkspace';
import { normalizeProductionBoard } from '@/lib/production-board/normalize';
import { mergeCalendarItems } from '@/lib/calendar/calendar-items';
import type { CalendarSalesStaff } from '@/lib/calendar/salesperson-layers';
import type { ProductionBookingRow } from '@/lib/production-board/types';

const alex = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
const blair = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
const date = '2026-10-06';
export function CalendarSalespersonLayersHarness({ filled = false, renamed = false }: { filled?: boolean; renamed?: boolean }) {
  const salesperson = (id: string, name: string, active: boolean, colorName: string): CalendarSalesStaff => ({ id, name, active, salesStaff: active, colorName, isCurrentUser: id===alex });
  const roster = [salesperson(alex,renamed?'Avery':'Alex',true,'Alex'),salesperson(blair,'Blair',!renamed,'Blair')];
  const booking = (id:string, name:string|null, staffId?:string):ProductionBookingRow => ({
    booking_id:id,job_id:null,title:id,production_date:date,shop_hours:1,salesperson:name,salesperson_staff_id:staffId,
    calendar_id:null,calendar_event_id:null,status:'active',schedule_status:'confirmed',booking_kind:'production',
    board_visible:true,all_day:true,calendar_sync_state:'native',source:'DoorGo Calendar',source_system:'doorgo_native',locked:false,
  });
  let board=normalizeProductionBoard(filled?[booking('alex-booking','Alex',alex),booking('former-booking','Blair',blair),booking('unassigned-booking',null),booking('historical-name','Former Name')]:[],[],[],{startDate:'2026-10-05',endDateExclusive:'2026-10-12',weeks:1,today:date});
  if(filled){
    const template=board.days.flatMap(day=>day.cards)[0];
    board=mergeCalendarItems(board,(['delivery','customer_pickup','note'] as const).map(kind=>({...template,bookingId:'item:'+kind,recordKind:'calendar_item',calendarItemType:kind,title:kind,bookingKind:kind})));
  }
  board.calendarSalesRoster=roster;
  return <CalendarWorkspace board={board} canAddBackorders={false} canUseCalendar={false} canManageSettings={false} canOpenJobs={false} currentMonday="2026-10-05" defaultSalesperson="Alex" initialTargetMonday="2026-10-05" preferenceOwner="fictional-roster-test" today={date}/>;
}
