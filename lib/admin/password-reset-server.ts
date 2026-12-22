import 'server-only';
import type { ResetResult } from './password-reset-operation';

// The shared-project pilot must never mutate the project's shared Auth identities.
export async function runAdminPasswordReset(id: string, form: FormData): Promise<ResetResult> {
  void id; void form;
  return { status: 'unavailable' };
}
