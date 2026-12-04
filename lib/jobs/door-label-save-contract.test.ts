import assert from 'node:assert/strict';
import { doorLabelValues, jobSpecificationSnapshot, mergeSavedDoorLabels, pendingDoorLabelSaves, retainPendingDoorLabelEdits } from './door-label-save-contract';
import { doorLineEquivalenceKey, defaultDoorLine, mergeEquivalentActiveLines } from './door-line-contract';
import { saveHostedDoorLineLabels } from './hosted-job-intake-repository';
import type { NativeJobAggregate } from './job-intake-types';

async function main() {
  const lineId = '22222222-2222-4222-8222-222222222222';
  const internalJobId = '11111111-1111-4111-8111-111111111111';
  for (const lifecycleStage of ['Draft', 'Confirmed Job'] as const) {
    const job = { internalJobId, revision: 7, lifecycleStage, lines: [{ lineId, doorId: 'Old', productCode: '001_A', qty: 2 }] } as NativeJobAggregate;
    const lines = [{ ...job.lines[0], doorId: '', productCode: ' 00-Ab_9 ' }, { lineId: 'new', doorId: 'New' }];
    const requests = pendingDoorLabelSaves(job, lines);
    assert.equal(requests.length, 1, 'new unsaved lines wait for their initial insert');
    assert.deepEqual(requests[0].changes, {
      doorId: { expected: 'Old', value: null }, productCode: { expected: '001_A', value: ' 00-Ab_9 ' },
    });
    const merged = mergeSavedDoorLabels(job.lines[0], requests[0]);
    assert.equal(merged.doorId, null);
    assert.equal(merged.qty, 2);
    assert.equal(job.revision, 7);
    assert.equal(pendingDoorLabelSaves({ ...job, lines: [merged] }, [merged]).length, 0, 'partial successes are retryable');
    const snapshot = (lines: unknown) => JSON.stringify({ values: { customer: 'Example' }, lines, lifecycleStage });
    assert.equal(jobSpecificationSnapshot(snapshot(job.lines)), jobSpecificationSnapshot(snapshot([merged])));
    assert.notEqual(jobSpecificationSnapshot(snapshot(job.lines)), jobSpecificationSnapshot(snapshot([{ ...merged, qty: 3 }])));
    assert.notEqual(jobSpecificationSnapshot(snapshot(job.lines)), jobSpecificationSnapshot(snapshot(lines)));
    const calls: unknown[] = [];
    await saveHostedDoorLineLabels({ rpc: async (name, args) => { calls.push({ name, args }); return { data: true, error: null }; } }, requests[0]);
    assert.deepEqual(calls, [{ name: 'dg_update_native_door_labels', args: { p_internal_job_id: internalJobId, p_line_id: lineId, p_changes: requests[0].changes } }]);
    await assert.rejects(saveHostedDoorLineLabels({ rpc: async () => ({ data: null, error: { message: 'native_job.stale_labels' } }) }, requests[0]), /another session/);
    await assert.rejects(saveHostedDoorLineLabels({ rpc: async () => { throw Error('must not call'); } }, { ...requests[0], changes: { qty: { expected: null, value: '3' } } } as never), /Invalid door label update/);
  }
  assert.deepEqual(doorLabelValues({}), { doorId: null, productCode: null, doorSlabSku: null, individualDoorIds: [] });
  assert.deepEqual(retainPendingDoorLabelEdits(
    [{ lineId: '1', doorId: 'Server room', productCode: 'REMOTE' }],
    [{ lineId: '1', doorId: 'Old room', productCode: 'OLD' }],
    [{ lineId: '1', doorId: '', productCode: 'OLD' }],
  ), [{ lineId: '1', doorId: null, productCode: 'REMOTE' }], 'retain a local clear typed during a full save while accepting unedited remote values');
  for (const lifecycleStage of ['Draft', 'Confirmed Job'] as const) {
    const job = { internalJobId, revision: 7, lifecycleStage, lines: [{ lineId, qty: 3, individualDoorIds: ['A', '', 'C'] }] } as NativeJobAggregate;
    const edited = { ...job.lines[0], individualDoorIds: ['A', 'B', 'C'] };
    const [request] = pendingDoorLabelSaves(job, [edited]);
    assert.deepEqual(request.changes, { individualDoorIds: { expected: ['A', '', 'C'], value: ['A', 'B', 'C'] } });
    const saved = mergeSavedDoorLabels(job.lines[0], request);
    assert.deepEqual(saved.individualDoorIds, ['A', 'B', 'C']);
    assert.equal(pendingDoorLabelSaves({ ...job, lines: [saved] }, [{ ...saved, qty: 1 }]).length, 0);
    assert.deepEqual(retainPendingDoorLabelEdits([saved], [edited], [{ ...edited, individualDoorIds: ['X', 'B', 'C'] }])[0].individualDoorIds, ['X', 'B', 'C']);
    await saveHostedDoorLineLabels({ rpc: async () => ({ data: true, error: null }) }, request);
    await assert.rejects(saveHostedDoorLineLabels({ rpc: async () => { throw Error('must not call'); } }, { ...request, changes: { individualDoorIds: { expected: [], value: [4] } } } as never), /Invalid door label values/);
  }
  const longSku = 'zz_SO_DOOR_0123_' + 'a'.repeat(150);
  const skuJob = { internalJobId, lines: [{ lineId, doorSlabSku: null }, { lineId: 'second', doorSlabSku: 'KEEP' }] } as NativeJobAggregate;
  const skuLines = [{ ...skuJob.lines[0], doorSlabSku: longSku }, skuJob.lines[1]];
  const [skuRequest] = pendingDoorLabelSaves(skuJob, skuLines);
  assert.deepEqual(skuRequest.changes, { doorSlabSku: { expected: null, value: longSku } });
  assert.equal(mergeSavedDoorLabels(skuLines[1], skuRequest), skuLines[1]);
  const skuSaved = mergeSavedDoorLabels(skuJob.lines[0], skuRequest);
  assert.equal(skuSaved.doorSlabSku, longSku);
  assert.notEqual(doorLineEquivalenceKey(skuSaved), doorLineEquivalenceKey({ ...skuSaved, doorSlabSku: 'OTHER' }), 'different SKUs cannot merge');
  const snapshot = (lines: unknown) => JSON.stringify({ lines });
  assert.equal(jobSpecificationSnapshot(snapshot(skuJob.lines)), jobSpecificationSnapshot(snapshot([skuSaved, skuJob.lines[1]])));
  assert.equal(retainPendingDoorLabelEdits([skuSaved], [skuSaved], [{ ...skuSaved, doorSlabSku: '' }])[0].doorSlabSku, null);
  await saveHostedDoorLineLabels({ rpc: async (_name, args) => {
    assert.equal((args!.p_changes as typeof skuRequest.changes).doorSlabSku!.value, longSku);
    return { data: true, error: null };
  } }, skuRequest);
  // Final consolidation must not mistake its newly combined IDs for user typing.
  const original = [
    {...defaultDoorLine('Interior'),lineId:'1',lineIndex:1,qty:1,productCode:'A',individualDoorIds:['A','Old A']},
    {...defaultDoorLine('Interior'),lineId:'2',lineIndex:2,qty:1,productCode:'B',individualDoorIds:['B','Old B']},
  ];
  const working = original.map(line=>({...line,productCode:'A'}));
  const final = mergeEquivalentActiveLines(working).lines;
  assert.equal(final[0].qty,2); assert.equal(final[1].lineStatus,'Merged');
  assert.deepEqual(final[0].individualDoorIds,['A','B','Old A','Old B']);
  assert.deepEqual(retainPendingDoorLabelEdits(final,working,working),final);
  const finalRequests = pendingDoorLabelSaves({internalJobId,lines:original} as NativeJobAggregate,final);
  assert.equal(finalRequests.length,2);
  assert.deepEqual(finalRequests[0].changes.individualDoorIds,{expected:['A','Old A'],value:['A','B','Old A','Old B']});
  console.log('Door label save contract and adapter tests passed');
}
void main();
