import { test, expect } from '@playwright/experimental-ct-react';
import { FinalJobSaveHarness } from './FinalJobSaveHarness';
import { mobileIntakeJob } from './final-job-save-fixture';
import { defaultDoorLine, normalizeDoorLineInput } from '../../lib/jobs/door-line-contract';
import type { MobileIntakeFixture } from './job-intake-actions-shim';
import type { NativeDoorLine } from '../../lib/jobs/job-intake-types';
type State = typeof globalThis & { mobileIntakeFixture: MobileIntakeFixture };
function fixture() {
  const job = mobileIntakeJob();
  job.lines = job.lines.map((line,index) => {
    const draft = {...defaultDoorLine('Interior'),doorType:'Shaker',qty:1,productCode:index?'B':'A',doorSlabSku:index?'SLAB-B':'SLAB-A',doorId:index?'Beta':'Alpha',individualDoorIds:[index?'Beta':'Alpha',index?'Old B':'Old A']};
    const checked = normalizeDoorLineInput(draft);
    if (!checked.ok) throw new Error('Invalid final-save fixture');
    return {...line,...draft,...checked.value} as NativeDoorLine;
  });
  return job;
}
for (const width of [1600,900,390]) test(`inline edits remain local, final Save merges atomically and clears dirty indicator at ${width}`,async({mount,page})=>{
  await page.setViewportSize({width,height:900});
  const job=fixture();
  await page.evaluate(job=>{(globalThis as State).mobileIntakeFixture={job,calls:0,requests:[]};},job);
  const component=await mount(<FinalJobSaveHarness job={job}/>);
  const hint=component.getByText('Save to apply changes',{exact:true});
  await expect(hint).not.toBeVisible();
  if(width<=1440) await component.getByRole('button',{name:/^Job Lines \(/}).click();
  const cards=component.locator('article');
  if(width===390) {
    await cards.nth(0).getByText('Identifiers & details',{exact:true}).click();
    await cards.nth(1).getByText('Identifiers & details',{exact:true}).click();
  }
  const code=cards.nth(1).getByRole('textbox',{name:'Product Code',exact:true});
  await code.fill('A'); await code.press('Enter'); await expect(code).not.toBeFocused();
  await cards.nth(1).getByRole('textbox',{name:'Door Slab SKU (Optional)',exact:true}).fill('SLAB-A');
  await cards.nth(1).getByRole('textbox',{name:'Door Slab SKU (Optional)',exact:true}).press('Tab');
  await cards.nth(0).getByRole('textbox',{name:'Door ID',exact:true}).fill('Shared A');
  await cards.nth(1).getByRole('textbox',{name:'Door ID',exact:true}).fill('Shared B');
  await component.getByRole('button',{name:'Save',exact:true}).focus();
  await expect(hint).toBeVisible(); await expect(cards).toHaveCount(2);
  expect(await page.evaluate(()=>document.documentElement.scrollWidth <= window.innerWidth)).toBe(true);
  expect(await page.evaluate(()=>(globalThis as State).mobileIntakeFixture.calls)).toBe(0);
  expect(await page.evaluate(()=>{const e=new Event('beforeunload',{cancelable:true});window.dispatchEvent(e);return e.defaultPrevented;}), 'Dirty job must register with the real navigation provider before Exit').toBe(true);
  await component.getByRole('button',{name:'Exit',exact:true}).click();
  await expect(page.getByRole('alertdialog',{name:'Unsaved changes',exact:true})).toBeVisible();
  await page.getByRole('button',{name:'Stay',exact:true}).click();
  await component.getByRole('button',{name:width===900?'Save and Exit':'Save',exact:true}).click();
  await expect(hint).not.toBeVisible(); await expect(cards).toHaveCount(1);
  const saved=await page.evaluate(()=>(globalThis as State).mobileIntakeFixture);
  expect(saved.calls).toBe(1); expect(saved.requests[0].labelChanges).toHaveLength(2);
  expect(saved.job.lines[0].qty).toBe(2); expect(saved.job.lines[0].individualDoorIds).toEqual(['Alpha','Beta','Old A','Old B']);
  expect(saved.job.lines[1].lineStatus).toBe('Merged'); expect(saved.job.revision).toBe(2);
  expect(await page.evaluate(()=>{const e=new Event('beforeunload',{cancelable:true});window.dispatchEvent(e);return e.defaultPrevented;})).toBe(false);
  await component.unmount();
  const reopened=await mount(<FinalJobSaveHarness job={saved.job}/>);
  await expect(reopened.getByText('Save to apply changes',{exact:true})).not.toBeVisible();
  await expect(reopened.locator('article')).toHaveCount(1);
});

test('failed label-only save retains all edits and dirty protection; retry uses one transaction',async({mount,page})=>{
  await page.setViewportSize({width:1600,height:900}); const job=fixture();
  await page.evaluate(job=>{(globalThis as State).mobileIntakeFixture={job,calls:0,requests:[],failNext:true};},job);
  const component=await mount(<FinalJobSaveHarness job={job}/>);
  const cards=component.locator('article');
  await cards.nth(0).getByRole('textbox',{name:'Door ID',exact:true}).fill('One');
  await cards.nth(1).getByRole('textbox',{name:'Door ID',exact:true}).fill('Two');
  await component.getByRole('button',{name:'Save and Exit',exact:true}).click();
  await expect(component.getByText('Fixture save failed. Input retained.',{exact:true})).toBeVisible();
  await expect(component.getByText('Save to apply changes',{exact:true})).toBeVisible();
  expect((await page.evaluate(()=>(globalThis as State).mobileIntakeFixture.job)).revision).toBe(1);
  await expect(cards.nth(0).getByRole('textbox',{name:'Door ID',exact:true})).toHaveValue('One');
  await component.getByRole('button',{name:'Save and Exit',exact:true}).click();
  await expect(component.getByText('Save to apply changes',{exact:true})).not.toBeVisible();
  const saved=await page.evaluate(()=>(globalThis as State).mobileIntakeFixture);
  expect(saved.job.lines.map(line=>line.doorId)).toEqual(['One','Two']);
  expect(saved.requests[1].labelChanges).toHaveLength(2); expect(saved.job.revision).toBe(2);
});

test('returning a header edit to its original value removes the indicator without saving',async({mount,page})=>{
  await page.setViewportSize({width:1600,height:900}); const job=fixture();
  await page.evaluate(job=>{(globalThis as State).mobileIntakeFixture={job,calls:0,requests:[]};},job);
  const component=await mount(<FinalJobSaveHarness job={job}/>);
  const customer=component.locator('#customer');
  await customer.fill('Changed'); await expect(component.getByText('Save to apply changes',{exact:true})).toBeVisible();
  await customer.fill(job.customer!); await expect(component.getByText('Save to apply changes',{exact:true})).not.toBeVisible();
  expect(await page.evaluate(()=>(globalThis as State).mobileIntakeFixture.calls)).toBe(0);
});

test('revision conflict leaves inline edits unsaved and does not consolidate local state',async({mount,page})=>{
  await page.setViewportSize({width:1600,height:900}); const job=fixture();
  await page.evaluate(job=>{(globalThis as State).mobileIntakeFixture={job,calls:0,requests:[]};},job);
  const component=await mount(<FinalJobSaveHarness job={job}/>);
  await component.locator('article').nth(1).getByRole('textbox',{name:'Product Code',exact:true}).fill('A');
  await component.locator('article').nth(1).getByRole('textbox',{name:'Door Slab SKU (Optional)',exact:true}).fill('SLAB-A');
  await page.evaluate(()=>{(globalThis as State).mobileIntakeFixture.job.revision=2;});
  await component.getByRole('button',{name:'Save',exact:true}).click();
  await expect(component.getByText('Fixture stale revision. Reopen the job.',{exact:true})).toBeVisible();
  await expect(component.getByText('Save to apply changes',{exact:true})).toBeVisible();
  await expect(component.locator('article')).toHaveCount(2);
  const remote=await page.evaluate(()=>(globalThis as State).mobileIntakeFixture.job);
  expect(remote.lines[1].productCode).toBe('B'); expect(remote.lines[0].qty).toBe(1);
});

test('v114 blank hours are retained and blocked; positive hours survive failure and retry; zero is explicit',async({mount,page})=>{
 const job=fixture();
 await page.setViewportSize({width:1600,height:900});
 await page.evaluate(job=>{(globalThis as State).mobileIntakeFixture={job,calls:0,requests:[],failNext:true};},job);
 const view=await mount(<FinalJobSaveHarness job={job}/>);
 const hours=view.locator('#shopHours');
 await hours.fill('2');await view.getByRole('button',{name:'Save',exact:true}).click();
 await expect(view.getByText('Fixture save failed. Input retained.')).toBeVisible();
 await expect(hours).toHaveValue('2');
 await view.getByRole('button',{name:'Save',exact:true}).click();
 await expect.poll(()=>page.evaluate(()=>(globalThis as State).mobileIntakeFixture.job.shopHours)).toBe(2);
 await hours.fill('');await view.getByRole('button',{name:'Save',exact:true}).click();
 await expect(hours).toHaveValue('');
 expect(await page.evaluate(()=>(globalThis as State).mobileIntakeFixture.calls)).toBe(2);
 await hours.fill('0');await view.getByRole('button',{name:'Save',exact:true}).click();
 await expect.poll(()=>page.evaluate(()=>(globalThis as State).mobileIntakeFixture.job.shopHours)).toBe(0);
 const captured=await page.evaluate(()=>(globalThis as State).mobileIntakeFixture.requests.map(r=>({hours:r.input.shopHours,model:r.input.productionModel,revision:r.expectedRevision})));
 expect(captured.map(r=>r.hours)).toEqual([2,2,0]);
 expect(captured.every(r=>typeof r.model?.calculated==='number')).toBe(true);
});

for(const width of [1600,390])test(`v114 Job Actions footprint stays stable during saving at ${width}`,async({mount,page})=>{
 await page.setViewportSize({width,height:900});const job=fixture();
 await page.evaluate(job=>{(globalThis as State).mobileIntakeFixture={job,calls:0,requests:[],delay:800};},job);
 const view=await mount(<FinalJobSaveHarness job={job}/>);
 const trigger=view.locator('.job-actions-menu>summary');
 if(width===390)await view.getByRole('button',{name:/Job details/}).click();
 const hours=view.locator('#shopHours');await hours.fill('2');
 const before=await trigger.boundingBox();expect(before).not.toBeNull();
 await view.getByRole('button',{name:'Save',exact:true}).click();
 await expect(trigger).toHaveAttribute('aria-disabled','true');
 const pending=await trigger.boundingBox();expect(pending).not.toBeNull();
 expect(Math.abs(pending!.x-before!.x)).toBeLessThan(1);expect(Math.abs(pending!.y-before!.y)).toBeLessThan(1);
 await expect(trigger).toHaveAttribute('aria-disabled','false');
});
