import {test,expect} from '@playwright/experimental-ct-react';
import {PhoneCalendarHarness} from './PhoneCalendarHarness';
import fs from 'node:fs';
const reviewRoot=process.env.DOORGO_PHONE_REVIEW_ROOT??'docs/mc01';
const out=reviewRoot+'/screenshots';
async function jump(page:import('playwright/test').Page,date:string){await page.getByRole('button',{name:/^Choose date:/}).click();await page.getByLabel('Jump to date',{exact:true}).fill(date);}
test.beforeEach(async({page})=>{await page.route('**/api/calendar/window?*',route=>route.fulfill({status:503,body:'{}'}));});
for(const [name,width,height,touch] of [['android',360,800,true],['iphone',390,844,true],['phone-landscape',844,390,true],['tablet-portrait',768,1024,true],['tablet-landscape',1024,768,true],['desktop',1440,900,false]] as const){
 test(`presentation ${name}`,async({mount,page})=>{await page.setViewportSize({width,height});if(touch)await page.emulateMedia({reducedMotion:'reduce'});await mount(<PhoneCalendarHarness/>);
 await page.unroute('**/api/calendar/window?*');await page.route('**/api/calendar/window?*',async route=>route.fulfill({json:{board:JSON.parse(await page.getByTestId('phone-board').textContent()??'{}')}}));await page.evaluate(()=>window.dispatchEvent(new Event('focus')));await expect(page.locator('.calendar-refresh-status')).toHaveAttribute('data-state','current');
 if(width<600 || name==='phone-landscape'){await expect(page.locator('.phone-calendar-tools')).toBeVisible();await expect(page.getByRole('region',{name:'Daily Calendar',exact:true})).toBeVisible();await expect(page.locator('.phone-calendar-row')).toHaveCount(26);expect(await page.locator('.phone-calendar-row').first().evaluate(e=>e.getBoundingClientRect().height)).toBeLessThanOrEqual(44);expect(await page.locator('.phone-calendar [draggable=true]').count()).toBe(0);}else{await expect(page.locator('.calendar-stream')).toBeVisible();}expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBe(true);fs.mkdirSync(out,{recursive:true});if(width<600 || name==='phone-landscape') {
 const metrics=await page.locator('.phone-calendar-schedule').evaluate(el=>{const box=el.getBoundingClientRect();return {scheduleTop:box.top,scheduleHeight:box.height,fullyVisibleBookings:[...el.querySelectorAll('.phone-calendar-row')].filter(row=>{const r=row.getBoundingClientRect();return r.top>=box.top&&r.bottom<=box.bottom;}).length};});
 const stage=process.env.MC01_HEADER_STAGE??'after';fs.mkdirSync(`${reviewRoot}/header-${stage}`,{recursive:true});fs.writeFileSync(`${reviewRoot}/header-${stage}/${name}.json`,JSON.stringify({viewport:{width,height},...metrics},null,2));await page.screenshot({path:`${reviewRoot}/header-${stage}/${name}.png`});
 }
 await page.screenshot({path:`${out}/${name}.png`});});
}
test('selected day, empty day, month/year transitions and details retain scroll',async({mount,page})=>{
 await page.setViewportSize({width:390,height:844});await mount(<PhoneCalendarHarness/>);
 const schedule=page.locator('.phone-calendar-schedule');await expect(page.locator('.phone-calendar-row')).toHaveCount(26);
 await schedule.evaluate(e=>{e.scrollTop=280;e.dispatchEvent(new Event('scroll'));});const top=await schedule.evaluate(e=>e.scrollTop);
 await page.locator('.phone-calendar-row').filter({hasText:'Sample customer 9'}).click();await expect(page.getByLabel('Calendar job actions')).toBeVisible();await page.screenshot({path:`${out}/booking-details.png`});await page.getByRole('button',{name:'Close Calendar details'}).click();expect(await schedule.evaluate(e=>e.scrollTop)).toBe(top);
 await jump(page,'2026-12-31');await expect(schedule).toHaveAttribute('aria-label','Bookings for 2026-12-31');await page.getByRole('button',{name:'Next day',exact:true}).click();await expect(schedule).toHaveAttribute('aria-label','Bookings for 2027-01-01');await page.getByRole('button',{name:'Today',exact:true}).click();await expect(schedule).toHaveAttribute('aria-label','Bookings for 2026-11-11');
});
test('phone edit reuses capacity picker, reacts to hours, confirms dirty cancellation',async({mount,page})=>{
 await page.setViewportSize({width:390,height:844});await mount(<PhoneCalendarHarness/>);await page.locator('.phone-calendar-row').first().click();await page.getByRole('button',{name:'Edit',exact:true}).click();await expect(page.getByRole('form',{name:'Edit Production schedule'})).toBeVisible();await page.getByRole('button',{name:'Production date',exact:true}).click();await expect(page.locator('.job-date-capacity-marker[data-capacity=fits]')).not.toHaveCount(0);const picker=(await page.getByRole('dialog',{name:'Production date calendar'}).boundingBox())!;expect(picker.x).toBeGreaterThanOrEqual(8);expect(picker.x+picker.width).toBeLessThanOrEqual(382);await page.screenshot({path:`${out}/capacity-date-edit.png`});
 await page.getByRole('button',{name:/2026-10-07, Fits/}).click();
 await page.getByLabel('Shop Hours',{exact:false}).fill('6');
 await page.getByRole('button',{name:'Production date',exact:true}).click();await expect(page.locator('.job-date-capacity-marker[data-capacity=exceeds]')).not.toHaveCount(0);
 await page.getByRole('button',{name:/2026-10-08, Would exceed/}).click();
 page.once('dialog',dialog=>dialog.dismiss());await page.getByRole('button',{name:'Cancel',exact:true}).click();await expect(page.getByRole('form',{name:'Edit Production schedule'})).toBeVisible();
 await page.evaluate(()=>document.documentElement.setAttribute('data-fail-calendar','true'));await page.getByRole('button',{name:'Save',exact:true}).click();await expect(page.getByRole('alert')).toHaveText('Test save failed');await expect(page.getByRole('form',{name:'Edit Production schedule'})).toBeVisible();
 await page.evaluate(()=>document.documentElement.removeAttribute('data-fail-calendar'));await page.getByRole('button',{name:'Save',exact:true}).click();await expect(page.getByRole('form',{name:'Edit Production schedule'})).toHaveCount(0);await expect(page.locator('.phone-calendar-schedule')).toHaveAttribute('aria-label','Bookings for 2026-11-11');
});
test('view permission retains details and job access but prevents mutations',async({mount,page})=>{await page.setViewportSize({width:360,height:800});await mount(<PhoneCalendarHarness readOnly/>);await expect(page.locator('.phone-calendar-capacity button')).toBeDisabled();await page.locator('.phone-calendar-row').first().click();await expect(page.getByRole('button',{name:'Edit',exact:true})).toHaveCount(0);await expect(page.getByRole('button',{name:'Complete',exact:true})).toHaveCount(0);await expect(page.getByRole('link',{name:'Open Job'})).toBeVisible();});

test('swipes distinguish days, weeks and vertical movement',async({mount,page})=>{
 await page.setViewportSize({width:390,height:844});await mount(<PhoneCalendarHarness/>);await expect(page.locator('.phone-calendar-row')).toHaveCount(26);
 const swipe=async(selector:string,dx:number,dy:number)=>page.evaluate(({selector,dx,dy})=>{const el=document.querySelector(selector)!;const point=(x:number,y:number)=>new Touch({identifier:1,target:el,clientX:x,clientY:y});el.dispatchEvent(new TouchEvent('touchstart',{bubbles:true,touches:[point(250,400)]}));el.dispatchEvent(new TouchEvent('touchend',{bubbles:true,changedTouches:[point(250+dx,400+dy)]}));},{selector,dx,dy});
 await swipe('.phone-calendar-schedule',-90,3);await expect(page.locator('.phone-calendar-schedule')).toHaveAttribute('aria-label','Bookings for 2026-11-12');
 await swipe('.phone-calendar-week',-90,3);await expect(page.locator('.phone-calendar-schedule')).toHaveAttribute('aria-label','Bookings for 2026-11-19');
 await swipe('.phone-calendar-schedule',10,160);await expect(page.locator('.phone-calendar-schedule')).toHaveAttribute('aria-label','Bookings for 2026-11-19');
});
test('return from linked job and refresh retain selected date and row anchor',async({mount,page})=>{
 await page.setViewportSize({width:390,height:844});let view=await mount(<PhoneCalendarHarness/>);await expect(page.locator('.phone-calendar-row')).toHaveCount(26);
 const schedule=page.locator('.phone-calendar-schedule');await schedule.evaluate(el=>{el.scrollTop=330;el.dispatchEvent(new Event('scroll'));});const top=await schedule.evaluate(el=>el.scrollTop);
 await page.locator('.phone-calendar-row').filter({hasText:'Sample customer 10'}).click();await expect(page.getByRole('link',{name:'Open Job'})).toHaveAttribute('href',/returnTo=%2Fcalendar%3Fweek%3D2026-11-09/);
 await view.unmount();view=await mount(<PhoneCalendarHarness/>);await expect(page.locator('.phone-calendar-row')).toHaveCount(26);await expect.poll(()=>schedule.evaluate(el=>el.scrollTop)).toBe(top);
 const board=JSON.parse(await page.getByTestId('phone-board').textContent()??'{}');const day=board.days.find((d:{date:string})=>d.date==='2026-11-11');day.cards.unshift({...day.cards[0],bookingId:'remote-new',customer:'Incoming booking'});
 await page.unroute('**/api/calendar/window?*');await page.route('**/api/calendar/window?*',route=>route.fulfill({json:{board}}));await page.evaluate(()=>window.dispatchEvent(new Event('focus')));await expect(page.locator('.phone-calendar-row')).toHaveCount(27);await expect(schedule).toHaveAttribute('aria-label','Bookings for 2026-11-11');await expect.poll(()=>schedule.evaluate(el=>el.scrollTop)).toBe(top+44);
});
test('search selects the booking day and completion retains that day',async({mount,page})=>{
 await page.setViewportSize({width:390,height:844});await mount(<PhoneCalendarHarness/>);await jump(page,'2026-11-12');await page.getByRole('button',{name:'Search Calendar',exact:true}).click();await page.getByRole('combobox',{name:'Search by name or sales order'}).fill('Alder');await page.getByRole('option').filter({hasText:'Alder Homes'}).click();await expect(page.locator('.phone-calendar-schedule')).toHaveAttribute('aria-label','Bookings for 2026-11-11');await page.locator('.phone-calendar-row').first().click();await page.getByRole('button',{name:'Complete',exact:true}).click();await expect(page.locator('.phone-calendar-row').first()).toHaveAttribute('data-completed','true');await expect(page.locator('.phone-calendar-schedule')).toHaveAttribute('aria-label','Bookings for 2026-11-11');
});

test('phone creation and operational layers stay reachable without dragging',async({mount,page})=>{
 await page.setViewportSize({width:360,height:800});await mount(<PhoneCalendarHarness/>);await page.locator('.phone-calendar-capacity button').click();await expect(page.getByRole('dialog',{name:/Add to Nov 11/})).toBeVisible();await page.getByRole('button',{name:'Close Add picker'}).click();await page.locator('.phone-calendar-schedule').evaluate(el=>{el.scrollTop=el.scrollHeight;el.dispatchEvent(new Event('scroll'));});await page.locator('.phone-calendar-row').filter({hasText:'Warren'}).click();await expect(page.locator('.calendar-staff-away-editor')).toBeVisible();
});

test('compact header keeps secondary controls accessible on demand',async({mount,page})=>{
 await page.setViewportSize({width:360,height:800});await mount(<PhoneCalendarHarness/>);
 await expect(page.getByLabel('Jump to date',{exact:true})).toHaveCount(0);
 await expect(page.getByRole('combobox',{name:'Search by name or sales order'})).toBeHidden();
 await page.getByRole('button',{name:'Search Calendar',exact:true}).click();await expect(page.getByRole('combobox',{name:'Search by name or sales order'})).toBeFocused();await page.getByRole('button',{name:'Close Calendar search'}).click();
 await page.getByRole('button',{name:'Layers',exact:true}).click();await expect(page.locator('.calendar-layers-menu')).toBeVisible();await page.getByRole('button',{name:'Layers',exact:true}).click();
 await page.getByLabel('Day information',{exact:true}).click();await expect(page.locator('.phone-calendar-day-popover')).toContainText('Special opening');await page.getByLabel('Day information',{exact:true}).click();
 await page.getByLabel('Synchronization status',{exact:true}).click();await expect(page.locator('.phone-calendar-sync .calendar-refresh-status')).toBeVisible();await page.getByLabel('Synchronization status',{exact:true}).click();
 await page.getByRole('button',{name:'Needs Attention · 1',exact:true}).click();await expect(page.getByRole('region',{name:'Needs Attention items'})).toBeVisible();
 await expect(page.getByRole('button',{name:'Documents · 0',exact:true})).toBeVisible();await page.getByRole('button',{name:'Needs Attention · 1',exact:true}).click();
 await page.getByRole('button',{name:/^Choose date:/}).click();await expect(page.getByRole('dialog',{name:'Choose Calendar date'})).toBeVisible();await page.screenshot({path:`${out}/date-jump.png`});await page.getByRole('button',{name:'Close date picker'}).click();await expect(page.getByLabel('Jump to date',{exact:true})).toHaveCount(0);
});
