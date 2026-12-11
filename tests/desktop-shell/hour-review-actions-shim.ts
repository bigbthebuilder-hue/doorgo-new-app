import type {MobileIntakeFixture} from './job-intake-actions-shim';
export async function loadProductionHourReview(){
 const fixture=(globalThis as typeof globalThis & {mobileIntakeFixture?:MobileIntakeFixture}).mobileIntakeFixture;
 if(!fixture)return null;
 return{total:fixture.job.shopHours??0,calculated:fixture.job.productionCalculatedHours??null,adjustment:fixture.job.productionAdjustment??null,jobRevision:fixture.job.revision,planRevision:null,items:[]};
}
export async function loadHourProposalCapacity(){return[];}
