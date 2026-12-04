import { test, expect } from '@playwright/experimental-ct-react';
import { MobileJobIntakeHarness, mobileIntakeJob } from './MobileJobIntakeHarness';
import { defaultDoorLine } from '../../lib/jobs/door-line-contract';
import type { MobileIntakeFixture } from './job-intake-actions-shim';
import type { NativeDoorLine } from '../../lib/jobs/job-intake-types';
const navigation = [{ href: '/jobs', label: 'Jobs', icon: 'jobs' as const }, { href: '/calendar', label: 'Calendar', icon: 'schedule' as const }];
type FixtureGlobal = typeof globalThis & { mobileIntakeFixture: MobileIntakeFixture };

for (const width of [390, 1600]) test(`entry consolidation is acknowledged, style-specific and preserves IDs at ${width}`, async ({ mount, page }) => {
  await page.setViewportSize({ width, height: 844 });
  const job = mobileIntakeJob();
  job.lines = [{ ...job.lines[0], ...defaultDoorLine('Interior'), doorType: 'Existing different style', qty: 1, individualDoorIds: [], doorId: 'Existing' } as NativeDoorLine];
  await page.evaluate(job => { (globalThis as FixtureGlobal).mobileIntakeFixture = { job, calls: 0, requests: [], delay: 400 }; }, job);
  const component = await mount(<MobileJobIntakeHarness job={job} navigation={navigation}/>);
  const pane = component.locator('#door-input-pane');
  await pane.getByRole('textbox', { name: 'Door Type', exact: true }).fill('Shaker');
  const id = pane.getByRole('textbox', { name: 'Door ID', exact: true });
  if (width === 390) {
    await id.fill('Bedroom 1'); await id.press('Enter');
    await expect(id).not.toBeFocused();
    expect(await page.evaluate(() => (globalThis as FixtureGlobal).mobileIntakeFixture.calls)).toBe(0);
  } else await id.fill('Bedroom 1');
  const add = pane.getByRole('button', { name: width === 390 ? 'Add Door & Next' : 'Add Door', exact: true });
  await add.click();
  await expect(component.getByRole('status').filter({hasText:'Bedroom 1 · New door added'})).toBeVisible();
  await expect(pane.getByRole('textbox', { name: 'Door Type', exact: true })).toHaveValue('Shaker');
  await expect(id).toHaveValue('');
  if (width === 390) { await expect(component.getByRole('status').filter({hasText:'Bedroom 1 · New door added'})).toHaveCSS('opacity','1'); await page.screenshot({ path: test.info().outputPath('new-line-toast.png'), fullPage: true }); }
  await id.fill('Bedroom 3');
  await add.click();
  await expect(component.getByRole('status').filter({hasText:'Bedroom 3 · Qty 1 → 2'})).toBeVisible();
  if (width === 390) {
    await expect(component.getByRole('status').filter({hasText:'Bedroom 3 · Qty 1 → 2'})).toHaveCSS('opacity','1');
    await page.screenshot({ path: test.info().outputPath('merged-line-toast.png'), fullPage: true });
    const saved = await page.evaluate(() => (globalThis as FixtureGlobal).mobileIntakeFixture.job);
    expect(saved.lines).toHaveLength(2);
    expect(saved.lines[1].individualDoorIds).toEqual(['Bedroom 1', 'Bedroom 3']);
    await component.getByRole('button', { name: /Job Lines/ }).click();
    await page.screenshot({ path: test.info().outputPath('compact-job-lines.png'), fullPage: true });
    await component.getByRole('button', { name: 'Open navigation', exact: true }).click();
    await expect(component.getByRole('dialog', { name: 'DoorGo navigation' })).toBeVisible();
    await expect(component.getByRole('dialog').getByRole('link', { name: 'Calendar', exact: true })).toBeVisible();
    await page.screenshot({ path: test.info().outputPath('hamburger-navigation.png'), fullPage: true });
  }
});

for (const kind of ['interior', 'double', 'exterior', 'glass', 'rip'] as const) test(`phone review ${kind}`, async ({ mount, page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  const job = mobileIntakeJob();
  const interior = kind !== 'exterior' && kind !== 'glass';
  job.lines = [{ ...job.lines[0], ...defaultDoorLine(interior ? 'Interior' : 'Exterior'), doorType: interior ? 'Smooth shaker' : 'Fibreglass 3 lite', individualDoorIds: [], qty: 1 } as NativeDoorLine];
  await page.evaluate(job => { (globalThis as FixtureGlobal).mobileIntakeFixture = { job, calls: 0, requests: [] }; }, job);
  const component = await mount(<MobileJobIntakeHarness job={job} navigation={navigation}/>);
  const pane = component.locator('#door-input-pane');
  await pane.getByRole('textbox', { name: 'Door Type', exact: true }).fill(interior ? 'Smooth shaker' : 'Fibreglass 3 lite');
  if (kind === 'double') {
    await pane.getByRole('combobox', { name: 'Configuration', exact: true }).selectOption('DD');
    await expect(pane.getByRole('combobox', { name: 'Prep', exact: true })).toHaveValue('NO');
  }
  if (kind === 'glass') await pane.getByRole('combobox', { name: 'Configuration', exact: true }).selectOption('With Glass');
  if (kind === 'rip') {
    await pane.getByRole('combobox', { name: 'Jamb Width', exact: true }).selectOption('RIP');
    await pane.getByRole('textbox', { name: 'Rip to', exact: true }).fill('5 3/8');
  }
  expect(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth)).toBe(true);
  await page.screenshot({ path: test.info().outputPath(`phone-${kind}.png`), fullPage: true });
});

test('tablet keeps sidebar and landscape editing', async ({ mount, page }) => {
  await page.setViewportSize({ width: 1024, height: 768 });
  const component = await mount(<MobileJobIntakeHarness job={mobileIntakeJob()} navigation={navigation}/>);
  await expect(component.locator('.app-shell-sidebar')).toBeVisible();
  await expect(component.getByRole('button', { name: 'Open navigation', exact: true })).not.toBeVisible();
  await expect(component.locator('#door-input-pane')).toBeVisible();
});

test('identified-copy removal and separation save atomically, retain input on failure and edit the separated copy', async ({ mount, page }) => {
  await page.setViewportSize({width:390,height:844});
  const job=mobileIntakeJob();
  await page.evaluate(job=>{(globalThis as FixtureGlobal).mobileIntakeFixture={job,calls:0,requests:[],failNext:true};},job);
  const component=await mount(<MobileJobIntakeHarness job={job}/>);
  await component.getByRole('button',{name:'Job Lines (2)',exact:true}).click();
  const card=component.locator('.job-line-card').first();
  await card.getByRole('button',{name:'Decrease quantity for A',exact:true}).click();
  const dialog=component.getByRole('dialog',{name:'Remove a door',exact:true});
  await dialog.getByRole('combobox',{name:'Which door?'}).selectOption('1');
  await dialog.getByRole('button',{name:'Remove a door',exact:true}).click();
  await expect(component.getByText('Fixture save failed. Input retained.',{exact:true})).toBeVisible();
  let fixture=await page.evaluate(()=>(globalThis as FixtureGlobal).mobileIntakeFixture);
  expect(fixture.job.lines[0].qty).toBe(2);
  expect(fixture.job.lines[0].individualDoorIds).toEqual(['A-1','A-2','Retained']);
  expect(fixture.requests[0].labelChanges?.[0].changes.individualDoorIds?.expected).toEqual(['A-1','A-2','Retained']);
  await dialog.getByRole('button',{name:'Remove a door',exact:true}).click();
  await expect(dialog).not.toBeVisible();
  fixture=await page.evaluate(()=>(globalThis as FixtureGlobal).mobileIntakeFixture);
  expect(fixture.job.lines[0].qty).toBe(1);
  expect(fixture.job.lines[0].individualDoorIds).toEqual(['A-1','Retained','A-2']);
  // Separate a selected copy from the other multi-copy fixture and enter its editor.
  await component.unmount();
  job.lines[1].qty=2; job.lines[1].individualDoorIds=['B-1','B-2'];
  await page.evaluate(job=>{(globalThis as FixtureGlobal).mobileIntakeFixture={job,calls:0,requests:[]};},job);
  const again=await mount(<MobileJobIntakeHarness job={job}/>);
  await again.getByRole('button',{name:'Job Lines (2)',exact:true}).click();
  const secondCard=again.locator('.job-line-card').nth(1);
  await secondCard.locator('summary').filter({hasText:/^Identifiers & details/}).click();
  await secondCard.getByText('Individual Door IDs',{exact:true}).click();
  await secondCard.getByRole('button',{name:'Edit individual door',exact:true}).click();
  const splitDialog=again.getByRole('dialog',{name:'Separate door for correction',exact:true});
  await splitDialog.getByRole('combobox',{name:'Which door?'}).selectOption('1');
  await splitDialog.getByRole('button',{name:'Separate door for correction',exact:true}).click();
  await expect(splitDialog).not.toBeVisible();
  await expect(again.locator('#door-input-pane').getByRole('textbox',{name:'Door ID',exact:true})).toHaveValue('B-2');
  fixture=await page.evaluate(()=>(globalThis as FixtureGlobal).mobileIntakeFixture);
  expect(fixture.job.lines).toHaveLength(3); expect(fixture.job.lines[1].qty).toBe(1);
  expect(fixture.job.lines[2].doorId).toBe('B-2');
});
