import type {SVGProps} from 'react';
/** One semantic function, one glyph. Decorative by default; the control owns its label. */
export const iconPaths = {
 add:'M12 5v14M5 12h14', close:'m6 6 12 12M6 18 18 6', menu:'M4 6h16M4 12h16M4 18h16',
 search:'M21 21l-5-5M18 10a8 8 0 1 1-16 0 8 8 0 0 1 16 0', refresh:'M20 7v5h-5M4 17v-5h5M6 7a7 7 0 0 1 12-2l2 3M4 16l2 3a7 7 0 0 0 12-2',
 filter:'M3 5h18l-7 8v6l-4 2v-8z', previous:'m15 5-7 7 7 7', next:'m9 5 7 7-7 7', chevron:'m6 9 6 6 6-6',
 home:'m3 11 9-8 9 8M5 10v10h14V10M9 20v-6h6v6', schedule:'M5 4h14v16H5zM8 2v4m8-4v4M5 9h14M8 13h3m2 0h3m-8 3h3',
 production:'M4 5h16v14H4zM8 9h2v6H8zm5-2h2v8h-2zm5 4h2v4h-2', delivery:'M3 6h11v12H3zM14 10h4l3 4v4h-7M6 21a2 2 0 1 0 0-4 2 2 0 0 0 0 4M18 21a2 2 0 1 0 0-4 2 2 0 0 0 0 4',
 customer_pickup:'M4 10h16v10H4zM3 10l2-6h14l2 6M9 20v-6h6v6', note:'M5 3h14v14l-4 4H5zM9 8h6m-6 4h6m-1 9v-5h5',
 staff_away:'M16 7a4 4 0 1 1-8 0 4 4 0 0 1 8 0M3 21v-2a7 7 0 0 1 12-5m3 1v6m-3-3h6',
 jobs:'M4 6h16v14H4zM9 6V4h6v2M4 11h16M10 11v2h4v-2', documents:'M6 3h9l3 3v15H6zM15 3v4h4M9 11h6m-6 4h6',
 calculator:'M5 3h14v18H5zM8 6h8v4H8zm0 8h2m3 0h2m-7 3h2m3 0h2', manager:'M4 5h16v14H4zM8 9h8M8 13h5M17 12v5m-2.5-2.5h5', account:'M16 8a4 4 0 1 1-8 0 4 4 0 0 1 8 0M4 21a8 8 0 0 1 16 0',
 recovery:'M4 12a8 8 0 1 0 2.3-5.7L4 8.6M4 4v4.6h4.6M12 8v4l3 2', checkpoint:'M6 3h12v18H6zM9 7h6m-6 4h6m-6 4h4m2 2 1.5 1.5L20 15',
 edit:'m4 16 12-12 4 4L8 20H4zM14 6l4 4', hours:'M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0M12 7v5l3 2',
 split:'M12 20v-7M12 13 5 6m7 7 7-7M5 11V5h6m2 0h6v6', combine:'M5 4v5l7 6 7-6V4M12 15v6m-4-4 4 4 4-4',
 start:'m8 4 12 8-12 8z', complete:'m5 12 4 4L19 6', reopen:'M4 10a8 8 0 1 1 1 8M4 4v6h6',
 print:'M6 8V3h12v5M6 17H3V9h18v8h-3M6 14h12v7H6z', label:'M3 3h9l9 9-9 9-9-9zM7 7h.01', download:'M12 3v12m-5-5 5 5 5-5M4 17v4h16v-4',
 send:'m3 3 18 9-18 9 4-9zM7 12h14', save:'M4 3h13l4 4v14H3V3zM7 3v6h10V3M7 21v-8h10v8', exit:'M10 4H4v16h6M10 12h11m-4-4 4 4-4 4',
 duplicate:'M8 8h13v13H8zM16 8V3H3v13h5', merge:'M4 4v5l8 7 8-7V4M12 16v5', delete:'M3 6h18M9 6V3h6v3M5 6l1 15h12l1-15M10 10v7m4-7v7',
 progress:'M4 20h16M6 16v-4m6 4V8m6 8V4', info:'M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0M12 11v6m0-10h.01'
} as const;
export type IconName=keyof typeof iconPaths;
export function Icon({name,className='',...props}:{name:IconName}&SVGProps<SVGSVGElement>){return <svg {...props} className={`dg-icon ${className}`} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true" focusable="false"><path d={iconPaths[name]}/></svg>;}
