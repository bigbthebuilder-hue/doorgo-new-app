'use client';
import { showProductionStarted } from '@/lib/calendar/presentation';
import { Icon } from '@/components/ui/Icon';
import { useEffect, useLayoutEffect, useRef, useState, useSyncExternalStore } from 'react';
import type { ProductionBoardCard, ProductionBoardDay } from '@/lib/production-board/types';
import { addDaysToDateOnly, getMondayForDate } from '@/lib/production-board/date-utils';
import { calendarCapacityLabel, calendarDayCapacityState, calendarCardColor, calendarCardIdentity, calendarExpandedCardMeta, calendarItemTypeLabel, type CalendarLayerColorId } from '@/lib/calendar/presentation';

// Narrow windows, plus short coarse-pointer phone landscape. A 600px tablet stays full-size.
const query = '(max-width: 599px), (max-width: 999px) and (max-height: 599px) and (pointer: coarse)';
const subscribe = (notify: () => void) => { const media = matchMedia(query); media.addEventListener('change', notify); return () => media.removeEventListener('change', notify); };
export function isPhoneCalendarViewport() { return matchMedia(query).matches; }
export function usePhoneCalendar() { return useSyncExternalStore(subscribe, () => matchMedia(query).matches, () => false); }
const validDate = (date: unknown): date is string => typeof date === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(date) && !Number.isNaN(Date.parse(date+'T00:00:00Z')) && new Date(date+'T00:00:00Z').toISOString().slice(0,10) === date;
export function usePhoneDate(enabled: boolean, owner: string, initial: string, minimum: string, maximum: string) {
  const [date, setDate] = useState(initial);
  const [ready, setReady] = useState(false);
  const key = `doorgo.calendar.phone.v1:${owner}`;
  useLayoutEffect(() => {
    if (!enabled) return;
    const read = () => {
      let stored: string | null = null;
      try { stored = localStorage.getItem(key); } catch { /* Session-only operation remains available. */ }
      const entry = history.state?.doorGoPhoneCalendar;
      const week = new URL(location.href).searchParams.get('week');
      let next = entry?.owner === owner && validDate(entry.date) ? entry.date : stored;
      if (validDate(week) && (!validDate(next) || getMondayForDate(next) !== week)) next = week;
      setDate(validDate(next) && next >= minimum && next < maximum ? next : initial);
      setReady(true);
    };
    read(); window.addEventListener('popstate', read);
    return () => window.removeEventListener('popstate', read);
  }, [enabled, owner, initial, minimum, maximum, key]);
  useEffect(() => {
    if (!enabled || !ready) return;
    try { localStorage.setItem(key, date); } catch { /* Private storage may be unavailable. */ }
    const url = new URL(location.href); if (url.pathname !== '/calendar') return;
    url.searchParams.set('week', getMondayForDate(date));
    history.replaceState({ ...history.state, doorGoPhoneCalendar: { owner, date } }, '', url);
  }, [date, enabled, ready, owner, key]);
  return { date, setDate, ready };
}

type Props = { loadError: boolean; onRetry: () => void; date: string; today: string; owner: string; day?: ProductionBoardDay; loading: boolean; minimum: string; maximum: string; cards: ProductionBoardCard[]; canAdd: boolean; highlighted: string | null; colorId: (card: ProductionBoardCard) => CalendarLayerColorId | undefined; onDate: (date: string) => void; onOpen: (card: ProductionBoardCard) => void; onAdd: () => void };
type Anchor = { id: string | null; offset: number; top: number };
export function PhoneCalendar({ date, today, owner, day, loading, loadError, onRetry, minimum, maximum, cards, canAdd, highlighted, colorId, onDate, onOpen, onAdd }: Props) {
  const schedule = useRef<HTMLDivElement>(null);
  const [datePickerOpen, setDatePickerOpen] = useState(false);
  const datePickerRoot = useRef<HTMLDivElement>(null);
  useEffect(()=>{if(!datePickerOpen)return;datePickerRoot.current?.querySelector<HTMLInputElement>('input')?.focus({preventScroll:true});const close=(event:PointerEvent)=>{if(!datePickerRoot.current?.contains(event.target as Node))setDatePickerOpen(false);};const key=(event:KeyboardEvent)=>{if(event.key==='Escape')setDatePickerOpen(false);};document.addEventListener('pointerdown',close,true);document.addEventListener('keydown',key);return()=>{document.removeEventListener('pointerdown',close,true);document.removeEventListener('keydown',key);};},[datePickerOpen]);
  const anchor = useRef<Anchor | null>(null);
  const restored = useRef('');
  const gesture = useRef<{ x: number; y: number; week: boolean; time: number } | null>(null);
  const moved = useRef(false);
  const key = `doorgo.calendar.phone-scroll.v1:${owner}:${date}`;
  const capture = () => {
    const el = schedule.current; if (!el) return;
    const top = el.getBoundingClientRect().top;
    const row = [...el.querySelectorAll<HTMLElement>('[data-booking-id]')].find(row => row.getBoundingClientRect().bottom > top);
    anchor.current = { id: row?.dataset.bookingId ?? null, offset: row ? row.getBoundingClientRect().top-top : 0, top: el.scrollTop };
    try { sessionStorage.setItem(key, JSON.stringify(anchor.current)); } catch { /* In-memory retention still works. */ }
  };
  useLayoutEffect(() => {
    const el = schedule.current; if (!el || loading) return;
    if (restored.current !== date) {
      restored.current = date; anchor.current = null;
      try { const saved = JSON.parse(sessionStorage.getItem(key) ?? 'null'); if (saved && Number.isFinite(saved.top) && Number.isFinite(saved.offset)) anchor.current = saved; } catch { /* Ignore invalid device state. */ }
      el.scrollTop = 0;
    }
    const value = anchor.current;
    if (!value) return;
    const row = [...el.querySelectorAll<HTMLElement>('[data-booking-id]')].find(row => row.dataset.bookingId === value.id);
    el.scrollTop = row ? el.scrollTop + row.getBoundingClientRect().top - el.getBoundingClientRect().top - value.offset : value.top;
  });
  useEffect(() => { const save = () => capture(); window.addEventListener('pagehide', save); return () => window.removeEventListener('pagehide', save); });
  const go = (next: string) => { if (next >= minimum && next < maximum) { capture(); setDatePickerOpen(false); onDate(next); } };
  const start = (event: React.TouchEvent, week: boolean) => { if (event.touches.length !== 1 || (event.target as HTMLElement).closest('input,select,textarea,[role=dialog]')) return; const t = event.touches[0]; moved.current = false; gesture.current = { x: t.clientX, y: t.clientY, week, time: performance.now() }; };
  const end = (event: React.TouchEvent) => { const g = gesture.current; gesture.current = null; if (!g || event.changedTouches.length !== 1) return; const t = event.changedTouches[0]; const dx = t.clientX-g.x, dy = t.clientY-g.y; if (performance.now()-g.time < 900 && Math.abs(dx) > 55 && Math.abs(dx) > Math.abs(dy)*1.8) { moved.current = true; go(addDaysToDateOnly(date, (dx < 0 ? 1 : -1)*(g.week ? 7 : 1))); } };
  const monday = getMondayForDate(date);
  const fullDate = new Intl.DateTimeFormat('en-CA', { weekday:'long', day:'numeric', month:'short', year:'numeric', timeZone:'UTC' }).format(new Date(date+'T00:00:00Z'));
  return <section className="phone-calendar" aria-label="Daily Calendar">
    <header className="phone-calendar-navigation">
      <div className="phone-calendar-heading" ref={datePickerRoot}>
        <button aria-label="Previous day" disabled={date <= minimum} onClick={() => go(addDaysToDateOnly(date,-1))}><Icon name="previous"/></button>
        <button className="phone-calendar-date-toggle" aria-label={`Choose date: ${fullDate}`} aria-expanded={datePickerOpen} aria-haspopup="dialog" onClick={()=>setDatePickerOpen(open=>!open)}>{new Intl.DateTimeFormat('en-CA',{weekday:'short',day:'numeric',month:'short',timeZone:'UTC'}).format(new Date(date+'T00:00:00Z'))} <span aria-hidden="true">▾</span></button>
        <button aria-label="Next day" disabled={addDaysToDateOnly(date,1) >= maximum} onClick={() => go(addDaysToDateOnly(date,1))}><Icon name="next"/></button><button onClick={() => go(today)}>Today</button>
        {datePickerOpen ? <div className="phone-calendar-jump" role="dialog" aria-label="Choose Calendar date"><label><span>Jump to date</span><input aria-label="Jump to date" type="date" min={minimum} max={addDaysToDateOnly(maximum,-1)} value={date} onChange={event => { if (validDate(event.target.value)) go(event.target.value); }}/></label><button aria-label="Close date picker" onClick={()=>setDatePickerOpen(false)}><Icon name="close"/></button></div> : null}
      </div>
      <div className="phone-calendar-week" onTouchStart={event => start(event,true)} onTouchEnd={end} onTouchCancel={() => { gesture.current = null; }}>
        <button aria-label="Previous week" disabled={addDaysToDateOnly(date,-7)<minimum} onClick={() => go(addDaysToDateOnly(date,-7))}><Icon name="previous"/></button>
        {Array.from({length:7},(_,i) => addDaysToDateOnly(monday,i)).map(d => <button aria-label={d} aria-pressed={d===date} disabled={d<minimum||d>=maximum} key={d} onClick={() => { if (!moved.current) go(d); moved.current=false; }}><span>{new Intl.DateTimeFormat('en',{weekday:'narrow',timeZone:'UTC'}).format(new Date(d+'T00:00:00Z'))}</span><strong>{Number(d.slice(8))}</strong></button>)}
        <button aria-label="Next week" disabled={addDaysToDateOnly(date,7)>=maximum} onClick={() => go(addDaysToDateOnly(date,7))}><Icon name="next"/></button>
      </div>
      <div className="phone-calendar-capacity" data-capacity-state={day ? calendarDayCapacityState(day) : 'unknown'}>
        <details key={date} className="phone-calendar-day-info"><summary aria-label="Day information">{loading ? 'Loading day…' : day ? `${day.totalKnownShopHours}h booked · ${calendarCapacityLabel(day)}` : 'Closed / unavailable'} <span aria-hidden="true">▾</span></summary>
          <div className="phone-calendar-day-popover">{day ? <><strong>{day.isClosed ? 'Closed day' : 'Day information'}</strong><p>{day.availableHours === null ? 'Capacity unavailable' : `${day.availableHours}h available capacity`}{day.missingShopHoursCount ? ` · ${day.missingShopHoursCount} bookings with hours TBD` : ''}</p>{day.capacityNotes ? <p>{day.capacityNotes}</p> : null}</> : <p>Closed or unavailable day.</p>}</div>
        </details>
        <button disabled={!canAdd||loading} onClick={onAdd}>+ Add</button>
      </div>
    </header>
    <div className="phone-calendar-schedule" ref={schedule} onScroll={capture} onTouchStart={event => start(event,false)} onTouchEnd={end} onTouchCancel={() => { gesture.current=null; }} aria-label={`Bookings for ${date}`} aria-busy={loading||undefined}>
      {!loading && loadError ? <p role="alert">This day could not load. <button onClick={onRetry}>Try again</button></p> : null}
      {!loading && !loadError && cards.map(card => { const identity=calendarCardIdentity(card); const color=calendarCardColor(card,colorId(card)); const operational=card.recordKind==='staff_away'||card.recordKind==='capacity_exception'||card.recordKind==='calendar_item'; return <button className="phone-calendar-row" data-booking-id={card.bookingId} data-completed={Boolean(card.completedAt)||undefined} data-highlighted={card.bookingId===highlighted||undefined} key={card.bookingId} style={{backgroundColor:color.background,color:color.foreground}} onClick={() => { if (!moved.current) { capture(); onOpen(card); } moved.current=false; }} title={[identity.primary,calendarExpandedCardMeta(card),card.siteAddress].filter(Boolean).join(' · ')}>
        <span className="phone-calendar-row-copy"><strong>{identity.primary}</strong><small>{[identity.salesOrder,card.siteAddress,operational ? calendarItemTypeLabel(card) : card.details || card.timing].filter(Boolean).join(' · ') || card.typeLabel}</small></span>
        <span className="phone-calendar-row-hours">{showProductionStarted(card)?<span aria-label="Production started">▶ </span>:null}{card.completedAt ? <span aria-label="Completed">✓ </span> : null}{!operational ? card.shopHoursKnown ? (card.allocation?.managed && (card.allocation.allocationCount??2)>1)?`${card.shopHours??0}/${card.allocation.totalHours}h`:`${card.shopHours ?? 0}h` : 'TBD' : card.calendarItemType==='delivery' ? '↗' : card.calendarItemType==='customer_pickup' ? '↙' : '•'}</span>
      </button>; })}
      {!loading&&!loadError&&!cards.length ? <p className="phone-calendar-empty">No visible bookings for this day.</p> : null}
    </div>
  </section>;
}
