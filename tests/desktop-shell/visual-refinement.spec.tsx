import { test, expect } from '@playwright/experimental-ct-react';
import { JobEditorWorkbenchHarness } from './JobEditorWorkbenchHarness';
import { CalendarStabilityHarness } from './CalendarStabilityHarness';
import { AppShell } from '@/components/app-shell/AppShell';
import { ProductionBoardView } from '@/components/ProductionBoardView';
import { normalizeProductionBoard } from '@/lib/production-board/normalize';
import fs from 'node:fs';
import { VisualCheckpointHarness } from './VisualCheckpointHarness';
import path from 'node:path';

for (const viewport of [{width:1440,height:900},{width:820,height:1180},{width:390,height:844}]) {
  for (const area of ['jobs','calendar','production','checkpoint']) {
    test(`visual ${area} ${viewport.width}`, async ({mount,page}) => {
      await page.setViewportSize(viewport);
      if(area==='checkpoint') await mount(<VisualCheckpointHarness/>);
      if(area==='jobs') await mount(<JobEditorWorkbenchHarness saved/>);
      if(area==='calendar') await mount(<AppShell navigation={[]}><CalendarStabilityHarness/></AppShell>);
      if(area==='production') {
        const board=normalizeProductionBoard([],[],[],{startDate:'2026-11-09',endDateExclusive:'2026-11-23',weeks:2,today:'2026-11-11'});
        await mount(<ProductionBoardView board={board} navigation={[]} presentation={{title:'Production Board',statusLabel:'Read only'}}/>);
      }
      await expect(page.locator('.app-shell').first()).toBeVisible();
      await expect.poll(()=>page.locator('.app-shell-brand img').first().evaluate((e:HTMLImageElement)=>e.complete&&e.naturalWidth>0)).toBe(true);
      const dir=path.resolve('docs/visual-refinement/screenshots',process.env.DOORGO_VISUAL_STAGE??'after');fs.mkdirSync(dir,{recursive:true});
      await page.screenshot({path:path.join(dir,`${area}-${viewport.width}.png`)});
    });
  }
}
