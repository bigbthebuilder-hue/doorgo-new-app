import 'server-only';
import { createAuthenticatedSupabaseServerClient } from '@/lib/supabase/server';

export type SalesStaff = {
  id: string; name: string; active: boolean; salesStaff: boolean; revision: number;
  linkedUserId: string | null; isCurrentUser: boolean;
};
export type SalesRoster = { staff: SalesStaff[]; users: { id: string; name: string }[] };

export async function loadSalesRoster(manage = false): Promise<SalesRoster> {
  const client = await createAuthenticatedSupabaseServerClient();
  const result = await client.rpc('dg_load_sales_staff', { p_manage: manage });
  if (result.error || !Array.isArray(result.data?.staff) || !Array.isArray(result.data?.users)) {
    throw new Error('Sales staff could not be loaded.');
  }
  return result.data as SalesRoster;
}

export async function loadSalespersonChoices() {
  const { staff } = await loadSalesRoster();
  const current = staff.filter(row => row.isCurrentUser);
  return {
    names: [...new Set(staff.map(row => row.name))],
    defaultName: current.length === 1 ? current[0].name : '',
  };
}

/** Calendar View/Use only; includes former sales staff for historical layer resolution. */
export async function loadCalendarSalesRoster(): Promise<import('@/lib/calendar/salesperson-layers').CalendarSalesStaff[]> {
  const client = await createAuthenticatedSupabaseServerClient();
  const { data, error } = await client.rpc('dg_load_calendar_sales_staff');
  if (error || !Array.isArray(data)) throw new Error('Calendar sales staff could not be loaded.');
  return data;
}
