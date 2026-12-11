'use client';
import {useRouter} from 'next/navigation';
import type {ProductionBoardCard} from '@/lib/production-board/types';
import {ProductionAllocationControls} from './ProductionAllocationControls';
export function PlanningAllocationActions({card}:{card:ProductionBoardCard}){const router=useRouter();return <details><summary className="cursor-pointer text-xs">Production actions</summary><ProductionAllocationControls card={card} onChanged={()=>router.refresh()}/></details>;}
