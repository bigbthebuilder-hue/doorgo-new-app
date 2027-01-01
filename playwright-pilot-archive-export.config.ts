import os from 'node:os';
import path from 'node:path';
import { defineConfig, devices } from '@playwright/experimental-ct-react';

const root = path.join(os.tmpdir(), 'doorgo-pilot-archive-export');
export default defineConfig({
  testDir: './tests/pilot-archive-export',
  outputDir: path.join(root,'results'),
  reporter: [['list']],
  use: { ...devices['Desktop Chrome'], launchOptions: process.env.DOORGO_CHROMIUM_PATH ? {executablePath:process.env.DOORGO_CHROMIUM_PATH} : undefined,
    ctPort: 3128, ctCacheDir: path.join(root,'cache'), trace: 'retain-on-failure' },
});
