import type { DoorLineInput, DoorLineMode } from './job-intake-types';
import { defaultDoorLine, prepAfterHeightChange } from './door-line-contract';
import { hasDoubleDoorCore } from './double-door-astragal-contract';
import { isGlassConfiguration } from './glass-geometry-contract';

// Sizing modes share existing persisted flags; switching discards inactive inputs.
export function changeSizingMode(line: DoorLineInput, mode: 'No' | 'WoodCustom' | 'RO'): DoorLineInput {
  return {
    ...line, customSlab: mode, customSlabWidth: '', customSlabHeight: '',
    roWidth: isGlassConfiguration(line.config) ? line.roWidth : '',
    roHeight: isGlassConfiguration(line.config) ? line.roHeight : '',
    doubleDoorSizing: mode === 'WoodCustom' && hasDoubleDoorCore(line.config)
      ? { kind: 'custom-slabs', activeWidth: '', inactiveWidth: '', height: '' }
      : line.doubleDoorSizing?.kind === 'patio' ? line.doubleDoorSizing : null,
    glassCalc: null, glassOverride: null, glassWarnings: [], glassBlockers: [],
    glassUnits: [], panelSidelights: [], glassWorkorderDetail: null, vendorCopyText: null,
  };
}

export type NewDoorSession = {
  mode: DoorLineMode | null;
  values: Partial<Record<DoorLineMode, DoorLineInput>>;
};

export function createNewDoorSession(): NewDoorSession {
  return { mode: null, values: {} };
}

export function rememberNewDoor(session: NewDoorSession, added: DoorLineInput, editingLineId: string | null): NewDoorSession {
  if (editingLineId !== null || (added.mode !== 'Interior' && added.mode !== 'Exterior')) return session;
  const mode = added.mode;
  const next = {
    ...structuredClone(added),
    lineId: undefined, lineIndex: undefined, lineStatus: undefined, intakeChange: undefined,
    doorId: '', individualDoorIds: [], notes: '', qty: 1, sellingPriceExpected: null,
    glassOverride: null, glassCalc: null, glassWorkorderDetail: null, vendorCopyText: null,
    glassCalcStatus: isGlassConfiguration(added.config) ? 'Ready' : 'Not Needed',
    glassWarnings: [], glassBlockers: [], glassUnits: [], panelSidelights: [],
  } satisfies DoorLineInput;
  return { mode, values: { ...session.values, [mode]: next } };
}

export function newDoorFromSession(session: NewDoorSession, mode: DoorLineMode = session.mode ?? 'Exterior'): DoorLineInput {
  const remembered = session.values[mode];
  return remembered ? structuredClone(remembered) : defaultDoorLine(mode);
}

export function isSameDoorMode(line: DoorLineInput, mode: DoorLineMode): boolean {
  return line.mode === mode;
}

// The workspace's loaded lines array is the current job order, including local reorders.
export function lastActiveDoorBaseline(lines: readonly DoorLineInput[]): DoorLineInput | null {
  return lines.filter((line) => (line.lineStatus ?? 'Active') === 'Active').at(-1) ?? null;
}

// Only an addition in this intake session can seed the next door.
export function newIntakeDoor(session: NewDoorSession): DoorLineInput {
  return session.mode ? newDoorFromSession(session, session.mode) : { qty: 1, notes: '' };
}

export function replaceDoorLineById(lines: readonly DoorLineInput[], editingLineId: string, saved: DoorLineInput): DoorLineInput[] {
  if (!editingLineId || saved.lineId !== editingLineId) throw new Error('Door line identity cannot change during an edit.');
  const matches = lines.filter((line) => line.lineId === editingLineId).length;
  if (matches !== 1) throw new Error('The edited door line identity is missing or duplicated. Reload and review the job.');
  return lines.map((line) => line.lineId === editingLineId ? structuredClone(saved) : line);
}

export function duplicateDoorLine(line: DoorLineInput, newLineId: string, lineIndex: number): DoorLineInput {
  if (!newLineId || newLineId === line.lineId) throw new Error('A duplicated door line requires a new identity.');
  return {
    ...structuredClone(line),
    lineId: newLineId,
    sellingPriceExpected: null,
    intakeChange: undefined,
    lineStatus: 'Active',
    lineIndex,
    glassOverride: null,
    glassCalcStatus: line.glassCalcStatus === 'Manual Override' ? 'Warning' : line.glassCalcStatus,
  };
}

// Configuration selection is intentional; subsequent prep selections remain manual.
export function preparationForConfiguration(line: DoorLineInput, config: string): Pick<DoorLineInput, 'prep' | 'prepSource'> {
  if (line.supplyType === 'slab-only') return { prep: line.prep, prepSource: line.prepSource };
  const single = line.config === 'D' || (isGlassConfiguration(line.config) && !hasDoubleDoorCore(line.config));
  const nextSingle = config === 'D' || (isGlassConfiguration(config) && !hasDoubleDoorCore(config));
  if (single && hasDoubleDoorCore(config)) return { prep: 'NO', prepSource: 'automatic' };
  if (hasDoubleDoorCore(line.config) && nextSingle) {
    const mode = line.mode === 'Interior' ? 'Interior' : 'Exterior';
    return { prep: prepAfterHeightChange(mode, config, '', line.height, 'automatic'), prepSource: 'automatic' };
  }
  return { prep: prepAfterHeightChange(line.mode === 'Interior' ? 'Interior' : 'Exterior', config, line.prepSource === 'automatic' ? '' : line.prep, line.height, line.prepSource), prepSource: line.prepSource };
}
