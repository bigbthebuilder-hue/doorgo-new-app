'use client';

import { usePathname } from 'next/navigation';
import { useLinkStatus } from 'next/link';
import { isAppNavigationItemActive, type AppNavigationIcon, type AppNavigationItem } from '@/lib/app-shell/navigation';
import { GuardedLink } from './UnsavedChangesGuard';
import { Icon } from '../ui/Icon';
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
  return <Icon className="app-shell-nav-icon" name={name}/>;
}
