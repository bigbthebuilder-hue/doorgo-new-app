import type {DoorLineInput} from '../../lib/jobs/job-intake-types';
import {useState} from 'react';
import {DoorLineWorkspace} from '../../components/jobs/DoorLineWorkspace';
import {INITIAL_SHOP_TIME_RATES} from '../../lib/jobs/shop-time-rates';
import {defaultDoorLine} from '../../lib/jobs/door-line-contract';
export function ShopTimeAllowancesHarness(){
 const [lines,setLines]=useState<DoorLineInput[]>([{...defaultDoorLine('Interior'),lineId:'synthetic-eight',height:`8'0"`,qty:16,doorType:'TEST Eight foot'}]);
 return <DoorLineWorkspace lines={lines} onChange={setLines} canEdit lifecycleStage="Draft" shopTimeRates={INITIAL_SHOP_TIME_RATES}/>;
}
