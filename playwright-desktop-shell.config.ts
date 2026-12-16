import os from 'node:os';
import path from 'node:path';
import { defineConfig, devices } from '@playwright/experimental-ct-react';

const artifactRoot = path.join(os.tmpdir(), 'doorgo-desktop-shell-tests');

export default defineConfig({
  testDir: './tests/desktop-shell',
  outputDir: path.join(artifactRoot, 'results'),
  reporter: [['list']],
  use: { ...devices['Desktop Chrome'], launchOptions: process.env.DOORGO_CHROMIUM_PATH ? { executablePath: process.env.DOORGO_CHROMIUM_PATH } : undefined, ctPort: 3120, ctCacheDir: path.join(artifactRoot, 'cache-fixed-workbench'), screenshot: 'only-on-failure', trace: 'retain-on-failure', ctViteConfig: { publicDir: path.resolve('public'), resolve: { alias: [
    { find: '@/lib/calendar/calendar-item-actions', replacement: path.resolve('tests/desktop-shell/calendar-note-actions-shim.ts') },
    { find: '@/lib/jobs/saved-job-print-actions', replacement: path.resolve('tests/desktop-shell/saved-job-print-actions-shim.ts') },
    { find: '@/lib/jobs/work-order-send-actions', replacement: path.resolve('tests/desktop-shell/saved-job-print-actions-shim.ts') },
    { find: '@/lib/production-bookings/hour-review-actions', replacement: path.resolve('tests/desktop-shell/hour-review-actions-shim.ts') },
    { find: '@/lib/jobs/production-association-actions', replacement: path.resolve('tests/desktop-shell/production-association-shim.ts') },
    { find: '@/lib/jobs/job-intake-actions', replacement: path.resolve('tests/desktop-shell/job-intake-actions-shim.ts') },
    { find: 'next/navigation', replacement: path.resolve('tests/desktop-shell/next-navigation-shim.ts') },
    { find: 'server-only', replacement: path.resolve('tests/desktop-shell/server-only-shim.ts') },
  ] } } },
});
