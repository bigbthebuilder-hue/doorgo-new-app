// Render shared controls with the real React renderer. No database or network.
import assert from 'node:assert/strict';
import {execFileSync} from 'node:child_process';
import {readFileSync,rmSync} from 'node:fs';
import {createRequire} from 'node:module';
execFileSync('node',['node_modules/typescript/bin/tsc','--pretty','false','--target','es2022','--module','commonjs','--moduleResolution','node','--esModuleInterop','--skipLibCheck','--jsx','react-jsx','--outDir','.tmp-interface-standard','components/ui/Icon.tsx','components/ui/Controls.tsx'],{stdio:'inherit'});
const require=createRequire(import.meta.url),React=require('react'),{renderToStaticMarkup}=require('react-dom/server');
try{
 const {Icon,iconPaths}=require('../.tmp-interface-standard/Icon.js');
 const {Button,ActionGroup}=require('../.tmp-interface-standard/Controls.js');
 for(const name of Object.keys(iconPaths))assert.match(renderToStaticMarkup(React.createElement(Icon,{name})),/aria-hidden="true"/);
 assert.match(renderToStaticMarkup(React.createElement(Button,{icon:'save',type:'submit',disabled:true},'Save')),/type="submit".*disabled=""/);
 const group=renderToStaticMarkup(React.createElement(ActionGroup,{label:'Schedule',icon:'schedule'},React.createElement(Button,{icon:'split'},'Split')));
 assert.match(group,/<details/);assert.match(group,/<summary/);assert.match(group,/Schedule/);assert.ok(!group.includes('open=""'));
 const search=readFileSync('components/CalendarWorkspace.tsx','utf8').slice(readFileSync('components/CalendarWorkspace.tsx','utf8').indexOf('function QuickAddPicker'));
 assert.ok(search.indexOf('Find job / Sales Order')<search.indexOf('Title *</span>'),'Find precedes booking details');
 const controls=readFileSync('components/calendar/ProductionAllocationControls.tsx','utf8');
 for(const label of ['Schedule','Production Progress'])assert.ok(controls.includes(`label="${label}"`));
 console.log('PASS shared icons/control semantics, explicit submit/disabled props, disclosure groups and search-first booking form.');
}finally{rmSync('.tmp-interface-standard',{recursive:true,force:true});}
