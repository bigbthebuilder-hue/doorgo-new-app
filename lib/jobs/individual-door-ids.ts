// Copy positions are stable. Never trim the array to the current door quantity.
export function individualDoorIds(value: unknown): string[] {
  return Array.isArray(value) ? value.map((id) => typeof id === 'string' ? id : '') : [];
}
export function validIndividualDoorIds(value: unknown): boolean {
  return value === undefined || (Array.isArray(value) && value.length <= 500 && value.every((id) => typeof id === 'string'));
}

import type { DoorLineInput } from './job-intake-types';

// Active copies come first; retained identifiers beyond qty remain available for reuse.
export function activeDoorIds(line: DoorLineInput): string[] {
  return Array.from({ length: Number(line.qty) || 1 }, (_, i) => line.individualDoorIds?.[i] || line.doorId || '');
}
export function combineDoorIds(keeper: DoorLineInput, added: DoorLineInput): string[] {
  return [...activeDoorIds(keeper), ...activeDoorIds(added),
    ...(keeper.individualDoorIds ?? []).slice(Number(keeper.qty)), ...(added.individualDoorIds ?? []).slice(Number(added.qty))];
}
export function canCombineDoorIds(keeper: DoorLineInput, added: DoorLineInput): boolean {
  return Number(keeper.qty) + Number(added.qty) <= 500 && combineDoorIds(keeper, added).length <= 500;
}
