import 'server-only';
import type { ReactivationResult } from './reactivation-operation';

// The shared-project pilot must never mutate the project's shared Auth identities.
export async function runReactivation(id: string, form: FormData): Promise<ReactivationResult> {
  void id; void form;
  return { status: 'unavailable' };
}
