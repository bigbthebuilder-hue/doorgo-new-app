import { MobileJobIntakeHarness } from './MobileJobIntakeHarness';
import type { NativeJobAggregate } from '../../lib/jobs/job-intake-types';

// A unique component entry for this suite's isolated Playwright registry.
export function FinalJobSaveHarness({ job }: { job: NativeJobAggregate }) {
  return <MobileJobIntakeHarness job={job}/>;
}
