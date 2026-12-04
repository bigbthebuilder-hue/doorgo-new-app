import { spawnSync } from 'node:child_process';
import { mkdtempSync, rmSync } from 'node:fs';
import { join } from 'node:path';
const out=mkdtempSync(join(process.cwd(),'.tmp-door-entry-'));
try {
 const run=args=>{const result=spawnSync(process.execPath,args,{stdio:'inherit'});if(result.status!==0)throw new Error('Door entry verification failed');};
 run(['node_modules/typescript/bin/tsc','--target','es2022','--module','commonjs','--moduleResolution','node','--esModuleInterop','--skipLibCheck','--outDir',out,'lib/jobs/door-entry-consolidation.test.ts','lib/jobs/door-label-reference.test.ts','lib/jobs/shop-time-rates.test.ts']);
 run([join(out,'jobs/door-entry-consolidation.test.js')]);
 run([join(out,'jobs/door-label-reference.test.js')]);
 run([join(out,'jobs/shop-time-rates.test.js')]);
} finally {rmSync(out,{recursive:true,force:true});}
