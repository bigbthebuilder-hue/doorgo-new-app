import type {AdminUser} from '../lib/admin/users-contract';
import {DOORGO_PERMISSION_KEYS,type DoorGoPermissionMap} from '../lib/auth/access';
import {validateWeekdays} from '../lib/manager/capacity-configuration';
const success=()=>new URLSearchParams(location.search).get('save')==='success';
const result=()=>({ok:success(),message:success()?'Synthetic saved.':'Synthetic save failed. Edits retained.'});
export type ManagerActionState={ok:boolean;message:string};
export const reviewUsers:AdminUser[]=[{userId:'fixture-user',displayName:'TEST Login',email:'fixture@example.test',active:true,companyLocation:'Synthetic shop',mustChangePassword:false,passwordChangedAt:null,permissions:Object.fromEntries(DOORGO_PERMISSION_KEYS.map(k=>[k,'none'])) as DoorGoPermissionMap}];
export async function publishShopTime(revision:number,rates:Record<string,number>){const r=result();return r.ok?{ok:true as const,settings:{revision:revision+1,rates},message:r.message}:{ok:false as const,message:r.message};}
export async function saveStaffCapacity(_:unknown,d:FormData){const days=Array.from({length:7},(_,weekday)=>({weekday,scheduledHours:Number(d.get(`scheduled-${weekday}`)),capacityHours:Number(d.get(`capacity-${weekday}`))}));const error=validateWeekdays(String(d.get('capacityRole')) as 'support'|'direct_production',days);return error?{ok:false,message:error}:result();}
export async function saveCompanyWorkweek(){return result();}
export async function saveClosure(){return result();}export async function deleteClosure(){return result();}
export async function saveSpecialDay(){return result();}export async function deleteSpecialDay(){return result();}
export async function saveCapacityOverride(){return result();}export async function toggleHoliday(){return result();}
export async function saveSalesStaff(){return result();}
export async function loadAdminUsers(){return {ok:true,users:reviewUsers};}
export async function saveAdminPermissions(id:string,permissions:DoorGoPermissionMap){const r=result();if(!r.ok)return r;const user={...reviewUsers[0],userId:id,permissions};reviewUsers[0]=user;return {...r,user};}
const denied=async()=>({ok:false,message:'Synthetic fixture: account and password mutations are disabled.'});
export const createAdminUser=denied,requireAdminPasswordChange=denied,resetAdminPassword=denied,reactivateAdminUser=denied,setAdminUserActive=denied;
