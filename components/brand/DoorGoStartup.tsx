import Image from 'next/image';
import type { ReactNode } from 'react';

/** Server-renderable fallback; React removes it as soon as the pending route resolves. */
export function DoorGoStartup({ recovery }: { recovery?: ReactNode }) {
  return <main className="doorgo-startup" aria-busy={recovery ? undefined : true}>
    <div className="doorgo-startup-content">
      <Image className="doorgo-startup-icon" src="/brand/v2/doorgo-app-192.png" alt="" width={144} height={144} priority unoptimized/>
      <h1 className="doorgo-startup-title">DoorGo</h1>
      <p className="doorgo-startup-descriptor">Door Shop Operations</p>
      {recovery ? <div className="doorgo-startup-error">{recovery}</div> : <>
        <div className="doorgo-startup-track" aria-hidden="true"/>
        <p className="doorgo-startup-status" role="status">Starting DoorGo…</p>
      </>}
    </div>
    <svg className="doorgo-startup-bands" viewBox="0 0 1200 240" preserveAspectRatio="none" aria-hidden="true"><path d="M0 75C320 220 780 220 1200 0V240H0Z"/><path d="M0 165C400 230 850 180 1200 55V240H0Z"/><path d="M0 240C400 230 880 225 1200 115V240Z"/></svg>
  </main>;
}
