import { test, expect } from '@playwright/experimental-ct-react';
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import Module from 'node:module';
import { randomUUID } from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { readFileSync, writeFileSync } from 'node:fs';
import { PDFDocument } from 'pdf-lib';
import { WorkOrderExport } from '../../components/jobs/WorkOrderExport';
import { createHostedJobIntakeRepository, type NativeJobRpcClient } from '../../lib/jobs/hosted-job-intake-repository';
import { resolveCurrentDoorGoAccess, type CurrentDoorGoAccess } from '../../lib/auth/access';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';

const actor = 'aaaaaaaa-1111-4000-8000-000000000001';
const finalNote = 'ARCHIVE FINAL NOTE ORANGE LANTERN 8421';
const earlierNote = 'OBSOLETE DRAFT NOTE 1111';

test('archived latest revision downloads exactly once from the developer export', async ({ mount, page }, testInfo) => {
  test.setTimeout(120000);
  // PGlite's helper is a native ESM module; bypass the CT CommonJS transformer.
  const nativeImport = new Function('url', 'return import(url)') as (url:string)=>Promise<typeof import('../../scripts/pilot/disposable-pilot-test-db.mjs')>;
  const {setupDisposablePilotDatabase}=await nativeImport(pathToFileURL(resolve('scripts/pilot/disposable-pilot-test-db.mjs')).href);
  const db = await setupDisposablePilotDatabase(process.env.DOORGO_PGLITE_ENTRY);
  const originalEnv = {...process.env};
  const req = createRequire(__filename);
  // Substitute only the transport/session boundaries of the actual route.
  // The repository adapter, permission gate, PDF route/rendering, and browser
  // export component are the unchanged production implementations.
  const moduleImpl = Module as unknown as {_load:(id:string,parent:unknown,isMain:boolean)=>unknown};
  const originalLoad = moduleImpl._load;
  let access: CurrentDoorGoAccess = resolveCurrentDoorGoAccess({user:null,profile:null});
  const calls: {name:string;args:Record<string,unknown>}[]=[];
  const client: NativeJobRpcClient = {rpc: async (name,args={})=>{
    if(!/^dg_[a-z0-9_]+$/.test(name)) throw new Error('Unexpected RPC');
    calls.push({name,args});
    try{
      const params=Object.keys(args).map((key,index)=>{
        if(!/^p_[a-z0-9_]+$/.test(key))throw new Error('Unexpected RPC argument');
        return `${key} => $${index+1}`;
      }).join(',');
      const result=await db.query(`SELECT dg_blank_pilot.${name}(${params}) AS data`,Object.values(args).map(value=>value!==null && typeof value==='object'?JSON.stringify(value):value));
      return {data:result.rows[0].data,error:null};
    }catch(error){
      const failure=error as {message:string;code?:string};
      return {data:null,error:{message:failure.message,code:failure.code}};
    }
  }};
  const repository=createHostedJobIntakeRepository({client});
  try{
    await db.exec(`INSERT INTO auth.users(id) VALUES ('${actor}');
      INSERT INTO dg_blank_pilot.dg_user_profiles(user_id,display_name,company_location,is_manager,must_change_password)
      VALUES ('${actor}','Fictional Local Developer','Fictional Shop',true,false);
      SELECT dg_blank_pilot.dg_refresh_effective_module_grants('${actor}','{"administration":"use","jobs":"use","calendar":"use"}');`);
    // The v1 installer intentionally omits the archive grant. Grant it only
    // here, to this disposable database role; do not change the pilot gate.
    assert.equal((await db.query("SELECT has_function_privilege('authenticated','dg_blank_pilot.dg_archive_native_job(uuid,bigint,text)','EXECUTE') AS allowed")).rows[0].allowed,false);
    await db.exec("GRANT EXECUTE ON FUNCTION dg_blank_pilot.dg_archive_native_job(uuid,bigint,text) TO authenticated");
    await db.query("SELECT set_config('request.jwt.claim.sub',$1,false)",[actor]);
    await db.exec('SET ROLE authenticated');
    process.env.NEXT_PUBLIC_DOORGO_ENVIRONMENT='blank-pilot';
    process.env.VERCEL_ENV='preview';
    process.env.DOORGO_PILOT_EXPORT_DEVELOPER_ID=actor;
    const developerAccess=resolveCurrentDoorGoAccess({
      user:{id:actor},profile:{user_id:actor,display_name:'Fictional Local Developer',active:true,is_manager:true,company_location:'Fictional Shop',must_change_password:false},
      permissionRows:[{permission_key:'administration',access_level:'use'},{permission_key:'jobs',access_level:'use'}]});
    const business=await client.rpc('dg_save_work_order_business_name',{p_name:'FICTIONAL LOCAL DOOR SHOP'});
    assert.equal(business.error,null);
    const input={customer:'Fictional Archived Lantern',notes:earlierNote,salesperson:'Fictional Staff',lifecycleStage:'Confirmed Job' as const,poNumbers:[],shopHours:0.25,shopHoursSource:'Estimated' as const,productionModel:{calculated:0.25}};
    const line={mode:'Interior' as const,config:'D',width:`2'6"`,height:`6'8"`,qty:1,doorType:'Fictional Test Door',jambWidth:`4-9/16"`,jambType:'Primed',hand:'LH',prep:'YES',hingeType:'REG',customSlab:'No',lineStatus:'Active' as const};
    const created=await repository.create({commandId:randomUUID(),actorUserId:actor,defaultSalesperson:null,input,lines:[line]});
    const saved=await repository.update({internalJobId:created.internalJobId,expectedRevision:created.revision,actorUserId:actor,input:{...input,notes:finalNote},lines:created.lines});
    const archived=await repository.archive({internalJobId:saved.internalJobId,expectedRevision:saved.revision,reason:'Disposable archived export verification'});
    assert.ok(archived.archivedAt);
    assert.equal(archived.notes,finalNote);
    assert.equal(archived.revision,saved.revision+1);
    const active=await repository.create({commandId:randomUUID(),actorUserId:actor,defaultSalesperson:null,input:{...input,customer:'Fictional Active Control',notes:'ACTIVE CONTROL NOTE 2222'},lines:[line]});
    assert.equal((await repository.listPage()).items.length,1,'ordinary list excludes archived');
    assert.equal((await repository.listPage({includeArchived:true})).items.length,2,'export list includes archived');
    assert.equal(await repository.findById(archived.internalJobId),null);
    assert.equal((await repository.findById(archived.internalJobId,{includeArchived:true}))?.notes,finalNote);
    moduleImpl._load = function(id,parent,isMain){
      if(id==='@/lib/auth/current-access')return {getCurrentDoorGoAccess:async()=>access};
      if(id==='@/lib/jobs/job-intake-repository')return {createJobIntakeRepository:()=>repository};
      if(id==='@/lib/supabase/server')return {createAuthenticatedSupabaseServerClient:async()=>client};
      if(id==='server-only')return {};
      return originalLoad.call(this,id,parent,isMain);
    };
    const {POST}=req('../../app/manager/work-order-export/route.ts') as {POST:(request:Request)=>Promise<Response>};
    moduleImpl._load=originalLoad;
    const request=(body:object)=>new Request('http://localhost/manager/work-order-export',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(body)});
    assert.equal((await POST(request({action:'list'}))).status,403,'unauthenticated export is refused');
    access={...developerAccess,user:{id:'other-fictional-user',email:null}} as CurrentDoorGoAccess;
    assert.equal((await POST(request({action:'list'}))).status,403,'nondeveloper is refused');
    access=developerAccess;
    process.env.VERCEL_ENV='production';
    assert.equal((await POST(request({action:'list'}))).status,403,'production export is refused');
    process.env.VERCEL_ENV='preview';

    const pdfIds: string[]=[];
    await page.route('**/manager/work-order-export',async route=>{
      const browserRequest=route.request();
      const body=browserRequest.postDataJSON();
      if(body.action==='pdf')pdfIds.push(body.id);
      const response=await POST(request(body));
      await route.fulfill({status:response.status,headers:Object.fromEntries(response.headers.entries()),body:Buffer.from(await response.arrayBuffer())});
    });
    const component=await mount(<WorkOrderExport/>);
    await component.getByRole('button',{name:'Export All Work Orders'}).click();
    await expect(component.getByRole('status')).toHaveText('Exported 2 of 2 Jobs. 0 failed.');
    assert.deepEqual(pdfIds.sort(),[archived.internalJobId,active.internalJobId].sort(),'one PDF request per saved Job');
    const zipDownload=page.waitForEvent('download');
    await component.getByRole('link',{name:'Work_Orders_Part_01.zip'}).click();
    const zip=await zipDownload;
    const zipPath=testInfo.outputPath(zip.suggestedFilename());
    await zip.saveAs(zipPath);
    const summaryDownload=page.waitForEvent('download');
    await component.getByRole('link',{name:'Work_Order_Export_Summary.txt'}).click();
    const summary=await summaryDownload;
    const summaryPath=testInfo.outputPath(summary.suggestedFilename());
    await summary.saveAs(summaryPath);
    const summaryText=readFileSync(summaryPath,'utf8');
    assert.match(summaryText,/Exported 2 of 2 saved Jobs across 1 ZIP files\./);
    const names=execFileSync('unzip',['-Z1',zipPath],{encoding:'utf8'}).trim().split('\n');
    assert.equal(names.length,2);
    const archiveNames=names.filter(name=>name.includes(archived.doorGoReference??'NOT_FOUND'));
    assert.equal(archiveNames.length,1,'archived job appears exactly once in ZIP');
    const pdf=execFileSync('unzip',['-p',zipPath,archiveNames[0]]);
    assert.ok((await PDFDocument.load(pdf)).getPageCount()>0,'open the actual extracted PDF');
    const pdfPath=testInfo.outputPath('archived-work-order.pdf');
    writeFileSync(pdfPath,pdf);
    const printed=execFileSync('pdftotext',['-layout',pdfPath,'-'],{encoding:'utf8'}).replace(/\s+/g,' ');
    assert.ok(printed.includes(archived.doorGoReference!),printed);
    assert.ok(printed.includes('Fictional Archived Lantern'),printed);
    assert.ok(printed.includes(finalNote),printed);
    assert.ok(!printed.includes(earlierNote),printed);
    assert.ok(printed.includes('FICTIONAL LOCAL DOOR SHOP'),printed);
    assert.equal(calls.filter(call=>call.name==='dg_get_native_job'&&call.args.p_internal_job_id===archived.internalJobId&&call.args.p_include_archived===true).length,2,'one explicit preflight read plus one export read');
    console.log(`PASS ${archived.doorGoReference}, archived revision ${archived.revision}, final note and business heading from downloaded PDF; ${summaryText.split('\n')[0]}`);
    await testInfo.attach('archive-summary',{path:summaryPath,contentType:'text/plain'});
    await testInfo.attach('archived-work-order',{path:pdfPath,contentType:'application/pdf'});
  } finally {
    moduleImpl._load=originalLoad;
    for(const key of ['NEXT_PUBLIC_DOORGO_ENVIRONMENT','VERCEL_ENV','DOORGO_PILOT_EXPORT_DEVELOPER_ID']){
      if(originalEnv[key]===undefined)delete process.env[key];else process.env[key]=originalEnv[key];
    }
    await db.close();
  }
});
