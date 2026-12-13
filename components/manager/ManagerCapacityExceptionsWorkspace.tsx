'use client';
import {useAdminEditor,useAdminNavigation} from './AdminEditing';

import { useActionState, useMemo, useState } from 'react';
import { useRouter } from 'next/navigation';
import type { CapacityStaff, ManagerCapacityConfiguration } from '@/lib/manager/capacity-configuration';
import { configuredStaffForDate, configuredWorkingDaysForDate, exceptionalCapacity, type ClosureRecord, type ManagerCapacityExceptions, type SpecialDayRecord, type SpecialDayStaff } from '@/lib/manager/capacity-exceptions';
import { deleteClosure, deleteSpecialDay, saveCapacityOverride, saveClosure, saveSpecialDay, toggleHoliday } from '@/lib/manager/capacity-exception-actions';
import type { ManagerActionState } from '@/lib/manager/capacity-actions';

const initial: ManagerActionState = { ok: false, message: '' };
function Result({ state }: { state: ManagerActionState }) { return state.message ? <p aria-live="polite" role="status">{state.message}</p> : null; }

export function ManagerCapacityExceptionsWorkspace({ canEdit, data, roster, workweeks }: { canEdit: boolean; data: ManagerCapacityExceptions; roster: CapacityStaff[]; workweeks: ManagerCapacityConfiguration['workweeks'] }) {
  const request=useAdminNavigation();
  const router = useRouter();
  const [type, setType] = useState<'closed' | 'special'>('closed');
  const [closure, setClosure] = useState<ClosureRecord | null>(null);
  const [special, setSpecial] = useState<SpecialDayRecord | null>(null);
  return <div className="manager-capacity-exceptions">
    <section>
      <div className="manager-section-heading"><div><h2>Closures &amp; Special Days</h2><p>Choose whether the date is closed or operating with a special staff roster.</p></div></div>
      <fieldset className="manager-exception-type"><legend>Exception type</legend><label><input checked={type === 'closed'} name="exceptionType" onChange={() => request(()=>setType('closed'))} type="radio"/>Closed</label><label><input checked={type === 'special'} name="exceptionType" onChange={() => request(()=>setType('special'))} type="radio"/>Open / Special Day</label></fieldset>
      {type === 'closed'
        ? <ClosureEditor canEdit={canEdit} record={closure} onDone={() => { setClosure(null); router.refresh(); }}/>
        : <SpecialDayEditor canEdit={canEdit} key={special?.specialDayId ?? 'new-special'} record={special} roster={roster} workweeks={workweeks} onDone={() => { setSpecial(null); router.refresh(); }}/>
      }
      <div className="manager-exception-records"><div><h3>Closures</h3><div className="manager-staff-list">{data.closures.map(item => <button disabled={!canEdit} key={item.closureId} onClick={() => request(()=>{ setClosure(item); setType('closed'); })}><strong>{item.title}</strong><span>{item.startDate === item.endDate ? item.startDate : `${item.startDate} – ${item.endDate}`}</span><span>Closed · 0h</span></button>)}</div></div><div><h3>Special Days</h3><div className="manager-staff-list">{data.specialDays.map(item => <button disabled={!canEdit} key={item.specialDayId} onClick={() => request(()=>{ setSpecial(item); setType('special'); })}><strong>{item.title}</strong><span>{item.date}</span><span>{item.calculatedCapacity}h · {item.staff.length} staff</span></button>)}</div></div></div>
    </section>
    <section><div className="manager-section-heading"><div><h2>Stat Holidays</h2><p>Region {data.regionCode}. Generated holidays are On/Off only.</p></div><div><button onClick={() => request(()=>router.push(`/manager?year=${data.year - 1}`))} type="button">{data.year - 1}</button><strong>{data.year}</strong><button onClick={() => request(()=>router.push(`/manager?year=${data.year + 1}`))} type="button">{data.year + 1}</button></div></div><div className="manager-staff-list">{data.holidays.map(item => <HolidayToggle canEdit={canEdit} item={item} year={data.year} key={item.holidayKey}/>)}</div></section>
    <section><h2>Capacity Overrides</h2><p>Final date-level available Production capacity. Blank restores calculated capacity.</p><OverrideEditor canEdit={canEdit}/><div className="manager-staff-list">{data.overrides.map(item => <div key={item.date}><strong>{item.date}</strong><span>Calculated {item.calculatedCapacity ?? 'unknown'}h · Override {item.overrideCapacity}h</span></div>)}</div></section>
  </div>;
}

function ClosureEditor({ canEdit, record, onDone }: { canEdit: boolean; record: ClosureRecord | null; onDone: () => void }) {
  const editor=useAdminEditor();
  const [state, action, pending] = useActionState(async (s: ManagerActionState, d: FormData) => { const result = await editor.run(()=>saveClosure(s, d)); if (result.ok) onDone(); return result; }, initial);
  const [removeState, remove, removing] = useActionState(async (s: ManagerActionState, d: FormData) => { const result = await editor.run(()=>deleteClosure(s, d)); if (result.ok) onDone(); return result; }, initial);
  return <form {...editor.formProps} action={action} className="manager-workweek" key={record?.closureId ?? 'new-closure'}><input name="closureId" type="hidden" value={record?.closureId ?? ''}/><input name="revision" type="hidden" value={record?.revision ?? ''}/><label>Start Date<input disabled={!canEdit} name="startDate" required type="date" defaultValue={record?.startDate}/></label><label>End Date<input disabled={!canEdit} name="endDate" required type="date" defaultValue={record?.endDate}/></label><label>Title<input disabled={!canEdit} name="title" required defaultValue={record?.title}/></label><label>Details<input disabled={!canEdit} name="details" defaultValue={record?.details ?? ''}/></label><span className="manager-readonly-capacity">Production capacity: 0h</span><button disabled={!canEdit || pending}>{pending ? 'Saving…' : 'Save Closure'}</button>{record ? <button disabled={removing} formAction={remove}>Delete Closure</button> : null}<Result state={state.message ? state : removeState}/></form>;
}

function SpecialDayEditor({ canEdit, record, roster, workweeks, onDone }: { canEdit: boolean; record: SpecialDayRecord | null; roster: CapacityStaff[]; workweeks: ManagerCapacityConfiguration['workweeks']; onDone: () => void }) {
  const [date, setDate] = useState(record?.date ?? '');
  const [selectedIds, setSelectedIds] = useState(() => new Set(record?.staff.map(item => item.staffId) ?? []));
  const editor=useAdminEditor(d=>{setDate(String(d.get('date')??''));setSelectedIds(new Set(d.getAll('staffId').map(String)));});
  const existingIds = useMemo(() => record?.staff.map(item => item.staffId) ?? [], [record]);
  const candidates = useMemo(() => date ? configuredStaffForDate(roster, date, configuredWorkingDaysForDate(workweeks, date), existingIds) : [], [date, existingIds, roster, workweeks]);
  const calculatedCapacity = exceptionalCapacity(candidates.filter(item => selectedIds.has(item.staffId)));
  const [state, action, pending] = useActionState(async (s: ManagerActionState, d: FormData) => { const result = await editor.run(()=>saveSpecialDay(s, d)); if (result.ok) onDone(); return result; }, initial);
  const [removeState, remove, removing] = useActionState(async (s: ManagerActionState, d: FormData) => { const result = await editor.run(()=>deleteSpecialDay(s, d)); if (result.ok) onDone(); return result; }, initial);
  const toggleStaff = (staffId: string) => setSelectedIds(current => { const next = new Set(current); if (next.has(staffId)) next.delete(staffId); else next.add(staffId); return next; });
  return <form {...editor.formProps} action={action} className="manager-editor" key={record?.specialDayId ?? 'new-special'}><input name="specialDayId" type="hidden" value={record?.specialDayId ?? ''}/><input name="revision" type="hidden" value={record?.revision ?? ''}/><div className="manager-form-row"><label>Date<input disabled={!canEdit} name="date" onChange={event => setDate(event.target.value)} required type="date" value={date}/></label><label>Title<input disabled={!canEdit} name="title" required defaultValue={record?.title}/></label><label>Details<input disabled={!canEdit} name="details" defaultValue={record?.details ?? ''}/></label></div>{date ? <StaffChecklist canEdit={canEdit} candidates={candidates} selectedIds={selectedIds} toggleStaff={toggleStaff}/> : <p className="manager-special-date-prompt">Select a date to load staff capacity.</p>}<output className="manager-readonly-capacity" aria-live="polite">Calculated Production capacity: {calculatedCapacity}h</output><p className="manager-capacity-hint">For a different final capacity, use Capacity Overrides.</p><footer><button disabled={!canEdit || pending}>{pending ? 'Saving…' : 'Save Special Day'}</button>{record ? <button disabled={removing} formAction={remove}>Delete Special Day</button> : null}</footer><Result state={state.message ? state : removeState}/></form>;
}

function StaffChecklist({canEdit,candidates,selectedIds,toggleStaff}:{canEdit:boolean;candidates:SpecialDayStaff[];selectedIds:Set<string>;toggleStaff:(staffId:string)=>void}){const groups:Array<{start:number;staff:SpecialDayStaff[]}>=[];for(let start=0;start<candidates.length;start+=10)groups.push({start,staff:candidates.slice(start,start+10)});return <fieldset className="manager-special-staff" disabled={!canEdit}><legend>Staff Working That Date</legend>{groups.map(group=><div className="manager-special-staff-group" key={group.start}>{candidates.length>10?<h4>Staff {group.start+1}–{group.start+group.staff.length}</h4>:null}{group.staff.map(staff=><label key={staff.staffId}><input checked={selectedIds.has(staff.staffId)} name="staffId" onChange={()=>toggleStaff(staff.staffId)} type="checkbox" value={staff.staffId}/><strong>{staff.displayName}</strong><span>— {staff.capacityRole==='direct_production'?`${staff.productiveHours}h production`:'Support'}</span></label>)}</div>)}</fieldset>}

function HolidayToggle({canEdit,item,year}:{canEdit:boolean;item:ManagerCapacityExceptions['holidays'][number];year:number}){const [enabled,setEnabled]=useState(item.enabled);const editor=useAdminEditor(d=>setEnabled(d.has('holidayEnabled')));const router=useRouter();const[state,action,pending]=useActionState(async(s:ManagerActionState,d:FormData)=>{const result=await editor.run(()=>toggleHoliday(s,d));if(result.ok)router.refresh();return result;},initial);return <form {...editor.formProps} action={action}><input name="year" type="hidden" value={year}/><input name="holidayKey" type="hidden" value={item.holidayKey}/><input name="enabled" type="hidden" value={String(enabled)}/><strong>{item.name}</strong><span>{item.date}</span><label><input type="checkbox" name="holidayEnabled" disabled={!canEdit||pending} checked={enabled} onChange={e=>setEnabled(e.target.checked)}/>On</label><button disabled={!canEdit||pending}>{pending?'Saving…':'Save Holiday'}</button><Result state={state}/></form>;}
function OverrideEditor({ canEdit }: { canEdit: boolean }) { const editor=useAdminEditor();const router = useRouter(); const [state, action, pending] = useActionState(async (s: ManagerActionState, d: FormData) => { const result = await editor.run(()=>saveCapacityOverride(s, d)); if (result.ok) router.refresh(); return result; }, initial); return <form {...editor.formProps} action={action} className="manager-workweek"><label>Date<input disabled={!canEdit} name="date" required type="date"/></label><label>Override capacity<input disabled={!canEdit} max="999" min="0" name="overrideCapacity" step=".25" type="number"/></label><label>Reason<input disabled={!canEdit} name="reason"/></label><button disabled={!canEdit || pending}>{pending ? 'Saving…' : 'Save / Clear Override'}</button><Result state={state}/></form>; }
