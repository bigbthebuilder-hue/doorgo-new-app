import 'server-only';
import type { WorkOrderEmailMessage, WorkOrderProviderResult } from './work-order-send-contract';
export type WorkOrderEmailProvider = { send: (message: WorkOrderEmailMessage) => Promise<WorkOrderProviderResult> };

export function createResendWorkOrderEmailProvider(environment: NodeJS.ProcessEnv = process.env): WorkOrderEmailProvider {
  void environment;
  return { send: async () => ({ ok: false }) };
}
