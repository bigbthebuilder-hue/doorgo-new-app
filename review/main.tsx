import {AdminEditingReview} from './admin-fixtures';
import {ManagerCapacityWorkspace} from '../components/manager/ManagerCapacityWorkspace';
import {DoorLabelDialog} from '../components/jobs/DoorLabelDialog';
import {defaultDoorLine} from '../lib/jobs/door-line-contract';
import type {NativeJobAggregate} from '../lib/jobs/job-intake-types';
import {createRoot} from 'react-dom/client';
import {useState} from 'react';
import '../app/globals.css';
import '../app/interface-standard.css';
import {PhoneCalendarHarness} from '../tests/desktop-shell/PhoneCalendarHarness';
import {JobEditorWorkbenchHarness} from '../tests/desktop-shell/JobEditorWorkbenchHarness';
import {ProductionAllocationsHarness} from '../tests/desktop-shell/ProductionAllocationsHarness';
import {JobsWorkspace} from '../components/jobs/JobsWorkspace';
import {AppShell} from '../components/app-shell/AppShell';
import {StandaloneGlassCalculator} from '../components/jobs/StandaloneGlassCalculator';
import {ManagerShopTimeWorkspace} from '../components/manager/ManagerShopTimeWorkspace';
import {INITIAL_SHOP_TIME_RATES} from '../lib/jobs/shop-time-rates';
import {Icon} from '../components/ui/Icon';
import {Button} from '../components/ui/Controls';
import type {NativeJobListItem} from '../lib/jobs/job-intake-types';
const params=new URLSearchParams(location.search),screen=params.get('screen');
const reviewHeight=params.get('height')==='600'?600:780;
const navigation=[{label:'New Job',href:'?screen=job',icon:'add' as const},{label:'Calendar',href:'?screen=calendar',icon:'schedule' as const},{label:'Jobs',href:'?screen=jobs',icon:'jobs' as const},{label:'Glass Measure',href:'?screen=glass',icon:'calculator' as const},{label:'Admin',href:'?screen=admin',icon:'manager' as const}];
const jobs=Array.from({length:8},(_,i)=>({internalJobId:`11111111-1111-4111-8111-${String(i+1).padStart(12,'0')}`,doorGoReference:`DG-000${100+i}`,bizTrackSalesOrder:String(2051000+i),customer:['TEST Alder Homes','TEST Riverside','TEST Harbour Construction'][i%3],siteAddress:'Synthetic review address',salesperson:'Barrett',lifecycleStage:'Confirmed Job',updatedAt:'2026-12-12T12:00:00Z',activeLineCount:2,archivedLineCount:0,isComplete:i===7})) as NativeJobListItem[];
function Review(){const[width,setWidth]=useState(390);return <main style={{padding:16,fontFamily:'Arial,sans-serif'}}><h1 style={{fontSize:20,fontWeight:700}}>DoorGo interface review</h1><p>Synthetic fixtures · No database, authentication or outbound transport · Production held</p><nav style={{display:'flex',gap:6,margin:'12px 0',flexWrap:'wrap'}}>{[320,390,768,1365].map(w=><Button key={w} onClick={()=>setWidth(w)}>{w}px</Button>)}</nav><div style={{display:'grid',gridTemplateColumns:`repeat(auto-fit,minmax(${Math.min(width,1000)}px,1fr))`,gap:20}}>{['calendar','allocation','job','jobs','glass','admin','capacity','labels'].map(name=><section key={name}><h2 style={{fontSize:16,fontWeight:700}}>{name}</h2><div style={{width:Math.min(width,1000),height:Math.round(reviewHeight*Math.min(1,1000/width)),overflow:'hidden',border:'1px solid #B6B8B8',background:'#FAF9F7'}}><iframe title={`${name} at ${width}px`} src={`?screen=${name}`} style={{border:0,width,height:reviewHeight,transform:width>1000?'scale('+1000/width+')':undefined,transformOrigin:'top left'}}/></div></section>)}</div></main>;}
function LabelReview(){const [open,setOpen]=useState(true);const job={internalJobId:'synthetic-label',doorGoReference:'DG-000123',bizTrackSalesOrder:'2051000',customer:'TEST Alder Homes',siteAddress:'Synthetic review address',lines:Array.from({length:12},(_,i)=>({...defaultDoorLine('Exterior'),lineId:'label-'+i,lineIndex:i+1,lineStatus:'Active',qty:2,doorId:'Door '+(i+1),individualDoorIds:['A'+(i+1),'B'+(i+1)],productCode:'FRAME-123',doorSlabSku:'SLAB-456',sellingPrice:'125.00'}))} as unknown as NativeJobAggregate;return <><Button onClick={()=>setOpen(true)}>Open labels</Button>{open?<DoorLabelDialog job={job} onClose={()=>setOpen(false)}/>:null}</>}
function Screen(){if(screen==='admin-editing')return <AdminEditingReview/>;if(screen==='job-validation')return <JobEditorWorkbenchHarness saved lineCount={2} invalidLines/>;if(screen==='labels')return <LabelReview/>;if(screen==='capacity')return <ManagerCapacityWorkspace canEdit configuration={{companyLocation:'Synthetic shop',staff:[],workweeks:[]}}/>;if(screen==='calendar')return <PhoneCalendarHarness/>;if(screen==='job')return <JobEditorWorkbenchHarness saved lineCount={2}/>;if(screen==='jobs')return <JobsWorkspace jobs={jobs} navigation={navigation.map(n=>({...n,icon:n.icon==='add'?'jobs':n.icon}))} canCreate currentSalesperson="Barrett"/>;if(screen==='allocation')return <main className="calendar-detail-panel" style={{position:'relative',left:0,top:0,width:'min(100%,368px)'}}><header><strong>TEST Alder Homes · Production</strong><Icon name="production"/></header><dl><div><dt>Sales Order</dt><dd>2051000</dd></div><div><dt>Production date</dt><dd>Dec 14</dd></div></dl><ProductionAllocationsHarness/></main>;if(screen==='glass')return <AppShell navigation={[]} hasBottomBar scrollOwner="workspace"><StandaloneGlassCalculator/></AppShell>;return <AppShell navigation={[]} scrollOwner="workspace"><main className="manager-tabbed-workspace" style={{padding:12}}><h1>Admin · synthetic review</h1><ManagerShopTimeWorkspace initial={{revision:1,rates:INITIAL_SHOP_TIME_RATES}} canEdit={false}/></main></AppShell>;}
createRoot(document.getElementById('root')!).render(screen?<Screen/>:<Review/>);
