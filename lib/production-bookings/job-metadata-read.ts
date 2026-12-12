/** Bounded server read. Native-job tables remain RPC-only. */
export type ProductionJobMetadata = {
  internal_job_id: string;
  revision: number;
  shop_hours: number | null;
  production_calculated_hours: number | null;
  production_adjustment: number | null;
  production_rate_revision: number | null;
  lines: unknown[] | null;
};
type MetadataClient = {rpc: (name:string,args:Record<string,unknown>) => PromiseLike<{data:unknown;error:unknown}>};
export async function readProductionJobMetadata(client:MetadataClient,ids:string[],includeLines=false):Promise<ProductionJobMetadata[]> {
  if (!ids.length) return [];
  if (ids.length>100 || ids.some(id=>!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(id)) || (includeLines && ids.length!==1)) throw new Error('Invalid production metadata request.');
  const {data,error}=await client.rpc('dg_read_production_job_metadata',{p_job_ids:ids,p_include_lines:includeLines});
  if(error||!Array.isArray(data)) throw new Error('Production job metadata could not be loaded.');
  return data.map((value:unknown)=>{
    if(!value||typeof value!=='object')throw new Error('Invalid production job metadata.');
    const r=value as Record<string,unknown>;
    const number=(key:string):number|null=>{if(r[key]===null)return null;const n=Number(r[key]);if(!Number.isFinite(n))throw new Error('Invalid production job metadata.');return n;};
    if(typeof r.internal_job_id!=='string'||!ids.includes(r.internal_job_id)||!Number.isSafeInteger(Number(r.revision))||Number(r.revision)<1||!(r.lines===null||Array.isArray(r.lines)))throw new Error('Invalid production job metadata.');
    return {internal_job_id:r.internal_job_id,revision:Number(r.revision),shop_hours:number('shop_hours'),production_calculated_hours:number('production_calculated_hours'),production_adjustment:number('production_adjustment'),production_rate_revision:number('production_rate_revision'),lines:r.lines as unknown[]|null};
  });
}
