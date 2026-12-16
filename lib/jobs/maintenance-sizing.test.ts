import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {defaultDoorLine,normalizeDoorLineInput} from './door-line-contract';
import {canonicalSidelightSpecifications,reconcileGlassDimensionCommit} from './glass-dimension-reconciliation-contract';
import {calculateGlassGeometry,numericDimension} from './glass-geometry-contract';
import type {DoorLineInput} from './job-intake-types';
function fixture():DoorLineInput{const l={...defaultDoorLine('Exterior'),config:'SDDS',customSlab:'RO',roWidth:'108 5/16',roHeight:'83',sidelightType:'Glass',sidelightGlass:'CLEAR',doubleDoorAstragal:'standard-metal-ds347'} as DoorLineInput;l.sidelightSpecifications=canonicalSidelightSpecifications(l).map(e=>({...e,finishedWidth:'14.5',tBarSize:'2.25'}));return l;}
let line=fixture();
const product=reconcileGlassDimensionCommit(line,{kind:'sidelightWidth',side:'left',index:1,value:'14.5'});assert.equal(product.sourcePatch.roWidth,'108 5/16"');
line={...line,...product.sourcePatch};
for(const format of ['107-13/16','107 13/16','107.8125','107-13/16"']){
 const result=reconcileGlassDimensionCommit(line,{kind:'roWidth',value:format});assert.deepEqual(result.blockers,[]);
 const next={...line,...result.sourcePatch},geometry=calculateGlassGeometry(next);
 assert.equal(numericDimension(next.sidelightSpecifications?.[0].finishedWidth).ok,true);
 assert.equal(next.sidelightSpecifications?.[0].finishedWidth,'14 1/4"');
 assert.equal(geometry.glassCalc?.activeLeafWidth,'35 3/4"');assert.equal(geometry.glassCalc?.inactiveLeafWidth,'35 3/4"');
 assert.equal(geometry.glassCalc?.widthCutDown,'0"');
}
const odd=reconcileGlassDimensionCommit(line,{kind:'roWidth',value:'107'});
assert.match(odd.sourcePatch.dimensionReview??'',/Equal sidelights/);assert.equal(odd.calculatedGeometry.status,'Blocked');assert.equal(odd.calculatedGeometry.glassCalc,null);
const invalid={...line,...odd.sourcePatch};assert.equal(normalizeDoorLineInput(invalid).ok,false);
const resolved=reconcileGlassDimensionCommit(invalid,{kind:'roWidth',value:'107 1/16'});assert.equal(resolved.sourcePatch.dimensionReview,null);assert.equal(resolved.blockers.length,0);
const custom={...line,doubleDoorSizing:{kind:'custom-slabs' as const,activeWidth:'35',inactiveWidth:'35',height:'79'}};
const changed=reconcileGlassDimensionCommit(custom,{kind:'sidelightWidth',side:'left',index:1,value:'14.5'});assert.deepEqual({...custom,...changed.sourcePatch}.doubleDoorSizing,custom.doubleDoorSizing);
const panel={...line,sidelightType:'Panel' as const,sidelightSpecifications:line.sidelightSpecifications!.map(e=>({...e,finishedWidth:'13 3/4',panelSizeMode:'standard' as const,glassTypeCode:null}))};
const panelEdit=reconcileGlassDimensionCommit(panel,{kind:'roWidth',value:'107'});assert.ok(panelEdit.sourcePatch.sidelightSpecifications?.every(e=>e.finishedWidth==='13 3/4'));
for(const f of JSON.parse(readFileSync('tests/maintenance-v114/historical-geometry.json','utf8')))assert.deepEqual(calculateGlassGeometry(f.input),f.result,`historical ${f.name} retains its existing output`);
console.log('v114 glass-first committed edits, format equivalence, equal-width review, fixed inputs and historical output: PASS');
for(const config of ['SD','DS','SDS','SDDS','DSS','SSD','T/SD','T/SDDS','T/SDS','TTT/SDDS'])for(const fit of [false,true]){
 const input={...fixture(),config,customSlab:fit?'RO':'No',roHeight:config.startsWith('T')?'106':'83'};
 input.sidelightSpecifications=canonicalSidelightSpecifications(input).map(e=>({...e,finishedWidth:'14.5',tBarSize:'2.25'}));
 const exact=reconcileGlassDimensionCommit(input,{kind:'sidelightWidth',side:input.sidelightSpecifications[0].side,index:1,value:'14.5'});
 const next={...input,...exact.sourcePatch};const reverse=reconcileGlassDimensionCommit(next,{kind:'roWidth',value:next.roWidth});
 assert.equal(reverse.blockers.length,0,config+' '+fit);
 assert.ok(reverse.sourcePatch.sidelightSpecifications?.every(e=>e.finishedWidth==='14 1/2"'));
}
console.log('v114 twenty topology/Fit exact reciprocal configurations: PASS');
