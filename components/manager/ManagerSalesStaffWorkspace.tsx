'use client';
import {useAdminEditor} from './AdminEditing';

import { useState, useTransition } from 'react';
import { useRouter } from 'next/navigation';
import { saveSalesStaff } from '@/lib/manager/sales-staff-actions';
import type { SalesRoster, SalesStaff } from '@/lib/manager/sales-staff-server';

function StaffRow({ staff, users }: { staff: SalesStaff; users: SalesRoster['users'] }) {
  const editor=useAdminEditor();
  const router = useRouter();
  const [pending, start] = useTransition();
  const [message, setMessage] = useState('');
  const savedUserUnavailable = staff.linkedUserId && !users.some(user => user.id === staff.linkedUserId);
  return <form {...editor.formProps} className="flex flex-wrap items-end gap-3 border-b py-2" onSubmit={event => {
    event.preventDefault();
    const values = new FormData(event.currentTarget);
    const linkedUser = String(values.get('login') ?? '');
    start(async () => {
      try {
        const result = await editor.run(()=>saveSalesStaff(staff.id, staff.revision, values.has('salesStaff'), linkedUser || null));
        setMessage(result.message);
        if (result.ok) router.refresh();
      } catch {
        editor.complete(false);
        setMessage('Sales staff settings could not be saved.');
      }
    });
  }}>
    <strong className="min-w-40">{staff.name}{staff.active ? '' : ' (inactive)'}</strong>
    <label><input type="checkbox" name="salesStaff" defaultChecked={staff.salesStaff} disabled={pending} /> Sales staff</label>
    <label> Linked login <select name="login" defaultValue={staff.linkedUserId ?? ''} disabled={pending}>
      <option value="">No linked login</option>
      {savedUserUnavailable && <option value={staff.linkedUserId ?? ''}>Unavailable login</option>}
      {users.map(user => <option key={user.id} value={user.id}>{user.name}</option>)}
    </select></label>
    <button type="submit" className="app-button" disabled={pending}>Save</button>
    <span role="status">{message}</span>
  </form>;
}

export function ManagerSalesStaffWorkspace({ roster }: { roster: SalesRoster }) {
  return <section className="app-workspace-panel p-4"><h2 className="font-semibold">Sales staff</h2>
    {roster.staff.length ? roster.staff.map(staff =>
      <StaffRow key={staff.id + ':' + staff.revision} staff={staff} users={roster.users} />)
      : <p>No staff records are available.</p>}
  </section>;
}
