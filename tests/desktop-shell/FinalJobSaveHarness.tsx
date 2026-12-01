import { AppShell } from '../../components/app-shell/AppShell';
import { JobHeaderForm } from '../../components/jobs/JobHeaderForm';
import type { NativeJobAggregate } from '../../lib/jobs/job-intake-types';

// Keep the full provider/editor tree in one browser entry, separate from Node fixtures.
export function FinalJobSaveHarness({ job }: { job: NativeJobAggregate }) {
  return <AppShell hasBottomBar hasTopBar navigation={[]} scrollOwner="workspace"><JobHeaderForm initialJob={job} canEdit defaultSalesperson="Fixture" inAppShell/></AppShell>;
}
