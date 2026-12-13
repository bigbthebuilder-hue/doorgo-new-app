'use client';
import { useEffect, useRef, useState, type PointerEvent as ReactPointerEvent, type RefObject } from 'react';
import { isPhoneCalendarViewport } from './PhoneCalendar';

// Presentation only: move the booking window, never a Calendar booking.
export function useBookingWindowDrag<T extends HTMLElement>(panel: RefObject<T | null>) {
  const [position, setPosition] = useState<{x:number;y:number}|null>(null);
  const offset = useRef<{ x: number; y: number } | null>(null);
  useEffect(() => {
    const fit = () => {
      offset.current = null;
      const node = panel.current;
      if (!node) return;
      if (isPhoneCalendarViewport()) { setPosition(null); return; }
      setPosition(current => {
        if (!current) return current;
        const box = node.getBoundingClientRect();
        return {x:Math.max(8, Math.min(current.x, window.innerWidth-box.width-8)),y:Math.max(8, Math.min(current.y, window.innerHeight-box.height-8))};
      });
    };
    const observer = new ResizeObserver(fit);
    if (panel.current) observer.observe(panel.current);
    window.addEventListener('resize', fit);
    return () => { observer.disconnect(); window.removeEventListener('resize', fit); };
  }, [panel]);
  const dragWindow = {
    onPointerDown(event: ReactPointerEvent<HTMLElement>) {
      if (isPhoneCalendarViewport() || event.button !== 0 || (event.target as HTMLElement).closest('button,input,select,a')) return;
      const box = panel.current?.getBoundingClientRect();
      if (!box) return;
      offset.current = { x: event.clientX - box.left, y: event.clientY - box.top };
      event.currentTarget.setPointerCapture(event.pointerId);
    },
    onPointerMove(event: ReactPointerEvent<HTMLElement>) {
      if (!offset.current || !panel.current) return;
      const node = panel.current, box = node.getBoundingClientRect();
      setPosition({ x: Math.max(8, Math.min(event.clientX-offset.current.x,window.innerWidth-box.width-8)), y: Math.max(8,Math.min(event.clientY-offset.current.y,window.innerHeight-box.height-8)) });
    },
    onPointerUp(event: ReactPointerEvent<HTMLElement>) {
      offset.current = null;
      if (event.currentTarget.hasPointerCapture(event.pointerId)) event.currentTarget.releasePointerCapture(event.pointerId);
    },
    onPointerCancel() { offset.current = null; },
    onLostPointerCapture() { offset.current = null; },
  };
  return {dragWindow, windowStyle: position ? {position:'fixed' as const,left:position.x,top:position.y} : undefined};
}
