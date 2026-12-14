import type {MobileIntakeFixture} from './job-intake-actions-shim';
export async function loadProductionHourReview(){
 const fixture=(globalThis as typeof globalThis & {mobileIntakeFixture?:MobileIntakeFixture}).mobileIntakeFixture;
 if(!fixture)return{total:11,calculated:10,adjustment:1,jobRevision:3,planRevision:2,items:[{id:'TEST-allocation',date:'2026-12-08',hours:4,completed:false,legacyAssumed:false,position:0,updatedAt:'2026-12-10T15:00:00Z',eligible:true},{id:'TEST-receiver',date:'2026-12-09',hours:7,completed:false,legacyAssumed:false,position:0,updatedAt:'2026-12-10T15:00:00Z',eligible:true}]};
 return{total:fixture.job.shopHours??0,calculated:fixture.job.productionCalculatedHours??null,adjustment:fixture.job.productionAdjustment??null,jobRevision:fixture.job.revision,planRevision:null,items:[]};
}
export async function loadHourProposalCapacity(){return[{date:'2026-12-08',before:7,projected:3,available:10,closed:false},{date:'2026-12-09',before:10,projected:14,available:12,closed:false}];}
