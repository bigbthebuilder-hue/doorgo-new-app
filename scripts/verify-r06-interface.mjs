import {chromium} from 'playwright';
import assert from 'node:assert/strict';
import fs from 'node:fs';
const out='docs/releases/r06-interface';fs.mkdirSync(`${out}/screenshots`,{recursive:true});
const browser=await chromium.launch({executablePath:process.env.DOORGO_CHROMIUM_PATH||'/usr/bin/chromium',headless:true,args:['--no-sandbox']});
const page=await browser.newPage({viewport:{width:1365,height:768}});
const base=process.env.DOORGO_REVIEW_URL||'http://127.0.0.1:4173/interface-review/index.html';
const results=[];
async function check(name,fn){try{await fn();results.push({name,pass:true});}catch(e){results.push({name,pass:false,error:String(e)});console.error(name,e.message);} }
const open=screen=>page.goto(`${base}?screen=${screen}`);
const shot=name=>page.screenshot({path:`${out}/screenshots/${name}.png`});
await check('Desktop create window moves; search remains usable',async()=>{
 await open('calendar');await page.locator('.calendar-week-group .calendar-day-header button').first().click().catch(async()=>page.getByRole('button',{name:'+ Add',exact:true}).last().click());
 const panel=page.locator('.calendar-quick-add');await panel.waitFor();const box=await panel.boundingBox();
 await page.mouse.move(box.x+80,box.y+17);await page.mouse.down();await page.mouse.move(box.x+200,box.y+57,{steps:5});await page.mouse.up();
 const moved=await panel.boundingBox();assert.ok(moved.x-box.x>80);await page.getByRole('button',{name:'Production',exact:true}).click();
 const input=page.getByRole('combobox',{name:'Find job / Sales Order',exact:true});await input.fill('Linked');await page.getByRole('option').waitFor();assert.equal(await input.inputValue(),'Linked');await shot('desktop-booking-search');await page.getByRole('option').click();assert.equal(await page.getByLabel('Name *',{exact:true}).inputValue(),'Linked customer');
});
await check('Desktop edit window moves and controls work',async()=>{
 await open('calendar');await page.locator('.calendar-production-card').first().click();await page.getByRole('button',{name:'Edit',exact:true}).click();
 const panel=page.locator('form.calendar-quick-add');await panel.waitFor();await page.getByLabel('Name *',{exact:true}).waitFor();const box=await panel.boundingBox();
 await page.mouse.move(box.x+70,box.y+17);await page.mouse.down();await page.mouse.move(box.x-40,box.y+50,{steps:5});await page.mouse.up();const moved=await panel.boundingBox();assert.ok(Math.abs(moved.x-box.x)>50);await shot('desktop-edit-dragged');await page.getByRole('button',{name:'Cancel',exact:true}).click();assert.equal(await panel.count(),0);
});
for(const [width,height] of [[1365,768],[1280,600],[768,1024],[390,844],[320,720]]){
 await page.setViewportSize({width,height});
 for(const screen of ['job','glass','capacity','labels'])await check(`${screen} fits ${width}x${height}`,async()=>{
  await open(screen);await page.locator('#root').waitFor();await page.waitForTimeout(200);
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1));await shot(`${screen}-${width}x${height}`);
  if(screen==='job'&&width>=768){
   const pane=page.locator('.door-input-pane');const b=await pane.boundingBox();assert.ok(b&&b.height>80&&b.y+b.height<=height+1);
   assert.equal(await page.evaluate(()=>document.documentElement.scrollHeight<=innerHeight+1),true);
   await pane.evaluate(n=>n.scrollTop=n.scrollHeight);assert.ok(await pane.evaluate(n=>n.scrollTop>0));
   await page.getByRole('button',{name:'Job Lines (2)',exact:true}).click();await shot(`job-lines-${width}`);
  }
  if(screen==='labels'){
   await page.getByRole('button',{name:'Print 24 labels',exact:true}).waitFor();const frame=page.frameLocator('iframe');await frame.locator('article').first().waitFor();assert.equal(await frame.locator('article').count(),24);
   const fit=await frame.locator('article').first().evaluate(e=>{const b=e.getBoundingClientRect();return {bottom:b.bottom,width:b.width,height:innerHeight}});assert.ok(fit.bottom<=fit.height+1);
   await page.getByRole('button',{name:'Back to Job',exact:true}).click();assert.equal(await page.locator('dialog[open]').count(),0);
  }
 });
}
await page.setViewportSize({width:1365,height:768});
await check('Staff drafts permit empty/zero; quantity and hours drafts retain emptiness',async()=>{
 await open('capacity');await page.getByRole('button',{name:'Add Staff',exact:true}).click();const input=page.getByLabel('Monday scheduled hours',{exact:true});await input.fill('');assert.equal(await input.inputValue(),'');assert.equal(await input.evaluate(n=>n.validity.valid),false);await input.fill('0');assert.equal(await input.inputValue(),'0');await input.fill('8');await shot('staff-numeric-draft');
 await open('job');const qty=page.getByLabel('Quantity',{exact:true});await qty.fill('');assert.equal(await qty.inputValue(),'');await qty.fill('2');const hours=page.getByLabel('Shop Hours',{exact:true});await hours.fill('');assert.equal(await hours.inputValue(),'');await hours.fill('0');assert.equal(await hours.inputValue(),'0');
});
await browser.close();fs.writeFileSync(`${out}/verification.json`,JSON.stringify(results,null,2));console.log(JSON.stringify(results,null,2));if(results.some(r=>!r.pass))process.exitCode=1;
