import { expect, test } from '@playwright/experimental-ct-react';
import { CalendarSalespersonLayersHarness } from './CalendarSalespersonLayersHarness';

test('empty roster, legacy preferences, rename, inactive production and independent operational layers', async ({mount,page})=>{
  await page.setViewportSize({width:1400,height:900});
  await page.evaluate(()=>{
    localStorage.setItem('doorgo.calendar.visible-layers.v1:fictional-roster-test',JSON.stringify(['production:alex','production:unassigned','fulfillment:delivery','fulfillment:pickup','other:notes']));
    localStorage.setItem('doorgo.calendar.layer-colors.v1:fictional-roster-test',JSON.stringify({'production:alex':'purple','production:blair':'teal'}));
  });
  let component=await mount(<CalendarSalespersonLayersHarness/>);
  await component.getByRole('button',{name:'Layers',exact:true}).click();
  await expect(component.getByRole('checkbox',{name:'Alex',exact:true})).toBeChecked();
  await expect(component.getByRole('checkbox',{name:'Blair',exact:true})).not.toBeChecked();
  await expect(component.getByRole('checkbox',{name:'Unassigned',exact:true})).toBeChecked();
  await expect(component.getByRole('button',{name:'Alex color: Purple'})).toBeVisible();
  await expect(component.getByRole('button',{name:'Blair color: Teal'})).toBeVisible();
  await expect.poll(()=>page.evaluate(()=>JSON.parse(localStorage.getItem('doorgo.calendar.layers.v2:fictional-roster-test')??'{}').colors?.['production-staff:aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'])).toBe('purple');
  await component.unmount();
  component=await mount(<CalendarSalespersonLayersHarness filled renamed/>);
  await component.getByRole('button',{name:'Layers',exact:true}).click();
  await expect(component.getByRole('checkbox',{name:'Avery',exact:true})).toBeChecked();
  await expect(component.getByRole('button',{name:'Avery color: Purple'})).toBeVisible();
  await expect(component.getByRole('checkbox',{name:'Blair',exact:true})).not.toBeChecked();
  await expect(component.locator('[data-booking-id="alex-booking"]')).toBeVisible();
  await expect(component.locator('[data-booking-id="former-booking"]')).toHaveCount(0);
  await component.getByRole('checkbox',{name:'Blair',exact:true}).check();
  await expect(component.locator('[data-booking-id="former-booking"]')).toBeVisible();
  await expect(component.locator('[data-booking-id="unassigned-booking"]')).toBeVisible();
  await component.getByRole('checkbox',{name:'Former Name',exact:true}).check();
  await expect(component.locator('[data-booking-id="historical-name"]')).toBeVisible();
  await component.getByRole('checkbox',{name:'Avery',exact:true}).uncheck();
  await expect(component.locator('[data-booking-id="alex-booking"]')).toHaveCount(0);
  for(const kind of ['delivery','customer_pickup','note']){
    await expect(component.locator(`[data-booking-id="item:${kind}"]`)).toBeVisible();
  }
});
