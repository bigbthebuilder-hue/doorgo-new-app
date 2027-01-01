import path from 'node:path';
import base from './playwright-calendar-permissions.config';
const vite = base.use?.ctViteConfig;
const aliases = typeof vite === 'object' && Array.isArray(vite.resolve?.alias) ? vite.resolve.alias : [];
export default {
  ...base, testMatch: '**/calendar-salesperson-layers.spec.tsx',
  use: { ...base.use, ctViteConfig: { ...vite, resolve: { alias: [
    {find: /^@\/lib\/(?:calendar\/(?:calendar-item-actions|staff-away-actions|fulfillment-actions)|production-bookings\/(?:calendar-production-actions|allocation-actions))$/,replacement:path.resolve('tests/desktop-shell/calendar-salesperson-actions-shim.ts')},
    ...aliases
  ] } } },
};
