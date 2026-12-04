'use client';

import { useEffect, useRef } from 'react';

export type AppConfirmationToastMessage = {
  id: number;
  tone: 'success' | 'error' | 'info';
  durationMs?: number;
  icon?: string;
  text: string;
};

export function AppConfirmationToast({
  message,
  onDismiss,
}: {
  message: AppConfirmationToastMessage | null;
  onDismiss: () => void;
}) {
  const dismiss = useRef(onDismiss);
  useEffect(() => { dismiss.current = onDismiss; }, [onDismiss]);
  useEffect(() => {
    if (!message) return;
    const timeout = window.setTimeout(
      () => dismiss.current(),
      message.durationMs ?? (message.tone === 'error' ? 6000 : 1100),
    );
    return () => window.clearTimeout(timeout);
  }, [message]);

  if (!message) return null;

  return (
    <div className="pointer-events-none fixed inset-x-3 top-3 z-[100] flex justify-center sm:top-4">
      <div
        role="status"
        style={message.durationMs ? { animationDuration: `${message.durationMs}ms` } : undefined}
        aria-live="polite"
        className={`max-w-lg rounded-full border px-4 py-2.5 text-center text-sm font-semibold shadow-lg ${
          message.tone === 'success'
            ? 'animate-[app-toast_1100ms_ease-in-out_both] border-emerald-300 bg-emerald-700 text-white'
            : message.tone === 'info' ? 'animate-[app-toast_1100ms_ease-in-out_both] border-sky-300 bg-sky-700 text-white'
            : 'animate-[app-toast_6000ms_ease-in-out_both] border-rose-300 bg-rose-700 text-white'
        }`}
      >
        {message.icon ? <span aria-hidden="true">{message.icon} </span> : null}{message.text}
      </div>
    </div>
  );
}
