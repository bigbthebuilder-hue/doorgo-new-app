import {test,expect} from '@playwright/experimental-ct-react';
import {PermissionContrastHarness} from './PermissionContrastHarness';
import {SlabSizingHarness} from './SlabSizingHarness';
import {defaultDoorLine} from '../../lib/jobs/door-line-contract';
test('modified selected permission has dark text on purple and clears when saved or restored',async({mount,page})=>{
 const view=await mount(<PermissionContrastHarness/>);const use=view.getByRole('radio',{name:'use',exact:true});
 await use.check();await expect(use).toHaveAttribute('data-admin-modified','');
 const label=use.locator('..');
 await expect(label).toHaveCSS('color','rgb(73, 50, 100)');await expect(label).toHaveCSS('background-color','rgb(243, 237, 251)');
 await view.getByRole('radio',{name:'none',exact:true}).check();await expect(use).not.toHaveAttribute('data-admin-modified','');
 await use.check();await view.getByRole('button',{name:'Save',exact:true}).click();await expect(use).not.toHaveAttribute('data-admin-modified','');
 await expect(label).toHaveCSS('color','rgb(255, 255, 255)');
 await page.keyboard.press('Tab');
});
for(const width of [390,768,1600])test(`optional sizing and notes use available width at ${width}`,async({mount,page})=>{
 await page.setViewportSize({width,height:1000});
 const view=await mount(<SlabSizingHarness line={{...defaultDoorLine('Interior'),lineId:'sizing',lineIndex:1,doorType:'TEST layout'}}/>);
 if(width===768)await view.getByRole('button',{name:/Job Lines/}).click();
 await view.getByRole('button',{name:'Edit',exact:true}).click();const pane=view.locator('#door-input-pane');
 await pane.getByRole('switch',{name:'Fit to RO',exact:true}).click();
 const ro=pane.locator('.door-ro-dimensions');await expect(ro).toBeVisible();
 const w=await ro.getByLabel('RO Width, inches',{exact:true}).boundingBox(),h=await ro.getByLabel('RO Height, inches',{exact:true}).boundingBox();
 expect(w).not.toBeNull();expect(h).not.toBeNull();expect(Math.abs(w!.y-h!.y)).toBeLessThan(1);
 const notes=await pane.getByRole('textbox',{name:'Line Notes'}).boundingBox();const region=await pane.locator('.door-notes-region').boundingBox();
 if(width>=768)expect(notes!.width).toBeGreaterThan((await pane.boundingBox())!.width*.85);
 else expect(notes!.width).toBeGreaterThan(region!.width*.85);
 expect(await pane.evaluate(n=>n.scrollWidth<=n.clientWidth+2)).toBe(true);
});
