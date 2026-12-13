'use client';
import {useAdminEditor,useAdminNavigation} from './AdminEditing';
import { Icon } from '@/components/ui/Icon';

import { useState, useTransition, type FormEvent } from 'react';
import { useRouter } from 'next/navigation';
import { DOORGO_PERMISSION_KEYS, type DoorGoPermissionMap } from '@/lib/auth/access';
import { MIN_PASSWORD_LENGTH, MAX_PASSWORD_LENGTH } from '@/lib/auth/password-setup';
import { changeModulePermission, MODULE_LABELS, permissionIssues, type AdminResult, type AdminUser } from '@/lib/admin/users-contract';
import { createAdminUser, loadAdminUsers, requireAdminPasswordChange, resetAdminPassword, reactivateAdminUser, saveAdminPermissions, setAdminUserActive } from '@/lib/admin/users-actions';

const emptyPermissions = () => Object.fromEntries(DOORGO_PERMISSION_KEYS.map(key => [key, 'none'])) as DoorGoPermissionMap;

const editablePermissions = (grants: DoorGoPermissionMap) => Object.fromEntries(
  DOORGO_PERMISSION_KEYS.map(key => [key, grants[key] ?? 'none']),
) as DoorGoPermissionMap;

export function UsersAccessWorkspace({ canEdit, callerId, initialUsers, loadError, defaultLocation }: {
  canEdit: boolean; callerId: string; initialUsers: AdminUser[]; loadError?: string; defaultLocation: string | null;
}) {
  const request=useAdminNavigation();
  const router = useRouter();
  const [users, setUsers] = useState(initialUsers);
  const [selected, setSelected] = useState<AdminUser | null>(null);
  const [creating, setCreating] = useState(false);
  const [permissions, setPermissions] = useState<DoorGoPermissionMap>(emptyPermissions);
  const accessEditor=useAdminEditor(()=>{if(selected)setPermissions(editablePermissions(selected.permissions));});
  const createEditor=useAdminEditor(()=>setPermissions(emptyPermissions()));
  const passwordEditor=useAdminEditor();
  const [message, setMessage] = useState(loadError ?? '');
  const [pending, startTransition] = useTransition();
  const [passwordKey, setPasswordKey] = useState(0);
  const [showReset, setShowReset] = useState(false);
  const [listReady, setListReady] = useState(!loadError);
  function clearEditor() { setSelected(null); setCreating(false); setShowReset(false); setPasswordKey(key => key + 1); }
  async function refreshList() {
    try {
      const result = await loadAdminUsers();
      if (!result.ok) { setMessage(result.message); setListReady(false); clearEditor(); return null; }
      setUsers(result.users); setListReady(true);
      return result.users;
    } catch { setMessage('Users could not be refreshed. Try again.'); setListReady(false); clearEditor(); return null; }
  }
  function openUser(id: string) {
    startTransition(async () => {
      const fresh = await refreshList();
      if (!fresh) return;
      const user = fresh.find(user => user.userId === id);
      if (!user) { clearEditor(); setMessage('User is no longer available.'); return; }
      setSelected(user); setPermissions(editablePermissions(user.permissions));
      setCreating(false); setShowReset(false); setMessage(''); setPasswordKey(key => key + 1);
    });
  }
  function run(operation: () => Promise<AdminResult>, editor=accessEditor) {
    startTransition(async () => {
      try {
        const result = await operation();
        editor.complete(result.ok);
        setMessage(result.message);
        if (result.ok && result.user) {
          const persisted = result.user;
          const user = { ...persisted, email: persisted.email ?? selected?.email ?? null };
          setUsers(old => [...old.filter(item => item.userId !== user.userId), user].sort((a, b) => a.displayName.localeCompare(b.displayName)));
          setSelected(user); setPermissions(editablePermissions(user.permissions));
          setCreating(false); setShowReset(false); router.refresh();
        } else if (result.ok) {
          // Confirmed mutation, unavailable refresh: do not retain a stale account
          // or encourage another Auth write (notably after a self-reset).
          clearEditor(); setListReady(false); router.refresh();
        }
      } catch { editor.complete(false);setMessage('The request could not be confirmed. Refresh users before retrying.'); }
      finally { setPasswordKey(key => key + 1); }
    });
  }
  function create(event: FormEvent<HTMLFormElement>) {
    event.preventDefault(); const form = new FormData(event.currentTarget);
    setPasswordKey(key => key + 1); run(() => createAdminUser(form, permissions), createEditor);
  }
  function reset(event: FormEvent<HTMLFormElement>) {
    event.preventDefault(); if (!selected) return;
    const form = new FormData(event.currentTarget);
    setPasswordKey(key => key + 1);
    run(() => selected.active ? resetAdminPassword(selected.userId, form) : reactivateAdminUser(selected.userId, form), passwordEditor);
  }
  return <section className="admin-users" aria-labelledby="users-access-heading">
    <div className="admin-users-heading"><div><h2 id="users-access-heading">Users &amp; Access</h2><p>Manage account access as staff complete training.</p></div>
      <div className="admin-user-actions"><button type="button" disabled={pending} onClick={() => request(()=>startTransition(async () => { clearEditor(); setMessage(''); await refreshList(); }))}><Icon name="refresh"/>Refresh Users</button>
        {canEdit && <button type="button" disabled={pending || !listReady} onClick={() => request(()=>{ clearEditor(); setCreating(true); setPermissions(emptyPermissions()); setMessage(''); })}>Create User</button>}</div>
    </div>
    {message && <p className="admin-user-message" role="status">{message}</p>}
    {pending && <p role="status">Working…</p>}
    <div className="admin-users-layout">
      <ul className="admin-user-list" aria-label="DoorGo users">{users.map(user => <li key={user.userId}><button type="button" disabled={pending || !listReady} aria-pressed={selected?.userId === user.userId} onClick={() => request(()=>openUser(user.userId))}>
        <strong>{user.displayName}</strong><span>{user.email ?? 'Email unavailable'}</span><span>{user.active ? 'Active' : 'Inactive'}{user.companyLocation ? ` · ${user.companyLocation}` : ''}</span>
      </button></li>)}{listReady && !users.length && <li>No DoorGo users found.</li>}</ul>
      <div className="admin-user-detail">
        {!selected && !creating && <p>Select a user to inspect their saved access.</p>}
        {creating && <form {...createEditor.formProps} onSubmit={create}><h3>Create User</h3><fieldset disabled={pending}>
          <label>Display name<input name="displayName" required maxLength={200}/></label>
          <label>Email<input name="email" type="email" required maxLength={254} autoComplete="off"/></label>
          <label>Company / location<input name="companyLocation" maxLength={200} defaultValue={defaultLocation ?? ''}/></label>
          <label>Status<select name="active" defaultValue="true"><option value="true">Active</option><option value="false">Inactive</option></select></label>
          <PasswordFields key={passwordKey}/><PermissionFields permissions={permissions} setPermissions={setPermissions} readOnly={false}/>
          <button type="submit">Create User</button><button type="button" onClick={()=>request(clearEditor)}>Cancel</button>
        </fieldset></form>}
        {selected && <><h3>{selected.displayName}</h3><dl className="admin-user-summary">
          <div><dt>Email</dt><dd>{selected.email ?? 'Unavailable'}</dd></div>
          <div><dt>Status</dt><dd>{selected.active ? 'Active' : 'Inactive'}</dd></div>
          <div><dt>Company / location</dt><dd>{selected.companyLocation ?? 'Not set'}</dd></div>
          <div><dt>Password change</dt><dd>{selected.mustChangePassword ? 'Required' : 'Setup complete'}</dd></div>
          <div><dt>Last setup completed</dt><dd>{selected.passwordChangedAt ? new Date(selected.passwordChangedAt).toLocaleString() : 'Not yet completed'}</dd></div>
        </dl>
          <form {...accessEditor.formProps} onSubmit={event=>{event.preventDefault();run(()=>saveAdminPermissions(selected.userId,permissions));}}><fieldset disabled={pending}><PermissionFields permissions={permissions} setPermissions={setPermissions} readOnly={!canEdit}/>
            {canEdit && <div className="admin-user-actions"><button type="submit">Save Access</button>
              <button type="button" disabled={selected.userId === callerId && selected.active} onClick={() => request(()=>{
                if (selected.active) run(() => setAdminUserActive(selected.userId, false));
                else { setShowReset(true); setPasswordKey(key => key + 1); }
              })}>{selected.active ? 'Deactivate' : 'Reactivate'}</button>
              <button type="button" disabled={!selected.active} onClick={() => request(()=>run(() => requireAdminPasswordChange(selected.userId)))}>Require Password Change</button>
              <button type="button" disabled={!selected.active} onClick={() => request(()=>{ setShowReset(!showReset); setPasswordKey(key => key + 1); })}>Reset Temporary Password</button></div>}
          </fieldset></form>
          {!selected.permissions.administration &&
            (['settings', 'users'].some(key => selected.permissions[key] && selected.permissions[key] !== 'none')) &&
            <p role="status">This account has legacy administrative grants. Administration is assigned separately.</p>}
          {!canEdit && <p>Your User Administration access is read-only.</p>}
          {showReset && canEdit && <form {...passwordEditor.formProps} onSubmit={reset}><fieldset disabled={pending}><legend>{selected.active ? 'Reset Temporary Password' : 'Reactivate with Temporary Password'}</legend><PasswordFields key={passwordKey}/><button type="submit">{selected.active ? 'Save Temporary Password' : 'Reset Password and Reactivate'}</button><button type="button" onClick={() => request(()=>setShowReset(false))}>Cancel</button></fieldset></form>}
        </>}
      </div>
    </div>
  </section>;
}
function PasswordFields() {
  return <div className="admin-password-fields"><label>Temporary password<input name="newPassword" type="password" required minLength={MIN_PASSWORD_LENGTH} maxLength={MAX_PASSWORD_LENGTH} autoComplete="new-password"/></label>
    <label>Confirm temporary password<input name="confirmPassword" type="password" required minLength={MIN_PASSWORD_LENGTH} maxLength={MAX_PASSWORD_LENGTH} autoComplete="new-password"/></label>
    <p>Use at least {MIN_PASSWORD_LENGTH} characters. The user must change this password when entering DoorGo.</p></div>;
}
function PermissionFields({ permissions, setPermissions, readOnly }: { permissions: DoorGoPermissionMap; setPermissions: (permissions: DoorGoPermissionMap) => void; readOnly: boolean }) {
  const issues = permissionIssues(permissions);
  return <div className="admin-permissions">{issues.length ? <p role="status">{issues.join(' ')}</p> : null}
  {permissions.administration === 'use' ? <p>Administration Use grants full effective access.</p> : null}
  {DOORGO_PERMISSION_KEYS.filter(key => key !== 'production_checkpoints').map(key => <fieldset key={key} disabled={readOnly}><legend>{MODULE_LABELS[key]}</legend><div className="admin-access-levels">
    {(['none', 'view', 'use'] as const).filter(level => level !== 'view' ||
      (key !== 'administration' && key !== 'production')).map(level => <label key={level} data-selected={(permissions[key] ?? 'none') === level}><input type="radio" name={`permission-${key}`} value={level} checked={(permissions[key] ?? 'none') === level} onChange={() => setPermissions(changeModulePermission(permissions, key, level))}/>{level[0].toUpperCase() + level.slice(1)}</label>)}
  </div></fieldset>)}</div>;
}
