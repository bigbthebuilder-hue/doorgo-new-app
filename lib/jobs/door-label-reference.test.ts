import assert from 'node:assert/strict';
import { prepareDoorLabels } from './door-label-contract';
import type { NativeJobAggregate } from './job-intake-types';

const job = {
  doorGoReference: 'DG-000123',
  bizTrackSalesOrder: null,
  customer: 'Test Customer',
  lines: [{ lineId: 'line', lineIndex: 1, lineStatus: 'Active', supplyType: 'slab-only', productCode: 'TEST123' }],
} as unknown as NativeJobAggregate;
const selection = { line: { selected: true, quantity: '1', doorIds: ['Bedroom'] } };
const withoutSalesOrder = prepareDoorLabels(job, selection, false);
assert.equal(withoutSalesOrder.count, 1);
assert.match(withoutSalesOrder.html ?? '', /<h1>DG-000123<\/h1>/);
assert.match(withoutSalesOrder.html ?? '', /Bedroom/);
assert.match(withoutSalesOrder.html ?? '', /Code 128 barcode/);

const withSalesOrder = prepareDoorLabels({ ...job, bizTrackSalesOrder: '12345' }, selection, false);
assert.match(withSalesOrder.html ?? '', /<h1>SO# 12345<\/h1>/);
assert.equal(prepareDoorLabels({ ...job, customer: '' }, selection, false).error, 'A customer name is required.');
console.log('Door labels use the saved DoorGo reference when there is no sales order.');
