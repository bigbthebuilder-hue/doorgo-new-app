'use client';

import type { ReactNode } from 'react';
import { CalendarSalespersonChoices } from './CalendarSalespersonField';

export function CalendarSalespersonProvider({ names, children }: { names: string[]; children: ReactNode }) {
  return <CalendarSalespersonChoices.Provider value={names}>{children}</CalendarSalespersonChoices.Provider>;
}
