import assert from 'node:assert/strict';
import { defaultDoorLine, doorLineEquivalenceKey, mergeEquivalentActiveLines, normalizeDoorLineInput } from './door-line-contract';
import { addOrConsolidateDoor, changeDoorCopy } from './door-entry-consolidation';
import { activeDoorIds } from './individual-door-ids';
import { createNewDoorSession, rememberNewDoor, newDoorFromSession, preparationForConfiguration } from './door-line-editor-state';
import { prepareDoorLabels } from './door-label-contract';
import { createWorkOrderRowGroup } from './work-order-document-contract';
import { calculateJ2AShopHours } from './door-line-contract';
import type { NativeJobAggregate, DoorLineInput, NativeDoorLine } from './job-intake-types';
const door = (extra: DoorLineInput = {}): DoorLineInput => ({ ...defaultDoorLine('Interior'), lineId: 'first', lineIndex: 1, lineStatus: 'Active', qty: 1, doorType: 'Shaker', ...extra });
const a = door({ doorId: 'Bedroom 1' });
const b = door({ lineId: 'second', lineIndex: 2, doorId: 'Bedroom 3' });
const original = JSON.stringify([a,b]);
const merged = addOrConsolidateDoor([a], b);
assert.equal(merged.merged, true); assert.equal(merged.before, 1); assert.equal(merged.line.qty, 2);
assert.deepEqual(activeDoorIds(merged.line), ['Bedroom 1','Bedroom 3']);
assert.equal(merged.line.lineId, a.lineId); assert.equal(JSON.stringify([a,b]), original);
for (const change of [{ doorType: 'Flush' }, { productCode: 'SKU-A' }, { doorSlabSku: 'SLAB-A' }, { notes: 'Fire rating' }, { prep: 'NO' }, { gapUnderDoor: '1/2' }, { ripJamb: 'Yes' }, { doubleDoorSizing: { kind: 'custom-slabs' as const, activeWidth: '20', inactiveWidth: '22', height: '80' } }, { sidelightSpecifications: [{ side: 'left' as const, index: 1, finishedWidth: '12' }] }]) {
  assert.equal(addOrConsolidateDoor([a], { ...b, ...change } as DoorLineInput).merged, false, JSON.stringify(change));
}
assert.equal(doorLineEquivalenceKey(a), doorLineEquivalenceKey(b));
const manual = mergeEquivalentActiveLines([a,b] as NativeDoorLine[]);
assert.equal(manual.mergedCount,1); assert.deepEqual(activeDoorIds(manual.lines[0]), activeDoorIds(merged.line));
assert.equal(manual.lines[1].lineStatus, 'Merged');
const retained = door({ qty: 2, individualDoorIds: ['A','B','Former'] });
const combined = addOrConsolidateDoor([retained], b);
assert.deepEqual(combined.line.individualDoorIds, ['A','B','Bedroom 3','Former']);
const remove = changeDoorCopy(combined.line,'remove',1);
assert.deepEqual(activeDoorIds(remove.line), ['A','Bedroom 3']);
assert.deepEqual(remove.line.individualDoorIds, ['A','Bedroom 3','Former','B']);
const add = changeDoorCopy(remove.line,'add',0,'New');
assert.deepEqual(activeDoorIds(add.line), ['A','Bedroom 3','New']);
assert.deepEqual(add.line.individualDoorIds?.slice(3), ['Former','B']);
const split = changeDoorCopy(add.line,'split',1,'','unique');
assert.equal(split.separated?.doorId,'Bedroom 3'); assert.equal(split.separated?.qty,1);
assert.deepEqual(activeDoorIds(split.line), ['A','New']);
assert.equal(split.separated?.productCode, add.line.productCode);
assert.throws(()=>changeDoorCopy(a,'remove',0));
for (const mode of ['Interior','Exterior'] as const) {
 const source = { ...defaultDoorLine(mode), doorType:'Remember me', doorId:'Clear me', jambWidth:'5 3/8', ripJamb:'Yes' };
 const session = rememberNewDoor(createNewDoorSession(),source,null);
 const next = newDoorFromSession(session,mode);
 assert.equal(next.doorType,'Remember me'); assert.equal(next.doorId,undefined);
 assert.equal(next.jambWidth,defaultDoorLine(mode).jambWidth); assert.notEqual(next.ripJamb,'Yes');
 const dd = {...source, config:'DD',...preparationForConfiguration(source,'DD')};
 assert.equal(dd.prep,'NO'); assert.ok(normalizeDoorLineInput(dd).ok);
 assert.equal(preparationForConfiguration(dd,'D').prep, defaultDoorLine(mode).prep);
}
console.log('Door entry consolidation: styles/products, identifiers/history/order, manual merge, copy operations, defaults and compatibility passed.');

const outputLine = {...merged.line,productCode:'PRODUCT-A',doorSlabSku:'SLAB-A'} as NativeDoorLine;
const outputJob = {internalJobId:'fixture',visibleIdentifier:'900001',bizTrackSalesOrder:'900001',customer:'Synthetic',lines:[outputLine]} as NativeJobAggregate;
const labels = prepareDoorLabels(outputJob,{[String(outputLine.lineId)]:{selected:true,quantity:'2',doorIds:[]}},false);
assert.ok(labels.html, JSON.stringify(labels));
assert.equal((labels.html.match(/<article/g) ?? []).length,2);
assert.match(labels.html,/Bedroom 1/); assert.match(labels.html,/Bedroom 3/);
assert.match(labels.html,/PRODUCT-A/); assert.match(labels.html,/SLAB-A/);
assert.equal(createWorkOrderRowGroup(outputLine,null).primaryRow.cells.quantity,'2');
assert.equal(calculateJ2AShopHours([a,b]).shopHours,calculateJ2AShopHours([merged.line]).shopHours);
console.log('Actual label/work-order generators retain per-copy IDs, two product barcodes, quantity and estimated hours after consolidation.');

for (const [single,double] of [['D','DD'],['SD','SDDS'],['T/D','T/DD'],['T/SDS','T/SDDS']]) {
 const line={...defaultDoorLine('Exterior'),config:single,prep:'SINGLE',prepSource:'manual' as const};
 const dd={...line,config:double,...preparationForConfiguration(line,double)};
 assert.equal(dd.prep,'NO'); assert.ok(normalizeDoorLineInput({...dd,roWidth:'100',roHeight:'100'}).ok);
 assert.equal(preparationForConfiguration(dd,single).prep,'STD');
}
