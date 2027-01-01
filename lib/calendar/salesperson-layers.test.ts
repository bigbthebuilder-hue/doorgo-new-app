import assert from 'node:assert/strict';
import { calendarItemLayerKey } from './calendar-items';
import { buildCalendarLayers, needsAttentionToolbarModel, salespersonColorId } from './presentation';
import { materializeLayerPreferences, readLayerPreferences } from './layer-preferences';
import { staffProductionLayerKey, type CalendarSalesStaff } from './salesperson-layers';
import type { ProductionBoardCard } from '../production-board/types';

const alex: CalendarSalesStaff = { id: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', name: 'Alex', active: true, salesStaff: true, colorName: 'Alex', isCurrentUser: true };
const blair: CalendarSalesStaff = { id: 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', name: 'Blair', active: true, salesStaff: true, colorName: 'Blair', isCurrentUser: false };
const roster = [alex, blair];
const aKey = staffProductionLayerKey(alex.id), bKey = staffProductionLayerKey(blair.id);
const card = (name: string | null, id?: string): ProductionBoardCard => ({
  bookingId: name ?? 'none', title: 'Fictional booking', customer: 'Fictional', jobId: null, type: 'biztrack_only', typeLabel: 'Standalone booking',
  productionDate: '2026-12-29', calendarId: null, calendarEventId: null, shopHours: 2, shopHoursKnown: true,
  salesperson: name, salespersonStaffId: id, source: null, sourceSystem: null, bookingKind: 'production', locked: false, completedAt: null,
});
const empty = buildCalendarLayers([], roster);
assert.deepEqual(empty.filter(l=>l.kind==='production').map(l=>[l.key,l.available]), [[aKey,true],[bKey,true],['production:unassigned',true]]);
assert.equal(empty.find(l=>l.key===aKey)?.colorId, salespersonColorId('Alex'));
assert.equal(calendarItemLayerKey(card(null),roster),'production:unassigned');
assert.equal(calendarItemLayerKey(card(' ALEX '),roster),aKey);
const assigned=card('Alex',alex.id);
const renamed={...alex,name:'Avery'};
const newRoster=[renamed,{...blair,active:false,salesStaff:false}];
const historical=card('Blair',blair.id);
const unmatched=card('Former Employee');
const layers=buildCalendarLayers([assigned,historical,unmatched,card(null)],newRoster);
assert.equal(calendarItemLayerKey(assigned,newRoster),aKey);
assert.equal(calendarItemLayerKey(card('Alex'),newRoster),aKey,'unique retained original name can resolve old name-only bookings');
assert.equal(layers.find(l=>l.key===aKey)?.label,'Avery');
assert.equal(layers.find(l=>l.key===aKey)?.colorId,salespersonColorId('Alex'));
assert.equal(layers.find(l=>l.key===bKey)?.label,'Blair');
assert.equal(buildCalendarLayers([] ,newRoster).some(l=>l.key===bKey),false);
assert.ok(layers.find(l=>l.key==='production:former employee'));
const duplicate=[renamed,{...blair,name:'Alex',colorName:'Blair'}];
assert.equal(calendarItemLayerKey(card('Alex'),duplicate),'production:alex','reused historical name remains separate');
assert.equal(calendarItemLayerKey(assigned,duplicate),aKey);
assert.equal(buildCalendarLayers([card('Alex')],duplicate).find(l=>l.key===aKey)?.legacyKeys?.includes('production:alex'),false);
for(const [kind,type,key] of [
  ['calendar_item','delivery','fulfillment:delivery'],
  ['calendar_item','customer_pickup','fulfillment:pickup'],
  ['calendar_item','note','other:notes'],
  ['staff_away','staff_away','other:away'],
  ['capacity_exception','closure','other:closures'],
] as const){
  const item={...assigned,recordKind:kind,calendarItemType:type};
  assert.equal(calendarItemLayerKey(item,newRoster), key);
  assert.equal(buildCalendarLayers([item],[]).some(l=>l.key===aKey),false);
}
assert.equal(needsAttentionToolbarModel([assigned,historical], [aKey],newRoster).visibleCards.length,1);
const old=readLayerPreferences(null,['production:alex','other:notes'],{'production:alex':'purple','production:blair':'teal','other:notes':'brown'});
const migrated=materializeLayerPreferences(old,empty);
assert.equal(migrated.visibility[aKey],true);
assert.equal(migrated.visibility[bKey],false);
assert.equal(migrated.colors[aKey],'purple');
assert.equal(migrated.colors[bKey],'teal');
assert.equal(migrated.colors['other:notes'],'brown');
const afterRename=materializeLayerPreferences(readLayerPreferences(JSON.parse(JSON.stringify(migrated)),null,null),layers);
assert.equal(afterRename.colors[aKey],'purple');
assert.equal(afterRename.visibility[aKey],true);
assert.equal(afterRename.visibility[bKey],false);
assert.equal(afterRename.colors[bKey],'teal');
assert.equal(materializeLayerPreferences(readLayerPreferences(null,null,null),empty).visibility[aKey],true);
console.log('PASS: empty roster layers, stable assignment/rename, inactive/history, ambiguity, unassigned, built-ins and preferences');
