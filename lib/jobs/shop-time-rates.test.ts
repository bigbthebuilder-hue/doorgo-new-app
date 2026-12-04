import assert from 'node:assert/strict';
import { calculateJ2AShopHours, calculateShopTimeBreakdown, withEffectiveShopHours } from './door-line-contract';
import { INITIAL_SHOP_TIME_RATES, isShopTimeRates } from './shop-time-rates';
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
assert.equal(calculateJ2AShopHours([{ ...exterior('D'), supplyType: 'slab-only' }], edited).shopHours, null);
assert.equal(withEffectiveShopHours({ shopHours: 3, shopHoursSource: 'Manual' }, [exterior('SDS')], edited).shopHours, 3);
console.log('Shop Time rate, quantity, breakdown and manual override checks passed.');
