import os from 'node:os';
import path from 'node:path';
import base from './playwright-final-job-save.config';
export default {...base,testMatch:['**/selling-price.spec.tsx'],outputDir:path.join(os.tmpdir(),'doorgo-selling-price-browser-results'),use:{...base.use,ctPort:3134,ctCacheDir:path.join(os.tmpdir(),'doorgo-selling-price-browser-cache-v1')}};
