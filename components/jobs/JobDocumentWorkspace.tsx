'use client';
import {useCallback,useRef,useState,type ComponentProps} from 'react';
import Link from 'next/link';
import {WorkOrderPreview} from './WorkOrderPreview';
import {DoorLabelDialog} from './DoorLabelDialog';
import {verifySavedJobDocumentRevision} from '@/lib/jobs/saved-job-print-actions';
import type {NativeJobAggregate} from '@/lib/jobs/job-intake-types';
type WorkOrderProps=ComponentProps<typeof WorkOrderPreview>;
export function JobDocumentWorkspace({job,workOrder,initialKind='work-order'}:{job:NativeJobAggregate;workOrder:WorkOrderProps;initialKind?:'work-order'|'labels'}){
 const [tab,setTab]=useState(initialKind),[labelsOpened,setLabelsOpened]=useState(initialKind==='labels'),[error,setError]=useState(''),[checking,setChecking]=useState(false);
 const checkLock=useRef(false);
 const verify=useCallback(async()=>{
  if(checkLock.current)return false;checkLock.current=true;setChecking(true);
  try{const result=await verifySavedJobDocumentRevision(job.internalJobId,job.revision);setError(result.ok?'':result.message);return result.ok;}
  catch{setError('The saved Job could not be verified. Reload before printing.');return false;}
  finally{checkLock.current=false;setChecking(false);}
 },[job.internalJobId,job.revision]);
 if(job.revision!==workOrder.sourceRevision||job.internalJobId!==workOrder.internalJobId)return <p role="alert">The saved document revisions differ. Reload the workspace.</p>;
 return <main className="job-document-workspace" aria-busy={checking||undefined}>
  <header className="job-document-header"><div><h1>{workOrder.visibleIdentifier}</h1><p>Saved Job documents · Revision {job.revision}</p></div><nav aria-label="Document navigation"><Link className="app-button app-button-secondary" href={`/jobs/${job.internalJobId}/edit`}>Go to Job</Link>{workOrder.canViewCalendar?<Link className="app-button app-button-secondary" href="/calendar" prefetch={false} onClick={event=>{event.preventDefault();window.location.assign('/calendar');}}>Go to Calendar</Link>:null}</nav></header>
  <div role="tablist" aria-label="Job documents" className="job-document-tabs"><button className="app-button" role="tab" id="work-order-tab" aria-controls="work-order-panel" aria-selected={tab==='work-order'} onClick={()=>setTab('work-order')} type="button">Work Order</button><button className="app-button" role="tab" id="labels-tab" aria-controls="labels-panel" aria-selected={tab==='labels'} onClick={()=>{setLabelsOpened(true);setTab('labels');}} type="button">Labels</button></div>
  {error?<div role="alert" className="job-document-error">{error}<button className="app-button" type="button" onClick={()=>window.location.reload()}>Reload saved documents</button></div>:null}
  {checking?<p role="status">Checking saved revision…</p>:null}
  <section role="tabpanel" id="work-order-panel" aria-labelledby="work-order-tab" hidden={tab!=='work-order'}><WorkOrderPreview {...workOrder} initialAction={workOrder.initialAction==='print'?'preview':workOrder.initialAction} embedded verifyRevision={verify}/></section>
  <section role="tabpanel" id="labels-panel" aria-labelledby="labels-tab" hidden={tab!=='labels'}>{labelsOpened?<DoorLabelDialog job={job} embedded onClose={()=>setTab('work-order')} verifyRevision={verify} onReady={workOrder.onReady}/>:null}</section>
 </main>;
}
