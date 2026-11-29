import { useState } from 'react';
import StartupError from '@/app/error';
export function StartupRecoveryHarness() { const [recovered,setRecovered]=useState(false);return recovered?<p>Recovered route</p>:<StartupError error={new Error('Private diagnostic')} unstable_retry={()=>setRecovered(true)}/>; }
