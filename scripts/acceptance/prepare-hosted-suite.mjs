// Self-contained adaptation of the existing suite for the explicitly authorized synthetic schema.
// Produces SQL only. Does not connect, migrate, seed, reset, or repeat a hosted run.
import assert from 'node:assert/strict';
import { readFileSync, writeFileSync } from 'node:fs';
const [stage,output]=process.argv.slice(2);
assert.ok(['completed','managed','consolidated','recovery'].includes(stage));
assert.ok(output?.startsWith('/'),'Absolute private output file required');
const read=name=>readFileSync('tests/production-allocations/'+name+'.sql','utf8');
const remap=s=>s.replace(/\bpublic(?=\.)/g,'dg_acceptance').replace(/'public'/g,"'dg_acceptance'");
const helper=(name,source)=>{const m=read(source).match(new RegExp('CREATE FUNCTION pg_temp\\.'+name+'\\(.*?END;\\$\\$;','s'));assert.ok(m,'Existing temporary helper required');return m[0];};
let sql="SET search_path=pg_catalog,dg_acceptance,extensions;\n"+
"DO $$BEGIN IF to_regnamespace('dg_acceptance') IS NULL OR EXISTS(SELECT 1 FROM dg_acceptance.dg_native_jobs WHERE customer NOT LIKE 'TEST%') THEN RAISE EXCEPTION 'acceptance.synthetic_schema_required';END IF;END$$;\n";
if(stage==='completed')sql+=read('completed-save');
if(stage==='managed')sql+=helper('save_completed_test','completed-save')+'\n'+['managed','carry','checkpoint-revision','integrity','permissions','failed-adoption','recovery'].map(read).join('\n');
if(stage==='consolidated'||stage==='recovery')sql+="SELECT set_config('request.jwt.claim.sub','d0600000-0000-4000-8000-000000000002',false);\n"+helper('act','carry')+'\n'+read(stage);
if(stage==='recovery')sql+="\nDO $$BEGIN IF NOT EXISTS(SELECT 1 FROM public.dg_native_jobs WHERE internal_job_id='d0610000-0000-4000-8000-000000000001' AND shop_hours=11 AND production_calculated_hours=11 AND production_adjustment=0) THEN RAISE EXCEPTION 'final_recovery_model_not_restored';END IF;END$$;";
sql=remap(sql);assert.ok(!/\bpublic\./.test(sql));
writeFileSync(output,sql+'\n');console.log('Prepared self-contained '+stage+' SQL for dg_acceptance only; no execution.');
