import {spawnSync} from 'node:child_process';
import {mkdtempSync,rmSync} from 'node:fs';
import {join} from 'node:path';
const out=mkdtempSync(join(process.cwd(),'.tmp-dg02-'));
try{
 for(const args of [['node_modules/typescript/bin/tsc','--target','es2022','--module','commonjs','--moduleResolution','node','--esModuleInterop','--skipLibCheck','--rootDir','.','--outDir',out,'lib/jobs/dg02-renumber-adapter.test.ts'],[join(out,'lib/jobs/dg02-renumber-adapter.test.js')]]){
  const result=spawnSync(process.execPath,args,{stdio:'inherit'});if(result.status!==0)throw new Error('DG-02 adapter verification failed');
 }
}finally{rmSync(out,{recursive:true,force:true});}
