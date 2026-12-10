import {test,expect} from '@playwright/experimental-ct-react';
import {ProductionAllocationsHarness} from './ProductionAllocationsHarness';
test('split uses exact versions and concise potential-carry acknowledgement',async({mount})=>{
 const view=await mount(<ProductionAllocationsHarness/>);
 await expect(view.getByText('4/11h · 7h completed · 4h outstanding · Started',{exact:true})).toBeVisible();
 await view.getByRole('button',{name:'Split',exact:true}).click();
 await view.getByRole('spinbutton').fill('2');await view.getByRole('button',{name:'Apply',exact:true}).click();
 await expect(view.getByRole('alert')).toContainText('Potential overlap');
 await view.getByRole('checkbox',{name:/These affected hours/}).check();await view.getByRole('button',{name:'Apply',exact:true}).click();
 const requests=JSON.parse(await view.getByTestId('allocation-requests').textContent()||'[]');
 expect(requests.at(-1).expectedRevision).toBe(2);expect(requests.at(-1).input.jobRevision).toBe(3);
 expect(requests.at(-1).input.hours).toBe(2);expect(requests.at(-1).input.carryAcknowledgements).toEqual(['TEST-checkpoint:1']);
 expect(requests.at(-1).commandId).toBe(requests.at(-2).commandId);
});
