'use client';
import { createContext, useContext, useEffect, useRef, useState, type ReactNode } from 'react';
import { usePathname } from 'next/navigation';
import Image from 'next/image';
import type { AppNavigationItem } from '@/lib/app-shell/navigation';
import { Icon } from '../ui/Icon';
import { DesktopNav } from './DesktopNav';

const PhoneTitle = createContext<((title: string) => void) | null>(null);
export function usePhoneWorkspaceTitle(title: string) {
  const publish = useContext(PhoneTitle);
  useEffect(() => { publish?.(title); return () => publish?.(''); }, [publish, title]);
}
export function PhoneNavigationProvider({ items, children }: { items: AppNavigationItem[]; children: ReactNode }) {
  const [title, setTitle] = useState('');
  const [open, setOpen] = useState(false);
  const pathname = usePathname();
  const dialog = useRef<HTMLDialogElement>(null);
  const trigger = useRef<HTMLButtonElement>(null);
  useEffect(() => {
    const query = window.matchMedia('(max-width: 640px)');
    const closeOnResize = () => { if (!query.matches) setOpen(false); };
    query.addEventListener('change', closeOnResize);
    return () => query.removeEventListener('change', closeOnResize);
  }, []);
  useEffect(() => { dialog.current?.close(); }, [pathname]);
  useEffect(() => {
    const node = dialog.current;
    if (open) node?.showModal(); else if (node?.open) node.close();
  }, [open]);
  const close = () => { setOpen(false); trigger.current?.focus(); };
  const destination = [...items].sort((a,b) => b.href.length - a.href.length).find(item => pathname === item.href || pathname.startsWith(item.href + '/'));
  return <PhoneTitle.Provider value={setTitle}>
    <header className="phone-workspace-header"><button ref={trigger} type="button" aria-label="Open navigation" aria-expanded={open} aria-controls="phone-navigation" onClick={() => setOpen(true)}><Icon name="menu"/></button><strong>{title || destination?.label || 'DoorGo'}</strong></header>
    <dialog id="phone-navigation" ref={dialog} onClose={() => setOpen(false)} aria-label="DoorGo navigation" className="phone-navigation-dialog" onCancel={event => { event.preventDefault(); close(); }} onClick={event => { if (event.target === event.currentTarget) close(); }}>
      <div className="phone-navigation-heading"><Image alt="DoorGo" src="/brand/v2/doorgo-internal-256.png" width={42} height={42} unoptimized/><div><strong>DoorGo</strong><small>Door Shop Operations</small></div><button autoFocus type="button" aria-label="Close navigation" onClick={close}><Icon name="close"/></button></div>
      <div onClick={event => { if ((event.target as HTMLElement).closest('a')) close(); }}><DesktopNav items={items}/></div>
    </dialog>
    {pathname.startsWith('/jobs') ? <p className="phone-portrait-guidance" role="status">Door entry is designed for portrait. Rotate your phone for the compact layout.</p> : null}
    {children}
  </PhoneTitle.Provider>;
}
