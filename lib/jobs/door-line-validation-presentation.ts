import {normalizeDoorLineInput} from './door-line-contract';
import type {DoorLineInput} from './job-intake-types';
export type DoorLineIssue={index:number;lineId:string|null;label:string;fields:Record<string,string>};
export const doorFieldLabels:Record<string,string>={width:'Width',height:'Height',qty:'Quantity',hand:'Swing',prep:'Prep',doorType:'Door Style',mode:'Interior / Exterior',config:'Configuration',hingeType:'Hinge Type',jambWidth:'Jamb Width',jambType:'Jamb Type',sellingPrice:'Selling Price',glass:'Glass details',lineId:'Line identity',customSlabWidth:'Actual slab width',customSlabHeight:'Actual slab height',gapUnderDoor:'Gap Under Door',doubleDoorSizing:'Double door sizing',individualDoorIds:'Individual Door IDs'};
export const doorFieldLabel=(field:string)=>doorFieldLabels[field]??field.replace(/([a-z])([A-Z])/g,'$1 $2');
export function doorLineIssues(lines:DoorLineInput[],serverErrors?:Record<string,string>):DoorLineIssue[]{
 return lines.flatMap((line,index)=>{
  const fields:Record<string,string>={};
  if(serverErrors){for(const [key,message] of Object.entries(serverErrors)){const match=/^lines\.(\d+)\.(.+)$/.exec(key);if(match&&Number(match[1])===index)fields[match[2]]=message;}}
  else{const result=normalizeDoorLineInput(line);if(result.ok===false)Object.assign(fields,result.fieldErrors);}
  return Object.keys(fields).length?[{index,lineId:typeof line.lineId==='string'?line.lineId:null,label:`Line ${line.lineIndex??index+1}${line.doorId?` · ${line.doorId}`:''}`,fields}]:[];
 });
}
