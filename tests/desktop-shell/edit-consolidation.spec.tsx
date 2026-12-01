import { test, expect } from '@playwright/experimental-ct-react';
import { EditConsolidationHarness } from './EditConsolidationHarness';
import { defaultDoorLine, normalizeDoorLineInput } from '../../lib/jobs/door-line-contract';
import type { DoorLineInput } from '../../lib/jobs/job-intake-types';

// Desktop acceptance: <=1440px intentionally switches to a single visible pane.
test.use({ viewport: { width: 1600, height: 900 } });
const doors = (): DoorLineInput[] => [
  {...defaultDoorLine('Interior'),lineId:'first',lineIndex:1,lineStatus:'Active' as const,doorType:'Shaker',productCode:'MATCH',qty:2,individualDoorIds:['A','B','Old']},
  {...defaultDoorLine('Interior'),lineId:'second',lineIndex:2,lineStatus:'Active' as const,doorType:'Other',productCode:'MATCH',qty:2,individualDoorIds:['C','D']},
].map(line => {
  const checked = normalizeDoorLineInput(line);
  if (!checked.ok) throw new Error('Invalid synthetic editor fixture');
  return { ...line, ...checked.value };
});
test('whole-line edit consolidates quantities and IDs through the actual Update Door action', async ({mount}) => {
  const component = await mount(<EditConsolidationHarness initial={doors()}/>);
  await expect(component.locator('#job-lines-pane')).toBeVisible();
  await component.locator('article').nth(1).getByRole('button',{name:'Edit',exact:true}).click();
  await component.getByRole('textbox',{name:'Door Type',exact:true}).fill('Shaker');
  await component.getByRole('button',{name:'Update Door',exact:true}).click();
  await expect(component.locator('article')).toHaveCount(1);
  const saved = JSON.parse(await component.getByTestId('lines').textContent() || '[]');
  expect(saved[0].qty).toBe(4); expect(saved[0].individualDoorIds).toEqual(['A','B','C','D','Old']);
  expect(saved[1].lineStatus).toBe('Merged');
  await component.unmount();
  const reopened = await mount(<EditConsolidationHarness initial={saved}/>);
  await expect(reopened.locator('article')).toHaveCount(1);
  await expect(reopened.locator('article > p').filter({hasText:/^Qty 4 · Est\. shop hours:/})).toBeVisible();
});
test('individual swing correction separates and restoring it consolidates again', async ({mount}) => {
  const component = await mount(<EditConsolidationHarness initial={[doors()[0]]}/>);
  await expect(component.locator('#job-lines-pane')).toBeVisible();
  await component.getByText('Individual Door IDs',{exact:true}).click();
  await component.getByRole('button',{name:'Edit individual door',exact:true}).click();
  await component.getByRole('button',{name:'Separate door for correction',exact:true}).click();
  await component.getByRole('combobox',{name:'Swing',exact:true}).selectOption('RH');
  await component.getByRole('button',{name:'Update Door',exact:true}).click();
  await expect(component.locator('article')).toHaveCount(2);
  await component.locator('article').nth(1).getByRole('button',{name:'Edit',exact:true}).click();
  await component.getByRole('combobox',{name:'Swing',exact:true}).selectOption('LH');
  await component.getByRole('button',{name:'Update Door',exact:true}).click();
  await expect(component.locator('article')).toHaveCount(1);
  const saved = JSON.parse(await component.getByTestId('lines').textContent() || '[]');
  expect(saved[0].qty).toBe(2); expect(saved[0].individualDoorIds.slice(0,2)).toEqual(['B','A']);
  expect(saved[0].individualDoorIds.slice(2)).toEqual(['Old','A']);
});
