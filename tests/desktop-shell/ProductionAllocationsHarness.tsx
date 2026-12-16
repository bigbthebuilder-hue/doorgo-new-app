import {useState} from 'react';
import {ProductionAllocationControls} from '../../components/calendar/ProductionAllocationControls';
import {requests} from './allocation-actions-shim';
import type {ProductionBoardCard} from '../../lib/production-board/types';
export function ProductionAllocationsHarness({combineEligible=true}:{combineEligible?:boolean}){
 const [saved,setSaved]=useState('');
 const card={bookingId:'TEST-allocation',internalJobId:'d0610000-0000-4000-8000-000000000001',shopHours:4,productionDate:'2026-12-08',completedAt:null,updatedAt:'2026-12-10T15:00:00Z',locked:false,allocation:{combineEligible,managed:true,planRevision:2,jobRevision:3,totalHours:11,completedHours:7,outstandingHours:4,differenceHours:0,startedAt:'2026-12-07T15:00:00Z'}} as ProductionBoardCard;
 return <><ProductionAllocationControls card={card} onChanged={()=>setSaved(JSON.stringify(requests))}/><output data-testid="allocation-requests">{saved}</output></>;
}
