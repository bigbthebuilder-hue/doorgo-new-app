'use client';
import {useAdminEditor} from './AdminEditing';

import { useState, useTransition } from 'react';
import { SHOP_TIME_ITEMS, SHOP_TIME_KEYS } from '@/lib/jobs/shop-time-rates';
import type { PublishedShopTime } from '@/lib/jobs/shop-time-server';
import { publishShopTime } from '@/lib/manager/shop-time-actions';

export function ManagerShopTimeWorkspace({ initial, canEdit }: { initial: PublishedShopTime; canEdit: boolean }) {
  const editor=useAdminEditor();
  const [current, setCurrent] = useState(initial);
  const [message, setMessage] = useState('');
  const [pending, startTransition] = useTransition();
  return <section className="app-workspace-panel p-4" aria-labelledby="shop-time-heading">
    <h2 id="shop-time-heading" className="text-lg font-semibold">Shop Time</h2>
    <p className="mb-3 text-sm">Set the minutes DoorGo uses when estimating shop hours.</p>
    <form {...editor.formProps} key={current.revision} onSubmit={event => {
      event.preventDefault();
      const data = new FormData(event.currentTarget);
      const rates = Object.fromEntries(SHOP_TIME_KEYS.map(key => [key, Number(data.get(key))]));
      startTransition(async () => {
        setMessage('');
        try {
          const result = await editor.run(()=>publishShopTime(current.revision, rates));
          if (result.ok) {
            setCurrent(result.settings);
            setMessage('Shop Time published.');
          } else setMessage(result.message);
        } catch {
          editor.complete(false);
          setMessage('Shop Time could not be published.');
        }
      });
    }}>
      <fieldset disabled={!canEdit || pending} className="grid gap-3 sm:grid-cols-2">
        {SHOP_TIME_KEYS.map(key => <label key={key} className="grid gap-1 text-sm">
          <span>{SHOP_TIME_ITEMS[key][0]} (min)</span>
          <input type="number" name={key} min={0} max={Number.MAX_SAFE_INTEGER} step={1} required
            defaultValue={current.rates[key]} className="rounded border px-2 py-1" />
        </label>)}
        {canEdit && <div><button type="submit" className="rounded bg-slate-800 px-4 py-2 text-white">{pending ? 'Publishing…' : 'Save Shop Time'}</button></div>}
      </fieldset>
      <p className="mt-2 text-sm" role="status">{message}</p>
    </form>
  </section>;
}
