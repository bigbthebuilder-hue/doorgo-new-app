import {test,expect} from '@playwright/experimental-ct-react';
import {SlabSizingHarness} from './SlabSizingHarness';
import {StandaloneGlassCalculator} from '../../components/jobs/StandaloneGlassCalculator';
import {defaultDoorLine} from '../../lib/jobs/door-line-contract';
import {canonicalSidelightSpecifications} from '../../lib/jobs/glass-dimension-reconciliation-contract';
import type {DoorLineInput} from '../../lib/jobs/job-intake-types';
for(const mode of ['Job','Calculator'])for(const width of [390,1600])test(`v114 committed dimension hierarchy ${mode} at ${width}`,async({mount,page})=>{
 await page.setViewportSize({width,height:1000});
 const line={...defaultDoorLine('Exterior'),lineId:'fixture',lineIndex:1,doorType:'TEST dimension hierarchy',config:'SDDS',customSlab:'RO',roWidth:'108 5/16',roHeight:'83',sidelightType:'Glass',sidelightGlass:'CLEAR'} as DoorLineInput;
 line.sidelightSpecifications=canonicalSidelightSpecifications(line).map(e=>({...e,finishedWidth:'14.5',tBarSize:'2.25'}));
 const view=mode==='Job'?await mount(<SlabSizingHarness line={line} initializeGlass/>):await mount(<StandaloneGlassCalculator/>);
 const pane=view.locator('#door-input-pane');
 if(mode==='Job')await view.getByRole('button',{name:'Edit',exact:true}).click();
 else{
  await pane.getByRole('combobox',{name:'Configuration',exact:true}).selectOption('With Glass');
  await pane.getByRole('button',{name:'Add right sidelight',exact:true}).click();
  await pane.getByRole('button',{name:'Double Door',exact:true}).click();
  await pane.getByRole('switch',{name:'Fit to RO',exact:true}).click();
 }
 const ro=pane.getByLabel('RO Width (inches)',{exact:true}),side=pane.getByLabel('Sidelight Product Width (inches)',{exact:true});
 await ro.fill('108-5/16');await ro.press('Enter');
 await pane.getByLabel('RO Height (inches)',{exact:true}).fill('83');await pane.getByLabel('RO Height (inches)',{exact:true}).press('Enter');
 await side.fill('14.5');await side.press('Enter');await expect(ro).toHaveValue('108 5/16');
 for(const value of ['107-13/16','107 13/16','107.8125','107-13/16"']){
  await ro.fill(value);await ro.press('Enter');await expect(ro).toHaveValue('107 13/16');await expect(side).toHaveValue('14 1/4');
 }
 await ro.fill('107');await ro.press('Enter');
 await expect(pane.getByText('Status: Blocked',{exact:true})).toBeVisible();
 await expect(pane.getByText(/Equal sidelights cannot fit/).first()).toBeVisible();
 if(mode==='Calculator')await expect(view.getByRole('button',{name:'Print',exact:true})).toBeDisabled();
 await ro.fill('107 1/16');await ro.press('Enter');await expect(side).toHaveValue('13 7/8');
 await expect(pane.getByText('Status: Blocked',{exact:true})).toHaveCount(0);
 expect(await pane.evaluate(n=>n.scrollWidth<=n.clientWidth+2)).toBe(true);
});
