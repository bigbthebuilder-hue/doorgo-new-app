import { expect, test } from '@playwright/experimental-ct-react';
import { AppShell } from '@/components/app-shell/AppShell';

for (const width of [1440, 768, 390, 320]) {
  test(`release version is readable in navigation at ${width}px`, async ({ mount, page }) => {
    await page.setViewportSize({ width, height: 900 });
    const shell = await mount(<AppShell navigation={[]}><p>Workspace</p></AppShell>);
    if (width <= 640) await shell.getByRole('button', { name: 'Open navigation' }).click();
    const version = shell.locator(width <= 640 ? '.phone-navigation-dialog .app-shell-version' : '.app-shell-sidebar .app-shell-version');
    await expect(version).toBeVisible();
    await expect(version).toHaveText('v1.0.0-rc.1');
    expect(await version.evaluate(node => node.scrollWidth <= node.clientWidth)).toBe(true);
    if (width <= 640) {
      await shell.getByRole('button', { name: 'Close navigation' }).click();
      await expect(version).not.toBeVisible();
    }
  });
}
