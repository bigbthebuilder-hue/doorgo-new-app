import { useGuardedNavigation as relativeNavigation } from '../../components/app-shell/UnsavedChangesGuard';
import { useGuardedNavigation as aliasedNavigation } from '@/components/app-shell/UnsavedChangesGuard';
import { AppShell } from '../../components/app-shell/AppShell';
import { JobHeaderForm } from '../../components/jobs/JobHeaderForm';
import type { NativeJobAggregate } from '../../lib/jobs/job-intake-types';

if (relativeNavigation !== aliasedNavigation) throw new Error('Final-save harness loaded duplicate navigation guard modules.');

// Keep the full provider/editor tree in one browser entry, separate from Node fixtures.
export function FinalJobSaveHarness({ job }: { job: NativeJobAggregate }) {
  return <AppShell hasBottomBar hasTopBar navigation={[]} scrollOwner="workspace"><JobHeaderForm initialJob={job} canEdit defaultSalesperson="Fixture" inAppShell/></AppShell>;
}
