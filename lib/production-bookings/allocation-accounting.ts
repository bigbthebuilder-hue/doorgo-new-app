/** Hours accounting only. No scheduling, reconciliation policy or database writes. */
export type Allocation = Readonly<{
  id: string; jobId: string; hours: number; date: string | null; position: number;
  revision: number; state: 'outstanding' | 'completed' | 'retired';
}>;
export class AllocationError extends Error {}
function units(hours: number): number {
  const value = Math.round(hours * 100);
  if (!Number.isFinite(hours) || hours < 0 || !Number.isSafeInteger(value) || Math.abs(value / 100 - hours) > 1e-8) throw new AllocationError('invalid_hours');
  return value;
}
function current(rows: readonly Allocation[], jobId: string) {
  const ids = new Set<string>();
  for (const row of rows) {
    if (!row.id || row.jobId !== jobId || ids.has(row.id)) throw new AllocationError('invalid_identity');
    if (!Number.isSafeInteger(row.revision) || row.revision < 0 || !Number.isSafeInteger(row.position)) throw new AllocationError('invalid_version_or_position');
    units(row.hours); ids.add(row.id);
  }
  return rows.filter(row => row.state !== 'retired');
}
export function allocationSummary(jobId: string, totalHours: number, rows: readonly Allocation[]) {
  const total = units(totalHours), active = current(rows, jobId);
  const completed = active.filter(row => row.state === 'completed').reduce((n, row) => n + units(row.hours), 0);
  const outstanding = active.filter(row => row.state === 'outstanding').reduce((n, row) => n + units(row.hours), 0);
  return { totalHours: total / 100, completedHours: completed / 100, outstandingHours: outstanding / 100,
    differenceHours: (total - completed - outstanding) / 100, needsReview: total !== completed + outstanding };
}
export function splitAllocation(row: Allocation, expectedRevision: number, firstHours: number, newId: string) {
  if (row.revision !== expectedRevision) throw new AllocationError('stale_revision');
  if (row.state !== 'outstanding') throw new AllocationError('not_outstanding');
  if (!newId || newId === row.id) throw new AllocationError('invalid_identity');
  const total = units(row.hours), first = units(firstHours);
  if (first <= 0 || first >= total) throw new AllocationError('invalid_split');
  return [{ ...row, hours: first / 100, revision: row.revision + 1 },
    { ...row, id: newId, hours: (total - first) / 100, revision: 0 }] as const;
}
export function partiallyCompleteAllocation(row: Allocation, expectedRevision: number, completedHours: number, newId: string) {
  const [finished, outstanding] = splitAllocation(row, expectedRevision, completedHours, newId);
  return [{ ...finished, state: 'completed' as const }, outstanding] as const;
}
