import base from './playwright-desktop-shell.config';
import path from 'node:path';
import os from 'node:os';
import {defineConfig} from '@playwright/experimental-ct-react';
const prior=base.use?.ctViteConfig as {resolve?:{alias?:{find:string|RegExp;replacement:string}[]}};
export default defineConfig({...base,testMatch:'production-allocations.spec.tsx',use:{...base.use,ctPort:3131,ctCacheDir:path.join(os.tmpdir(),'doorgo-production-allocations-ct'),ctViteConfig:{...prior,resolve:{...prior.resolve,alias:[{find:'@/lib/production-bookings/allocation-actions',replacement:path.resolve('tests/desktop-shell/allocation-actions-shim.ts')},...(prior.resolve?.alias??[])]}}}});
