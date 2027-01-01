import { isBusinessSetupMode } from '@/lib/supabase/pilot-routing';
import { redirect } from 'next/navigation';
import { AppShell } from '@/components/app-shell/AppShell';
import { CalendarWorkspace } from '@/components/CalendarWorkspace';
import { buildProtectedAppNavigation } from '@/lib/app-shell/navigation';
import { requireDoorGoProtectedAccess } from '@/lib/auth/protected-access';
import { canMutateCalendar } from '@/lib/calendar/permissions';
import { canUse, hasAtLeastView } from '@/lib/auth/access';
import { getCurrentDateInTimeZone, getMondayForDate, parseProductionBoardParams } from '@/lib/production-board/date-utils';
import { loadProductionBoardReadOnly } from '@/lib/production-board/queries';
import {initialCalendarRange} from '@/lib/calendar/continuous-range';

export default async function CalendarPage({ searchParams }: { searchParams?: Promise<Record<string, string | string[] | undefined>> }) {
  const access = await requireDoorGoProtectedAccess();
  if (isBusinessSetupMode()) redirect('/');
  if (access.state !== 'active' || !hasAtLeastView(access, 'calendar')) redirect('/account');

  const today = getCurrentDateInTimeZone('America/Vancouver');
  const requested = parseProductionBoardParams(await searchParams, today);
  const {startDate,weeks,endDateExclusive}=initialCalendarRange(today);
  const canOpenJobs = hasAtLeastView(access, 'jobs');
  const board = await loadProductionBoardReadOnly({ boardStart: startDate, boardEndExclusive: endDateExclusive, includeNativeJobLinks: canOpenJobs, includeOperationalCalendarItems:true,includeCalendarSalesRoster:true, includeStaffAway:hasAtLeastView(access,'calendar'),includeCapacityExceptions:true, weeks, today });

  const current = (board.calendarSalesRoster ?? []).filter(staff => staff.active && staff.salesStaff && staff.isCurrentUser);
  return <AppShell navigation={buildProtectedAppNavigation(access)} scrollOwner="workspace">
    <CalendarWorkspace board={board} canAddBackorders={canMutateCalendar(access)} canUseCalendar={canMutateCalendar(access)} canManageSettings={canUse(access,'settings')} canOpenJobs={canOpenJobs} currentMonday={getMondayForDate(today)} defaultSalesperson={current.length === 1 ? current[0].name : ''} initialTargetMonday={requested.startDate} preferenceOwner={access.user.id} today={today}/>
  </AppShell>;
}
