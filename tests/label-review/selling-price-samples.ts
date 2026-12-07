import {samples} from '../../door-label-preview/samples';
import {prepareDoorLabels,type LabelSelection} from '../../lib/jobs/door-label-contract';
import type {NativeDoorLine} from '../../lib/jobs/job-intake-types';
const base={...samples[0].job.lines[0],qty:1,doorId:'Stock 101',individualDoorIds:[],doorType:'Madison two panel',productCode:'zz_DW_6380',doorSlabSku:'30MADSL',notes:'',sellingPrice:null};
const entries:{name:string;patch:Partial<NativeDoorLine>;customer?:string}[]=[
 {name:'Unpriced complete prehung',patch:{mode:'Exterior',doorType:'Smooth flush panel',sill:'STD'}},
 {name:'Priced complete prehung - two individual copies',patch:{mode:'Exterior',doorType:'Smooth flush panel',sill:'STD',sellingPrice:'495.00',qty:2,individualDoorIds:['Stock A','Stock B']}},
 {name:'Unpriced Slab Only',patch:{supplyType:'slab-only',hand:null,prep:null,jambWidth:null}},
 {name:'Priced Slab Only',patch:{supplyType:'slab-only',hand:null,prep:null,jambWidth:null,sellingPrice:'125.50'}},
 {name:'Unpriced Frame Only',patch:{doorType:'Frame Only',prep:'NO',notes:'Frame only - no slab.'}},
 {name:'Priced Frame Only',patch:{doorType:'Frame Only',prep:'NO',notes:'Frame only - no slab.',sellingPrice:'85.00'}},
 {name:'Explicit zero price - no barcodes - DoorGo reference',patch:{sellingPrice:'0.00',productCode:null,doorSlabSku:null}},
 {name:'Long identity, notes, high price and dual barcodes',customer:'Stock Doors - Clearance and Resale',patch:{doorType:'Custom fir four-lite door',doorId:'Clearance C-204',sellingPrice:'9999999.99',notes:'Display sample. Minor cosmetic marks on finished face.'}},
];
export const sellingPriceReviewCases=entries.map((entry,i)=>{
 const line={...base,...entry.patch,lineId:'price-review-'+i,lineIndex:1} as NativeDoorLine;
 const job={...samples[0].job,customer:entry.customer??'Stock Doors',bizTrackSalesOrder:i===6?null:String(9999900+i),doorGoReference:'DG-000901',siteAddress:'',lines:[line]};
 const selection:LabelSelection={[line.lineId]:{selected:true,quantity:String(line.qty),doorIds:[]}};
 const preview=prepareDoorLabels(job,selection,false);if(preview.error||!preview.html)throw new Error(entry.name+': '+preview.error);
 return {name:entry.name,job,line,selection,omitNotes:false,html:preview.html};
});
