export type AllocationRequest={commandId:string;jobId:string;expectedRevision:number;operation:string;input:Record<string,unknown>};
export let requests:AllocationRequest[]=[];
export async function changeProductionAllocation(request:AllocationRequest){
 requests.push(request);
 if(request.operation==='split'&&!(request.input.carryAcknowledgements as string[])?.length)return{ok:false as const,code:'potential_carry_overlap',message:'Potential overlap with Actual Carry. Confirm exclusion or reconcile.',checkpoints:['TEST-checkpoint:1']};
 return{ok:true as const,data:{revision:request.expectedRevision+1}};
}
export async function loadProductionAllocationAvailability(){return{};}
