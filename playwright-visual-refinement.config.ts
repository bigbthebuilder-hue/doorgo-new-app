import path from 'node:path';
import base from './playwright-calendar-permissions.config';
const vite=base.use.ctViteConfig;
const config = { ...base, testMatch: '**/visual-refinement.spec.tsx',use:{...base.use,ctViteConfig:{...vite,resolve:{alias:[{find:'@/lib/production-flow/checkpoint-actions',replacement:path.resolve('tests/desktop-shell/visual-checkpoint-actions-shim.ts')},...vite.resolve.alias]}}} };

export default config;
