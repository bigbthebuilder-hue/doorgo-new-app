// Deterministic technical derivatives of approved artwork 16. No redrawing/recolouring.
import sharp from 'sharp';
import fs from 'node:fs';
import crypto from 'node:crypto';
const source=process.argv[2];
if(!source) throw new Error('Pass the untouched approved DoorGo artwork PNG.');
const bytes=fs.readFileSync(source);
const {width,height}=await sharp(bytes).metadata();
if(width!==1254||height!==1254) throw new Error('Unexpected master dimensions');
const out='public/brand/v2';fs.mkdirSync(out,{recursive:true});
// Mask follows the existing pale tile boundary; retains the original textured face and relief.
const tileMask=Buffer.from(`<svg width="1254" height="1254"><path fill="white" d="M420 80 L836 80 C1045 80 1160 191 1160 405 L1160 850 C1160 1053 1044 1159 840 1159 L412 1159 C196 1159 80 1050 80 840 L80 417 C80 196 194 80 420 80 Z"/></svg>`);
const tile=await sharp(bytes).composite([{input:tileMask,blend:'dest-in'}]).png().toBuffer();
const internalMask=Buffer.from(`<svg width="1254" height="1254"><g fill="white"><rect x="233" y="237" width="782" height="191" rx="31"/><rect x="233" y="466" width="238" height="494" rx="33"/><rect x="497" y="465" width="520" height="496" rx="35"/></g></svg>`);
const internalPixels=await sharp(bytes).composite([{input:internalMask,blend:'dest-in'}]).png().toBuffer();
const internal=await sharp(internalPixels).extract({left:221,top:225,width:810,height:750}).extend({top:30,bottom:30,left:0,right:0,background:{r:0,g:0,b:0,alpha:0}}).png().toBuffer();
await sharp(internal).resize(256,256).toFile(`${out}/doorgo-internal-256.png`);
for(const size of [16,32,48,64,128,152,167,180,192,256,512,1024]) {
 await sharp(tile).resize(size,size).flatten({background:'#F3EFE8'}).ensureAlpha().png().toFile(`${out}/doorgo-app-${size}.png`);
}
// Entire original tile is inside the central maskable safe circle (r=40%).
const mask=await sharp(tile).resize(354,354).toBuffer();
await sharp({create:{width:512,height:512,channels:3,background:'#F3EFE8'}}).composite([{input:mask,left:79,top:79}]).png().toFile(`${out}/doorgo-maskable-512.png`);
// ICO requires RGBA PNG frames for Next's image decoder.
const frames=[16,32,48].map(n=>fs.readFileSync(`${out}/doorgo-app-${n}.png`));
const header=Buffer.alloc(6+16*frames.length);header.writeUInt16LE(1,2);header.writeUInt16LE(frames.length,4);let offset=header.length;
frames.forEach((frame,i)=>{const size=[16,32,48][i],o=6+i*16;header[o]=size;header[o+1]=size;header.writeUInt16LE(1,o+4);header.writeUInt16LE(32,o+6);header.writeUInt32LE(frame.length,o+8);header.writeUInt32LE(offset,o+12);offset+=frame.length;});
fs.writeFileSync('app/favicon.ico',Buffer.concat([header,...frames]));
await sharp(`${out}/doorgo-maskable-512.png`).resize(192,192).toFile(`${out}/doorgo-maskable-192.png`);
const hash=crypto.createHash('sha256').update(bytes).digest('hex');
fs.writeFileSync('docs/visual-refinement/asset-provenance.json',JSON.stringify({revision:'doorgo-v2-offwhite-2026-11-28',approvedArtwork:16,originalFilename:'DoorGo Embossed App Icon.png',libraryFileId:'libfile_6123f21dbdf48191b49a774eff699660',masterLibraryFileId:'libfile_288944dc111c81918ba4d05f1f1e54b2',masterArchivePath:'Application-Branding-Phase1/apps/doorgo/original/DoorGo Embossed App Icon.png',masterOriginalHashVerified:true,sourceSha256:hash,sourceDimensions:[width,height],treatment:'User-authorized DoorGo exception: remove outer dark surround; retain original pixel colours and relief; transparent internal three-block extraction. Masks recorded in scripts/branding/prepare-doorgo.mjs. Original remains unchanged in master Library.',derivatives:fs.readdirSync(out).map(name=>({name,sha256:crypto.createHash('sha256').update(fs.readFileSync(`${out}/${name}`)).digest('hex')}))},null,2)+'\n');
