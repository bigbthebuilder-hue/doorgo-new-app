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

// DG-04/05: count physical leaves, then line quantities; retain exact minutes before existing rounding.
const eight = (mode: 'Interior' | 'Exterior', config = 'D', qty = 1): DoorLineInput => ({mode,config,qty,height:`8'0"`,width:`3'0"`,prep:mode==='Exterior'?'STD':'YES'});
for (const mode of ['Interior','Exterior'] as const) {
 const base = eight(mode);
 const minutes = (line: DoorLineInput, rates=INITIAL_SHOP_TIME_RATES) => calculateShopTimeBreakdown([line],rates).breakdown[0].minutes;
 assert.equal(minutes(base)-minutes({...base,height:`6'8"`}),5);
 assert.equal(minutes({...base,config:'DD',qty:8})-minutes({...base,config:'DD',qty:8,height:`7'0"`}),80);
 assert.equal(minutes({...base,qty:16})-minutes({...base,qty:16,height:'95 15/16"'}),80);
 assert.equal(minutes({...base,height:'Custom',customSlab:'CustomHeight',customSlabHeight:'96'})-minutes({...base,height:'Custom',customSlab:'CustomHeight',customSlabHeight:'95'}),5);
 assert.equal(minutes(base,{...INITIAL_SHOP_TIME_RATES,eightFootDoor:0}),minutes({...base,height:'80'}));
 for (const prep of [null,'MTM','MULTI'] as const) {
  const line={...base,supplyType:'slab-only' as const,prep,slabDrilling:prep==='MTM'?'MULTI':null};
  const result=calculateShopTimeBreakdown([line],INITIAL_SHOP_TIME_RATES).breakdown[0];
  assert.equal(result.minutes,(mode==='Interior'?15:25)+5+(prep?60:0));
  assert.equal(result.components.filter(c=>c.item==='slabOnlyInterior'||c.item==='slabOnlyExterior').length,1);
  assert.ok(!result.components.some(c=>['exteriorSingle','interiorSingle','singleDrill','doubleDrill'].includes(c.item)));
 }
}
const sixteen=calculateShopTimeBreakdown([eight('Interior','D',16)],INITIAL_SHOP_TIME_RATES);
assert.equal(sixteen.breakdown[0].components.find(c=>c.item==='eightFootDoor')!.minutes*16,80);
assert.equal(sixteen.shopHours,Math.round(sixteen.breakdown[0].minutes/15)/4);
assert.deepEqual(calculateShopTimeBreakdown(Array.from({length:16},()=>eight('Interior')),INITIAL_SHOP_TIME_RATES).shopHours,sixteen.shopHours);
assert.equal(withEffectiveShopHours({shopHours:2.75,shopHoursSource:'Manual'},[eight('Exterior','DD',8)],INITIAL_SHOP_TIME_RATES).shopHours,2.75);
assert.equal(calculateShopTimeBreakdown([{...eight('Interior'),lineStatus:'Archived'}]).shopHours,null);
const oldHeightRates:Record<string,number>={...INITIAL_SHOP_TIME_RATES};delete oldHeightRates.eightFootDoor;
assert.equal(readShopTimeRates(oldHeightRates)!.eightFootDoor,5);
console.log('DG04/05 height, leaf/quantity, exact 80-minute package, slab/MTM/multipoint, custom height, breakdown and manual override checks passed.');
