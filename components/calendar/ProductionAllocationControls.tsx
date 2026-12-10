'use client';
import {useState,useRef,useCallback} from 'react';
import type {ProductionBoardCard} from '@/lib/production-board/types';
import {changeProductionAllocation,loadProductionAllocationAvailability,type AllocationRequest} from '@/lib/production-bookings/allocation-actions';
import {DateOnlyPicker} from '../jobs/DateOnlyPicker';
const createSecureCommandId=()=>crypto.randomUUID();
export function ProductionAllocationControls({card,onChanged}:{card:ProductionBoardCard;onChanged:(dates:string[])=>void}){
 const [operation,setOperation]=useState<AllocationRequest['operation']|null>(null);
 const [hours,setHours]=useState(String(card.shopHours??''));const [date,setDate]=useState(card.productionDate??'');
 const [reason,setReason]=useState('');const [closed,setClosed]=useState(false);const [tokens,setTokens]=useState<string[]>([]);const [ack,setAck]=useState(false);
 const [error,setError]=useState('');const [pending,setPending]=useState(false);const command=useRef('');
 const availability=useCallback((month:string,_id:string|null,_estimated:number|null)=>{if(!operation||!['split','partial','edit','add'].includes(operation))return Promise.resolve(null);const requested=['split','partial'].includes(operation)?Math.max(0,(card.shopHours??0)-Number(hours)):Number(hours);return loadProductionAllocationAvailability(month,card.bookingId,operation as 'split'|'partial'|'edit'|'add',requested);},[operation,hours,card.bookingId,card.shopHours]);
 const meta=card.allocation;if(!meta||!card.internalJobId)return null;
 const begin=(op:AllocationRequest['operation'])=>{command.current=createSecureCommandId();setOperation(op);setHours(String(op==='add'?Math.max(0,meta.differenceHours):card.shopHours??''));setDate(card.productionDate??'');setError('');setTokens([]);setAck(false);setClosed(false);setReason('');};
 const run=async(op:AllocationRequest['operation'])=>{
  if(pending)return;setPending(true);setError('');if(!command.current)command.current=createSecureCommandId();
  const result=await changeProductionAllocation({commandId:command.current,jobId:card.internalJobId!,expectedRevision:meta.planRevision,operation:op,input:{jobRevision:meta.jobRevision,bookingId:card.bookingId,updatedAt:card.updatedAt,
   ...(['split','partial','edit','add'].includes(op)?{hours:Number(hours),date:date||null}:{}),...(op==='reopen'?{reason}:{}),closedAcknowledged:closed,carryAcknowledgements:ack?tokens:[]}});
  setPending(false);if(!result.ok){setError(result.message);if(result.checkpoints){setTokens(result.checkpoints);setAck(false);}return;}
  setOperation(null);command.current='';onChanged([...new Set([card.productionDate,date].filter((v):v is string=>Boolean(v)))]);
 };
 return <section aria-label="Production allocations">
  <p>{card.shopHours??'?'}/{meta.totalHours}h · {meta.completedHours}h completed · {meta.outstandingHours}h outstanding{meta.startedAt?' · Started':''}</p>
  {meta.differenceHours!==0?<p role="status">{Math.abs(meta.differenceHours)}h {meta.differenceHours>0?'not allocated':'over the job total'} — review allocations. Dates and hours have been kept.</p>:null}
  {!operation?<div className="calendar-note-actions">
   {!meta.startedAt?<button type="button" disabled={pending||card.locked} onClick={()=>{begin('start');void run('start');}}>Mark started</button>:null}
   {!card.completedAt?<><button type="button" disabled={pending||card.locked} onClick={()=>begin('split')}>Split</button><button type="button" disabled={pending||card.locked||!card.productionDate} onClick={()=>begin('partial')}>Partial complete</button><button type="button" disabled={pending||card.locked||!card.productionDate} onClick={()=>{begin('complete');void run('complete');}}>Complete</button><button type="button" disabled={pending||card.locked} onClick={()=>begin('edit')}>Edit allocation</button></>:<button type="button" disabled={pending||card.locked} onClick={()=>begin('reopen')}>Reopen</button>}
   {meta.differenceHours>0?<button type="button" disabled={pending||card.locked} onClick={()=>begin('add')}>Allocate remaining hours</button>:null}
  </div>:<form onSubmit={event=>{event.preventDefault();void run(operation);}}>
   <h3>{({split:'Split production',partial:'Partially complete production',edit:'Edit allocation',reopen:'Reopen allocation',add:'Allocate remaining hours',start:'Mark started',complete:'Complete allocation',move:'Move allocation',retire:'Remove allocation'})[operation]}</h3>
   {['split','partial','edit','add'].includes(operation)?<>
    <label>{operation==='partial'?'Hours completed':operation==='split'?'Hours to keep on the original item':'Allocation hours'}<input autoFocus type="number" min="0.01" step="0.01" value={hours} onChange={e=>{setHours(e.target.value);setAck(false);}} required disabled={pending}/></label>
    <label>{['split','partial'].includes(operation)?'Remaining work date':'Production date'}<DateOnlyPicker ariaLabel="Allocation date" id={`allocation-date-${card.bookingId}`} value={date} onChange={value=>{setDate(value);setAck(false);}} disabled={pending} capacity={{estimatedHours:Number(hours)||null,internalJobId:card.internalJobId,loadAvailability:availability}}/></label>
    <small>A blank date keeps outstanding work in Needs Attention. Other allocations are unchanged.</small>
   </>:null}
   {operation==='reopen'?<label>Reason<input value={reason} required maxLength={500} disabled={pending} onChange={e=>setReason(e.target.value)}/></label>:null}
   {error==='Confirm scheduling on the closed day.'?<label><input type="checkbox" checked={closed} onChange={e=>setClosed(e.target.checked)}/>Schedule on this closed day</label>:null}
   {tokens.length?<label><input type="checkbox" checked={ack} onChange={e=>setAck(e.target.checked)}/>These affected hours are not included in Actual Carry. If already included, cancel and reconcile before continuing.</label>:null}
   <footer><button type="button" disabled={pending} onClick={()=>setOperation(null)}>Cancel</button><button type="submit" disabled={pending||(tokens.length>0&&!ack)}>{pending?'Saving…':'Apply'}</button></footer>
  </form>}
  {error?<p role="alert">{error}</p>:null}
 </section>;
}
