import assert from 'node:assert/strict';
import { normalizeProductionBoard } from './normalize';
import type { ProductionBookingRow } from './types';
import type { DailyCapacity } from './capacity-types';
import { calendarItemCard, mergeCalendarItems, type CalendarItemRow } from '../calendar/calendar-items';

const params = { startDate: '2026-12-07', endDateExclusive: '2026-12-12', weeks: 1, today: '2026-12-12' };
const row = (overrides: Partial<ProductionBookingRow> = {}): ProductionBookingRow => ({
  booking_id: 'one', job_id: null, calendar_id: null, calendar_event_id: null,
  title: 'Synthetic capacity verification', production_date: params.startDate, day_order: 1,
  shop_hours: 8, salesperson: null, status: 'active', schedule_status: 'confirmed',
  booking_kind: 'production', board_visible: true, all_day: true, calendar_sync_state: null,
  source: null, source_system: null, locked: false, ...overrides,
});
const capacity = (productionDate: string, availableHours = 12): DailyCapacity => ({
  productionDate, availableHours, staffCapacityHours: 15.5, deductionHours: 3.5,
  source: 'calculated', isClosed: false, notes: null, details: {}, calculatedAt: null, mirroredAt: null,
});
const capacities = [capacity('2026-12-07'), capacity('2026-12-08')];
const board = (rows: ProductionBookingRow[], caps = capacities) => normalizeProductionBoard(rows, [], caps, params);
const before = board([row()]);
const completed = board([row({ completed_at: '2026-12-07T20:00:00Z' })]);
assert.equal(before.days[0].remainingHours, 4);
assert.equal(completed.days[0].remainingHours, before.days[0].remainingHours, 'completion retains consumed capacity');
assert.equal(completed.needsAttentionCards.length, 0, 'completed work stays out of outstanding queue');
const partialRows = [row({ shop_hours: 3, completed_at: '2026-12-07T20:00:00Z' }), row({ booking_id: 'two', shop_hours: 5 })];
const partial = board(partialRows);
assert.equal(partial.days[0].totalKnownShopHours, 8, 'partial completion counts each allocation once');
assert.equal(partial.days[0].remainingHours, 4);
const moved = board([partialRows[0], { ...partialRows[1], production_date: '2026-12-08' }]);
assert.deepEqual(moved.days.slice(0, 2).map(d => d.totalKnownShopHours), [3, 5], 'only outstanding hours transfer');
assert.deepEqual(moved.days.slice(0, 2).map(d => d.remainingHours), [9, 7]);
const reopened = board([{ ...partialRows[0], completed_at: null }, partialRows[1]]);
assert.equal(reopened.days[0].remainingHours, partial.days[0].remainingHours, 'same-date reopen preserves capacity');
for (const legacy of [true, false]) {
  const historical = board([row({ legacy_assumed_completed: legacy, completed_at: legacy ? null : '2026-12-07T20:00:00Z', shop_hours: '8.00' })]);
  assert.equal(historical.days[0].totalKnownShopHours, 8);
  assert.equal(historical.days[0].remainingHours, 4, 'historical native and legacy completion retain hours');
}
const unknown = board([row({ completed_at: '2026-12-07T20:00:00Z', shop_hours: null })]);
assert.equal(unknown.days[0].missingShopHoursCount, 1);
assert.equal(unknown.days[0].remainingHours, null, 'unknown completed hours cannot imply free capacity');
assert.equal(board([row({ production_date: null })]).days[0].totalKnownShopHours, 0);
const item = (item_type: CalendarItemRow['item_type']) => calendarItemCard({
  item_id: item_type, item_type, scheduled_date: params.startDate, linked_internal_job_id: null,
  customer_name: 'Synthetic', sales_order: null, salesperson: null, timing: null, fulfillment_note: null,
  title: null, details: null, day_order: 10, completed_at: null, revision: 1, order_family_key: null,
});
const calendar = mergeCalendarItems(partial, [item('delivery'), item('customer_pickup')]);
assert.equal(calendar.days[0].cards.length, 4);
assert.equal(calendar.days[0].remainingHours, partial.days[0].remainingHours, 'fulfillment consumes no manufacturing capacity');
assert.equal(calendar.weekGroups[0].days[0].totalKnownShopHours, partial.days[0].totalKnownShopHours, 'Calendar and Production use identical capacity metrics');
assert.equal(board([row()], [capacity(params.startDate, 9.5)]).days[0].remainingHours, 1.5, 'effective staff/absence result is retained');
const closed = board([row()], [{ ...capacity(params.startDate), isClosed: true, source: 'closure' }]);
assert.equal(closed.days[0].availableHours, 0);
assert.equal(closed.days[0].overloadHours, 8);
const unknownCapacity = board([row()], [{ ...capacity(params.startDate), availableHours: null, source: 'unknown' }]);
assert.equal(unknownCapacity.days[0].remainingHours, null);
// Read-only production aggregates observed December 12; no customer records copied or changed.
for (const [date, effective, done, open, free, over] of [
  ['2026-12-07', 12, 8.25, 0, 3.75, 0], ['2026-12-08', 9.5, 9.5, 0, 0, 0],
  ['2026-12-09', 13.5, 15, 0, 0, 1.5], ['2026-12-10', 9.5, 9.5, 0, 0, 0],
  ['2026-12-11', 15.5, 5.5, 6.75, 3.25, 0],
] as const) {
  const result = board([row({ production_date: date, shop_hours: done, completed_at: date + 'T20:00:00Z' }),
    row({ booking_id: 'two', production_date: date, shop_hours: open })], [capacity(date, effective)]);
  const day = result.days.find(d => d.date === date)!;
  assert.equal(day.remainingHours, free);
  assert.equal(day.overloadHours, over);
}
console.log('v1.1.1 completed capacity: all targeted scenarios passed');
