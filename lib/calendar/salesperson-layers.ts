/** Calendar projection of the business's configured sales roster (no login details). */
export type CalendarSalesStaff = {
  id: string;
  name: string;
  active: boolean;
  salesStaff: boolean;
  colorName: string;
  isCurrentUser: boolean;
};

export const UNASSIGNED_PRODUCTION_LAYER = 'production:unassigned';
export const salespersonNameKey = (name: string | null) => name?.trim().toLocaleLowerCase() || '';
export const legacyProductionLayerKey = (name: string | null) => `production:${salespersonNameKey(name) || 'unassigned'}`;
export const staffProductionLayerKey = (id: string) => `production-staff:${id}`;

/** A saved name is only a historical identity hint, never an ambiguous reassignment. */
export function matchingHistoricalStaff(name: string | null, roster: readonly CalendarSalesStaff[]) {
  const key = salespersonNameKey(name);
  if (!key) return undefined;
  const candidates = roster.filter(staff =>
    [staff.name, staff.colorName].some(value => salespersonNameKey(value) === key));
  return candidates.length === 1 ? candidates[0] : undefined;
}

export function salespersonLayerKey(name: string | null, staffId: string | null | undefined, roster: readonly CalendarSalesStaff[]) {
  if (staffId) return staffProductionLayerKey(staffId);
  const match = matchingHistoricalStaff(name, roster);
  return match ? staffProductionLayerKey(match.id) : legacyProductionLayerKey(name);
}
