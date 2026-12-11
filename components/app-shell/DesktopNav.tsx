'use client';

import { usePathname } from 'next/navigation';
import { useLinkStatus } from 'next/link';
import { isAppNavigationItemActive, type AppNavigationIcon, type AppNavigationItem } from '@/lib/app-shell/navigation';
import { GuardedLink } from './UnsavedChangesGuard';
import { APP_VERSION } from '@/lib/app-shell/version';

export function DesktopNav({ items }: { items: AppNavigationItem[] }) {
  const pathname = usePathname();
  return (
    <nav className="app-shell-nav" aria-label="DoorGo application navigation">
      <small className="app-shell-version">{APP_VERSION}</small>
      {items.map((item) => {
        const active = isAppNavigationItemActive(pathname, item);
        return (
          <GuardedLink
            aria-label={item.label}
            aria-current={active ? 'page' : undefined}
            className="app-shell-nav-link"
            data-placement={item.placement}
            data-prominent={item.prominent || undefined}
            href={item.href}
            key={item.href}
            title={item.label}
          >
            <NavIcon name={item.icon}/>
            <NavPendingLabel active={active} label={item.label}/>
          </GuardedLink>
        );
      })}
    </nav>
  );
}

function NavPendingLabel({active,label}:{active:boolean;label:string}) {
  const {pending}=useLinkStatus();
  const loading=pending&&!active;
  return <><span aria-busy={loading||undefined} className="app-shell-nav-label">{loading?'Loading…':label}</span>{loading?<span className="sr-only" role="status">Loading {label}</span>:null}</>;
}

function NavIcon({ name }: { name: AppNavigationIcon }) {
  const paths: Record<AppNavigationIcon, React.ReactNode> = {
    home: <><path d="m3 11 9-8 9 8"/><path d="M5 10v10h14V10M9 20v-6h6v6"/></>,
    production: <><path d="M4 5h16v14H4z"/><path d="M8 9h2v6H8zm5-2h2v8h-2zm5 4h2v4h-2"/></>,
    schedule: <><path d="M5 4h14v16H5zM8 2v4m8-4v4M5 9h14"/><path d="M8 13h3m2 0h3m-8 3h3"/></>,
    recovery: <><path d="M4 12a8 8 0 1 0 2.3-5.7L4 8.6"/><path d="M4 4v4.6h4.6M12 8v4l3 2"/></>,
    checkpoint: <><path d="M6 3h12v18H6zM9 7h6m-6 4h6m-6 4h4"/><path d="m15 17 1.5 1.5L20 15"/></>,
    jobs: <><path d="M4 6h16v14H4zM9 6V4h6v2M4 11h16"/><path d="M10 11v2h4v-2"/></>,
    calculator: <><rect x="5" y="3" width="14" height="18" rx="1"/><path d="M8 6h8v4H8zm0 8h2m3 0h2m-7 3h2m3 0h2"/></>,
    documents: <><path d="M6 3h9l3 3v15H6z"/><path d="M15 3v4h4M9 11h6m-6 4h6"/></>,
    manager: <><path d="M4 5h16v14H4zM8 9h8M8 13h5"/><path d="M17 12v5m-2.5-2.5h5"/></>,
    account: <><circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/></>,
  };
  return <svg className="app-shell-nav-icon" viewBox="0 0 24 24" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round">{paths[name]}</svg>;
}
