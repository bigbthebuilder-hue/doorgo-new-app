import 'server-only';
import type { EmployeeSetupResult } from './employee-password-operation';

// The shared-project pilot must never mutate the project's shared Auth identities.
export async function runEmployeePasswordSetup(form: FormData): Promise<EmployeeSetupResult> {
  void form;
  return { status: 'unavailable' };
}
