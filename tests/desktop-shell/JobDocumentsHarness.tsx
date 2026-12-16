import {JobDocumentWorkspace} from '../../components/jobs/JobDocumentWorkspace';
import {mobileIntakeJob} from './final-job-save-fixture';
export function JobDocumentsHarness(){
 const job=mobileIntakeJob();job.customer='TEST document workspace';job.revision=9;job.visibleIdentifier='9911499';job.lines=job.lines.map(l=>({...l,doorId:'TEST door',qty:1}));
 return <JobDocumentWorkspace job={job} workOrder={{internalJobId:job.internalJobId,sourceRevision:9,onReady:()=>{},visibleIdentifier:'9911499',pdfFilename:'TEST_9911499.pdf',preflight:{issues:[],blocked:false,acknowledgementRequired:false},recipients:[],recipientDirectoryError:null,canViewCalendar:true,sendWorkOrder:async()=>({ok:false,message:'Synthetic workspace: no sending.'})}}/>;
}
