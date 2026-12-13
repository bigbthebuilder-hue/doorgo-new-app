'use client';
import {AdminEditingProvider,useAdminNavigation} from './AdminEditing';
import {Icon} from '../ui/Icon';

import { ManagerSalesStaffWorkspace } from './ManagerSalesStaffWorkspace';
import type { SalesRoster } from '@/lib/manager/sales-staff-server';
import { ManagerShopTimeWorkspace } from './ManagerShopTimeWorkspace';
import type { PublishedShopTime } from '@/lib/jobs/shop-time-server';
import { useState } from 'react';
import type { ManagerCapacityConfiguration } from '@/lib/manager/capacity-configuration';
import type { ManagerCapacityExceptions } from '@/lib/manager/capacity-exceptions';
import { ManagerCapacityWorkspace } from './ManagerCapacityWorkspace';
import { ManagerCapacityExceptionsWorkspace } from './ManagerCapacityExceptionsWorkspace';
import { UsersAccessWorkspace } from './UsersAccessWorkspace';
import type { ComponentProps } from 'react';

const MANAGER_TABS = [
  { id: 'staff', label: 'Staff & Capacity' },
  { id: 'working-days', label: 'Working Days' },
  { id: 'exceptions', label: 'Closures & Special Days' },
  { id: 'holidays', label: 'Stat Holidays' },
  { id: 'overrides', label: 'Capacity Overrides' },
] as const;

export type ManagerTab = (typeof MANAGER_TABS)[number]['id'] | 'users' | 'shop-time' | 'sales-staff';

function ManagerTabbedContent({ canEdit, configuration, exceptions, usersAccess, shopTime, salesRoster }: {
  canEdit: boolean;
  salesRoster?: SalesRoster | null;
  shopTime?: PublishedShopTime | null;
  configuration: ManagerCapacityConfiguration | null;
  exceptions: ManagerCapacityExceptions | null;
  usersAccess?: ComponentProps<typeof UsersAccessWorkspace>;
}) {
  const request=useAdminNavigation();
  const [activeTab, setActiveTab] = useState<ManagerTab>(usersAccess ? 'users' : configuration ? 'staff' : 'shop-time');
  const chooseTab=(tab:ManagerTab)=>{if(tab!==activeTab)request(()=>setActiveTab(tab));};
  return <div className="app-workspace app-workspace-region manager-tabbed-workspace" data-active-tab={activeTab}>
    <header className="manager-workspace-header">
      <div><h1>Admin</h1><p>Company administration{configuration ? ` · ${configuration.companyLocation}` : ''}</p></div>
      <nav aria-label="Admin sections" className="manager-tabs">
        {usersAccess && <button aria-pressed={activeTab === 'users'} className="manager-tab" onClick={() => chooseTab('users')} type="button"><Icon name="account"/>Users &amp; Access</button>}
        {configuration && MANAGER_TABS.map(tab => <button aria-pressed={activeTab === tab.id} className="manager-tab" key={tab.id} onClick={() => chooseTab(tab.id)} type="button"><Icon name={tab.id==='staff'?'staff_away':tab.id==='working-days'?'schedule':tab.id==='overrides'?'edit':'schedule'}/>{tab.label}</button>)}
        {shopTime && <button aria-pressed={activeTab === 'shop-time'} className="manager-tab" onClick={() => chooseTab('shop-time')} type="button"><Icon name="hours"/>Shop Time</button>}
        {salesRoster && <button aria-pressed={activeTab === 'sales-staff'} className="manager-tab" onClick={() => chooseTab('sales-staff')} type="button"><Icon name="account"/>Sales staff</button>}
      </nav>
    </header>
    {usersAccess && activeTab === 'users' && <UsersAccessWorkspace {...usersAccess}/>}
    {salesRoster && activeTab === 'sales-staff' && <ManagerSalesStaffWorkspace roster={salesRoster}/>}
    {shopTime && activeTab === 'shop-time' && <ManagerShopTimeWorkspace initial={shopTime} canEdit={canEdit}/>}
    {!configuration && shopTime && <p className="text-sm" role="status">Staff &amp; Capacity settings are unavailable for this account.</p>}
    {configuration && activeTab !== 'shop-time' && activeTab !== 'sales-staff' && <ManagerCapacityWorkspace canEdit={canEdit} configuration={configuration}/>}
    {configuration && exceptions && activeTab !== 'shop-time' && activeTab !== 'sales-staff' && <ManagerCapacityExceptionsWorkspace canEdit={canEdit} data={exceptions} roster={configuration.staff} workweeks={configuration.workweeks}/>}
  </div>;
}

export function ManagerTabbedWorkspace(props:ComponentProps<typeof ManagerTabbedContent>){return <AdminEditingProvider><ManagerTabbedContent {...props}/></AdminEditingProvider>;}
