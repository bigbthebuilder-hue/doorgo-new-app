import os from 'node:os';
import path from 'node:path';
import base from './playwright-desktop-shell.config';

const baseVite = base.use?.ctViteConfig;
if (typeof baseVite === 'function') throw new Error('Review async base Vite configuration before extending this harness.');
const aliases = baseVite?.resolve?.alias;
if (aliases && !Array.isArray(aliases)) throw new Error('Review non-array base aliases before extending this harness.');

const cacheRun = process.env.DOORGO_FINAL_SAVE_CACHE_RUN ?? 'manual-provider-tree-v2';
if (!/^[a-zA-Z0-9-]+$/.test(cacheRun)) throw new Error('Invalid final-save test cache identity.');

const config = {
  ...base,
  testMatch: ['**/final-job-save.spec.tsx'],
  use: {
    ...base.use,
    ctPort: 3126,
    ctViteConfig: {
      ...baseVite,
      resolve: { alias: [
        // Provider and hooks must resolve to one module, including Windows relative/@ paths.
        { find: /^.*[/\\]UnsavedChangesGuard(?:\.tsx)?$/, replacement: path.resolve('components/app-shell/UnsavedChangesGuard.tsx') },
        { find: '@/lib/calendar/fulfillment-actions', replacement: path.resolve('tests/desktop-shell/calendar-permissions-actions-shim.ts') },
        ...(aliases ?? []),
      ] },
    },
    ctCacheDir: path.join(os.tmpdir(), 'doorgo-final-job-save-tests', cacheRun),
  },
};

export default config;
