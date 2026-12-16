import {useState} from 'react';
import {ProductionHoursConfirmation} from '../../components/calendar/ProductionHoursConfirmation';
export function ProductionHoursHarness({desired=5}:{desired?:number}){
 const [result,setResult]=useState('');
 return <><ProductionHoursConfirmation jobId="d0610000-0000-4000-8000-000000000001" calculated={4} desired={desired} review={{total:4,calculated:4,adjustment:0,jobRevision:1,planRevision:1,items:[{id:'done',date:'2026-12-01',hours:2,completed:true,legacyAssumed:false,known:true,eligible:true,position:1,updatedAt:'2026-12-01T00:00:00Z'},{id:'open',date:'2027-01-15',hours:2,completed:false,legacyAssumed:false,known:true,eligible:true,position:2,updatedAt:'2026-12-01T00:00:00Z'}]}} onConfirm={r=>setResult(JSON.stringify(r))} onCancel={()=>setResult('cancelled')}/><output data-testid="hours-result">{result}</output></>;
}
