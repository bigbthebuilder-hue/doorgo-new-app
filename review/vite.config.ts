import {defineConfig} from 'vite';
import path from 'node:path';
const root=process.cwd();
const at=(name:string)=>path.resolve(root,name);
export default defineConfig({root:at('review'),base:'/interface-review/',publicDir:false,resolve:{alias:[
 {find:'next/link',replacement:at('review/link-shim.tsx')},{find:'next/image',replacement:at('review/image-shim.tsx')},{find:'next/navigation',replacement:at('tests/desktop-shell/next-navigation-shim.ts')},{find:'server-only',replacement:at('tests/desktop-shell/server-only-shim.ts')},
 {find:/^@\/lib\/(?:calendar\/(?:calendar-item-actions|staff-away-actions|fulfillment-actions)|production-bookings\/calendar-production-actions)$/,replacement:at('tests/desktop-shell/calendar-permissions-actions-shim.ts')},
 {find:'@/lib/production-bookings/allocation-actions',replacement:at('tests/desktop-shell/allocation-actions-shim.ts')},
 {find:'@/lib/production-bookings/hour-review-actions',replacement:at('review/hour-actions-shim.ts')},
 {find:/^@\/lib\/jobs\/(saved-job-print-actions|work-order-send-actions)$/,replacement:at('tests/desktop-shell/saved-job-print-actions-shim.ts')},
 {find:'@/lib/jobs/job-intake-actions',replacement:at('tests/desktop-shell/job-intake-actions-shim.ts')},
 {find:'@/lib/manager/capacity-actions',replacement:at('review/admin-actions-shim.ts')},
 {find:'@/lib/manager/shop-time-actions',replacement:at('review/admin-actions-shim.ts')},
 {find:/^@\/lib\/(?:manager\/(?:capacity-exception-actions|sales-staff-actions)|admin\/users-actions)$/,replacement:at('review/admin-actions-shim.ts')},
 {find:'@',replacement:root}
]},build:{outDir:at('public/interface-review'),emptyOutDir:true,sourcemap:false}});
