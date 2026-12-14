'use client';
import {useEffect,useRef,useState} from 'react';
import type {ProductionBoardCard} from '@/lib/production-board/types';
import {loadProductionHourReview,loadHourProposalCapacity} from '@/lib/production-bookings/hour-review-actions';
import {changeProductionAllocation} from '@/lib/production-bookings/allocation-actions';
type Review=NonNullable<Awaited<ReturnType<typeof loadProductionHourReview>>>;
type Capacity=Awaited<ReturnType<typeof loadHourProposalCapacity>>;
export function CombineProductionAllocations({card,onCancel,onChanged}:{card:ProductionBoardCard;onCancel:()=>void;onChanged:(dates:string[])=>void}){
 const [review,setReview]=useState<Review|null>(null),[destination,setDestination]=useState('');
 const [capacity,setCapacity]=useState<Capacity>(null),[previewReady,setPreviewReady]=useState(false);
 const [error,setError]=useState(''),[pending,setPending]=useState(false);
 const command=useRef('');
 useEffect(()=>{let active=true;void loadProductionHourReview(card.internalJobId!).then(value=>{
  if(!active)return;
  const source=value?.items.find(r=>r.id===card.bookingId);
  if(!value||!source||source.completed||!source.eligible||source.updatedAt!==card.updatedAt||value.planRevision!==card.allocation?.planRevision||value.jobRevision!==card.allocation?.jobRevision){setError('Production changed or could not be reviewed. Reload before combining.');return;}
  setReview(value);const eligible=value.items.filter(r=>r.id!==source.id&&!r.completed&&r.eligible);
  if(eligible.length===1)setDestination(eligible[0].id);
 }).catch(()=>{if(active)setError('Production could not be reviewed. Reload and try again.');});return()=>{active=false;};},[card]);
 const source=review?.items.find(r=>r.id===card.bookingId),target=review?.items.find(r=>r.id===destination);
 useEffect(()=>{let active=true;
  if(!source||!target)return;
  void loadHourProposalCapacity(card.internalJobId!,[{id:source.id,hours:0},{id:target.id,hours:Math.round((source.hours+target.hours)*100)/100}]).then(value=>{if(active){setCapacity(value);setPreviewReady(true);}}).catch(()=>{if(active){setCapacity(null);setPreviewReady(true);}});
  return()=>{active=false;};
 },[card.internalJobId,source,target]);
 const run=async()=>{
  if(pending||!source||!target||!previewReady)return;
  setPending(true);setError('');if(!command.current)command.current=crypto.randomUUID();
  const result=await changeProductionAllocation({commandId:command.current,jobId:card.internalJobId!,expectedRevision:review!.planRevision!,operation:'combine',input:{jobRevision:review!.jobRevision,bookingId:source.id,updatedAt:source.updatedAt,destinationId:target.id,destinationUpdatedAt:target.updatedAt}});
  setPending(false);if(!result.ok){setError(result.message);return;}
  onChanged([...new Set([source.date,target.date].filter((date):date is string=>Boolean(date)))]);
 };
 return <form onSubmit={e=>{e.preventDefault();void run();}}><h3>Combine production</h3>
  {!review&&!error?<p>Loading…</p>:null}
  {review?<label>Receiving allocation<select disabled={pending} value={destination} onChange={e=>{setDestination(e.target.value);setPreviewReady(false);setCapacity(null);setError('');command.current='';}}><option value="">Select allocation</option>{review.items.filter(r=>r.id!==card.bookingId&&!r.completed&&r.eligible).map(r=><option key={r.id} value={r.id}>{r.date??'Unscheduled'} · {r.hours}h</option>)}</select></label>:null}
  {review&&!review.items.some(r=>r.id!==card.bookingId&&!r.completed&&r.eligible)?<p>No other outstanding allocation is available. Completed production cannot receive these hours.</p>:null}
  {source&&target?<><p>{source.date??'Unscheduled'}: {source.hours} → 0h · {target.date??'Unscheduled'}: {target.hours} → {Math.round((source.hours+target.hours)*100)/100}h</p><p>Total {review!.total}h unchanged · Calculated {review!.calculated??'?'}h · Adjustment {review!.adjustment??'?'}h</p>
   {!previewReady?<p>Loading capacity…</p>:capacity===null?<p>Capacity unavailable; review the affected dates before confirming.</p>:capacity.map(day=><p key={day.date}>{day.date}: {day.before??'?'} → {day.projected??'?'} / {day.available??'?'}h{day.projected!==null&&day.available!==null&&day.projected>day.available?' · Over capacity':''}{day.closed?' · Closed':''}</p>)}
   {!source.date||!target.date?<p>Unscheduled work consumes no dated capacity.</p>:null}<p>The receiving date stays unchanged. Completed production is preserved.</p></>:null}
  {error?<p role="alert">{error}</p>:null}
  <footer><button type="button" disabled={pending} onClick={onCancel}>Cancel</button><button type="submit" disabled={pending||!source||!target||!previewReady}>{pending?'Saving…':'Combine'}</button></footer>
 </form>;
}
