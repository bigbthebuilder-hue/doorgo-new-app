import assert from 'node:assert/strict';
import { createHostedJobIntakeRepository,type NativeJobRpcClient } from './hosted-job-intake-repository';
import { JobIntakeFailure } from './job-intake-types';
import { jobFailureMessage } from './job-intake-contract';
import { readFileSync } from 'node:fs';

const job={internal_job_id:'11111111-1111-4111-8111-111111111111',door_go_reference:'DG-000013',biztrack_sales_order:null,
  customer:'Adapter Test',site_address:'Test Site',phone:null,email:null,salesperson:'Tester',lifecycle_stage:'Draft',notes:null,
  hinge_color:null,shop_hours:1,shop_hours_source:'Calculated',po_numbers:['100'],fulfillment_plan:null,delivery_date:null,
  customer_pickup_date:null,shop_date:null,shop_date_source:null,created_at:'2026-07-29T10:00:00.000Z',updated_at:'2026-07-29T10:00:00.000Z',
  revision:1,created_by_user_id:'22222222-2222-4222-8222-222222222222',updated_by_user_id:'22222222-2222-4222-8222-222222222222'};
const line={line_id:'33333333-3333-4333-8333-333333333333',line_index:1,line_status:'Active',mode:'Interior',door_type:'Madison H/C',
  config:'D',width:`2'6"`,height:`6'8"`,custom_slab:'No',custom_slab_width:null,custom_slab_height:null,hand:'LH',prep:'YES',glass:null,
  jamb_width:`4-9/16"`,jamb_type:'Primed',sill:null,weatherstrip:null,hinge_type:'REG',notes:null,qty:1,ro_width:null,ro_height:null,
  material:null,door_thickness:null,rip_jamb:null,glass_calc_status:'Not Needed',glass_workorder_detail:null,vendor_copy_text:null,
  glass_warnings:[],glass_blockers:[],glass_override:null,glass_units:[],glass_calc:null,sidelight_type:null,sidelight_glass:null,
  transom_glass:null,sidelight_measurement_left:null,sidelight_measurement_right:null,panel_sidelight_width:null,panel_sidelights:[],
  include_diagram_on_work_order:true,created_at:job.created_at,updated_at:job.updated_at,created_by_user_id:job.created_by_user_id,updated_by_user_id:job.updated_by_user_id};

async function main(){
  const calls:{name:string;args:Record<string,unknown>}[]=[];
  const client:NativeJobRpcClient={rpc:async(name,args)=>{calls.push({name,args});
    if(name==='dg_list_native_jobs')return {data:{items:[{...job,active_line_count:1,archived_line_count:0,archived_at:null}],page:{limit:2,has_more:true,next_cursor_updated_at:job.updated_at,next_cursor_internal_job_id:job.internal_job_id}},error:null};
    if(name==='dg_delete_native_job')return {data:{internal_job_id:job.internal_job_id,visible_identifier:'DG-000013',deleted_production_bookings:2},error:null};
    return {data:{job,lines:[line]},error:null};}};
  const repository=createHostedJobIntakeRepository({client});
  const factory=readFileSync('lib/jobs/job-intake-repository.ts','utf8');
  assert.match(factory,/if \(testRepository\) return testRepository/,'explicit test repository injection remains available');
  assert.match(factory,/createHostedJobIntakeRepository/,'normal runtime selects hosted persistence');
  assert.doesNotMatch(factory,/createLocalJobIntakeRepository/,'normal runtime has no local fallback');
  const created=await repository.create({commandId:'44444444-4444-4444-8444-444444444444',actorUserId:job.created_by_user_id,
    defaultSalesperson:'Tester',input:{customer:'Adapter Test',poNumbers:['100'],lifecycleStage:'Draft'},lines:[{lineId:line.line_id,lineStatus:'Active',mode:'Interior',doorType:'Madison H/C',config:'D',width:`2'6"`,height:`6'8"`,customSlab:'No',hand:'LH',prep:'YES',jambWidth:`4-9/16"`,jambType:'Primed',hingeType:'REG',qty:1} ]});
  assert.equal(created.internalJobId,job.internal_job_id);assert.equal(created.lines[0].lineId,line.line_id);
  assert.deepEqual(calls[0],{name:'dg_create_native_job',args:{p_command_id:'44444444-4444-4444-8444-444444444444',p_origin:'native',p_legacy_job_id:null,p_legacy_identifier_kind:null,
    p_header:{biztrack_sales_order:null,customer:'Adapter Test',site_address:null,phone:null,email:null,salesperson:'Tester',notes:null,hinge_color:null,shop_hours:null,shop_hours_source:null,po_numbers:['100'],fulfillment_plan:null,delivery_date:null,customer_pickup_date:null,shop_date:null,shop_date_source:null,lifecycle_stage:'Draft'},p_lines:[{line_id:line.line_id,line_index:1,line_status:'Active',mode:'Interior',door_type:'Madison H/C',config:'D',width:`2'6"`,height:`6'8"`,custom_slab:'No',custom_slab_width:null,custom_slab_height:null,hand:'LH',prep:'YES',glass:null,jamb_width:`4-9/16"`,jamb_type:'Primed',sill:'STD',weatherstrip:null,hinge_type:'REG',notes:null,qty:1,ro_width:null,ro_height:null,material:'wood',door_thickness:null,rip_jamb:null,glass_calc_status:'Ready',glass_workorder_detail:null,vendor_copy_text:null,glass_warnings:[],glass_blockers:[],glass_override:null,glass_units:[],glass_calc:null,sidelight_type:null,sidelight_glass:null,transom_glass:null,sidelight_measurement_left:null,sidelight_measurement_right:null,panel_sidelight_width:null,panel_sidelights:[],sidelight_specifications:[],transom_t_bar_size:null,transom_glass_type_code:null,transom_custom_glass_description:null,include_diagram_on_work_order:false}]}});
  const callCount=calls.length;
  await assert.rejects(repository.create({commandId:'66666666-6666-4666-8666-666666666666',actorUserId:job.created_by_user_id,defaultSalesperson:'Tester',input:{customer:'Invalid line'},lines:[{mode:'Interior',config:'INVALID',width:`2'6"`,height:`6'8"`,qty:1}]}),(error)=>error instanceof JobIntakeFailure&&error.code==='validation_failed'&&error.fieldErrors['lines.0.config']==='That configuration is not available for the selected mode.');
  assert.equal(calls.length,callCount,'field-level validation rejects invalid lines before an RPC call');
  await repository.update({internalJobId:job.internal_job_id,expectedRevision:1,actorUserId:job.created_by_user_id,input:{notes:'Updated'},lines:[{...created.lines[0]}]});
  assert.equal(calls[1].name,'dg_update_native_job');assert.equal(calls[1].args.p_expected_revision,1);
  await repository.archive({internalJobId:job.internal_job_id,expectedRevision:2,reason:'Done'});assert.equal(calls[2].name,'dg_archive_native_job');
  assert.equal((await repository.findById(job.internal_job_id))?.lines[0].config,'D');assert.equal(calls[3].name,'dg_get_native_job');
  const fercoRepository=createHostedJobIntakeRepository({client:{rpc:async()=>({data:{job,lines:[{...line,config:'DD',glass_calc:{doubleDoorAstragal:'wood-ferco-astra-lock'}}]},error:null})}});
  assert.equal((await fercoRepository.findById(job.internal_job_id))?.lines[0].doubleDoorAstragal,'wood-ferco-astra-lock','hosted reads rehydrate the explicit astragal from the existing glass_calc JSON unit payload');
  let fercoPayload:Record<string,unknown>|null=null;
  const fercoWriteRepository=createHostedJobIntakeRepository({client:{rpc:async(_name,args)=>{fercoPayload=args;return {data:{job,lines:[line]},error:null};}}});
  await fercoWriteRepository.create({commandId:'88888888-8888-4888-8888-888888888888',actorUserId:job.created_by_user_id,defaultSalesperson:'Tester',input:{customer:'Ferco'},lines:[{lineId:line.line_id,mode:'Exterior',config:'DD',width:`3'0"`,height:`6'8"`,customSlab:'No',hand:'LHOUT',prep:'STD',jambWidth:`6-9/16"`,jambType:'Primed',sill:'STD',weatherstrip:'WHT',hingeType:'BB',material:'fiberglass',doubleDoorAstragal:'wood-ferco-astra-lock',qty:1}]});
  assert.ok(fercoPayload);
  const writtenLine=((fercoPayload as unknown as Record<string,unknown>).p_lines as Record<string,unknown>[])[0];
  assert.equal((writtenLine.glass_calc as Record<string,unknown>).doubleDoorAstragal,'wood-ferco-astra-lock','hosted writes persist the stable enum in the existing glass_calc JSON unit payload');
  const exactCode = ' 00-Ab_9 ';
  const doorId = 'North 02';
  const labelRepository = createHostedJobIntakeRepository({ client: {
    rpc: async (name, args) => {
        assert.equal(name, 'dg_create_native_job');
      const written = (args.p_lines as Record<string, unknown>[])[0];
      assert.deepEqual(written.glass_calc, { labelDoorId: doorId, labelProductCode: exactCode, labelIndividualDoorIds: ['Copy A', '', 'Retained C'], labelSlabSku: 'zz_SO_DOOR_0123_' + 'x'.repeat(100) });
      return { data: { job: { ...job, lifecycle_stage: 'Confirmed Job' }, lines: [{ ...line, glass_calc: written.glass_calc }] }, error: null };
    },
  } });
  const updatedLabelJob = await labelRepository.create({
    commandId: '99999999-9999-4999-8999-999999999999', actorUserId: job.updated_by_user_id, defaultSalesperson: 'Tester',
    input: { lifecycleStage: 'Confirmed Job', customer: 'Label fixture' },
    lines: [{ ...created.lines[0], doorId, productCode: exactCode, doorSlabSku: 'zz_SO_DOOR_0123_' + 'x'.repeat(100), individualDoorIds: ['Copy A', '', 'Retained C'] }],
  });
  assert.deepEqual(updatedLabelJob.lines[0].individualDoorIds, ['Copy A', '', 'Retained C']);
  assert.equal(updatedLabelJob.lines[0].doorId, doorId);
  assert.equal(created.lines[0].doorId, null);
  assert.equal(updatedLabelJob.lines[0].productCode, exactCode);
  assert.equal(updatedLabelJob.lines[0].doorSlabSku, 'zz_SO_DOOR_0123_' + 'x'.repeat(100));
  assert.equal(created.lines[0].doorSlabSku, null);
  assert.equal(updatedLabelJob.lines[0].glassCalc, null);
  assert.equal(created.lines[0].productCode, null);
  const page=await repository.listPage({limit:2,cursor:{updatedAt:'2026-07-29T11:00:00.000Z',internalJobId:'55555555-5555-4555-8555-555555555555'}});
  assert.equal(page.items[0].activeLineCount,1);assert.equal(page.page.hasMore,true);assert.equal(page.page.nextCursor?.internalJobId,job.internal_job_id);
  assert.deepEqual(calls[4].args,{p_include_archived:false,p_limit:2,p_cursor_updated_at:'2026-07-29T11:00:00.000Z',p_cursor_internal_job_id:'55555555-5555-4555-8555-555555555555'});
  await repository.createTransferred({commandId:'77777777-7777-4777-8777-777777777777',actorUserId:job.created_by_user_id,defaultSalesperson:'Tester',
    provenance:{direction:'legacy_to_native',sourceSystem:'legacy-doorgo',sourceJobState:'active',transferSchema:'doorgo.legacy-job-transfer',transferVersion:1,sourceIdentifierKind:'legacy_job_id',sourceIdentifierValue:'JOB-0065',sourceSavedAt:'2026-07-30T09:30:00.000Z',exportedAt:'2026-07-30T10:00:00.000Z',sourceFingerprint:'a'.repeat(64)},
    input:{customer:'Adapter Test',lifecycleStage:'Draft'},lines:[{doorSlabSku:'zz_SO_DOOR_0123',lineId:line.line_id,lineStatus:'Active',mode:'Interior',doorType:'Madison H/C',config:'D',width:`2'6"`,height:`6'8"`,customSlab:'No',hand:'LH',prep:'YES',jambWidth:`4-9/16"`,jambType:'Primed',hingeType:'REG',qty:1}]});
  assert.equal(calls[5].name,'dg_create_transferred_native_job');
  assert.equal((calls[5].args.p_lines as Array<{glass_calc: {labelSlabSku: string}}>)[0].glass_calc.labelSlabSku, 'zz_SO_DOOR_0123');
  assert.deepEqual(calls[5].args.p_provenance,{direction:'legacy_to_native',source_system:'legacy-doorgo',source_job_state:'active',transfer_schema:'doorgo.legacy-job-transfer',transfer_version:1,source_identifier_kind:'legacy_job_id',source_identifier_value:'JOB-0065',source_saved_at:'2026-07-30T09:30:00.000Z',exported_at:'2026-07-30T10:00:00.000Z',source_fingerprint:'a'.repeat(64)});
  assert.equal((calls[5].args.p_header as Record<string,unknown>).biztrack_sales_order,null,'JOB identifiers never populate Sales Order');
  const deleted=await repository.deletePermanently({internalJobId:job.internal_job_id,expectedRevision:1});
  assert.deepEqual(deleted,{internalJobId:job.internal_job_id,visibleIdentifier:'DG-000013',deletedProductionBookings:2});
  assert.deepEqual(calls[6],{name:'dg_delete_native_job',args:{p_internal_job_id:job.internal_job_id,p_expected_revision:1}});
  await assert.rejects(repository.listPage({limit:101}),(error)=>error instanceof JobIntakeFailure&&error.code==='validation_failed');
  for(const [token,code] of [['authentication_required','authentication_required'],['permission_required','permission_required'],['stale_revision','stale_revision'],['duplicate_sales_order','duplicate_biztrack_sales_order'],['duplicate_door_go_reference','duplicate_door_go_reference']] as const){
    const failing=createHostedJobIntakeRepository({client:{rpc:async()=>({data:null,error:{message:`native_job.${token}`}})}});
    await assert.rejects(failing.create({commandId:job.internal_job_id,actorUserId:job.created_by_user_id,defaultSalesperson:null,input:{customer:'Valid'},lines:[{lineId:line.line_id,mode:'Interior',config:'D',width:`2'6"`,height:`6'8"`,hand:'LH',prep:'YES',jambWidth:`4-9/16"`,jambType:'Primed',hingeType:'REG',qty:1}]}),(error)=>error instanceof JobIntakeFailure&&error.code===code);
  }
  const rejected=createHostedJobIntakeRepository({client:{rpc:async()=>({data:null,error:{message:'native_job.validation_failed',details:'sensitive database detail'}})}});
  await assert.rejects(rejected.create({commandId:job.internal_job_id,actorUserId:job.created_by_user_id,defaultSalesperson:null,input:{customer:'Valid'},lines:[{lineId:line.line_id,mode:'Interior',config:'D',width:`2'6"`,height:`6'8"`,hand:'LH',prep:'YES',jambWidth:`4-9/16"`,jambType:'Primed',hingeType:'REG',qty:1}]}),(error)=>error instanceof JobIntakeFailure&&error.message==='Hosted Job Intake rejected one or more job or door-line fields. Review the entered values and try again.'&&!error.message.includes('sensitive'));
  for(const code of ['authentication_required','active_profile_required','permission_required','stale_revision','not_found','archived'] as const){
    const failing=createHostedJobIntakeRepository({client:{rpc:async()=>({data:null,error:{message:`native_job.${code}`}})}});
    await assert.rejects(failing.archive({internalJobId:job.internal_job_id,expectedRevision:1,reason:'Controlled test'}),(error)=>error instanceof JobIntakeFailure&&error.code===code&&error.message===jobFailureMessage(code));
  }
  const nonManager=createHostedJobIntakeRepository({client:{rpc:async()=>({data:null,error:{message:'native_job.manager_required'}})}});
  await assert.rejects(nonManager.deletePermanently({internalJobId:job.internal_job_id,expectedRevision:1}),(error)=>error instanceof JobIntakeFailure&&error.code==='manager_required');
  const unavailable=createHostedJobIntakeRepository({client:{rpc:async()=>{throw new Error('network');}}});
  await assert.rejects(unavailable.list(),(error)=>error instanceof JobIntakeFailure&&error.code==='unavailable');
  for(const [token,code] of [['duplicate_legacy_job_id','duplicate_legacy_job_id'],['duplicate_source_fingerprint','duplicate_source_fingerprint'],['duplicate_legacy_transfer','duplicate_legacy_transfer']] as const){
    const failing=createHostedJobIntakeRepository({client:{rpc:async()=>({data:null,error:{message:`native_job.${token}`}})}});
    await assert.rejects(failing.createTransferred({commandId:job.internal_job_id,actorUserId:job.created_by_user_id,defaultSalesperson:null,provenance:{direction:'legacy_to_native',sourceSystem:'legacy-doorgo',sourceJobState:'active',transferSchema:'doorgo.legacy-job-transfer',transferVersion:1,sourceIdentifierKind:'legacy_job_id',sourceIdentifierValue:'JOB-0065',sourceSavedAt:job.created_at,exportedAt:job.updated_at,sourceFingerprint:'b'.repeat(64)},input:{customer:'Valid'},lines:[{lineId:line.line_id,mode:'Interior',config:'D',width:`2'6"`,height:`6'8"`,hand:'LH',prep:'YES',jambWidth:`4-9/16"`,jambType:'Primed',hingeType:'REG',qty:1}]}),(error)=>error instanceof JobIntakeFailure&&error.code===code);
  }
  console.log('Hosted native-job repository adapter tests passed');
}
void main();

async function verifyCompleteList() {
  const ids = [job.internal_job_id, '88888888-8888-4888-8888-888888888888'];
  let requests = 0;
  const paginated = createHostedJobIntakeRepository({ client: { rpc: async (name, args) => {
    assert.equal(name, 'dg_list_native_jobs');
    assert.equal(args.p_include_archived, false);
    assert.equal(args.p_limit, 100);
    const second = args.p_cursor_internal_job_id !== null;
    requests += 1;
    return { data: {
      items: [{...job,internal_job_id:ids[second ? 1 : 0],salesperson:second ? 'Aaron' : 'Barrett',is_complete:second,active_line_count:1,archived_line_count:0,archived_at:null}],
      page: {limit:100,has_more:!second,next_cursor_updated_at:second?null:job.updated_at,next_cursor_internal_job_id:second?null:ids[0]},
    },error:null};
  } } });
  const items = await paginated.list();
  assert.equal(requests,2);
  assert.deepEqual(items.map(item => item.salesperson), ['Barrett','Aaron']);
  assert.deepEqual(items.map(item => item.isComplete), [false,true]);
  const repeated = createHostedJobIntakeRepository({client:{rpc:async()=>({data:{
    items:[],page:{limit:100,has_more:true,next_cursor_updated_at:job.updated_at,next_cursor_internal_job_id:job.internal_job_id},
  },error:null})}});
  await assert.rejects(repeated.list(), error => error instanceof JobIntakeFailure && error.code === 'unavailable');
  console.log('Jobs list loads every authorized page, retains salesperson assignments and rejects repeated cursors.');
}
verifyCompleteList().catch(error => { console.error(error); process.exitCode = 1; });

async function verifyPreparationRoundTrip() {
  for (const selected of ['STD', 'SINGLE', 'MULTI']) for (const source of ['manual', 'automatic'] as const) {
    let stored = { ...line, mode: 'Exterior', config: 'D', height: `8'0"`, width: `3'0"`, hand: 'LH',
      material: 'fiberglass', hinge_type: 'BB', prep: selected, glass_calc: source === 'automatic' ? { prepControl: 'automatic' } : null } as Record<string, unknown>;
    const rpc: NativeJobRpcClient = { rpc: async (name, args) => {
      if (name === 'dg_update_native_job') stored = { ...stored, ...(args.p_lines as Record<string, unknown>[])[0] };
      return { data: { job, lines: [stored] }, error: null };
    } };
    const repository = createHostedJobIntakeRepository({ client: rpc });
    const opened = (await repository.findById(job.internal_job_id))!;
    assert.equal(opened.lines[0].prepSource, source);
    assert.equal(opened.lines[0].prep, selected, 'read never reinterprets a stored choice');
    assert.equal(opened.lines[0].glassCalc, null, 'control metadata stays outside geometry');
    const result = await repository.update({ internalJobId: job.internal_job_id, expectedRevision: 1,
      actorUserId: job.created_by_user_id, input: { customer: 'Unrelated change' }, lines: opened.lines });
    assert.equal(result.lines[0].prep, source === 'automatic' ? 'MULTI' : selected);
    assert.equal(result.lines[0].prepSource, source);
    const refreshed = (await createHostedJobIntakeRepository({ client: rpc }).findById(job.internal_job_id))!;
    assert.equal(refreshed.lines[0].prepSource, source);
    assert.equal(refreshed.lines[0].prep, source === 'automatic' ? 'MULTI' : selected);
    // A deliberate choice must clear the stored automatic marker on the next full save.
    await repository.update({ internalJobId: job.internal_job_id, expectedRevision: 1,
      actorUserId: job.created_by_user_id, input: {}, lines: [{ ...refreshed.lines[0], prep: 'STD', prepSource: 'manual' }] });
    const reopened = (await repository.findById(job.internal_job_id))!;
    assert.equal(reopened.lines[0].prep, 'STD');
    assert.equal(reopened.lines[0].prepSource, 'manual');
    await repository.update({ internalJobId: job.internal_job_id, expectedRevision: 1,
      actorUserId: job.created_by_user_id, input: { notes: 'Header-only save' } });
    assert.equal((await repository.findById(job.internal_job_id))!.lines[0].prep, 'STD');
  }
  console.log('Preparation hosted-adapter save, fresh repository reopen, legacy values, full-job saves and manual-marker clearing passed (synthetic RPC).');
}
verifyPreparationRoundTrip().catch(error => { console.error(error); process.exitCode = 1; });

async function verifyIntakeReceiptRoundTrip() {
  const receipt = { id: '99999999-9999-4999-8999-999999999999', revision: 2, kind: 'quantity', before: 1, quantity: 2 };
  let stored: Record<string, unknown> = { ...line, qty: 2, glass_calc: { intakeReceipt: JSON.stringify(receipt), labelIndividualDoorIds: ['A','B','Retained'], labelSlabSku: 'SLAB' } };
  const repository = createHostedJobIntakeRepository({ client: { rpc: async (name, args) => {
    if (name === 'dg_update_native_job') stored = { ...stored, ...(args.p_lines as Record<string, unknown>[])[0] };
    return { data: { job: { ...job, revision: 2 }, lines: [stored] }, error: null };
  } } });
  const opened = (await repository.findById(job.internal_job_id))!;
  assert.deepEqual(opened.lines[0].intakeChange, receipt);
  assert.equal(opened.lines[0].glassCalc, null, 'receipt metadata must never masquerade as calculated geometry');
  const saved = await repository.update({ internalJobId: job.internal_job_id, expectedRevision: 2, actorUserId: job.created_by_user_id,
    input: { notes: 'Unrelated header save' }, lines: opened.lines });
  assert.deepEqual(saved.lines[0].intakeChange, receipt);
  assert.deepEqual(saved.lines[0].individualDoorIds, ['A','B','Retained']);
  assert.equal(saved.lines[0].doorSlabSku, 'SLAB');
  assert.deepEqual((await repository.findById(job.internal_job_id))!.lines[0].intakeChange, receipt);
  console.log('Mobile intake receipt survives hosted-adapter full save/reopen without geometry or individual-ID loss (synthetic RPC).');
}
verifyIntakeReceiptRoundTrip().catch(error => { console.error(error); process.exitCode = 1; });

async function verifySlabOnlyRoundTrip() {
  const { defaultDoorLine } = await import('./door-line-contract');
  const { changeSupplyType } = await import('./slab-only-contract');
  for (const mode of ['Interior', 'Exterior'] as const) {
    let rows: Record<string, unknown>[] = [];
    const client: NativeJobRpcClient = { rpc: async (name, args) => {
      if (name === 'dg_update_native_job') rows = structuredClone(args.p_lines as Record<string, unknown>[]);
      return { data: { job, lines: rows }, error: null };
    } };
    const frame = { ...defaultDoorLine(mode), lineId: line.line_id, lineIndex: 1, jambType: 'Fir', doorId: 'Opening 1', doorSlabSku: 'SLAB_1' };
    const slab = { ...changeSupplyType(frame, 'slab-only'), prep: 'MTM', hand: null, slabDrilling: null };
    const repo = createHostedJobIntakeRepository({ client });
    await repo.update({ actorUserId: job.created_by_user_id, internalJobId: job.internal_job_id, expectedRevision: 1, input: { customer: 'Fixture', lifecycleStage: 'Draft' }, lines: [frame, { ...slab, lineId: '44444444-4444-4444-8444-444444444444', lineIndex: 2 }] });
    const reopened = await createHostedJobIntakeRepository({ client }).findById(job.internal_job_id);
    assert.ok(reopened);
    const saved = reopened.lines[1];
    assert.equal(saved.supplyType, 'slab-only'); assert.equal(saved.prep, 'MTM'); assert.equal(saved.hand, null); assert.equal(saved.slabDrilling, null);
    assert.equal(saved.jambType, 'Fir'); assert.equal(saved.doorSlabSku, 'SLAB_1');
    assert.ok(!saved.glassCalc || !('slabSupply' in saved.glassCalc));
    const restored = changeSupplyType(saved, 'prehung');
    assert.equal(restored.hand, 'LH'); assert.equal(restored.prep, mode === 'Exterior' ? 'STD' : 'YES');
    const edited = { ...saved, hand: 'RH', slabDrilling: mode === 'Exterior' ? 'STD' : 'YES', qty: 3 };
    await repo.update({ actorUserId: job.created_by_user_id, internalJobId: job.internal_job_id, expectedRevision: 1, input: { customer: 'Fixture', lifecycleStage: 'Draft' }, lines: [reopened.lines[0], edited] });
    const again = await createHostedJobIntakeRepository({ client }).findById(job.internal_job_id);
    assert.ok(again); assert.equal(again.lines[1].slabDrilling, edited.slabDrilling); assert.equal(again.lines[1].qty, 3);
  }
  console.log('Mixed prehung/Slab Only MTM persists through full save and fresh hosted-adapter reopen (synthetic RPC).');
}
verifySlabOnlyRoundTrip().catch(error => { console.error(error); process.exitCode = 1; });

async function verifyBottomGapRoundTrip() {
  const { defaultDoorLine, normalizeDoorLineInput } = await import('./door-line-contract');
  const { calculateNonGlassFrameCut } = await import('./non-glass-frame-cut-contract');
  let stored: Record<string, unknown>[] = [];
  const client: NativeJobRpcClient = { rpc: async (name, args) => {
    if (name === 'dg_update_native_job') stored = structuredClone(args.p_lines as Record<string, unknown>[]);
    return { data: { job, lines: stored }, error: null };
  } };
  const base = { ...defaultDoorLine('Interior'), customSlab: 'RO', roHeight: '77 1/4', lineId: line.line_id, lineIndex: 1, doorId: 'Door A', doorSlabSku: 'SLAB_A' };
  const repo = createHostedJobIntakeRepository({ client });
  await repo.update({ actorUserId: job.created_by_user_id, internalJobId: job.internal_job_id, expectedRevision: 1, input: { customer: 'Fixture', lifecycleStage: 'Draft' }, lines: [{ ...base, gapUnderDoor: '1/2' }, { ...defaultDoorLine(), lineId: '44444444-4444-4444-8444-444444444444', lineIndex: 2 }] });
  const reopened = await createHostedJobIntakeRepository({ client }).findById(job.internal_job_id);
  assert.ok(reopened); assert.equal(reopened.lines[0].gapUnderDoor, '1/2"');
  assert.equal(reopened.lines[0].doorSlabSku, 'SLAB_A');
  assert.ok(!reopened.lines[0].glassCalc || !('interiorBottomGap' in reopened.lines[0].glassCalc));
  assert.equal(calculateNonGlassFrameCut(reopened.lines[0]).values?.finalSlabHeight.display, '75 3/8"');
  const checked = normalizeDoorLineInput(reopened.lines[0]); assert.ok(checked.ok);
  await repo.update({ actorUserId: job.created_by_user_id, internalJobId: job.internal_job_id, expectedRevision: 1, input: { customer: 'Fixture', lifecycleStage: 'Draft' }, lines: [{ ...reopened.lines[0], gapUnderDoor: '1' }, reopened.lines[1]] });
  assert.ok(!('interiorBottomGap' in (stored[0].glass_calc as Record<string, unknown>)), 'reset to default removes obsolete metadata');
  const again = await createHostedJobIntakeRepository({ client }).findById(job.internal_job_id);
  assert.ok(again); assert.equal(calculateNonGlassFrameCut(again.lines[0]).values?.finalSlabHeight.display, '74 7/8"');
  for (const config of ['D', 'DD']) for (const customSlab of ['No', 'WoodCustom', 'RO']) {
    const draft = { ...base, config, customSlab: config === 'D' && customSlab === 'WoodCustom' ? 'CustomHeight' : customSlab, customSlabHeight: '78', gapUnderDoor: '1/2', ...(customSlab === 'WoodCustom' && config === 'DD' ? { doubleDoorSizing: { kind: 'custom-slabs' as const, activeWidth: '22 7/8', inactiveWidth: '22 7/8', height: '78' } } : {}) };
    await repo.update({ actorUserId: job.created_by_user_id, internalJobId: job.internal_job_id, expectedRevision: 1, input: { customer: 'Fixture', lifecycleStage: 'Draft' }, lines: [draft, again.lines[1]] });
    const fresh = await createHostedJobIntakeRepository({ client }).findById(job.internal_job_id);
    assert.ok(fresh); assert.equal(fresh.lines[0].gapUnderDoor, '1/2"');
    assert.deepEqual(calculateNonGlassFrameCut(fresh.lines[0]).values, calculateNonGlassFrameCut(draft).values);
  }
  console.log('Interior bottom gap survives mixed-job save/fresh hosted-adapter reopen and default reset without label/spec loss (synthetic RPC).');
}
verifyBottomGapRoundTrip().catch(error => { console.error(error); process.exitCode = 1; });

async function verifyTBarControlRoundTrip() {
  const { defaultDoorLine } = await import('./door-line-contract');
  const { withUnitTBarControl } = await import('./unit-tbar-contract');
  let stored: Record<string, unknown>[] = [];
  const client: NativeJobRpcClient = { rpc: async (name,args) => {
    if (name === 'dg_update_native_job') stored = structuredClone(args.p_lines as Record<string,unknown>[]);
    return {data:{job,lines:stored},error:null};
  }};
  for (const source of ['automatic','manual'] as const) {
    const input: import('./job-intake-types').DoorLineInput = { ...defaultDoorLine('Exterior'), lineId: line.line_id, config:'T/D', roWidth:'38', roHeight:'95', transomGlassTypeCode:'CLEAR', transomTBarSize:'1.5', unitTBarControl:{source,size:'1.5' as const} };
    const repo = createHostedJobIntakeRepository({client});
    await repo.update({actorUserId:job.created_by_user_id,internalJobId:job.internal_job_id,expectedRevision:1,input:{customer:'Fixture',lifecycleStage:'Draft'},lines:[input]});
    const reopened = await createHostedJobIntakeRepository({client}).findById(job.internal_job_id);assert.ok(reopened);
    assert.deepEqual(reopened.lines[0].unitTBarControl,{source,size:'1.5'});
    assert.equal(reopened.lines[0].transomTBarSize,'1.5');
    assert.equal(withUnitTBarControl({...reopened.lines[0],config:'T/DD'},reopened.lines[0]).transomTBarSize,source==='automatic'?'2.25':'1.5');
    assert.ok(!reopened.lines[0].glassCalc || !('tBarControl' in reopened.lines[0].glassCalc));
  }
  console.log('T-bar automatic/manual provenance survives fresh hosted-adapter save/reopen (synthetic RPC).');
}
verifyTBarControlRoundTrip().catch(error=>{console.error(error);process.exitCode=1;});

async function verifyConsolidatedCopiesRoundTrip() {
  const { defaultDoorLine } = await import('./door-line-contract');
  const { addOrConsolidateDoor, editOrConsolidateDoor, changeDoorCopy } = await import('./door-entry-consolidation');
  let stored: Record<string, unknown>[] = [];
  const client: NativeJobRpcClient = { rpc: async (name, args) => {
    if (name === 'dg_update_native_job') stored = structuredClone(args.p_lines as Record<string, unknown>[]);
    return { data: { job, lines: stored }, error: null };
  } };
  const base = { ...defaultDoorLine('Interior'), lineId: line.line_id, lineIndex: 1, doorType: 'Molded', doorId: 'Bedroom 1', productCode: 'PRODUCT-A', doorSlabSku: 'SLAB-A' };
  const merged = addOrConsolidateDoor([base], { ...base, lineId: '44444444-4444-4444-8444-444444444444', doorId: 'Bedroom 3' });
  const repo = createHostedJobIntakeRepository({ client });
  await repo.update({ actorUserId: job.created_by_user_id, internalJobId: job.internal_job_id, expectedRevision: 1, input: { customer: 'Fixture', lifecycleStage: 'Draft' }, lines: merged.lines });
  const reopened = await createHostedJobIntakeRepository({ client }).findById(job.internal_job_id);
  assert.ok(reopened); assert.equal(reopened.lines[0].qty, 2);
  assert.deepEqual(reopened.lines[0].individualDoorIds, ['Bedroom 1','Bedroom 3']);
  assert.equal(reopened.lines[0].productCode,'PRODUCT-A'); assert.equal(reopened.lines[0].doorSlabSku,'SLAB-A');
  const split = changeDoorCopy(reopened.lines[0], 'split', 1, '', '44444444-4444-4444-8444-444444444444');
  assert.ok(split.separated);
  await repo.update({ actorUserId: job.created_by_user_id, internalJobId: job.internal_job_id, expectedRevision: 1, input: { customer: 'Fixture', lifecycleStage: 'Draft' }, lines: [split.line, { ...split.separated, lineIndex: 2, doorType: 'Corrected style' }] });
  const separated = await createHostedJobIntakeRepository({ client }).findById(job.internal_job_id);
  assert.ok(separated); assert.equal(separated.lines[1].doorId,'Bedroom 3');
  assert.equal(separated.lines[1].productCode,'PRODUCT-A'); assert.equal(separated.lines[0].qty,1);
  const reconsolidated = editOrConsolidateDoor(separated.lines, separated.lines[1].lineId, { ...separated.lines[1], doorType: separated.lines[0].doorType });
  assert.equal(reconsolidated.merged, true);
  await repo.update({ actorUserId: job.created_by_user_id, internalJobId: job.internal_job_id, expectedRevision: 1, input: { customer: 'Fixture', lifecycleStage: 'Draft' }, lines: reconsolidated.lines });
  const restored = await createHostedJobIntakeRepository({ client }).findById(job.internal_job_id);
  assert.ok(restored); assert.equal(restored.lines[0].qty, 2);
  assert.deepEqual(restored.lines[0].individualDoorIds, ['Bedroom 1','Bedroom 3','Bedroom 3']);
  assert.equal(restored.lines[1].lineStatus, 'Merged');
  assert.equal(restored.lines[0].productCode, 'PRODUCT-A'); assert.equal(restored.lines[0].doorSlabSku, 'SLAB-A');
  console.log('Added, separated and edit-reconsolidated IDs/product barcodes survive full save/fresh adapter reopen (synthetic RPC).');
}
verifyConsolidatedCopiesRoundTrip().catch(error => { console.error(error); process.exitCode = 1; });

async function verifyAtomicLabelRpcSelection() {
  const calls: { name: string; args: Record<string, unknown> }[] = [];
  const client: NativeJobRpcClient = { rpc: async (name,args) => {
    calls.push({name,args});
    return { data: {job,lines:[line]}, error: null };
  } };
  const repo = createHostedJobIntakeRepository({client});
  const command = {actorUserId:job.created_by_user_id,internalJobId:job.internal_job_id,expectedRevision:1,input:{customer:'Fixture'},lines:[{...(await import('./door-line-contract')).defaultDoorLine('Interior'),lineId:line.line_id,lineIndex:1}]};
  const labelChanges = [{lineId:line.line_id,changes:{individualDoorIds:{expected:[],value:['Door A']}}}];
  await repo.update({...command,labelChanges});
  assert.equal(calls[0].name,'dg_update_native_job_with_labels');
  assert.deepEqual(calls[0].args.p_label_changes,labelChanges);
  assert.equal(calls.length,1,'Combined quantity/ID change uses a single RPC');
  await repo.update(command);
  assert.equal(calls[1].name,'dg_update_native_job','Existing callers remain compatible');
  assert.ok(!('p_label_changes' in calls[1].args));
  const failed = createHostedJobIntakeRepository({client:{rpc:async(name) => { assert.equal(name,'dg_update_native_job_with_labels'); return {data:null,error:{message:'native_job.stale_labels'}}; }}});
  await assert.rejects(()=>failed.update({...command,labelChanges}));
  console.log('Atomic RPC routing, one-call save, unchanged old callers and fail-closed conflicts passed.');
}
verifyAtomicLabelRpcSelection().catch(error=>{console.error(error);process.exitCode=1;});
