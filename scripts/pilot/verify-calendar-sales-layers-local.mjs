// Disposable in-memory PostgreSQL, never connects to a hosted project.
// Usage: node scripts/pilot/verify-calendar-sales-layers-local.mjs /absolute/path/to/pglite/dist/index.js
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { randomUUID } from 'node:crypto';
import { setupDisposablePilotDatabase } from './disposable-pilot-test-db.mjs';

const db = await setupDisposablePilotDatabase(process.argv[2]);
const sql = name => readFileSync(new URL('../../supabase/pilot/' + name, import.meta.url), 'utf8');
const one = async (query, args = []) => Object.values((await db.query(query, args)).rows[0])[0];
const actor = 'aaaaaaaa-0000-4000-8000-000000000001';
const outsider = 'aaaaaaaa-0000-4000-8000-000000000002';
const alice = 'bbbbbbbb-0000-4000-8000-000000000001';
const otherAlice = 'bbbbbbbb-0000-4000-8000-000000000002';
const departed = 'bbbbbbbb-0000-4000-8000-000000000003';
const schema = 'dg_blank_pilot';
const asActor = async id => {
  await db.exec('RESET ROLE');
  await one("SELECT set_config('request.jwt.claim.sub', $1, false)", [id]);
  await db.exec('SET ROLE authenticated');
};
try {
  assert.equal(await one('SELECT count(*)::int FROM dg_blank_pilot.dg_production_bookings'),0);
  await db.exec(`INSERT INTO auth.users(id) VALUES ('${actor}'),('${outsider}');
    INSERT INTO ${schema}.dg_user_profiles(user_id,display_name,company_location,is_manager,must_change_password)
      VALUES ('${actor}','Synthetic Admin','Fictional Login',true,false),('${outsider}','Synthetic Outsider','Other',false,false);
    SELECT ${schema}.dg_refresh_effective_module_grants('${actor}','{"administration":"use","jobs":"use","calendar":"use"}');
    INSERT INTO ${schema}.dg_sales_roster_location_aliases VALUES ('Fictional Login','Fictional Shop');
    INSERT INTO ${schema}.dg_capacity_staff(staff_id,company_location,display_name,active,sales_staff,created_by_user_id,updated_by_user_id)
      VALUES ('${alice}','Fictional Shop','Alice Fiction',true,true,'${actor}','${actor}'),
             ('${otherAlice}','Other','Alice Fiction',true,true,'${actor}','${actor}'),
             ('${departed}','Fictional Shop','Former Fiction',true,true,'${actor}','${actor}');`);
  await assert.rejects(()=>db.exec(sql('003-calendar-salesperson-layers-candidate.sql')),/disposable_local_target_required/);
  await db.exec('ROLLBACK');
  await db.exec("SET doorgo.calendar_layers_target = 'disposable-local'");
  await db.exec(sql('003-calendar-salesperson-layers-candidate.sql'));
  // Local only: allow the real Calendar create entry point for this rehearsal.
  await db.exec(`GRANT EXECUTE ON FUNCTION ${schema}.create_calendar_item(uuid,text,date,uuid,text,text,text,numeric,text,text,text,text) TO authenticated;`);
  await asActor(outsider);
  await assert.rejects(()=>one('SELECT dg_blank_pilot.dg_load_calendar_sales_staff()'),/permission_required|access_required/);
  await asActor(actor);
  const roster = await one('SELECT dg_blank_pilot.dg_load_calendar_sales_staff()');
  assert.deepEqual(roster.map(row=>row.id),[alice,departed]);
  assert.equal(roster[0].colorName,'Alice Fiction');
  const create = (kind, name, salesperson, jobId=null) => one(
    'SELECT dg_blank_pilot.create_calendar_item($1,$2,$3,$4,$5,NULL,$6,$7,NULL,NULL,$8,NULL)',
    [randomUUID(),kind,'2027-01-04',jobId,name,salesperson,kind==='production'?1:null,kind==='note'?name:null]);
  await create('production','Fictional booking','Alice Fiction');
  await create('production','Former booking','Former Fiction');
  await create('delivery','Fictional delivery','Alice Fiction');
  await create('customer_pickup','Fictional pickup','Alice Fiction');
  await create('note','Fictional note','Alice Fiction');
  // New Job snapshots get the same ID through the canonical create RPC.
  const saved = await one('SELECT dg_blank_pilot.dg_create_native_job($1,$2,NULL,NULL,$3::jsonb,$4::jsonb)',[
    randomUUID(),'native',JSON.stringify({customer:'Linked fictional job',salesperson:'Alice Fiction',lifecycle_stage:'Confirmed Job',shop_hours:0.25,shop_hours_source:'Estimated',po_numbers:[],production_model:{calculated:0.25}}), JSON.stringify([{line_index:1,line_status:'Active',mode:'Interior',config:'D',width:'30',height:'80',qty:1,door_type:'Fictional test door'}])]);
  const jobId = saved.job.internal_job_id;
  await db.exec('RESET ROLE');
  assert.equal(await one("SELECT salesperson_staff_id FROM dg_blank_pilot.dg_production_bookings WHERE title='Fictional booking'"),alice);
  assert.equal(await one("SELECT salesperson_staff_id FROM dg_blank_pilot.dg_native_jobs WHERE internal_job_id=$1",[jobId]),alice);
  assert.equal(await one("SELECT count(*)::int FROM dg_blank_pilot.dg_calendar_items WHERE item_type IN ('delivery','customer_pickup','note')"),3);
  await db.exec(`UPDATE ${schema}.dg_capacity_staff SET display_name='Avery Fiction' WHERE staff_id='${alice}';
    UPDATE ${schema}.dg_capacity_staff SET active=false,sales_staff=false WHERE staff_id='${departed}';`);
  await asActor(actor);
  const changed = await one('SELECT dg_blank_pilot.dg_load_calendar_sales_staff()');
  assert.equal(changed.find(s=>s.id===alice).name,'Avery Fiction');
  assert.equal(changed.find(s=>s.id===alice).colorName,'Alice Fiction');
  assert.equal(changed.find(s=>s.id===departed).active,false);
  await create('production','Renamed new booking','Avery Fiction');
  await create('production','Linked fictional job','Alice Fiction',jobId);
  await db.exec('RESET ROLE');
  assert.equal(await one("SELECT salesperson_staff_id FROM dg_blank_pilot.dg_production_bookings WHERE title='Fictional booking'"),alice);
  assert.equal(await one("SELECT salesperson_staff_id FROM dg_blank_pilot.dg_production_bookings WHERE title='Renamed new booking'"),alice);
  assert.equal(await one("SELECT salesperson_staff_id FROM dg_blank_pilot.dg_production_bookings WHERE title='Former booking'"),departed);
  assert.equal(await one("SELECT salesperson_staff_id FROM dg_blank_pilot.dg_production_bookings WHERE linked_internal_job_id=$1",[jobId]),alice,'late booking inherits saved Job identity after rename');
  // Allocation splits use a whole-row copy: retain the staff ID even after departure.
  await db.exec(`DO $$ DECLARE child dg_blank_pilot.dg_production_bookings%ROWTYPE; BEGIN
    SELECT * INTO child FROM dg_blank_pilot.dg_production_bookings WHERE title='Former booking';
    child.booking_id := 'fictional-split'; child.title := 'Fictional split';
    INSERT INTO dg_blank_pilot.dg_production_bookings SELECT (child).*;
    child.booking_id := 'fictional-unassigned'; child.title := 'Fictional unassigned'; child.salesperson := NULL; child.salesperson_staff_id := NULL;
    INSERT INTO dg_blank_pilot.dg_production_bookings SELECT (child).*;
  END $$;`);
  assert.equal(await one("SELECT salesperson_staff_id FROM dg_blank_pilot.dg_production_bookings WHERE booking_id='fictional-split'"),departed);
  assert.equal(await one("SELECT salesperson_staff_id FROM dg_blank_pilot.dg_production_bookings WHERE booking_id='fictional-unassigned'"),null);
  // Unchanged name in a subsequent booking save does not re-resolve after rename.
  await db.exec("UPDATE dg_blank_pilot.dg_production_bookings SET salesperson=salesperson WHERE title='Fictional booking'");
  assert.equal(await one("SELECT salesperson_staff_id FROM dg_blank_pilot.dg_production_bookings WHERE title='Fictional booking'"),alice);
  console.log('PASS disposable schema: scoped roster, denied outsider, canonical new Job/production assignment, rename, inactive history, delivery/pickup/note persistence');
} finally { await db.close(); }
