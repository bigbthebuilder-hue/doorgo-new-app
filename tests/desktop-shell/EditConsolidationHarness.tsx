import { useState } from 'react';
import { DoorLineWorkspace } from '../../components/jobs/DoorLineWorkspace';
import type { DoorLineInput } from '../../lib/jobs/job-intake-types';
export function EditConsolidationHarness({ initial }: { initial: DoorLineInput[] }) {
  const [lines, setLines] = useState(initial);
  return <><DoorLineWorkspace lines={lines} onChange={setLines} canEdit lifecycleStage="Draft"/>
    <output data-testid="lines">{JSON.stringify(lines)}</output></>;
}
