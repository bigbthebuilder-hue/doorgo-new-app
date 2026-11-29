import assert from 'node:assert/strict';
import fs from 'node:fs';
import {execFileSync} from 'node:child_process';
import sharp from 'sharp';
const css=fs.readFileSync('app/globals.css','utf8');
const old=execFileSync('git',['show','b630431:app/globals.css'],{encoding:'utf8'});
const operational=/[^{}]*(?:data-capacity-state|data-day-state|data-drop-target|data-comparison-different|data-last-edited|data-last-saved|job-date-capacity-marker|app-job-lifecycle)[^{}]*\{[^{}]*\}/g;
assert.deepEqual(css.match(operational),old.match(operational),'Functional colour rules must remain identical');
for(const file of ['lib/calendar/presentation.ts','lib/supabase/proxy.ts','lib/auth/current-access.ts','lib/auth/protected-access.ts','lib/jobs/work-order-pdf-contract.ts']) assert.equal(fs.readFileSync(file,'utf8'),execFileSync('git',['show',`b630431:${file}`],{encoding:'utf8'}),`${file} must remain unchanged`);
const manifest=JSON.parse(fs.readFileSync('app/manifest.webmanifest'));
const before=JSON.parse(execFileSync('git',['show','b630431:app/manifest.webmanifest'],{encoding:'utf8'}));
for(const key of ['id','name','short_name','scope','start_url','display'])assert.equal(manifest[key],before[key]);
for(const icon of manifest.icons){const file='public'+icon.src;const size=Number(icon.sizes.split('x')[0]);const meta=await sharp(file).metadata();assert.equal(meta.width,size);assert.equal(meta.height,size);const pixels=await sharp(file).ensureAlpha().raw().toBuffer();for(let i=3;i<pixels.length;i+=4)assert.equal(pixels[i],255);}
const mask=await sharp('public/brand/v2/doorgo-maskable-512.png').ensureAlpha().raw().toBuffer();
for(let y=0;y<512;y++)for(let x=0;x<512;x++){const i=(y*512+x)*4;if(Math.max(Math.abs(mask[i]-243),Math.abs(mask[i+1]-239),Math.abs(mask[i+2]-232))>3)assert.ok(Math.hypot(x-255.5,y-255.5)<=204.8,'Artwork inside maskable safe circle');}
const internal=await sharp('public/brand/v2/doorgo-internal-256.png').ensureAlpha().raw().toBuffer();assert.equal(internal[3],0);assert.ok(internal.some((value,i)=>i%4===3&&value===255));
const ico=fs.readFileSync('app/favicon.ico');assert.equal(ico.readUInt16LE(2),1);assert.equal(ico.readUInt16LE(4),3);
for(let i=0;i<3;i++){const size=ico.readUInt32LE(6+i*16+8),offset=ico.readUInt32LE(6+i*16+12);assert.equal((await sharp(ico.subarray(offset,offset+size)).metadata()).channels,4);}
const startup=fs.readFileSync('components/brand/DoorGoStartup.tsx','utf8');assert.doesNotMatch(startup,/setTimeout|setInterval|aria-valuenow|\d+%/);assert.match(startup,/Starting DoorGo…/);
function lum(hex){return hex.match(/\w\w/g).map(v=>parseInt(v,16)/255).map(v=>v<=.04045?v/12.92:((v+.055)/1.055)**2.4).reduce((a,v,i)=>a+v*[.2126,.7152,.0722][i],0);}
for(const [fg,bg] of [['142D49','FAF9F7'],['526174','FAF9F7'],['0560B8','E8E1D7'],['FFFFFF','0369A1']])assert.ok((Math.max(lum(fg),lum(bg))+.05)/(Math.min(lum(fg),lum(bg))+.05)>=4.5,`${fg} on ${bg}`);
console.log('Functional colour/source preservation, manifest identity, opaque icons, transparency, ICO frames, startup and text contrast passed.');
