import { CalendarWorkspace } from '@/components/CalendarWorkspace';
import { AppShell } from '@/components/app-shell/AppShell';
import { normalizeProductionBoard } from '@/lib/production-board/normalize';
import { initialCalendarRange } from '@/lib/calendar/continuous-range';
export function PhoneCalendarHarness({readOnly=false}:{readOnly?:boolean}) {
 const today='2026-11-11', range=initialCalendarRange(today);
 const board=normalizeProductionBoard([],[],[],{...range,today});
 const base={bookingId:'phone-0',recordKind:'production' as const,type:'doorgo_linked' as const,typeLabel:'DoorGo-linked' as const,productionDate:today,dayOrder:1024,title:'Alder Homes',customer:'Alder Homes',jobId:'1817000',internalJobId:'11111111-1111-4111-8111-111111111111',calendarId:null,calendarEventId:null,shopHours:1.5,shopHoursKnown:true,salesperson:'Aaron',source:'DoorGo Calendar',sourceSystem:'doorgo_native',bookingKind:'production',locked:false,completedAt:null,updatedAt:'2026-11-11T10:00:00Z',siteAddress:'42 Cedar Lane · North entrance'};
 const day=board.days.find(d=>d.date===today)!;
 day.cards=Array.from({length:24},(_,i)=>({...base,bookingId:'phone-'+i,dayOrder:(i+1)*1024,customer:i===1?'Cameron Construction — Long customer name for narrow phone review':i===0?'Alder Homes':`Sample customer ${i+1}`,jobId:String(1817000+i),salesperson:['Aaron','Barrett','Jerry','Steve'][i%4],shopHours:(i%3+1)*.5,completedAt:i===2?'2026-11-11T12:00:00Z':null}));
 day.cards.push({...base,bookingId:'item:pickup',recordKind:'calendar_item',calendarItemType:'customer_pickup',customer:'Customer pickup · Riverside',shopHours:null,shopHoursKnown:false});
 day.cards.push({...base,bookingId:'away-1',recordKind:'staff_away',calendarItemType:'staff_away',customer:'Warren · Away',staffAwayMode:'partial',staffAwayCompanyLocation:'Comox',staffAwayInEditScope:false});
 day.availableHours=17;day.capacityKnown=true;day.totalKnownShopHours=24;day.remainingHours=0;day.overloadHours=7;day.capacityNotes='Special opening · adjusted roster';
 board.needsAttentionCards=[{...base,bookingId:'unscheduled-phone',productionDate:null,customer:'Unscheduled example'}];
 return <><output data-testid="phone-board" style={{display:'none'}}>{JSON.stringify(board)}</output><AppShell navigation={[{label:'Calendar',href:'/calendar',icon:'schedule'},{label:'Jobs',href:'/jobs',icon:'jobs'}]} scrollOwner="workspace"><CalendarWorkspace board={board} canAddBackorders={!readOnly} canUseCalendar={!readOnly} canManageSettings={!readOnly} canOpenJobs currentMonday="2026-11-09" initialTargetMonday="2026-11-09" defaultSalesperson="Aaron" preferenceOwner="phone-test" today={today}/></AppShell></>;
}
