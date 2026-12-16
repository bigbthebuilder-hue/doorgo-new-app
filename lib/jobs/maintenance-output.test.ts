import assert from 'node:assert/strict';
import {defaultDoorLine,normalizeDoorLineInput,JAMB_WIDTHS,jambWidthChoices} from './door-line-contract';
import {calculateNonGlassFrameCut} from './non-glass-frame-cut-contract';
import {createWorkOrderRowGroup} from './work-order-document-contract';
import type {NativeDoorLine} from './job-intake-types';
assert.deepEqual(jambWidthChoices('Interior'),JAMB_WIDTHS);
assert.deepEqual(jambWidthChoices('Exterior'),JAMB_WIDTHS);
assert.equal(JAMB_WIDTHS[1],'4-13/16"');
assert.equal(defaultDoorLine('Interior').jambWidth,'4-9/16"');
assert.equal(defaultDoorLine('Exterior').jambWidth,'6-9/16"');
for(const mode of ['Interior','Exterior'] as const){
 const draft={...defaultDoorLine(mode),lineId:'11111111-1111-4111-8111-111111111111',lineIndex:1,lineStatus:'Active' as const,doorType:'TEST stock jamb',jambWidth:'4-13/16"',customSlab:'RO',roWidth:mode==='Interior'?'31':'36',roHeight:'80'};
 const normalized=normalizeDoorLineInput(draft);assert.ok(normalized.ok,JSON.stringify(normalized));
 assert.equal(normalized.value.jambWidth,'4-13/16"');
 const reopened=normalizeDoorLineInput(structuredClone(normalized.value));assert.ok(reopened.ok);
 const result=calculateNonGlassFrameCut(reopened.value);assert.notEqual(result.status,'Blocked');
 const output=createWorkOrderRowGroup({...draft,...reopened.value} as NativeDoorLine,null);
 const rendered=JSON.stringify(output);
 assert.doesNotMatch(rendered,/Recommended RO|Minimum no-cut RO|VERIFY SIZE AVAILABILITY/i);
 assert.match(rendered,/4-13\/16/);
 assert.match(rendered,/Jamb|Header|slab/i);
 assert.match(JSON.stringify(result),/VERIFY SIZE AVAILABILITY/i,'sales editor calculation guidance is retained');
}
console.log('v114 stock jamb/defaults/normalize/reopen/frame/output and manufacturing-only projection: PASS');
