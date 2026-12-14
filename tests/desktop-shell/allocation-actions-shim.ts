export type AllocationRequest={commandId:string;jobId:string;expectedRevision:number;operation:string;input:Record<string,unknown>};
export let requests:AllocationRequest[]=[];
export async function changeProductionAllocation(request:AllocationRequest){
 requests.push(request);
 return{ok:true as const,data:{revision:request.expectedRevision+1}};
}
export async function loadProductionAllocationAvailability(){return{};}
