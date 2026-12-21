import 'server-only';
import type { EmployeeSetupResult } from './employee-password-operation';

// Acceptance must never mutate the project's shared Auth identities.
export async function runEmployeePasswordSetup(form: FormData): Promise<EmployeeSetupResult> {
  void form;
  return { status: 'unavailable' };
}
