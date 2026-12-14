import {test,expect} from '@playwright/experimental-ct-react';
import {FinalJobSaveHarness} from './FinalJobSaveHarness';
import {mobileIntakeJob} from './final-job-save-fixture';
import {defaultDoorLine} from '../../lib/jobs/door-line-contract';
import type {NativeDoorLine} from '../../lib/jobs/job-intake-types';
import type {MobileIntakeFixture} from './job-intake-actions-shim';
type State=typeof globalThis & {mobileIntakeFixture:MobileIntakeFixture};
const priceLabel='Selling Price (per unit, optional)';
function fixture(){const job=mobileIntakeJob();job.customer='Stock Doors';job.lines=job.lines.map((line,i)=>({...line,...defaultDoorLine('Interior'),doorType:'Madison',qty:1,productCode:'TEST-PRODUCT',doorSlabSku:'TEST-SLAB',doorId:i?'B':'A',individualDoorIds:[],sellingPrice:i?'200.00':'100.00',sellingPriceExpected:i?'200.00':'100.00'} as NativeDoorLine));return job;}
for(const width of [1600,900,390])test(`inline price edit, Save consolidation and reopen at ${width}`,async({mount,page})=>{
 await page.setViewportSize({width,height:900});const job=fixture();
 await page.evaluate(job=>{(globalThis as State).mobileIntakeFixture={job,calls:0,requests:[]};},job);
 const component=await mount(<FinalJobSaveHarness job={job}/>);
 if(width<=1440)await component.getByRole('button',{name:/^Job Lines \(/}).click();
 const cards=component.locator('article');await expect(cards).toHaveCount(2);
 if(width===390)await cards.first().getByText('Identifiers & details',{exact:true}).click();
 const input=cards.first().getByRole('textbox',{name:priceLabel,exact:true});await input.fill('200.00');await input.press('Enter');await expect(input).not.toBeFocused();
 await expect(component.getByText('Save to apply changes',{exact:true})).toBeVisible();
 await component.getByRole('button',{name:'Save',exact:true}).click();await expect(cards).toHaveCount(1);
 await expect(component.getByText('Save to apply changes',{exact:true})).toHaveCount(0);
 const saved=await page.evaluate(()=>(globalThis as State).mobileIntakeFixture.job);
 expect(saved.lines.filter(l=>l.lineStatus==='Active')[0].qty).toBe(2);
 expect(saved.lines.filter(l=>l.lineStatus==='Active')[0].sellingPrice).toBe('200.00');
 expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBe(true);
 await component.unmount();const reopened=await mount(<FinalJobSaveHarness job={saved}/>);
 if(width<=1440)await reopened.getByRole('button',{name:/^Job Lines \(/}).click();
 if(width===390)await reopened.locator('article').getByText('Identifiers & details',{exact:true}).click();
 await expect(reopened.locator('article').getByRole('textbox',{name:priceLabel,exact:true})).toHaveValue('200.00');
});
test('failed price save retains the edit and retry remains explicit',async({mount,page})=>{
 await page.setViewportSize({width:1600,height:900});const job=fixture();
 await page.evaluate(job=>{(globalThis as State).mobileIntakeFixture={job,calls:0,requests:[],failNext:true};},job);
 const component=await mount(<FinalJobSaveHarness job={job}/>);const input=component.locator('article').first().getByRole('textbox',{name:priceLabel,exact:true});
 await input.fill('75.00');await component.getByRole('button',{name:'Save',exact:true}).click();
 await expect(component.getByText('Save to apply changes',{exact:true})).toBeVisible();await expect(input).toHaveValue('75.00');await expect(component.locator('article')).toHaveCount(2);
 await component.getByRole('button',{name:'Save',exact:true}).click();await expect(component.getByText('Save to apply changes',{exact:true})).toHaveCount(0);
});
