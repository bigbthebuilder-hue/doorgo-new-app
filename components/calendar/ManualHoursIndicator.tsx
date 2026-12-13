'use client';
export function ManualHoursIndicator({calculated,adjustment}:{calculated:number|null|undefined;adjustment:number|null|undefined}){
 if(calculated==null||!adjustment)return null;
 return <details className="manual-hours-disclosure inline-block text-xs"><summary className="cursor-pointer text-amber-700" title={`Calculated ${calculated}h; adjustment ${adjustment>0?'+':''}${adjustment}h; total ${Math.round((calculated+adjustment)*100)/100}h`}>M/Hr</summary><span>Calculated {calculated}h · Adjustment {adjustment>0?'+':''}{adjustment}h · Total {Math.round((calculated+adjustment)*100)/100}h</span></details>;
}
