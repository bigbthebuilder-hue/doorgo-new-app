import assert from 'node:assert/strict';
import { calculateJ2AShopHours, calculateShopTimeBreakdown, withEffectiveShopHours } from './door-line-contract';
import { INITIAL_SHOP_TIME_RATES, isShopTimeRates, readShopTimeRates } from './shop-time-rates';
import type { DoorLineInput } from './job-intake-types';

const exterior = (config: string, prep = 'MULTI', qty = 1): DoorLineInput => ({ mode: 'Exterior', config, prep, qty });

assert.equal(calculateJ2AShopHours([exterior('D')]).shopHours, 1.75);
assert.equal(calculateJ2AShopHours([exterior('DD')], INITIAL_SHOP_TIME_RATES).shopHours, 3.5);
assert.equal(calculateJ2AShopHours([exterior('SDS', 'STD')], INITIAL_SHOP_TIME_RATES).shopHours, 4.5);

const estimate = calculateShopTimeBreakdown([exterior('SDS', 'MULTI', 2)], INITIAL_SHOP_TIME_RATES);
assert.equal(estimate.shopHours, 12);
assert.equal(estimate.breakdown[0].minutes, 720);
assert.deepEqual(estimate.breakdown[0].components.map(({ item, minutes }) => [item, minutes]), [
  ['exteriorSingle', 60], ['firstSidelight', 120], ['additionalSidelight', 90], ['multipointSingle', 90],
]);

const edited = { ...INITIAL_SHOP_TIME_RATES, multipointSingle: 0, singleDrill: 10 };
assert.equal(isShopTimeRates(edited), true);
assert.equal(isShopTimeRates({ ...edited, singleDrill: -1 }), false);
assert.equal(isShopTimeRates({ ...edited, singleDrill: '10' }), false);
assert.equal(isShopTimeRates({ multipointSingle: 0 }), false);
assert.equal(calculateJ2AShopHours([exterior('D')], edited).shopHours, 1);
assert.equal(calculateJ2AShopHours([exterior('D', 'SINGLE')], edited).shopHours, 1.25);
const slab = (mode: 'Interior' | 'Exterior', prep?: string, slabDrilling?: string, qty = 1): DoorLineInput =>
  ({ mode, config: 'D', supplyType: 'slab-only', prep, slabDrilling, qty });
const estimateSlab = (line: DoorLineInput) => calculateShopTimeBreakdown([line], edited);
assert.equal(estimateSlab(slab('Interior')).breakdown[0].minutes, 15);
assert.equal(estimateSlab(slab('Exterior')).breakdown[0].minutes, 25);
assert.equal(estimateSlab(slab('Exterior', 'MULTI')).breakdown[0].minutes, 85);
assert.equal(estimateSlab(slab('Exterior', 'MULTI')).shopHours, 1.5);
assert.equal(estimateSlab(slab('Exterior', 'MTM', 'MULTI', 2)).breakdown[0].minutes, 170);
assert.equal(estimateSlab(slab('Exterior', 'MTM', 'STD')).breakdown[0].minutes, 25);
assert.equal(estimateSlab({ ...slab('Exterior'), ripJamb: 'Yes', customSlab: 'RO' }).breakdown[0].minutes, 25);
const priorRates: Record<string, number> = { ...INITIAL_SHOP_TIME_RATES };
for (const key of ['slabOnlyInterior', 'slabOnlyExterior', 'slabOnlyMultipoint']) delete priorRates[key];
assert.deepEqual(readShopTimeRates(priorRates), INITIAL_SHOP_TIME_RATES);
assert.equal(withEffectiveShopHours({ shopHours: 3, shopHoursSource: 'Manual' }, [exterior('SDS')], edited).shopHours, 3);
console.log('Shop Time rate, quantity, breakdown and manual override checks passed.');
