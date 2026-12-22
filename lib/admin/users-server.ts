import 'server-only';
import { UserAdminError } from './users-contract';
import { usersService } from './users-service';

export async function currentUsersService(): Promise<ReturnType<typeof usersService>> {
  throw new UserAdminError('Account administration is unavailable in the blank pilot rehearsal.');
}
