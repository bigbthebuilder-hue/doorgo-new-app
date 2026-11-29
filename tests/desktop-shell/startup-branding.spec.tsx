import { test, expect } from '@playwright/experimental-ct-react';
import { DoorGoStartup } from '@/components/brand/DoorGoStartup';
import { StartupRecoveryHarness } from './StartupRecoveryHarness';
for(const width of [1440,820,390]) test(`startup ${width}`,async({mount,page})=>{
 await page.setViewportSize({width,height:900});await mount(<DoorGoStartup/>);
 await expect(page.getByRole('status')).toHaveText('Starting DoorGo…');
 await expect(page.locator('.doorgo-startup')).toHaveAttribute('aria-busy','true');
 await expect(page.locator('.doorgo-startup')).not.toContainText('%');
 await expect.poll(()=>page.locator('img').evaluate((e:HTMLImageElement)=>e.complete&&e.naturalWidth>0)).toBe(true);
 await page.screenshot({path:`docs/visual-refinement/screenshots/after/startup-${width}.png`});
 await page.emulateMedia({reducedMotion:'reduce'});
 expect(await page.locator('.doorgo-startup-track').evaluate(e=>getComputedStyle(e,'::after').animationName)).toBe('none');
});
test('startup recovery replaces failure and does not expose internal diagnostics',async({mount,page})=>{
 await mount(<StartupRecoveryHarness/>);await expect(page.getByText('DoorGo couldn’t load')).toBeVisible();
 await expect(page.locator('.doorgo-startup-track')).toHaveCount(0);
 await expect(page.getByText('Private diagnostic')).toHaveCount(0);
 await page.getByRole('button',{name:'Try again'}).click();await expect(page.getByText('Recovered route')).toBeVisible();
 await expect(page.locator('.doorgo-startup')).toHaveCount(0);
});
