'use client';
import { Icon } from '@/components/ui/Icon';
import { useEffect, useRef, useState } from 'react';
import type { DoorLineInput } from '@/lib/jobs/job-intake-types';
import { activeDoorIds } from '@/lib/jobs/individual-door-ids';

export function DoorCopiesDialog({ line, action, busy, onClose, onApply }: { line: DoorLineInput; action: 'add' | 'remove' | 'split'; busy: boolean; onClose: () => void; onApply: (index: number, label: string) => void }) {
  const dialog = useRef<HTMLDialogElement>(null);
  const [index, setIndex] = useState(0);
  const [label, setLabel] = useState('');
  useEffect(() => { const node = dialog.current; node?.showModal(); return () => node?.close(); }, []);
  const title = action === 'add' ? 'Add a door' : action === 'remove' ? 'Remove a door' : 'Separate door for correction';
  return <dialog ref={dialog} className="door-copies-dialog rounded-xl border p-4 shadow-xl" onCancel={event => { event.preventDefault(); if (!busy) onClose(); }} aria-labelledby="door-copies-title">
    <form onSubmit={event => { event.preventDefault(); if (!busy) onApply(index, label); }}>
      <h2 id="door-copies-title" className="text-lg font-bold">{title}</h2>
      {action === 'add' ? <label className="grid gap-1 my-3">Door ID (optional)<input autoFocus onKeyDown={event => { if (event.key === 'Enter') { event.preventDefault(); event.currentTarget.blur(); } }} value={label} onChange={event => setLabel(event.target.value)} className="app-input"/></label> : <label className="grid gap-1 my-3">Which door?<select autoFocus value={index} onChange={event => setIndex(Number(event.target.value))}>{activeDoorIds(line).map((id, i) => <option key={i} value={i}>{id || 'Unlabelled door'} · {i + 1}</option>)}</select></label>}
      {action === 'split' ? <p className="text-sm">This copy will become a separate line for editing. The other doors keep their specifications.</p> : null}
      <div className="flex gap-2 justify-end mt-3"><button className="app-button" type="button" disabled={busy} onClick={onClose}><Icon name="close"/>Cancel</button><button className="app-button app-button-primary" disabled={busy} type="submit"><Icon name={action==='add'?'add':action==='remove'?'delete':'split'}/>{busy ? 'Saving…' : title}</button></div>
    </form>
  </dialog>;
}
