import type { DoorLineInput } from './job-intake-types';
import { doorLineEquivalenceKey } from './door-line-contract';
import { activeDoorIds, canCombineDoorIds, combineDoorIds } from './individual-door-ids';

export function addOrConsolidateDoor(lines: readonly DoorLineInput[], added: DoorLineInput) {
  const key = doorLineEquivalenceKey(added);
  const keeper = lines.find(line => (line.lineStatus ?? 'Active') === 'Active' && doorLineEquivalenceKey(line) === key && canCombineDoorIds(line, added));
  if (!keeper) return { lines: [...lines, added], line: added, before: null, merged: false };
  const line = { ...keeper, qty: Number(keeper.qty) + Number(added.qty), doorId: null,
    individualDoorIds: combineDoorIds(keeper, added),
    includeDiagramOnWorkOrder: keeper.includeDiagramOnWorkOrder !== false || added.includeDiagramOnWorkOrder !== false };
  return { lines: lines.map(item => item === keeper ? line : item), line, before: Number(keeper.qty), merged: true };
}

export function changeDoorCopy(line: DoorLineInput, action: 'add' | 'remove' | 'split', index = 0, label = '', newLineId = '') {
  const qty = Number(line.qty);
  if (!Number.isSafeInteger(qty) || qty < 1 || qty > 500) throw new Error('Invalid door quantity.');
  const active = activeDoorIds(line);
  const retained = (line.individualDoorIds ?? []).slice(qty);
  if (action === 'add') {
    if (qty >= 500) throw new Error('Use a new line for additional doors.');
    // An explicit new ID must not accidentally reuse a retained former copy ID.
    const ids = [...active, label, ...retained];
    if (ids.length > 500) throw new Error('Retained IDs fill this line. Use a new line.');
    return { line: { ...line, qty: qty + 1, doorId: null, individualDoorIds: ids }, separated: null };
  }
  if (qty <= 1 || !Number.isInteger(index) || index < 0 || index >= qty) throw new Error('Select an active door from a line with multiple doors.');
  const removed = active.splice(index, 1)[0];
  const next = { ...line, qty: qty - 1, doorId: null, individualDoorIds: [...active, ...retained, removed] };
  if (action === 'remove') return { line: next, separated: null };
  if (!newLineId || newLineId === line.lineId) throw new Error('A separated door requires a new line identity.');
  const separated = { ...structuredClone(line), lineId: newLineId, qty: 1, doorId: removed || null,
    individualDoorIds: [], intakeChange: undefined, glassOverride: null, glassCalcStatus: line.glassCalcStatus === 'Manual Override' ? 'Warning' : line.glassCalcStatus };
  return { line: next, separated };
}
