import {ManagerTabbedWorkspace} from '../components/manager/ManagerTabbedWorkspace';
import {AppShell} from '../components/app-shell/AppShell';
import {INITIAL_SHOP_TIME_RATES} from '../lib/jobs/shop-time-rates';
import {reviewUsers} from './admin-actions-shim';
export function AdminEditingReview(){
 return <AppShell navigation={[{label:'Calendar',href:'?screen=calendar',icon:'schedule'}]} scrollOwner="workspace"><ManagerTabbedWorkspace canEdit configuration={{companyLocation:'Synthetic shop',staff:[{staffId:'staff-1',displayName:'TEST Builder',active:true,revision:1,versions:[{effectiveFrom:'2026-01-01',capacityRole:'direct_production',weekdays:Array.from({length:7},(_,weekday)=>({weekday,scheduledHours:weekday>0&&weekday<6?8:0,capacityHours:weekday>0&&weekday<6?7:0}))}]}],workweeks:[{effectiveFrom:'2026-01-01',weekdays:[1,2,3,4,5]}]}} exceptions={{regionCode:'BC',year:2026,closures:[],specialDays:[],overrides:[],holidays:[{holidayKey:'new-year',name:'New Year',date:'2026-01-01',enabled:true}]}} shopTime={{revision:1,rates:INITIAL_SHOP_TIME_RATES}} salesRoster={{staff:[{id:'staff-1',name:'TEST Builder',active:true,salesStaff:false,revision:1,linkedUserId:null,isCurrentUser:false}],users:[{id:'login-1',name:'TEST Login'}]}} usersAccess={{canEdit:true,callerId:'fixture-admin',initialUsers:reviewUsers,defaultLocation:'Synthetic shop'}}/></AppShell>;
}
