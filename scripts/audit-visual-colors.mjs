import fs from 'node:fs';
import path from 'node:path';
const roots=['app','components','lib'];
const rows=[];
function walk(dir){for(const entry of fs.readdirSync(dir,{withFileTypes:true})){const file=path.join(dir,entry.name);if(entry.isDirectory())walk(file);else if(/\.(css|tsx|ts|svg)$/.test(file)&&!file.includes('.test.')){fs.readFileSync(file,'utf8').split('\n').forEach((line,i)=>{const matches=line.match(/#[\da-fA-F]{3,8}\b|(?:bg|text|border|ring)-(?:white|black|slate|gray|sky|blue|emerald|green|amber|orange|rose|red|violet|purple|yellow)(?:-\d+)?(?:\/\d+)?|rgba?\([^)]*\)/g);if(matches)rows.push({file,line:i+1,colours:[...new Set(matches)]});});}}}
roots.forEach(walk);
fs.writeFileSync('docs/visual-refinement/colour-inventory.json',JSON.stringify(rows,null,2)+'\n');
console.log(`${rows.length} colour-bearing lines across ${new Set(rows.map(r=>r.file)).size} files; inventory includes functional and print colours, not a replacement list.`);
