import {test,expect} from '@playwright/experimental-ct-react';
import {ProductionAllocationsHarness} from './ProductionAllocationsHarness';
test('split uses exact versions without aggregate carry prompts',async({mount})=>{
 const view=await mount(<ProductionAllocationsHarness/>);
 await expect(view.getByText('4h allocation · 7h completed · 4h outstanding',{exact:true})).toBeVisible();
 await view.getByText('Schedule',{exact:true}).click();
 await view.getByRole('button',{name:'Split',exact:true}).click();
 await view.getByRole('spinbutton').fill('2');await view.getByRole('button',{name:'Apply',exact:true}).click();
 const requests=JSON.parse(await view.getByTestId('allocation-requests').textContent()||'[]');
 expect(requests.at(-1).expectedRevision).toBe(2);expect(requests.at(-1).input.jobRevision).toBe(3);
 expect(requests.at(-1).input.hours).toBe(2);expect(requests.at(-1).input.carryAcknowledgements).toBeUndefined();
 expect(requests).toHaveLength(1);
});

test('invalid split cannot submit while an hours draft is empty or exceeds allocation',async({mount})=>{
 const view=await mount(<ProductionAllocationsHarness/>);
 await view.getByText('Schedule',{exact:true}).click();
 await view.getByRole('button',{name:'Split',exact:true}).click();
 await view.getByRole('spinbutton').fill('');await expect(view.getByRole('button',{name:'Apply',exact:true})).toBeDisabled();
 await view.getByRole('spinbutton').fill('4');await expect(view.getByRole('button',{name:'Apply',exact:true})).toBeDisabled();
 await view.getByRole('spinbutton').fill('2');await expect(view.getByRole('button',{name:'Apply',exact:true})).toBeEnabled();
});

for(const size of [{width:390,height:844},{width:768,height:1024},{width:1365,height:900}]){
 test(`production controls remain accessible at ${size.width}px`,async({mount,page})=>{
  await page.setViewportSize(size);
  const view=await mount(<ProductionAllocationsHarness/>);
  await view.getByText('Production Progress',{exact:true}).click();
  await view.getByRole('button',{name:'Partial complete',exact:true}).click();
  await view.getByRole('spinbutton').fill('1');
  await expect(view.getByRole('button',{name:'Apply',exact:true})).toBeVisible();
  await view.getByRole('button',{name:'Allocation date',exact:true}).click();
  await expect(view.getByRole('dialog',{name:'Allocation date calendar'})).toBeVisible();
  expect(await page.evaluate(()=>document.documentElement.scrollWidth<=window.innerWidth)).toBe(true);
 });
}

import {ProductionHoursHarness} from './ProductionHoursHarness';
for(const size of [{width:390,height:844},{width:768,height:1024},{width:1365,height:900}]){
 test(`hour review is compact and scrollable at ${size.width}px`,async({mount,page})=>{
  await page.setViewportSize(size);
  const view=await mount(<ProductionHoursHarness/>);
  await expect(view.getByRole('checkbox')).toHaveCount(0);
  await expect(view.getByRole('button',{name:'Apply and save'})).toBeEnabled();
  await page.setViewportSize({...size,height:340});
  await expect.poll(async()=>{const box=await view.getByRole('dialog').boundingBox();return box!.y+box!.height;}).toBeLessThanOrEqual(341);
  await view.getByRole('button',{name:'Apply and save'}).click();
  await expect(view.getByTestId('hours-result')).toContainText('"id":"open"');
 });
}
test('hours below completed work are blocked with a readable message',async({mount})=>{
 const view=await mount(<ProductionHoursHarness desired={1}/>);
 await expect(view.getByRole('alert')).toHaveText('The total cannot be below completed production.');
 await expect(view.getByRole('button',{name:'Apply and save'})).toBeDisabled();
});

test('Combine auto-selects the sole receiver and previews both dates before submitting exact revisions',async({mount})=>{
 const view=await mount(<ProductionAllocationsHarness/>);
 await view.getByText('Schedule',{exact:true}).click();
 await view.getByRole('button',{name:'Combine',exact:true}).click();
 await expect(view.getByRole('combobox')).toHaveValue('TEST-receiver');
 await expect(view.getByText('2026-12-08: 7 → 3 / 10h')).toBeVisible();
 await expect(view.getByText('2026-12-09: 10 → 14 / 12h · Over capacity')).toBeVisible();
 await view.getByRole('button',{name:'Combine',exact:true}).click();
 const requests=JSON.parse(await view.getByTestId('allocation-requests').textContent()||'[]');
 expect(requests.at(-1)).toMatchObject({operation:'combine',expectedRevision:2,input:{jobRevision:3,bookingId:'TEST-allocation',destinationId:'TEST-receiver',destinationUpdatedAt:'2026-12-10T15:00:00Z'}});
 expect(requests.at(-1).input.hours).toBeUndefined();
});

test('Combine is absent when the authoritative source/receiver eligibility is false',async({mount})=>{
 const view=await mount(<ProductionAllocationsHarness combineEligible={false}/>);
 await view.getByText('Schedule',{exact:true}).click();
 await expect(view.getByRole('button',{name:'Combine',exact:true})).toHaveCount(0);
 await expect(view.getByRole('button',{name:'Edit allocation'})).toBeVisible();
});
