import assert from 'node:assert/strict';
import { defaultDoorLine, doorLineEquivalenceKey, mergeEquivalentActiveLines, normalizeDoorLineInput } from './door-line-contract';
import { addOrConsolidateDoor, editOrConsolidateDoor, changeDoorCopy } from './door-entry-consolidation';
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

// Editing uses the same equivalence/merge rules as adding and manual merge.
const editSource = door({ lineId: 'edit', lineIndex: 2, qty: 2, productCode: 'OTHER', individualDoorIds: ['C','D','Old source'] });
const editKeeper = door({ qty: 2, productCode: 'MATCH', individualDoorIds: ['A','B','Old keeper'] });
const snapshot = JSON.stringify([editKeeper, editSource]);
const updated = editOrConsolidateDoor([editKeeper, editSource], 'edit', { ...editSource, productCode: 'MATCH' });
assert.equal(updated.merged, true); assert.equal(updated.line.lineId, editKeeper.lineId);
assert.equal(updated.line.qty, 4);
assert.deepEqual(updated.line.individualDoorIds, ['A','B','C','D','Old keeper','Old source']);
assert.equal(updated.lines.find(line => line.lineId === 'edit')?.lineStatus, 'Merged');
assert.equal(JSON.stringify([editKeeper, editSource]), snapshot);
const mismatch = editOrConsolidateDoor([editKeeper, editSource], 'edit', { ...editSource, hand: 'RH' });
assert.equal(mismatch.merged, false);
assert.equal(mismatch.lines.filter(line => line.lineStatus === 'Active').length, 2);
const splitForEdit = changeDoorCopy(editKeeper, 'split', 1, '', 'split');
const separated = { ...splitForEdit.separated!, lineIndex: 3, hand: 'RH' };
const separateLines = [splitForEdit.line, separated];
assert.equal(editOrConsolidateDoor(separateLines, 'split', separated).merged, false);
const restored = editOrConsolidateDoor(separateLines, 'split', { ...separated, hand: editKeeper.hand });
assert.equal(restored.merged, true); assert.equal(restored.line.qty, 2);
assert.deepEqual(activeDoorIds(restored.line), ['A','B']);
assert.deepEqual(restored.line.individualDoorIds?.slice(2), ['Old keeper','B']);
// Earlier edited lines remain the keeper; unrelated equivalent groups are not swept.
const earlier = editOrConsolidateDoor([editKeeper, editSource], String(editKeeper.lineId), { ...editKeeper, productCode: 'OTHER' });
assert.equal(earlier.line.lineId, editKeeper.lineId); assert.equal(earlier.line.qty, 4);
const unrelated = [door({lineId:'u1',doorType:'Unrelated'}),door({lineId:'u2',doorType:'Unrelated'})];
const scoped = editOrConsolidateDoor([...unrelated,editKeeper,editSource], 'edit', {...editSource,productCode:'MATCH'});
assert.equal(scoped.lines[0], unrelated[0]); assert.equal(scoped.lines[1], unrelated[1]);
const full = door({qty:499,individualDoorIds:[]});
assert.equal(editOrConsolidateDoor([full,editSource], 'edit', {...editSource,productCode:full.productCode}).merged,false);
assert.throws(()=>editOrConsolidateDoor([editKeeper], 'missing', editSource));
// Real output generators print active edited copies, not merged rows or retained IDs.
const editedJob = {...outputJob, lines: updated.lines} as NativeJobAggregate;
const editedLabels = prepareDoorLabels(editedJob, {[String(updated.line.lineId)]:{selected:true,quantity:'4',doorIds:[]}},false);
assert.ok(editedLabels.html); assert.equal((editedLabels.html.match(/<article/g) ?? []).length,4);
for (const id of ['A','B','C','D']) assert.ok(editedLabels.html.includes(id));
assert.ok(!editedLabels.html.includes('Old keeper')); assert.ok(!editedLabels.html.includes('Old source'));
assert.equal(createWorkOrderRowGroup(updated.line as NativeDoorLine,null).primaryRow.cells.quantity,'4');
console.log('Edit consolidation: whole/multiple-copy edits, split/restore, codes, limits, history, ordering and actual outputs passed.');
