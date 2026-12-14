import {calculateNonGlassFrameCut} from './non-glass-frame-cut-contract';
import {createWorkOrderRowGroup} from './work-order-document-contract';
import assert from 'node:assert/strict';
import { sellingPrice, sellingPriceDisplay } from './selling-price';
import { defaultDoorLine, normalizeDoorLineInput, calculateJ2AShopHours, mergeEquivalentActiveLines } from './door-line-contract';
import { addOrConsolidateDoor, editOrConsolidateDoor, changeDoorCopy } from './door-entry-consolidation';
import { prepareDoorLabels } from './door-label-contract';
import { samples } from '../../door-label-preview/samples';
import { jobSpecificationSnapshot } from './door-label-save-contract';
import type { NativeDoorLine } from './job-intake-types';
for (const [input, value] of [[undefined,null],['',null],['  ',null],['0','0.00'],['00125.5','125.50'],['9999999.99','9999999.99']] as const) assert.deepEqual(sellingPrice(input),{ok:true,value});
for (const input of ['-1','1.001','1e3','NaN','$5','1,200',true,12]) assert.equal(sellingPrice(input).ok,false);
assert.equal(sellingPriceDisplay('1250'),'$1,250.00');
const base = {...defaultDoorLine('Interior'),lineId:'first',lineIndex:1,lineStatus:'Active' as const,doorType:'Shaker',qty:2,individualDoorIds:['A','B','Retained'],productCode:'zz_DW_1234',doorSlabSku:'30MADSL'};
for (const supplyType of ['prehung','slab-only'] as const) {
 const source={...base,supplyType,sellingPrice:'125.5'};
 const normalized=normalizeDoorLineInput(source);
 assert.equal(normalized.ok,true);if(normalized.ok) assert.equal(normalized.value.sellingPrice,'125.50');
 assert.deepEqual(calculateJ2AShopHours([source]),calculateJ2AShopHours([{...source,sellingPrice:null}]));
 assert.deepEqual(calculateNonGlassFrameCut(source),calculateNonGlassFrameCut({...source,sellingPrice:null}));
 assert.deepEqual(createWorkOrderRowGroup(source as NativeDoorLine,null),createWorkOrderRowGroup({...source,sellingPrice:null} as NativeDoorLine,null));
}
const priced={...base,sellingPrice:'125.50'};
for(const sellingPrice of ['100',null,'0']) {
 const other={...base,lineId:'second',lineIndex:2,sellingPrice};
 assert.equal(addOrConsolidateDoor([priced],other).merged,false);
 assert.equal(mergeEquivalentActiveLines([priced,other]).mergedCount,0);
}
assert.equal(addOrConsolidateDoor([priced],{...base,lineId:'second',sellingPrice:'125.5'}).merged,true);
const split=changeDoorCopy(priced,'split',0,'','second');assert.equal(split.line.sellingPrice,'125.50');assert.equal(split.separated?.sellingPrice,'125.50');
const restored=editOrConsolidateDoor([split.line,split.separated!],'second',split.separated!);assert.equal(restored.merged,true);assert.equal(restored.line.qty,2);
assert.equal(restored.line.sellingPrice,'125.50');assert.ok(restored.line.individualDoorIds?.includes('Retained'));
assert.notEqual(jobSpecificationSnapshot(JSON.stringify({lines:[priced]})),jobSpecificationSnapshot(JSON.stringify({lines:[{...priced,sellingPrice:'50'}]})));
const job={...samples[0].job,customer:'Stock Doors',lines:[{...samples[0].job.lines[0],...priced} as NativeDoorLine]};
const sel={first:{selected:true,quantity:'2',doorIds:[]}};
const html=prepareDoorLabels(job,sel,false);assert.ok(html.html?.includes('$125.50'));assert.equal(html.count,2);
assert.equal((html.html?.match(/class="selling-price"/g)||[]).length,2);
assert.equal((prepareDoorLabels({...job,lines:job.lines.map(l=>({...l,sellingPrice:null}))},sel,false).html?.match(/class="selling-price"/g)||[]).length,0);
assert.ok(prepareDoorLabels({...job,lines:job.lines.map(l=>({...l,sellingPrice:'bad'}))},sel,false).error);
console.log('Selling price: validation, canonical merge identity, split/history, geometry/hours isolation and per-unit batch labels passed.');
