'use client';

import { createContext, useContext } from 'react';
export const CalendarSalespersonChoices = createContext<string[] | undefined>(undefined);

export function CalendarSalespersonField({ value, onChange, required }: {
  value: string; onChange: (value: string) => void; required?: boolean;
}) {
  const choices = useContext(CalendarSalespersonChoices);
  if (!choices) return <input required={required} value={value} onChange={event => onChange(event.target.value)} />;
  return <select required={required} value={value} onChange={event => onChange(event.target.value)}>
    <option value="">Not assigned</option>
    {value && !choices.includes(value) && <option value={value}>{value}</option>}
    {choices.map(name => <option key={name} value={name}>{name}</option>)}
  </select>;
}
