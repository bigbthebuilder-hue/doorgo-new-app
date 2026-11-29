import { CheckpointOperationForms } from '@/app/production-checkpoints/checkpoint-operation-forms';
import { AppShell } from '@/components/app-shell/AppShell';
import { ContextTopBar } from '@/components/app-shell/ContextTopBar';
export function VisualCheckpointHarness(){return <AppShell navigation={[]} topBar={<ContextTopBar title="Carry Checkpoint" secondary="Record actual unfinished shop hours"/>}><div className="app-workspace app-workspace-focused"><CheckpointOperationForms state={{kind:'empty',current:null,operation:'confirm'}} productionDate="2026-11-11" calculatedCarryHours={2}/></div></AppShell>;}
