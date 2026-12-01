import os from 'node:os';
import path from 'node:path';
import base from './playwright-desktop-shell.config';

const baseVite = base.use?.ctViteConfig;
if (typeof baseVite === 'function') throw new Error('Review async base Vite configuration before extending this harness.');
const aliases = baseVite?.resolve?.alias;
if (aliases && !Array.isArray(aliases)) throw new Error('Review non-array base aliases before extending this harness.');

const config = {
  ...base,
  testMatch: ['**/final-job-save.spec.tsx'],
  use: {
    ...base.use,
    ctPort: 3126,
    ctViteConfig: {
      ...baseVite,
      resolve: { alias: [
        { find: '@/lib/calendar/fulfillment-actions', replacement: path.resolve('tests/desktop-shell/calendar-permissions-actions-shim.ts') },
        ...(aliases ?? []),
      ] },
    },
    ctCacheDir: path.join(os.tmpdir(), 'doorgo-final-job-save-tests', 'cache'),
  },
};

export default config;
