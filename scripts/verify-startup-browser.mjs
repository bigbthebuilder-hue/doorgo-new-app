import {spawn} from 'node:child_process';
import {chromium} from 'playwright';
import assert from 'node:assert/strict';
import fs from 'node:fs';
const port=3102,base=`http://127.0.0.1:${port}`;
const server=spawn(process.execPath,['node_modules/next/dist/bin/next','start','--hostname','127.0.0.1','--port',String(port)],{env:{...process.env,NEXT_PUBLIC_SUPABASE_URL:'http://127.0.0.1:4401',NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY:'doorgo-isolated-test-key'},stdio:['ignore','pipe','pipe']});
let browser;
try {
 await new Promise((resolve,reject)=>{server.stdout.on('data',b=>{if(b.toString().includes('Ready'))resolve();});server.on('exit',c=>reject(new Error(`Server exited ${c}`)));setTimeout(()=>reject(new Error('Server startup timeout')),20000).unref();});
 const response=await fetch(base+'/login');const html=await response.text();assert.equal(response.status,200);assert.ok(html.includes('Sign in to DoorGo'));assert.ok(html.includes('Starting DoorGo'),'Initial HTML must contain a streamed route fallback');
 browser=await chromium.launch({executablePath:process.env.DOORGO_CHROMIUM_PATH});const page=await browser.newPage();
 for(const width of [1440,820,390]){await page.setViewportSize({width,height:900});await page.goto(base+'/login');await page.getByRole('heading',{name:'Sign in to DoorGo'}).waitFor();assert.equal(await page.locator('.doorgo-startup').count(),0);assert.equal(await page.locator('img').first().evaluate(e=>e.complete&&e.naturalWidth>0),true);await page.screenshot({path:`docs/visual-refinement/screenshots/after/login-${width}.png`});}
 const manifest=await(await fetch(base+'/manifest.webmanifest')).json();
 for(const icon of manifest.icons){const r=await fetch(base+icon.src);assert.equal(r.status,200);assert.ok(r.headers.get('content-type').includes('image/'));}
 const ico=await fetch(base+'/favicon.ico');assert.equal(ico.status,200);
 await page.goto(base+'/production-checkpoints');await page.getByRole('heading',{name:'Sign in to DoorGo'}).waitFor();assert.ok(page.url().endsWith('/login'));
 fs.writeFileSync('docs/visual-refinement/startup-local-verification.json',JSON.stringify({build:'local production build',backend:'isolated unreachable localhost test configuration; no session or hosted service used',streamedFallbackInInitialHTML:true,removedAfterLoginRenders:true,protectedRouteRedirectPreserved:true,manifestIconsReachable:true,widths:[1440,820,390],authenticatedSessionRestoration:'not tested'},null,2)+'\n');
 console.log('Production build: streamed fallback, resolved login, protected redirect, icon URLs and manifest passed with isolated local configuration.');
}finally{await browser?.close();server.kill('SIGTERM');}
