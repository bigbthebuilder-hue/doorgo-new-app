'use client';
import {useState,useRef,useCallback} from 'react';
import type {ProductionBoardCard} from '@/lib/production-board/types';
import {changeProductionAllocation,loadProductionAllocationAvailability,type AllocationRequest} from '@/lib/production-bookings/allocation-actions';
import {CombineProductionAllocations} from './CombineProductionAllocations';
import {ActionGroup,Button} from '../ui/Controls';
import {ManualHoursIndicator} from './ManualHoursIndicator';
import {DateOnlyPicker} from '../jobs/DateOnlyPicker';
const createSecureCommandId=()=>crypto.randomUUID();
export function ProductionAllocationControls({card,onChanged,onOperationChange}:{card:ProductionBoardCard;onChanged:(dates:string[])=>void;onOperationChange?:(active:boolean)=>void}){
 const [operation,setOperation]=useState<AllocationRequest['operation']|null>(null);
 const [hours,setHours]=useState(String(card.shopHours??''));const [date,setDate]=useState(card.productionDate??'');
 const [closed,setClosed]=useState(false);
 const [error,setError]=useState('');const [pending,setPending]=useState(false);const command=useRef('');
 const availability=useCallback((month:string)=>{if(!operation||!['split','partial','edit','add'].includes(operation))return Promise.resolve(null);const requested=['split','partial'].includes(operation)?Math.max(0,(card.shopHours??0)-Number(hours)):Number(hours);return loadProductionAllocationAvailability(month,card.bookingId,operation as 'split'|'partial'|'edit'|'add',requested);},[operation,hours,card.bookingId,card.shopHours]);
 const meta=card.allocation;if(!meta||!card.internalJobId)return null;
 const begin=(op:AllocationRequest['operation'])=>{command.current=createSecureCommandId();setOperation(op);onOperationChange?.(true);setHours(String(op==='add'?1:card.shopHours??''));setDate(card.productionDate??'');setError('');setClosed(false);};
 const run=async(op:AllocationRequest['operation'])=>{
  if(pending)return;setPending(true);setError('');if(!command.current)command.current=createSecureCommandId();
  const result=await changeProductionAllocation({commandId:command.current,jobId:card.internalJobId!,expectedRevision:meta.planRevision,operation:op,input:{jobRevision:meta.jobRevision,bookingId:card.bookingId,updatedAt:card.updatedAt,
   ...(['split','partial','edit','add'].includes(op)?{hours:Number(hours),date:date||null}:{}),closedAcknowledged:closed,hoursConfirmed:true}});
  setPending(false);if(!result.ok){setError(result.message);return;}
  setOperation(null);onOperationChange?.(false);command.current='';onChanged([...new Set([card.productionDate,date].filter((v):v is string=>Boolean(v)))]);
 };
 if(operation==='combine')return <section className="production-controls"><CombineProductionAllocations card={card} onCancel={()=>{setOperation(null);onOperationChange?.(false);}} onChanged={dates=>{setOperation(null);onOperationChange?.(false);onChanged(dates);}}/></section>;
 const numeric=Number(hours);const needsHours=operation&&['split','partial','edit','add'].includes(operation);
 const valid=!needsHours||(hours.trim()!==''&&Number.isFinite(numeric)&&numeric>0&&Math.abs(numeric*100-Math.round(numeric*100))<1e-6&&(!['split','partial'].includes(operation!)||numeric<Number(card.shopHours)));
 return <section className="production-controls" aria-label="Production allocations">
  <p>{card.shopHours??'?'}h allocation · {meta.completedHours}h completed · {meta.outstandingHours}h outstanding</p>
  {operation?<ManualHoursIndicator calculated={meta.calculatedHours} adjustment={meta.manualAdjustment}/>:null}
  {!operation?<div className="dg-production-groups">
   <ActionGroup label="Schedule" icon="schedule">
    <small>{card.shopHours??'?'}h on this allocation · Total {meta.totalHours}h</small>
    <ManualHoursIndicator calculated={meta.calculatedHours} adjustment={meta.manualAdjustment}/>
    {!card.completedAt?<><Button icon="edit" disabled={pending||card.locked} onClick={()=>begin('edit')}>Edit allocation</Button><Button icon="split" disabled={pending||card.locked} onClick={()=>begin('split')}>Split</Button>{meta.combineEligible?<Button icon="combine" disabled={pending||card.locked} onClick={()=>begin('combine')}>Combine</Button>:null}</>:<Button icon="add" disabled={pending||card.locked} onClick={()=>begin('add')}>Add production hours</Button>}
   </ActionGroup>
   <ActionGroup label="Production Progress" icon="progress">
    {!meta.startedAt?<Button icon="start" disabled={pending||card.locked} onClick={()=>{begin('start');void run('start');}}>Mark started</Button>:null}
    {meta.startedAt&&meta.completedHours===0?<Button icon="reopen" disabled={pending||card.locked} onClick={()=>begin('unstart')}>Mark not started</Button>:null}
    {!card.completedAt?<><Button icon="progress" disabled={pending||card.locked||!card.productionDate} onClick={()=>begin('partial')}>Partial complete</Button><Button icon="complete" disabled={pending||card.locked||!card.productionDate} onClick={()=>{begin('complete');void run('complete');}}>Complete</Button></>:<Button icon="reopen" disabled={pending||card.locked} onClick={()=>begin('reopen')}>Reopen</Button>}
   </ActionGroup>
  </div>:<form onSubmit={event=>{event.preventDefault();if(valid)void run(operation);}}>
   <h3>{({unstart:'Mark not started',split:'Split production',partial:'Partially complete production',edit:'Edit allocation',reopen:'Reopen allocation',add:'Add production hours',start:'Mark started',complete:'Complete allocation',move:'Move allocation',retire:'Remove allocation'})[operation]}</h3>
   {['split','partial','edit','add'].includes(operation)?<>
    <label>{operation==='partial'?'Hours completed':operation==='split'?'Hours to keep on the original item':'Allocation hours'}<input autoFocus type="number" min="0.01" step="0.01" value={hours} onChange={e=>{setHours(e.target.value);}} required disabled={pending}/></label>
    <label>{['split','partial'].includes(operation)?'Remaining work date':'Production date'}<DateOnlyPicker ariaLabel="Allocation date" id={`allocation-date-${card.bookingId}`} value={date} onChange={value=>{setDate(value);}} disabled={pending} capacity={{estimatedHours:Number(hours)||null,internalJobId:card.internalJobId,loadAvailability:availability}}/></label>
    <small>A blank date keeps outstanding work in Needs Attention. Other allocations are unchanged.</small>
   </>:null}
   {operation==='unstart'?<p>Clear Started for this job? All production must be outstanding. Allocations stay separate.</p>:null}
   {operation==='reopen'?<p>Return this allocation to outstanding production? Completed history is preserved.</p>:null}
   {error==='Confirm scheduling on the closed day.'?<label><input type="checkbox" checked={closed} onChange={e=>setClosed(e.target.checked)}/>Schedule on this closed day</label>:null}
   {operation==='edit'?<p>Total {meta.totalHours} → {Math.round((meta.totalHours+Number(hours)-Number(card.shopHours))*100)/100}h · Completed {meta.completedHours}h unchanged</p>:null}
   <footer><button type="button" disabled={pending} onClick={()=>{setOperation(null);onOperationChange?.(false);}}>Cancel</button><button type="submit" disabled={pending||!valid||(operation==='add'&&!date)}>{pending?'Saving…':'Apply'}</button></footer>
  </form>}
  {error?<p role="alert">{error}</p>:null}
 </section>;
}
