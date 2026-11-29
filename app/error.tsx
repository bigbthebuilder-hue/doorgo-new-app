'use client';
import { DoorGoStartup } from '@/components/brand/DoorGoStartup';
export default function Error({ unstable_retry }: { error: Error & { digest?: string }; unstable_retry: () => void }) {
  return <DoorGoStartup recovery={<>
    <h2 className="text-xl font-semibold">DoorGo couldn’t load</h2>
    <p>Check your connection and try again.</p>
    <button type="button" className="app-button app-button-primary" onClick={unstable_retry}>Try again</button>
    <a className="underline" href="/login">Return to sign in</a>
  </>}/>;
}
