'use client';
import { Icon } from '@/components/ui/Icon';

import { workOrderSendEntryDecision } from '@/lib/jobs/work-order-send-contract';

export function WorkOrderSendEntryButton({ hasSavedJob, dirty, hasUnappliedLineChanges, disabled, onOpen, onBlocked }: { hasSavedJob: boolean; dirty: boolean; hasUnappliedLineChanges: boolean; disabled?: boolean; onOpen: () => void; onBlocked: (message: string) => void }) {
  return <button className="app-button app-button-secondary" disabled={disabled} onClick={() => {
    const decision = workOrderSendEntryDecision({ hasSavedJob, dirty, hasUnappliedLineChanges });
    if (!decision.ok) { onBlocked(decision.message); return; }
    onOpen();
  }} type="button"><Icon name="send"/>Send Work Order</button>;
}
