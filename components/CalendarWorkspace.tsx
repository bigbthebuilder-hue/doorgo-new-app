'use client';
import {prepareLinkedProduction} from '@/lib/calendar/calendar-item-actions';
import {ProductionHoursConfirmation} from '@/components/calendar/ProductionHoursConfirmation';
import type {JobHeaderInput} from '@/lib/jobs/job-intake-types';

import { showProductionStarted } from '@/lib/calendar/presentation';
import { useBookingWindowDrag } from './calendar/useBookingWindowDrag';
import {Icon} from './ui/Icon';
import {ActionGroup} from './ui/Controls';
import {ProductionAllocationControls} from './calendar/ProductionAllocationControls';
import {changeProductionAllocation} from '@/lib/production-bookings/allocation-actions';
import { CalendarSalespersonChoices, CalendarSalespersonField } from '@/components/calendar/CalendarSalespersonField';
import { materializeLayerPreferences, readLayerPreferences, type LayerPreferences } from '@/lib/calendar/layer-preferences';
import type { CalendarSalesStaff } from '@/lib/calendar/salesperson-layers';
import { PhoneCalendar, isPhoneCalendarViewport, usePhoneCalendar, usePhoneDate } from './calendar/PhoneCalendar';
import { SavedJobPrint, type SavedPrintRequest } from './jobs/SavedJobPrint';
import { clampActionCard, centreActionCard } from '@/lib/calendar/action-card-position';
import { CalendarActivityProvider, useCalendarActivity } from './calendar/CalendarActivity';

import { useCallback, useEffect, useLayoutEffect, useMemo, useRef, useState, useTransition } from 'react';
import { useCalendarJobSearch } from './search/useCalendarJobSearch';
import { useRetainedSearch } from './search/useRetainedSearch';
import { useCalendarViewport } from './calendar/useCalendarViewport';
import { useCalendarRefresh } from './calendar/useCalendarRefresh';
import { mergeRefreshedCalendarWindow } from '@/lib/calendar/refresh-window';
import Link from 'next/link';
import { createPortal } from 'react-dom';
import { AppConfirmationToast, type AppConfirmationToastMessage } from '@/components/AppConfirmationToast';
import type { ProductionBoardCard, ProductionBoardViewModel } from '@/lib/production-board/types';
import { addDaysToDateOnly, getMondayForDate } from '@/lib/production-board/date-utils';
import { completeCalendarProductionBooking, deleteCalendarProductionBooking, loadCalendarWindow, placeCalendarProductionBooking, reloadCalendarProductionDays, reopenCalendarProductionBooking } from '@/lib/production-bookings/calendar-production-actions';
import { createCalendarItem, deleteCalendarItem, moveCalendarItem, reorderCalendarItems, searchScheduledCalendar, setCalendarItemCompletion, type CalendarCreateInput, type CalendarSearchTarget } from '@/lib/calendar/calendar-item-actions';
import type {CalendarJobOption} from '@/lib/calendar/calendar-job-linking';
import {calendarOperationalBounds,dateWithinCalendarBounds,mergeContinuousCalendarBoards,nextCalendarChunk} from '@/lib/calendar/continuous-range';
import { AddBackorderDialog } from '@/components/calendar/AddBackorderDialog';
import {StaffAwayEditor} from '@/components/calendar/StaffAwayEditor';
import {NoteActionPanel,NoteDetailsActions} from '@/components/calendar/NoteDetailsActions';
import { OperationalFields } from '@/components/calendar/OperationalFields';
import type { CalendarEditSnapshot } from '@/lib/calendar/calendar-item-actions';
import { OperationalItemDateEditor } from '@/components/calendar/OperationalItemDateEditor';
import { deleteFulfillmentBackorder, setFulfillmentItemType } from '@/lib/calendar/fulfillment-actions';
import { calendarItemLayerKey, calendarOrderCards, calendarRecordKey, isCalendarNoteCard, removeCalendarCardLocally, replaceCalendarCardLocally } from '@/lib/calendar/calendar-items';
import { getProductionScheduleCompletionBlockReason } from '@/lib/production-schedule/completion-ui-contract';
import { getCalendarProductionMoveBlockReason } from '@/lib/calendar/production-move-eligibility';
import { jobEditorHref } from '@/lib/jobs/job-editor-navigation';
import { beginCalendarCardDrag, calendarUndoInsertionBefore, calendarDayDropTarget, canRestoreCalendarOrder, getCalendarMoveRequirements, insertCalendarCardLocally, isActiveCalendarDragOrigin, needsAttentionDismissal, placeCalendarBookingLocally, reorderBookingIds, reorderCalendarDayLocally, shouldDismissQuickAdd } from '@/lib/calendar/interaction';
import {
  buildCalendarLayers,
  calendarCapacityLabel,
  calendarDayCapacityState,
  calendarMonthSegments,
  calendarCardColor,
  calendarCardIdentity,
  calendarCardText,
  calendarExpandedCardMeta,
  needsAttentionToolbarModel,
  searchCalendarCards,
  calendarItemTypeLabel,
  dedupeCalendarRecords,
  CALENDAR_LAYER_PALETTE,
  layerPaletteColor,
  type CalendarLayerColorId,
  type CalendarLayer,
} from '@/lib/calendar/presentation';

const matchesCalendarTarget = (target: CalendarSearchTarget, query: string) =>
  [target.customer, target.jobId].some(value => value?.toLocaleLowerCase().includes(query.toLocaleLowerCase()));
const loadCalendarSearch = async (query: string) => {
  const reply = await searchScheduledCalendar({ query });
  return reply.ok ? { ok: true as const, items: reply.targets } : { ok: false as const, message: 'Calendar search could not complete. Please try again.' };
};

type ReopenState = { card: ProductionBoardCard; reason: string; pending: boolean; error: string | null };
type CalendarDropTarget = { date: string; targetId: string | null; before: boolean };
type CalendarMoveState = {
  beforeId?:string;

  card: ProductionBoardCard;
  destinationDate: string | null;
  sourceOrder: string[];
  requiresClosedOverride: boolean;
  closedAcknowledged: boolean;
  pending: boolean;
  error: string | null;
  undoing: boolean;
};
type CalendarUndo = { bookingId: string; fromDate: string | null; toDate: string | null; sourceOrder: string[] };
type CalendarSearchOption={kind:'card';card:ProductionBoardCard}|{kind:'target';target:CalendarSearchTarget};

const EMPTY_CALENDAR_SALES_ROSTER: CalendarSalesStaff[] = [];

type WorkspaceProps={board:ProductionBoardViewModel;canAddBackorders:boolean;canUseCalendar:boolean;canManageSettings:boolean;canOpenJobs:boolean;currentMonday:string;defaultSalesperson:string;initialTargetMonday:string;preferenceOwner:string;today:string};
export function CalendarWorkspace(props: WorkspaceProps) {
  return <CalendarActivityProvider><CalendarWorkspaceSession {...props} key={props.preferenceOwner}/></CalendarActivityProvider>;
}

function CalendarWorkspaceSession({ board, canAddBackorders, canUseCalendar,canManageSettings, canOpenJobs, currentMonday, defaultSalesperson, initialTargetMonday, preferenceOwner, today }: WorkspaceProps) {
  const isPhone = usePhoneCalendar();
  const [phoneSearchExpanded, setPhoneSearchExpanded] = useState(false);
  const [phoneNavigation, setPhoneNavigation] = useState<HTMLElement | null>(null);
  const canInteract = canUseCalendar;
  const [displayBoard, setDisplayBoard] = useState(board);
  const [pending, startTransition] = useTransition();
  const [search, setSearch] = useState('');
  const [searchOpen, setSearchOpen] = useState(false);
  const calendarSearch = useRetainedSearch({ query: search, scope: preferenceOwner, delay: 250,
    load: loadCalendarSearch, matches: matchesCalendarTarget, failureMessage: 'Calendar search could not complete. Please try again.' });
  const { items: remoteSearchResults, pending: searchPending } = calendarSearch;
  const [highlightedResult, setHighlightedResult] = useState(0);
  const [highlightedBookingId, setHighlightedBookingId] = useState<string | null>(null);
  const [printRequest, setPrintRequest] = useState<SavedPrintRequest | null>(null);
  const [detailBookingId, setDetailBookingId] = useState<string | null>(null);
  const [detailGeneration, setDetailGeneration] = useState(0);
  const [detailPosition, setDetailPosition] = useState<{ x: number; y: number } | null>(null);
  const [quickAdd, setQuickAdd] = useState<{date:string|null}|null>(null);
  const [noteAction,setNoteAction]=useState<{mode:'edit'|'convert';card:ProductionBoardCard}|null>(null);
  const [operationalEditCard,setOperationalEditCard]=useState<ProductionBoardCard|null>(null);
  const [completionPendingId, setCompletionPendingId] = useState<string | null>(null);
  const [moveState, setMoveState] = useState<CalendarMoveState | null>(null);
  const [dropTarget, setDropTarget] = useState<CalendarDropTarget | null>(null);
  const [moveUndo, setMoveUndo] = useState<CalendarUndo | null>(null);
  const [dragBusy, setDragBusy] = useState(false);
  const [dragging, setDragging] = useState(false);
  const [loadingCount, setLoadingCount] = useState(0);
  const [toast, setToast] = useState<AppConfirmationToastMessage | null>(null);
  const [layersOpen, setLayersOpen] = useState(false);
  const [needsAttentionOpen, setNeedsAttentionOpen] = useState(false);
  const [needsAttentionDropReady, setNeedsAttentionDropReady] = useState(false);
  const workspaceRef = useRef<HTMLDivElement>(null);
  const streamRef=useRef<HTMLElement>(null);
  const rangeLoadRef=useRef<Promise<ProductionBoardViewModel|null>|null>(null);
  const initialScrollDone=useRef(false);
  const viewport = useCalendarViewport(streamRef, preferenceOwner, !isPhone);
  const initialAnchorReady = viewport.ready;
  const searchWrapper = useRef<HTMLDivElement>(null);
  useLayoutEffect(() => {
    if (!isPhone) return;
    const frame = requestAnimationFrame(() => setPhoneNavigation(workspaceRef.current?.closest('.app-shell')?.querySelector<HTMLElement>('.app-shell-sidebar') ?? null));
    return () => cancelAnimationFrame(frame);
  }, [isPhone]);
  useEffect(() => {
    if (!isPhone || !phoneSearchExpanded) return;
    searchWrapper.current?.querySelector<HTMLInputElement>('input')?.focus();
  }, [isPhone, phoneSearchExpanded]);

  const needsAttentionWrapper = useRef<HTMLDivElement>(null);
  const highlightTimer = useRef<number | null>(null);
  const toastId = useRef(0);
  const draggedCard = useRef<ProductionBoardCard | null>(null);
  const suppressCardClick = useRef(false);
  const allCards = useMemo(() => [...displayBoard.days.flatMap((day) => day.cards), ...displayBoard.needsAttentionCards], [displayBoard.days, displayBoard.needsAttentionCards]);
  const roster = displayBoard.calendarSalesRoster ?? EMPTY_CALENDAR_SALES_ROSTER;
  const layerKeyForCard = (card: ProductionBoardCard) => calendarItemLayerKey(card, roster);
  const layers = useMemo(() => buildCalendarLayers(allCards, roster), [allCards, roster]);
  const availableKeys = useMemo(() => layers.filter((layer) => layer.available).map((layer) => layer.key), [layers]);
  const preferenceStorageKey = `doorgo.calendar.layers.v2:${preferenceOwner}`;
  const [preferences, setPreferences] = useState<LayerPreferences | null>(null);
  const effectivePreferences = materializeLayerPreferences(preferences ?? readLayerPreferences(null, null, null), layers);
  const visibleLayers = availableKeys.filter(key => effectivePreferences.visibility[key]);
  const layerColors = effectivePreferences.colors;
  const rosterChoices = displayBoard.calendarSalesRoster?.filter(staff => staff.active && staff.salesStaff);
  const currentStaff = rosterChoices?.filter(staff => staff.isCurrentUser);
  const currentDefaultSalesperson = currentStaff ? (currentStaff.length === 1 ? currentStaff[0].name : '') : defaultSalesperson;
  const searchResults = useMemo(() => dedupeCalendarRecords(searchCalendarCards(allCards, search)), [allCards, search]);
  const searchOptions=useMemo<CalendarSearchOption[]>(()=>[...searchResults.map((card)=>({kind:'card' as const,card})),...remoteSearchResults.filter((target)=>!allCards.some((card)=>card.bookingId===target.bookingId)).map((target)=>({kind:'target' as const,target}))],[allCards,remoteSearchResults,searchResults]);
  useCalendarActivity(dragBusy || moveState?.pending || completionPendingId ? 'Updating calendar…' : pending || (searchPending && !searchOptions.length) || loadingCount > 0 ? 'Loading…' : null);
  const activeSearchOption=searchOptions[Math.min(highlightedResult,searchOptions.length-1)];
  const activeSearchId=activeSearchOption?(activeSearchOption.kind==='card'?activeSearchOption.card.bookingId:activeSearchOption.target.bookingId):undefined;
  const detailCard = detailBookingId ? allCards.find((card) => card.bookingId === detailBookingId) ?? null : null;
  const bounds=useMemo(()=>calendarOperationalBounds(today),[today]);
  const phone = usePhoneDate(isPhone, preferenceOwner, initialTargetMonday === currentMonday ? today : initialTargetMonday, bounds.minimumMonday, bounds.maximumEndExclusive);
  const phoneDateRequest = useRef(0);
  const [phoneLoadedDate, setPhoneLoadedDate] = useState<string | null>(null);
  const phoneLoading = phoneLoadedDate !== phone.date;
  const [phoneLoadError, setPhoneLoadError] = useState(false);
  const [phoneLoadAttempt, setPhoneLoadAttempt] = useState(0);
  const [navigationMonday,setNavigationMonday]=useState(currentMonday);
  const [visibleEndMonday,setVisibleEndMonday]=useState(addDaysToDateOnly(currentMonday,7));

  useEffect(() => {
    function read(key: string) {
      try { return JSON.parse(window.localStorage.getItem(key) ?? 'null'); } catch { return null; }
    }
    const loaded = readLayerPreferences(read(preferenceStorageKey),
      read(`doorgo.calendar.visible-layers.v1:${preferenceOwner}`),
      read(`doorgo.calendar.layer-colors.v1:${preferenceOwner}`));
    const timer = window.setTimeout(() => setPreferences(loaded), 0);
    return () => window.clearTimeout(timer);
  }, [preferenceOwner, preferenceStorageKey]);

  // Materialize identity-key preferences when a roster layer first appears.
  // Keep old keys and preferences for layers outside the loaded date range.
  useEffect(() => {
    if (!preferences) return;
    const next = materializeLayerPreferences(preferences, layers);
    try { window.localStorage.setItem(preferenceStorageKey, JSON.stringify(next)); } catch { /* in-memory preferences still work */ }
    if (JSON.stringify(next) !== JSON.stringify(preferences)) {
      const timer = window.setTimeout(() => setPreferences(current => current === preferences ? next : current), 0);
      return () => window.clearTimeout(timer);
    }
  }, [layers, preferences, preferenceStorageKey]);

  useEffect(() => () => {
    if (highlightTimer.current !== null) window.clearTimeout(highlightTimer.current);
  }, []);

  useEffect(() => {
    if (!moveUndo) return;
    const timer = window.setTimeout(() => setMoveUndo(null), 7000);
    return () => window.clearTimeout(timer);
  }, [moveUndo]);

  useEffect(() => {
    if (!needsAttentionOpen) return;
    const onPointerDown = (event: PointerEvent) => {
      if (needsAttentionWrapper.current?.contains(event.target as Node)) return;
      if (isActiveCalendarDragOrigin(event.target as Element)) return;
      const decision=needsAttentionDismissal((event.target as HTMLElement).closest('.calendar-stream')?'calendar':'toolbar');
      if (decision.close) setNeedsAttentionOpen(false);
    };
    const onKeyDown = (event: KeyboardEvent) => { if (event.key === 'Escape') setNeedsAttentionOpen(false); };
    document.addEventListener('pointerdown', onPointerDown, true);
    document.addEventListener('keydown', onKeyDown);
    return () => { document.removeEventListener('pointerdown', onPointerDown, true); document.removeEventListener('keydown', onKeyDown); };
  }, [needsAttentionOpen]);

  const announce = (tone: 'success' | 'error', text: string) => {
    toastId.current += 1;
    setToast({ id: toastId.current, tone, text });
    if (tone === 'error') window.dispatchEvent(new Event('doorgo:calendar-refresh'));
  };
  const fetchChunk=async(base:ProductionBoardViewModel,direction:'prepend'|'append')=>{const request=nextCalendarChunk(base,direction,bounds);if(!request)return base;if(rangeLoadRef.current)return rangeLoadRef.current;setLoadingCount(count=>count+1);const task=loadCalendarWindow({boardStart:request.startDate,boardEndExclusive:request.endDateExclusive,weeks:request.weeks,today}).then((result)=>{if(!result.ok)return null;const merged=mergeContinuousCalendarBoards(base,result.board);setDisplayBoard((current)=>mergeContinuousCalendarBoards(current,result.board));return merged;}).catch(()=>{announce('error','Calendar could not load more dates. Please try again.');return null;}).finally(()=>{rangeLoadRef.current=null;setLoadingCount(count=>count-1);});rangeLoadRef.current=task;return task;};
  const ensureDateLoaded=async(date:string,token?:number)=>{if(!dateWithinCalendarBounds(date,bounds))return null;let loaded=displayBoard;while(date<loaded.startDate){if(token!==undefined&&!viewport.current(token))return null;const next=await fetchChunk(loaded,'prepend');if(!next||next===loaded)break;loaded=next;}while(date>=loaded.endDateExclusive){if(token!==undefined&&!viewport.current(token))return null;const next=await fetchChunk(loaded,'append');if(!next||next===loaded)break;loaded=next;}return loaded;};
  const scrollToWeek=(monday:string,token:number)=>{if(!viewport.current(token))return;setNavigationMonday(monday);viewport.jump({week:monday,offset:0},token);};
  const navigate = (monday: string) => {
    const token=viewport.prepare();
    startTransition(async()=>{const clamped=monday<bounds.minimumMonday?bounds.minimumMonday:monday>=bounds.maximumEndExclusive?addDaysToDateOnly(bounds.maximumEndExclusive,-7):monday;const loaded=await ensureDateLoaded(clamped,token);if(loaded)scrollToWeek(clamped,token);});
  };

  useLayoutEffect(() => {
    if(isPhone || isPhoneCalendarViewport() || initialScrollDone.current)return;
    initialScrollDone.current=true;
    const stored=viewport.read();
    const target=stored&&dateWithinCalendarBounds(stored.week,bounds)?stored:{week:dateWithinCalendarBounds(initialTargetMonday,bounds)?initialTargetMonday:currentMonday,offset:0};
    const token=viewport.prepare();
    if(!viewport.place(target,token))void ensureDateLoaded(target.week,token).then(loaded=>{if(loaded)viewport.jump(target,token);});
    return()=>{initialScrollDone.current=false;};
    // One initialization per account mount. User input invalidates its token.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [isPhone]);
  useEffect(() => {
    if (isPhone) return;
    const restoreHistory=()=>{const target=viewport.read();if(!target||!dateWithinCalendarBounds(target.week,bounds))return;const token=viewport.prepare();void ensureDateLoaded(target.week,token).then(loaded=>{if(loaded)viewport.jump(target,token);});};
    window.addEventListener('popstate',restoreHistory);
    return()=>window.removeEventListener('popstate',restoreHistory);
  });
  useEffect(() => {
    if (!isPhone || !phone.ready) return;
    const token = ++phoneDateRequest.current;
    void ensureDateLoaded(phone.date).then(loaded => {
      if (token !== phoneDateRequest.current) return;
      setPhoneLoadedDate(phone.date);
      const failed = !loaded || phone.date < loaded.startDate || phone.date >= loaded.endDateExclusive;
      setPhoneLoadError(failed);
    });
    return () => { /* A later request gets a different generation. */ };
    // Range loading shares the desktop repository; board refresh must not restart navigation.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [isPhone, phone.ready, phone.date, phoneLoadAttempt]);
  const applyRefreshedWindow = useCallback((incoming: ProductionBoardViewModel, baseline: ProductionBoardViewModel) => {
    setDisplayBoard(current => current === baseline ? mergeRefreshedCalendarWindow(current,incoming) : current);
  }, []);
  const refreshStatus = useCalendarRefresh({
    board: displayBoard, monday: isPhone ? getMondayForDate(phone.date) : navigationMonday, endMonday: isPhone ? addDaysToDateOnly(getMondayForDate(phone.date),7) : visibleEndMonday, today, onBoard: applyRefreshedWindow,
    blocked: dragging || pending || searchPending || loadingCount > 0 || dragBusy || Boolean(moveState || completionPendingId || detailBookingId || quickAdd || noteAction || operationalEditCard || layersOpen || searchOpen),
  });
  const setLayerVisibility = (key: string, visible: boolean) => setPreferences(current => {
    const next = materializeLayerPreferences(current ?? readLayerPreferences(null, null, null), layers);
    return { ...next, visibility: { ...next.visibility, [key]: visible } };
  });
  const toggleLayer = (key: string) => setLayerVisibility(key, !visibleLayers.includes(key));
  const setLayerColor = (key: string, colorId: CalendarLayerColorId) => setPreferences(current => {
    const next = materializeLayerPreferences(current ?? readLayerPreferences(null, null, null), layers);
    return { ...next, colors: { ...next.colors, [key]: colorId } };
  });
  const colorIdForCard = (card: ProductionBoardCard) =>
    layerColors[layerKeyForCard(card)] ?? layers.find(layer => layer.key === layerKeyForCard(card))?.colorId;
  const selectSearchResult = (card: ProductionBoardCard) => {
    if (isPhone && card.productionDate) phone.setDate(card.productionDate);
    const token=viewport.prepare();
    setLayerVisibility(layerKeyForCard(card), true);
    setSearchOpen(false);
    setHighlightedBookingId(card.bookingId);
    if (card.productionDate === null) {
      setNeedsAttentionOpen(true);
    }
    window.requestAnimationFrame(() => {
      if(!viewport.current(token))return;
      document.getElementById(bookingElementId(card.bookingId))?.scrollIntoView({ behavior: 'instant', block: 'nearest' });
      viewport.finish();
    });
    if (highlightTimer.current !== null) window.clearTimeout(highlightTimer.current);
    highlightTimer.current = window.setTimeout(() => setHighlightedBookingId(null), 2200);
  };
  const selectSearchTarget=(target:CalendarSearchTarget)=>{setSearchOpen(false);if(isPhone)phone.setDate(target.productionDate);if(!dateWithinCalendarBounds(target.productionDate,bounds)){announce('error','This item exists outside the operational Calendar range.');setSearchOpen(false);return;}const token=viewport.prepare();startTransition(async()=>{const loaded=await ensureDateLoaded(target.productionDate,token);if(!loaded||!viewport.current(token))return;scrollToWeek(getMondayForDate(target.productionDate),token);const card=[...loaded.days.flatMap((day)=>day.cards),...loaded.needsAttentionCards].find((item)=>item.bookingId===target.bookingId);if(card)window.setTimeout(()=>{if(viewport.current(token))selectSearchResult(card);},0);});};
  const onSearchKeyDown = (event: React.KeyboardEvent<HTMLInputElement>) => {
    if (event.key === 'Escape') {
      setSearchOpen(false);
      return;
    }
    if (!searchOptions.length) return;
    if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
      event.preventDefault();
      setSearchOpen(true);
      setHighlightedResult((current) => event.key === 'ArrowDown'
        ? (current + 1) % searchOptions.length
        : (current - 1 + searchOptions.length) % searchOptions.length);
      return;
    }
    if (event.key === 'Enter' && searchOpen) {
      event.preventDefault();
      const option=searchOptions[Math.min(highlightedResult,searchOptions.length-1)];if(option.kind==='card')selectSearchResult(option.card);else selectSearchTarget(option.target);
    }
  };

  const reconcileDays = async (dates: string[]) => {
    setLoadingCount(count=>count+1);
    try {
    const result = await reloadCalendarProductionDays({ boardStart: displayBoard.startDate, boardEndExclusive: displayBoard.endDateExclusive, weeks: displayBoard.weeks, today, dates });
    if (!result.ok) return;
    const replacements = new Map(result.days.map((day) => [day.date, day]));
    const replace = (days: typeof displayBoard.days) => days.map((day) => replacements.get(day.date) ?? day);
    setDisplayBoard((current) => ({ ...current, needsAttentionCards: result.needsAttentionCards, days: replace(current.days), weekGroups: current.weekGroups.map((week) => ({ ...week, days: replace(week.days) })) }));
    } catch { announce('error','Calendar could not refresh. Retrying automatically.'); } finally { setLoadingCount(count=>count-1); }
  };
  const updateCompletionLocally = (bookingId: string, completedAt: string | null) => {
    setDetailBookingId(current => current === bookingId ? null : current);
    const date = allCards.find(card => card.bookingId === bookingId)?.productionDate;
    if (date) void reconcileDays([date]);
    const updateDays = (days: typeof displayBoard.days) => days.map((day) => ({
      ...day,
       cards: day.cards.map((card) => card.bookingId === bookingId ? { ...card, completedAt,revision:(card.revision??0)+1 } : card),
    }));
    setDisplayBoard((current) => ({
      ...current,
      days: updateDays(current.days),
       needsAttentionCards:current.needsAttentionCards.map((card)=>card.bookingId===bookingId?{...card,completedAt,revision:(card.revision??0)+1}:card),
       weekGroups: current.weekGroups.map((week) => ({ ...week, days: updateDays(week.days) })),
    }));
  };
  const completeCard = async (card: ProductionBoardCard) => {
    if (!canInteract || completionPendingId) return;
    if(card.recordKind==='calendar_item'){
      setCompletionPendingId(card.bookingId);const result=await setCalendarItemCompletion({commandId:createSecureCommandId(),itemId:card.bookingId.slice(5),expectedRevision:card.revision??0,completed:true}).catch(()=>({ok:false as const,message:'Calendar could not complete this item.',code:'unavailable'}));setCompletionPendingId(null);
      if(!result.ok){announce('error',result.message);return;}updateCompletionLocally(card.bookingId,new Date().toISOString());announce('success','Calendar item marked complete.');return;
    }
    if(!canUseCalendar||getProductionScheduleCompletionBlockReason(card,false))return;
    if (!card.productionDate) { announce('error', 'Unscheduled completion is not supported by the current authoritative completion contract.'); return; }
    setCompletionPendingId(card.bookingId);
    const result = await completeCalendarProductionBooking({ commandId: createSecureCommandId(), bookingId: card.bookingId, expectedProductionDate: card.productionDate }).catch(()=>({ok:false as const,message:'Calendar could not complete this Production item.',code:'unavailable'}));
    setCompletionPendingId(null);
    if (!result.ok) {
      announce('error', result.message);
      if (result.code === 'stale_booking' || result.code === 'already_completed') void reconcileDays([card.productionDate]);
      return;
    }
    updateCompletionLocally(card.bookingId, result.event.resultingCompletedAt);
    announce('success', 'Production booking marked complete.');
  };
  const reopenCard = async (card: ProductionBoardCard) => {
    if (!canInteract || completionPendingId || !card.completedAt) return;
    if(card.recordKind==='calendar_item'){
      setCompletionPendingId(card.bookingId);const result=await setCalendarItemCompletion({commandId:createSecureCommandId(),itemId:card.bookingId.slice(5),expectedRevision:card.revision??0,completed:false}).catch(()=>({ok:false as const,message:'Calendar could not reopen this item.',code:'unavailable'}));setCompletionPendingId(null);
      if(!result.ok){announce('error',result.message);return;}updateCompletionLocally(card.bookingId,null);announce('success','Calendar item reopened.');return;
    }
    if(!canUseCalendar)return;
    if (!card.productionDate) { announce('error', 'Unscheduled reopen is not supported by the current authoritative completion contract.'); return; }
    setCompletionPendingId(card.bookingId);
    const result = await reopenCalendarProductionBooking({ commandId: createSecureCommandId(), bookingId: card.bookingId, expectedProductionDate: card.productionDate, expectedCompletedAt: card.completedAt }).catch(()=>({ok:false as const,message:'Calendar could not reopen this Production item.',code:'unavailable'}));
    setCompletionPendingId(null);
    if (!result.ok) {
      announce('error', result.message);
      if (result.code === 'stale_booking' || result.code === 'not_completed') void reconcileDays([card.productionDate]);
      return;
    }
    updateCompletionLocally(card.bookingId, null);
    announce('success', 'Production booking reopened.');
  };
  const openDetails = (card: ProductionBoardCard) => {
    setQuickAdd(null);
    setNoteAction(null);
    setOperationalEditCard(null);
    setDetailBookingId(card.bookingId);
    setDetailGeneration(value => value + 1);
    setDetailPosition(null);
  };
  const openQuickAdd = (date: string | null) => {
    setDetailBookingId(null);
    setNoteAction(null);
    setOperationalEditCard(null);
    setQuickAdd({date});
  };
  const saveOperationalEdit = async (card:ProductionBoardCard, item:CalendarEditSnapshot) => {
    const updated={...card,title:item.name,customer:item.name,jobId:item.salesOrder,nativeSalesOrder:item.salesOrder,salesperson:item.salesperson,salespersonStaffId:item.salesperson===card.salesperson?card.salespersonStaffId:null,shopHours:item.shopHours??null,shopHoursKnown:item.shopHours!=null,productionDate:item.date,revision:item.revision??card.revision,dayOrder:item.dayOrder??card.dayOrder,updatedAt:item.updatedAt??card.updatedAt,timing:item.timing??null,fulfillmentNote:item.fulfillmentNote??null};
    if (visibleLayers.includes(layerKeyForCard(card))) setLayerVisibility(layerKeyForCard(updated), true);
    setDisplayBoard(current=>replaceCalendarCardLocally(current,updated));
    await reconcileDays([card.productionDate,item.date].filter((date):date is string=>Boolean(date)));
  };
  const executeMove = async (snapshot: CalendarMoveState) => {
    if (snapshot.pending || dragBusy) return;
    if (snapshot.requiresClosedOverride && !snapshot.closedAcknowledged) {
      setMoveState({ ...snapshot, error: 'Confirm the required acknowledgement before moving.' });
      return;
    }
    const before = displayBoard;
    const optimistic = placeCalendarBookingLocally(before, snapshot.card.bookingId, snapshot.destinationDate);
    setDisplayBoard(optimistic);
    setMoveState((current) => current ? { ...current, pending: true, error: null } : current);
    setDragBusy(true);
    const result = await (snapshot.card.recordKind==='calendar_item'
      ? moveCalendarItem({commandId:createSecureCommandId(),itemId:snapshot.card.bookingId.slice(5),expectedRevision:snapshot.card.revision??0,destinationDate:snapshot.destinationDate,closedAcknowledged:snapshot.closedAcknowledged})
      : snapshot.card.allocation&&snapshot.card.internalJobId ? changeProductionAllocation({commandId:createSecureCommandId(),jobId:snapshot.card.internalJobId,expectedRevision:snapshot.card.allocation.planRevision,operation:'move',input:{jobRevision:snapshot.card.allocation.jobRevision,bookingId:snapshot.card.bookingId,updatedAt:snapshot.card.updatedAt,date:snapshot.destinationDate,beforeId:snapshot.beforeId,closedAcknowledged:snapshot.closedAcknowledged}}) : placeCalendarProductionBooking({commandId:createSecureCommandId(),bookingId:snapshot.card.bookingId,expectedProductionDate:snapshot.card.productionDate,destinationProductionDate:snapshot.destinationDate,
        whollyUnstartedAcknowledged:false,backdateReason:null,closedDateOverrideAcknowledged:snapshot.requiresClosedOverride?snapshot.closedAcknowledged:false})).catch(()=>({ok:false as const,code:'unavailable',message:'Connection interrupted. The move may have saved; checking the current schedule.'}));
    setDragBusy(false);
    if (!result.ok) {
      setDisplayBoard(before);
      setMoveState((current) => current ? { ...current, pending: false, error: result.message } : current);
      announce('error', result.message);
      if (['stale_booking','stale_item','not_found','unavailable'].includes(result.code)) void reconcileDays([snapshot.card.productionDate, snapshot.destinationDate].filter((date): date is string => date !== null));
      if (['stale_booking','stale_item','not_found','ineligible_booking','completed_item','permission_required','unavailable'].includes(result.code)) setMoveState(null);
      return;
    }
    if(!snapshot.card.allocation&&snapshot.beforeId&&snapshot.destinationDate){
      const day=optimistic.days.find(d=>d.date===snapshot.destinationDate);const ids=calendarOrderCards(day?.cards??[]).map(c=>c.bookingId).filter(id=>id!==snapshot.card.bookingId);const at=ids.indexOf(snapshot.beforeId);if(at>=0){ids.splice(at,0,snapshot.card.bookingId);await restoreUndoOrder(optimistic,snapshot.destinationDate,ids,snapshot.card.bookingId);}
    }
    setMoveState(null);
    if(snapshot.card.allocation)await reconcileDays([snapshot.card.productionDate,snapshot.destinationDate].filter((v):v is string=>Boolean(v)));
    setMoveUndo(snapshot.undoing ? null : { bookingId: snapshot.card.bookingId, fromDate: snapshot.card.productionDate, toDate: snapshot.destinationDate, sourceOrder: snapshot.sourceOrder });
    if (snapshot.undoing) announce('success', 'Move undone.');
    if (snapshot.undoing && snapshot.destinationDate && !snapshot.card.allocation) await restoreUndoOrder(optimistic, snapshot.destinationDate, snapshot.sourceOrder, snapshot.card.bookingId);
  };
  const restoreUndoOrder = async (authoritativeCandidate: ProductionBoardViewModel, date: string, desiredOrder: string[], movedId: string) => {
    const day = authoritativeCandidate.days.find((item) => item.date === date);
    if (!day) return;
    const sortableCards = calendarOrderCards(day.cards);
    const currentIds = sortableCards.map((card) => card.bookingId);
    if (!canRestoreCalendarOrder(currentIds, desiredOrder, movedId)) {
      announce('success', 'Move undone. The day’s newer card order was kept.');
      void reconcileDays([date]);
      return;
    }
    if (currentIds.every((id, index) => id === desiredOrder[index])) return;
    const byId=new Map(sortableCards.map((card)=>[card.bookingId,card]));
    const result = await reorderCalendarItems({ scheduledDate: date, expectedKeys:currentIds.map((id)=>calendarRecordKey(byId.get(id)!)),orderedKeys:desiredOrder.map((id)=>calendarRecordKey(byId.get(id)!)) }).catch(()=>({ok:false as const,code:'unavailable',message:'Connection interrupted. Checking the current card order.'}));
    if (!result.ok) {
      announce('error', 'The date was restored, but its prior order could not be restored.');
      void reconcileDays([date]);
    } else {
      setDisplayBoard((current)=>reorderCalendarDayLocally(current,date,desiredOrder));
    }
  };
  const beginDateMove = (card: ProductionBoardCard, destinationDate: string | null, sourceOrder: string[], undoing = false, beforeId?:string) => {
    if (!undoing) setMoveUndo(null);
    const destination = destinationDate ? displayBoard.days.find((day) => day.date === destinationDate) : null;
    const blocked = !canUseCalendar ? 'Calendar use permission is required.'
      : card.completedAt ? 'Reopen this Calendar item before moving it.'
      : destinationDate && !destination ? 'The destination is not loaded. Reopen Calendar and try again.'
      : card.recordKind !== 'calendar_item' && !card.allocation?.managed ? getCalendarProductionMoveBlockReason(card, false) : null;
    if (blocked) {
      announce('error', blocked);
      return;
    }
    if(undoing&&card.allocation){const destinationIds=calendarOrderCards(destination?.cards??displayBoard.needsAttentionCards).map(c=>c.bookingId);beforeId=calendarUndoInsertionBefore(sourceOrder,card.bookingId,destinationIds);}
    const requirements = destinationDate
      ? getCalendarMoveRequirements(card.productionDate ?? destinationDate, destinationDate, today, destination?.isExplicitlyClosed ?? false)
      : { requiresClosedOverride: false };
    const exceptional: CalendarMoveState = {
      card, destinationDate, sourceOrder, beforeId,
      ...requirements,
      closedAcknowledged: false, pending: false, error: null, undoing,
    };
    if (exceptional.requiresClosedOverride) setMoveState(exceptional);
    else void executeMove(exceptional);
  };
  const reorderDay = async (date: string, draggedId: string, targetId: string, beforeTarget: boolean) => {
    const day = displayBoard.days.find((item) => item.date === date);
    if (!day) return;
    const sortableCards = calendarOrderCards(day.cards);
    if(!canUseCalendar&&sortableCards.some((card)=>card.recordKind!=='calendar_item')){announce('error','Calendar use permission is required to change a mixed day order.');return;}
    const expected = sortableCards.map((card) => card.bookingId);
    const ordered = reorderBookingIds(expected, draggedId, targetId, beforeTarget);
    if (ordered === expected || ordered.every((id, index) => id === expected[index])) return;
    const before = displayBoard;
    setDisplayBoard(reorderCalendarDayLocally(before, date, ordered));
    setDragBusy(true);
    const byId=new Map(sortableCards.map((card)=>[card.bookingId,card]));
    const result = await reorderCalendarItems({ scheduledDate:date,expectedKeys:expected.map((id)=>calendarRecordKey(byId.get(id)!)),orderedKeys:ordered.map((id)=>calendarRecordKey(byId.get(id)!)) }).catch(()=>({ok:false as const,code:'unavailable',message:'Connection interrupted. Checking the current card order.'}));
    setDragBusy(false);
    if(result.ok&&sortableCards.some(c=>c.allocation?.managed))void reconcileDays([date]);
    if (!result.ok) {
      setDisplayBoard(before);
      announce('error', result.message);
      if (result.code === 'stale_order' || result.code === 'unavailable') void reconcileDays([date]);
      return;
    }
  };
  const beginUndo = () => {
    if (!moveUndo) return;
    const card = allCards.find((item) => item.bookingId === moveUndo.bookingId);
    if (!card || card.productionDate !== moveUndo.toDate) { setMoveUndo(null); announce('error', 'Undo is no longer safe because the booking changed.'); return; }
    beginDateMove(card, moveUndo.fromDate, moveUndo.sourceOrder, true);
  };
  const onCardDragStart = (card: ProductionBoardCard, event: React.DragEvent<HTMLElement>) => {
    if (isPhone || !beginCalendarCardDrag(card,canInteract&&!dragBusy&&(card.recordKind==='calendar_item'||canUseCalendar),event.dataTransfer)) { event.preventDefault(); return; }
    draggedCard.current = card;
    setDragging(true);
    suppressCardClick.current = true;
    if (card.productionDate !== null) {
      setNeedsAttentionDropReady(true);
    }
  };
  const onDayDragOver = (date: string, event: React.DragEvent<HTMLElement>) => {
    if (!draggedCard.current || dragBusy) return;
    event.preventDefault();
    event.dataTransfer.dropEffect = 'move';
    const sortableIds = new Set(calendarOrderCards(displayBoard.days.find((day) => day.date === date)?.cards ?? []).map((card) => card.bookingId));
    const targets=[...event.currentTarget.querySelectorAll<HTMLElement>(':scope > .calendar-card-list > [data-booking-id]')]
      .filter((target)=>sortableIds.has(target.dataset.bookingId!) && target.dataset.bookingId!==draggedCard.current?.bookingId)
      .map((target)=>{const rect=target.getBoundingClientRect();return {id:target.dataset.bookingId!,top:rect.top,bottom:rect.bottom};});
    const {targetId,before}=calendarDayDropTarget(event.clientY,targets);
    setDropTarget((current) => current?.date === date && current.targetId === targetId && current.before === before ? current : { date, targetId, before });
  };
  const onDayDrop = (date: string, event: React.DragEvent<HTMLElement>) => {
    const card = draggedCard.current;
    if (!card) return;
    event.preventDefault();
    draggedCard.current = null; setDragging(false);
    const target = dropTarget?.date === date ? dropTarget : null;
    setDropTarget(null);
    const sourceDay = displayBoard.days.find((day) => day.date === card.productionDate);
    if (date === card.productionDate) {
      if (target?.targetId) void reorderDay(date, card.bookingId, target.targetId, target.before);
      else {
        const bottomTarget=calendarOrderCards(sourceDay?.cards ?? []).findLast((item)=>item.bookingId!==card.bookingId);
        if(bottomTarget)void reorderDay(date,card.bookingId,bottomTarget.bookingId,false);
      }
      return;
    }
    const destinationIds=calendarOrderCards(displayBoard.days.find(day=>day.date===date)?.cards??[]).map(c=>c.bookingId).filter(id=>id!==card.bookingId);
    const insertion=target?.targetId?(target.before?target.targetId:destinationIds[destinationIds.indexOf(target.targetId)+1]):undefined;
    beginDateMove(card, date, calendarOrderCards(sourceDay?.cards ?? displayBoard.needsAttentionCards).map((item) => item.bookingId),false,insertion);
  };
  const onCardDragEnd = () => { draggedCard.current = null; setDragging(false); setDropTarget(null); setNeedsAttentionDropReady(false); window.setTimeout(()=>{suppressCardClick.current=false;},0); };
  const needsAttentionModel = needsAttentionToolbarModel(displayBoard.needsAttentionCards, visibleLayers, roster);
  const visibleNeedsAttention = needsAttentionModel.visibleCards;
  const onNeedsAttentionDrop = (event: React.DragEvent<HTMLElement>) => {
    const card = draggedCard.current;
    if (!card) return;
    event.preventDefault();
    draggedCard.current = null; setDragging(false);
    setDropTarget(null);
    setNeedsAttentionDropReady(false);
    if (card.productionDate === null) {
      const target=(event.target as HTMLElement).closest<HTMLElement>('[data-booking-id]');
      const targetId=target?.dataset.bookingId;
      if(!targetId||targetId===card.bookingId)return;
      if(!canUseCalendar&&displayBoard.needsAttentionCards.some((item)=>item.recordKind!=='calendar_item')){announce('error','Calendar use permission is required to change mixed Needs Attention ordering.');return;}
      const expected=displayBoard.needsAttentionCards.map((item)=>item.bookingId);
      const ordered=reorderBookingIds(expected,card.bookingId,targetId,event.clientY<target.getBoundingClientRect().top+target.getBoundingClientRect().height/2);
      setDisplayBoard((current)=>({...current,needsAttentionCards:ordered.map((id,index)=>{const item=current.needsAttentionCards.find((card)=>card.bookingId===id)!;return {...item,dayOrder:(index+1)*1024,revision:item.recordKind==='calendar_item'?(item.revision??0)+1:item.revision};})}));
       const byId=new Map(displayBoard.needsAttentionCards.map((item)=>[item.bookingId,item]));
       setDragBusy(true); void reorderCalendarItems({scheduledDate:null,expectedKeys:expected.map((id)=>calendarRecordKey(byId.get(id)!)),orderedKeys:ordered.map((id)=>calendarRecordKey(byId.get(id)!))}).then((result)=>{setDragBusy(false);if(!result.ok){announce('error',result.message);void reconcileDays([]);}}).catch(()=>{setDragBusy(false);announce('error','Connection interrupted. Checking Needs Attention.');void reconcileDays([]);});
      return;
    }
    const source = displayBoard.days.find((day) => day.date === card.productionDate);
    beginDateMove(card, null, calendarOrderCards(source?.cards ?? []).map((item) => item.bookingId));
  };

  const phoneTools = <>{isPhone ? <button type="button" className="calendar-phone-search-toggle" aria-label="Search Calendar" aria-expanded={phoneSearchExpanded} onClick={()=>{setPhoneSearchExpanded(open=>!open);setLayersOpen(false);setNeedsAttentionOpen(false);}}><Icon name="search"/>Search</button> : null}
      <div className="calendar-search" data-phone-search-open={phoneSearchExpanded || undefined} ref={searchWrapper} onBlur={() => window.setTimeout(() => { if (!searchWrapper.current?.contains(document.activeElement)) setSearchOpen(false); }, 0)}>
        <label><span className="sr-only">Search by name or sales order</span><input aria-activedescendant={searchOpen&&activeSearchId?searchResultId(activeSearchId):undefined} aria-autocomplete="list" aria-controls="calendar-search-results" aria-expanded={searchOpen} onChange={(event) => { const value = event.target.value; calendarSearch.invalidate(!value.trim()); setSearch(value); setHighlightedResult(0); setSearchOpen(Boolean(value.trim())); }} onFocus={() => { setNeedsAttentionOpen(false); setSearchOpen(Boolean(search.trim())); }} onKeyDown={onSearchKeyDown} placeholder="Name / SO Search" role="combobox" type="search" value={search}/></label>
        {isPhone ? <button type="button" aria-label="Close Calendar search" onClick={()=>{setPhoneSearchExpanded(false);setSearchOpen(false);}}><Icon name="close"/></button> : null}
        {searchOpen ? <div className="calendar-search-results" id="calendar-search-results" role="listbox">
          {/* React's refs rule cannot trace that these callbacks run only from click events. */}
          {/* eslint-disable-next-line react-hooks/refs */}
          {searchOptions.length ? searchOptions.map((option,index)=>option.kind==='card'?<button aria-selected={index===highlightedResult} className="calendar-search-result" id={searchResultId(option.card.bookingId)} key={option.card.bookingId} onClick={()=>selectSearchResult(option.card)} onMouseDown={(event)=>event.preventDefault()} role="option" type="button"><span>{calendarCardIdentity(option.card).primary}</span><small>{[calendarCardIdentity(option.card).salesOrder,calendarItemTypeLabel(option.card),option.card.productionDate?formatSearchDate(option.card.productionDate):'Needs Attention'].filter(Boolean).join(' · ')}</small></button>:<button aria-selected={index===highlightedResult} className="calendar-search-result" id={searchResultId(option.target.bookingId)} key={option.target.bookingId} onClick={()=>selectSearchTarget(option.target)} onMouseDown={(event)=>event.preventDefault()} role="option" type="button"><span>{option.target.customer}</span><small>{[option.target.jobId?.trim(),searchTargetTypeLabel(option.target.calendarItemType),formatSearchDate(option.target.productionDate)].filter(Boolean).join(' · ')}</small></button>) : <p aria-live="polite" className="calendar-search-empty" role="status">{searchPending ? 'Searching…' : calendarSearch.error || 'No Calendar matches.'}</p>}
        </div> : null}
      </div>
      <LayersPicker colors={layerColors} layers={layers} onColor={setLayerColor} open={layersOpen} setOpen={isPhone ? open=>{setLayersOpen(open);if(open)setPhoneSearchExpanded(false);} : setLayersOpen} toggle={toggleLayer} visible={visibleLayers}/>
</>;

  return <CalendarSalespersonChoices.Provider value={rosterChoices?.map(staff => staff.name)}><div className="calendar-workspace" data-phone-calendar={isPhone || undefined} data-operation-pending={dragBusy || moveState?.pending || undefined} ref={workspaceRef}>
    <header className="calendar-toolbar" aria-label="Calendar controls" onPointerDown={(event) => { if (!(event.target as HTMLElement).closest('.calendar-needs-attention-toolbar')) setNeedsAttentionOpen(false); }}>
      <div className="calendar-toolbar-cluster" aria-label="Calendar date navigation">
        <ToolbarButton label="Previous month" disabled={pending||navigationMonday<=bounds.minimumMonday} onClick={() => navigate(addDaysToDateOnly(navigationMonday, -28))}>&lsaquo;</ToolbarButton>
        <ToolbarButton label="Current week" disabled={pending || navigationMonday === currentMonday} onClick={() => navigate(currentMonday)}>Today</ToolbarButton>
        <ToolbarButton label="Next month" disabled={pending||navigationMonday>=addDaysToDateOnly(bounds.maximumEndExclusive,-7)} onClick={() => navigate(addDaysToDateOnly(navigationMonday, 28))}>&rsaquo;</ToolbarButton>
      </div>
      {isPhone && phoneNavigation ? createPortal(<div className="phone-calendar-tools">{phoneTools}</div>,phoneNavigation) : isPhone ? <div className="phone-calendar-tools">{phoneTools}</div> : phoneTools}
      <NeedsAttentionToolbar calendarWeek={isPhone ? getMondayForDate(phone.date) : navigationMonday} canInteract={canInteract} canDrag={!isPhone} canUseCalendar={canUseCalendar} canOpenJobs={canOpenJobs} cards={visibleNeedsAttention} colorIdForCard={colorIdForCard} count={displayBoard.needsAttentionCards.length} dropReady={needsAttentionDropReady} highlightedBookingId={highlightedBookingId} onAdd={()=>openQuickAdd(null)} onDetails={openDetails} onDragEnd={onCardDragEnd} onDragStart={onCardDragStart} onDrop={onNeedsAttentionDrop} onToggle={() => setNeedsAttentionOpen((open) => !open)} open={needsAttentionOpen} wrapperRef={needsAttentionWrapper}/>
      <button className="calendar-toolbar-button" type="button" title="Calendar document workflow is planned for a later pass"><Icon name="documents"/>Documents · 0</button>
      {isPhone ? <details className="phone-calendar-sync"><summary aria-label="Synchronization status" title="Synchronization status">↻</summary><span className="calendar-refresh-status" data-state={refreshStatus.state} role="status" title={refreshStatus.checkedAt ? 'Last checked '+new Date(refreshStatus.checkedAt).toLocaleTimeString() : 'Checks for shared changes every 10 seconds while idle'}>{refreshStatus.label}</span></details> : <div className="calendar-refresh-slot"><span className="calendar-refresh-status" data-state={refreshStatus.state} role="status" title={refreshStatus.checkedAt ? 'Last checked '+new Date(refreshStatus.checkedAt).toLocaleTimeString() : 'Checks for shared changes every 10 seconds while idle'}>{refreshStatus.label}</span></div>}
      {pending ? <span className="sr-only" role="status">Loading Calendar…</span> : null}
    </header>
    {isPhone ? <PhoneCalendar loadError={phoneLoadError} onRetry={()=>{setPhoneLoadedDate(null);setPhoneLoadError(false);setPhoneLoadAttempt(value=>value+1);}} date={phone.date} today={today} owner={preferenceOwner} minimum={bounds.minimumMonday} maximum={bounds.maximumEndExclusive} loading={phoneLoading || !phone.ready} day={displayBoard.days.find(day=>day.date===phone.date)} cards={(displayBoard.days.find(day=>day.date===phone.date)?.cards ?? []).filter(card=>visibleLayers.includes(layerKeyForCard(card)))} canAdd={canInteract} highlighted={highlightedBookingId} colorId={colorIdForCard} onDate={date=>phone.setDate(date)} onOpen={openDetails} onAdd={()=>openQuickAdd(phone.date)}/> : <>
    <main className="calendar-stream" aria-label="DoorGo Calendar" onScroll={(event)=>{const stream=event.currentTarget;const top=stream.getBoundingClientRect().top+8;const visibleWeeks=[...stream.querySelectorAll<HTMLElement>('[data-calendar-week]')].filter(week=>{const rect=week.getBoundingClientRect();return rect.bottom>top&&rect.top<stream.getBoundingClientRect().bottom;});const visible=visibleWeeks[0];const last=visibleWeeks.at(-1)?.dataset.calendarWeek;if(last)setVisibleEndMonday(addDaysToDateOnly(last,7));if(visible?.dataset.calendarWeek)setNavigationMonday(visible.dataset.calendarWeek);if(initialAnchorReady.current&&stream.scrollTop<480&&displayBoard.startDate>bounds.minimumMonday)void fetchChunk(displayBoard,'prepend');if(stream.scrollHeight-stream.scrollTop-stream.clientHeight<640&&displayBoard.endDateExclusive<bounds.maximumEndExclusive)void fetchChunk(displayBoard,'append');}} ref={streamRef}>
      {displayBoard.weekGroups.map((week) => <section className="calendar-week" data-calendar-week={week.startDate} key={week.startDate}>
        <div className="calendar-month-row" style={{gridTemplateColumns:`repeat(${week.days.length}, minmax(0, 1fr))`}}>
          {calendarMonthSegments(week.days.map((day) => day.date)).map((segment) => <span key={`${week.startDate}-${segment.label}`} style={{ gridColumn: `${segment.startColumn} / span ${segment.span}` }}>{segment.label}</span>)}
        </div>
        <div className="calendar-days" style={{gridTemplateColumns:`repeat(${week.days.length}, minmax(0, 1fr))`}}>
          {week.days.map((day) => {
            const cards = day.cards.filter((card) => visibleLayers.includes(layerKeyForCard(card)));
            const overloaded = day.capacityKnown && day.availableHours !== null && day.totalKnownShopHours > day.availableHours;
            const capacityState=calendarDayCapacityState(day);
            return <article className="calendar-day" data-calendar-date={day.date} data-capacity-state={capacityState} data-day-state={day.dateState} data-drop-target={dropTarget?.date === day.date || undefined} data-overloaded={overloaded || undefined} key={day.date} onDragLeave={(event) => { if (!event.currentTarget.contains(event.relatedTarget as Node | null)) setDropTarget((current) => current?.date === day.date ? null : current); }} onDragOver={(event) => onDayDragOver(day.date, event)} onDrop={(event) => onDayDrop(day.date, event)}>
              <header className="calendar-day-header">
                <div><strong>{formatDay(day.date)}</strong><span>{calendarCapacityLabel(day)}</span></div>
                <div className="calendar-day-actions"><button disabled={!canUseCalendar} onClick={(event) => { event.stopPropagation(); openQuickAdd(day.date); }} type="button">+ Add</button></div>
              </header>
              <div className="calendar-card-list">
                {cards.map(card => <CalendarProductionCard canDrag={canInteract && !dragBusy && !card.locked && !card.completedAt} card={card} colorId={colorIdForCard(card)} dropPosition={dropTarget?.date === day.date && dropTarget.targetId === card.bookingId ? (dropTarget.before ? 'before' : 'after') : null} highlighted={card.bookingId === highlightedBookingId} key={card.bookingId} onClick={() => { if (!suppressCardClick.current) openDetails(card); }} onDetails={() => openDetails(card)} onDragEnd={onCardDragEnd} onDragStart={event => onCardDragStart(card,event)}/>)}

              </div>
            </article>;
          })}
        </div>
      </section>)}
    </main></>}
    {printRequest ? <SavedJobPrint key={printRequest.internalJobId + printRequest.kind} request={printRequest} onClose={() => setPrintRequest(null)} onReady={() => setDetailBookingId(null)}/> : null}
    {detailCard ? detailCard.recordKind==='staff_away'?<StaffAwayEditor canEdit={canUseCalendar} card={detailCard} onChanged={(dates)=>{announce('success','Staff Away updated.');void reconcileDays(dates);}} onClose={()=>setDetailBookingId(null)} roster={displayBoard.staffAwayRoster??[]}/>:detailCard.recordKind==='capacity_exception'?<CapacityExceptionDetails canEdit={canManageSettings} card={detailCard} onClose={()=>setDetailBookingId(null)}/>:<ProductionDetailPanel onAllocationChanged={(dates)=>{setDetailBookingId(null);void reconcileDays(dates);}} key={detailCard.bookingId + ":" + detailGeneration} onPrint={kind => { if (detailCard.internalJobId && canOpenJobs) setPrintRequest({ internalJobId: detailCard.internalJobId, kind }); }} calendarWeek={isPhone ? getMondayForDate(phone.date) : navigationMonday} canAddBackorders={canAddBackorders&&canInteract} canDelete={canInteract} canDeleteProduction={canUseCalendar} completionPending={completionPendingId === detailCard.bookingId} onProductionCompletion={() => void (detailCard.completedAt ? reopenCard(detailCard) : completeCard(detailCard))} canEdit={canInteract} canOpenJobs={canOpenJobs} card={detailCard} onCardCreated={(created)=>{setDisplayBoard((current)=>insertCalendarCardLocally(current,created));setDetailBookingId(current => current === detailCard.bookingId ? null : current);void reconcileDays([created.productionDate].filter((value):value is string=>Boolean(value)));}} onCardDeleted={(deleted)=>{setDisplayBoard((current)=>removeCalendarCardLocally(current,deleted.bookingId));setDetailBookingId(null);announce('success','Deleted');void reconcileDays([deleted.productionDate].filter((value):value is string=>Boolean(value)));}} onCardUpdated={(updated)=>{setDisplayBoard((current)=>replaceCalendarCardLocally(current,updated));setDetailBookingId(current => current === detailCard.bookingId ? null : current);void reconcileDays([updated.productionDate].filter((value):value is string=>Boolean(value)));}} onClose={() => setDetailBookingId(null)} onEditOperational={(card)=>{setDetailBookingId(null);setQuickAdd(null);setNoteAction(null);setOperationalEditCard(card);}} onNoteAction={(mode,card)=>{setDetailBookingId(null);setQuickAdd(null);setOperationalEditCard(null);setNoteAction({mode,card});}} position={detailPosition} setPosition={setDetailPosition}/> : null}
    {operationalEditCard ? <OperationalItemDateEditor phone={isPhone} card={operationalEditCard} closedDates={displayBoard.days.filter((day)=>day.isExplicitlyClosed).map((day)=>day.date)} onClose={()=>setOperationalEditCard(null)} onSave={(snapshot)=>saveOperationalEdit(operationalEditCard,snapshot)}/> : null}
    {noteAction ? <NoteActionPanel boardStart={displayBoard.startDate} canUseCalendar={canUseCalendar} card={noteAction.card} mode={noteAction.mode} onClose={()=>setNoteAction(null)} onConverted={(dates)=>{setDisplayBoard(current=>removeCalendarCardLocally(current,noteAction.card.bookingId));setNoteAction(null);announce('success','Note converted.');void reconcileDays(dates);}} onSaved={(updated)=>setDisplayBoard((current)=>replaceCalendarCardLocally(current,updated))} roster={displayBoard.staffAwayRoster??[]} today={today} weeks={Math.max(1,Math.ceil(displayBoard.days.length/7))}/> : null}
    {quickAdd ? <QuickAddPicker canUseCalendar={canUseCalendar} date={quickAdd.date} defaultSalesperson={currentDefaultSalesperson} onAwayChanged={(dates)=>{setQuickAdd(null);announce('success','Staff Away added.');void reconcileDays(dates);}} onClose={() => setQuickAdd(null)} onCreated={(card)=>{setDisplayBoard((current)=>insertCalendarCardLocally(current,card));setQuickAdd(null);announce('success','Calendar item added.');}} roster={displayBoard.staffAwayRoster??[]} today={today}/> : null}
    {moveState ? <ExceptionalMovePanel state={moveState} onCancel={() => { if (!moveState.pending) setMoveState(null); }} onChange={(changes) => setMoveState((current) => current ? { ...current, ...changes, error: null } : current)} onSubmit={() => void executeMove(moveState)}/> : null}
    {moveUndo ? <div className="calendar-move-undo" role="status"><span>{moveUndo.toDate === null ? 'Moved to Needs Attention' : 'Scheduled'}</span><span aria-hidden="true">·</span><button disabled={dragBusy} onClick={beginUndo} type="button">Undo</button></div> : null}
    <AppConfirmationToast message={toast} onDismiss={() => setToast(null)}/>
  </div></CalendarSalespersonChoices.Provider>;
}

function NeedsAttentionToolbar({ calendarWeek, canDrag, canInteract, canUseCalendar, canOpenJobs, cards, colorIdForCard, count, dropReady, highlightedBookingId, onAdd, onDetails, onDragEnd, onDragStart, onDrop, onToggle, open, wrapperRef }: {
  calendarWeek:string; canDrag:boolean; canInteract:boolean;canUseCalendar:boolean; canOpenJobs:boolean; cards:ProductionBoardCard[];colorIdForCard:(card:ProductionBoardCard)=>CalendarLayerColorId|undefined; count:number; dropReady:boolean; highlightedBookingId:string|null;onAdd:()=>void;
  onDetails:(card:ProductionBoardCard)=>void; onDragEnd:()=>void; onDragStart:(card:ProductionBoardCard,event:React.DragEvent<HTMLElement>)=>void;
  onDrop:(event:React.DragEvent<HTMLElement>)=>void; onToggle:()=>void; open:boolean; wrapperRef:React.RefObject<HTMLDivElement|null>;
}) {
  const preview=cards[0]??null;
  return <div className="calendar-needs-attention-toolbar" data-drop-ready={dropReady||undefined} data-empty={!preview||undefined} onDragOver={(event)=>{event.preventDefault();event.dataTransfer.dropEffect='move';}} onDrop={onDrop} ref={wrapperRef}>
    <button aria-expanded={count>0&&open} className="calendar-needs-attention-toggle" onClick={count>0?onToggle:undefined} type="button">Needs Attention · {count}</button>
    {preview?<CalendarProductionCard canDrag={canDrag&&canInteract&&!preview.locked&&!preview.completedAt&&(preview.recordKind==='calendar_item'||canUseCalendar)} card={preview} colorId={colorIdForCard(preview)} dropPosition={null} highlighted={preview.bookingId===highlightedBookingId} onDragEnd={onDragEnd} onDragStart={(event)=>onDragStart(preview,event)}/>:count>0?<span className="calendar-needs-attention-hidden">Hidden by Layers</span>:null}
    <button className="calendar-needs-attention-add" disabled={!canInteract} onClick={onAdd} type="button">+ Add</button>
    {count>0?<button aria-expanded={open} className="calendar-needs-attention-expand" onClick={onToggle} type="button">{open?'Collapse':'Expand'}</button>:null}
    {open&&count>0?<section aria-label="Needs Attention items" className="calendar-needs-attention-dropdown">
      <div className="calendar-needs-attention-list">
      {cards.length?cards.map((card)=><div className="calendar-needs-attention-item" data-booking-id={card.bookingId} data-completed={card.completedAt!==null||undefined} data-highlighted={card.bookingId===highlightedBookingId||undefined} draggable={canDrag&&canInteract&&!card.locked&&!card.completedAt&&(card.recordKind==='calendar_item'||canUseCalendar)||undefined} id={`${bookingElementId(card.bookingId)}-needs-attention`} key={card.bookingId} onDragEnd={onDragEnd} onDragStart={(event)=>onDragStart(card,event)} style={{backgroundColor:calendarCardColor(card,colorIdForCard(card)).background,color:calendarCardColor(card,colorIdForCard(card)).foreground}}>
        <span aria-hidden="true" className="calendar-drag-handle">⋮⋮</span><CalendarItemIcon card={card}/><div><strong>{calendarCardIdentity(card).primary}</strong>{calendarExpandedCardMeta(card)?<span>{calendarExpandedCardMeta(card)}</span>:null}</div>
        {card.completedAt?<span aria-label="Completed">✓</span>:null}{card.internalJobId&&canOpenJobs?<Link href={jobHref(card.internalJobId,calendarWeek)}>Open Job</Link>:null}<button aria-label="More details" onClick={()=>onDetails(card)} type="button">•••</button>
      </div>):<p className="calendar-needs-attention-empty">No visible Needs Attention items.</p>}
      </div>
    </section>:null}
  </div>;
}

function LayersPicker({ colors, layers, onColor, open, setOpen, toggle, visible }: { colors:Record<string,CalendarLayerColorId>;layers: CalendarLayer[]; onColor:(key:string,color:CalendarLayerColorId)=>void;open: boolean; setOpen: (open: boolean) => void; toggle: (key: string) => void; visible: string[] }) {
  const wrapper = useRef<HTMLDivElement>(null);
  useEffect(() => {
    if (!open) return;
    const onPointerDown = (event: PointerEvent) => { if (!wrapper.current?.contains(event.target as Node)) setOpen(false); };
    const onKeyDown = (event: KeyboardEvent) => { if (event.key === 'Escape') setOpen(false); };
    document.addEventListener('pointerdown', onPointerDown);
    document.addEventListener('keydown', onKeyDown);
    return () => { document.removeEventListener('pointerdown', onPointerDown); document.removeEventListener('keydown', onKeyDown); };
  }, [open, setOpen]);

  const groups = [
    ['PRODUCTION', layers.filter((layer) => layer.kind === 'production')],
    ['FULFILLMENT', layers.filter((layer) => layer.kind === 'delivery' || layer.kind === 'customer_pickup')],
    ['OTHER', layers.filter((layer) => !['production', 'delivery', 'customer_pickup'].includes(layer.kind))],
  ] as const;
  return <div className="calendar-layers" ref={wrapper}>
    <button aria-expanded={open} className="calendar-toolbar-button" onClick={() => setOpen(!open)} type="button"><Icon name="filter"/>Layers</button>
    {open ? <div className="calendar-layers-menu">
      {groups.map(([label, groupLayers]) => <fieldset key={label}><legend>{label}</legend>{groupLayers.map((layer) => <div className="calendar-layer-row" data-unavailable={!layer.available || undefined} key={layer.key}><label><input checked={layer.available && visible.includes(layer.key)} disabled={!layer.available} onChange={() => toggle(layer.key)} type="checkbox"/><span>{layer.label}</span></label>{!layer.available?<small>Later</small>:null}<LayerColorPicker label={layer.label} onChange={(color)=>onColor(layer.key,color)} value={colors[layer.key]??layer.colorId??'sky'}/></div>)}</fieldset>)}
    </div> : null}
  </div>;
}

function LayerColorPicker({label,onChange,value}:{label:string;onChange:(color:CalendarLayerColorId)=>void;value:CalendarLayerColorId}){
  const [open,setOpen]=useState(false);const [activeIndex,setActiveIndex]=useState(()=>Math.max(0,CALENDAR_LAYER_PALETTE.findIndex((color)=>color.id===value)));const wrapper=useRef<HTMLDivElement>(null);const selected=layerPaletteColor(value);
  useEffect(()=>{if(!open)return;const pointer=(event:PointerEvent)=>{if(!wrapper.current?.contains(event.target as Node))setOpen(false);};const key=(event:KeyboardEvent)=>{if(event.key==='Escape')setOpen(false);};document.addEventListener('pointerdown',pointer);document.addEventListener('keydown',key);return()=>{document.removeEventListener('pointerdown',pointer);document.removeEventListener('keydown',key);};},[open]);
  const focusOption=(index:number)=>{setActiveIndex(index);window.requestAnimationFrame(()=>wrapper.current?.querySelector<HTMLButtonElement>(`[data-color-index="${index}"]`)?.focus());};
  const keyDown=(event:React.KeyboardEvent)=>{if(event.key==='ArrowDown'||event.key==='ArrowUp'){event.preventDefault();if(!open){setOpen(true);focusOption(Math.max(0,CALENDAR_LAYER_PALETTE.findIndex((color)=>color.id===value)));return;}focusOption((activeIndex+(event.key==='ArrowDown'?1:-1)+CALENDAR_LAYER_PALETTE.length)%CALENDAR_LAYER_PALETTE.length);}else if(event.key==='Home'&&open){event.preventDefault();focusOption(0);}else if(event.key==='End'&&open){event.preventDefault();focusOption(CALENDAR_LAYER_PALETTE.length-1);}};
  return <div className="calendar-layer-color-picker" onKeyDown={keyDown} ref={wrapper}><button aria-expanded={open} aria-haspopup="listbox" aria-label={`${label} color: ${selected.label}`} className="calendar-layer-color-button" onClick={()=>setOpen((current)=>!current)} style={{backgroundColor:selected.background,color:selected.foreground}} type="button">{selected.label}<span aria-hidden="true">▾</span></button>{open?<div aria-label={`${label} colors`} className="calendar-layer-color-list" role="listbox">{CALENDAR_LAYER_PALETTE.map((color,index)=><button aria-selected={color.id===value} data-color-index={index} key={color.id} onClick={()=>{onChange(color.id);setOpen(false);}} role="option" style={{backgroundColor:color.background,color:color.foreground}} type="button">{color.label}</button>)}</div>:null}</div>;
}

function ProductionDetailPanel({ onAllocationChanged, onPrint, completionPending, onProductionCompletion, calendarWeek, canAddBackorders, canDelete, canDeleteProduction, canEdit, canOpenJobs, card, onCardCreated, onCardDeleted, onCardUpdated, onClose, onEditOperational, onNoteAction, position, setPosition }: { onAllocationChanged:(dates:string[])=>void; onPrint: (kind: SavedPrintRequest['kind']) => void; completionPending: boolean; onProductionCompletion: () => void; calendarWeek: string; canAddBackorders:boolean;canDelete:boolean;canDeleteProduction:boolean;canEdit:boolean; canOpenJobs: boolean; card: ProductionBoardCard; onCardCreated:(card:ProductionBoardCard)=>void;onCardDeleted:(card:ProductionBoardCard)=>void;onCardUpdated:(card:ProductionBoardCard)=>void;onClose: () => void;onEditOperational:(card:ProductionBoardCard)=>void;onNoteAction:(mode:'edit'|'convert',card:ProductionBoardCard)=>void; position: { x: number; y: number } | null; setPosition: (position: { x: number; y: number }) => void }) {
  const panelRef = useRef<HTMLDivElement>(null);
  const phonePanel = usePhoneCalendar();
  useEffect(() => {
    if (!phonePanel) return;
    const previous = document.activeElement instanceof HTMLElement ? document.activeElement : null;
    panelRef.current?.querySelector<HTMLButtonElement>('button')?.focus({preventScroll:true});
    const trap = (event: KeyboardEvent) => {
      if (event.key !== 'Tab') return;
      const nodes = [...(panelRef.current?.querySelectorAll<HTMLElement>('button:not(:disabled),a[href],input:not(:disabled),select:not(:disabled),textarea:not(:disabled)') ?? [])];
      const first=nodes[0], last=nodes.at(-1);
      if (event.shiftKey && document.activeElement===first) {event.preventDefault();last?.focus();}
      if (!event.shiftKey && document.activeElement===last) {event.preventDefault();first?.focus();}
    };
    document.addEventListener('keydown',trap);
    return () => {document.removeEventListener('keydown',trap);previous?.focus({preventScroll:true});};
  },[phonePanel]);

  const [allocationOperation,setAllocationOperation]=useState(false);
  const [addingBackorder,setAddingBackorder]=useState(false);const [savingOrders,setSavingOrders]=useState(false);const [deleting,setDeleting]=useState(false);const [orderError,setOrderError]=useState<string|null>(null);
  const [noteCompletionPending,setNoteCompletionPending]=useState(false);
  useCalendarActivity(deleting ? 'Deleting…' : savingOrders || noteCompletionPending ? 'Updating calendar…' : null);
  const deleteAllowed=canDelete&&(card.recordKind==='calendar_item'||canDeleteProduction);
  const noteCard=isCalendarNoteCard(card);
  const identity=calendarCardIdentity(card);
  const dragOffset = useRef<{ x: number; y: number } | null>(null);
  const onCloseRef = useRef(onClose);
  useEffect(() => { onCloseRef.current = onClose; }, [onClose]);
  const visibleViewport = () => {
    const viewport = window.visualViewport;
    return { left: viewport?.offsetLeft ?? 0, top: viewport?.offsetTop ?? 0, width: viewport?.width ?? window.innerWidth, height: viewport?.height ?? window.innerHeight };
  };
  const clamp = (next: { x: number; y: number }) => {
    const bounds = panelRef.current?.getBoundingClientRect();
    return bounds ? clampActionCard(next, bounds, visibleViewport()) : next;
  };
  useLayoutEffect(() => {
    const panel = panelRef.current;
    if (!panel) return;
    const fit = (centre = false) => {
      const viewport = visibleViewport();
      panel.style.maxWidth = Math.max(0, viewport.width - 16) + 'px';
      panel.style.maxHeight = Math.max(0, viewport.height - 16) + 'px';
      const bounds = panel.getBoundingClientRect();
      setPosition(centre ? centreActionCard(bounds, viewport) : clampActionCard({ x: bounds.left, y: bounds.top }, bounds, viewport));
    };
    fit(true);
    const resize = () => {fit();const active=document.activeElement;if(active instanceof HTMLElement&&panel.contains(active))requestAnimationFrame(()=>active.scrollIntoView({block:'nearest'}));};
    const observer = new ResizeObserver(resize);
    observer.observe(panel);
    window.addEventListener('resize', resize);
    window.visualViewport?.addEventListener('resize', resize);
    window.visualViewport?.addEventListener('scroll', resize);
    return () => { observer.disconnect(); window.removeEventListener('resize', resize); window.visualViewport?.removeEventListener('resize', resize); window.visualViewport?.removeEventListener('scroll', resize); };
  }, [card.bookingId, setPosition]);
  useEffect(() => {
    const pointer = (event: PointerEvent) => {
      if (document.querySelector('dialog[open]') || panelRef.current?.contains(event.target as Node) || isActiveCalendarDragOrigin(event.target as Element)) return;
      event.preventDefault(); event.stopPropagation(); onCloseRef.current();
    };
    const key = (event: KeyboardEvent) => { if (event.key === 'Escape' && !document.querySelector('dialog[open]')) onCloseRef.current(); };
    document.addEventListener('pointerdown', pointer, true); document.addEventListener('keydown', key);
    return () => { document.removeEventListener('pointerdown', pointer, true); document.removeEventListener('keydown', key); };
  }, []);
  const move = (event: React.PointerEvent<HTMLElement>) => {
    if (dragOffset.current) setPosition(clamp({ x: event.clientX - dragOffset.current.x, y: event.clientY - dragOffset.current.y }));
  };
  const deleteBackorder=async()=>{const order=card.nativeSalesOrder;if(savingOrders||!order||!window.confirm(`Delete backorder ${order}? This removes its current fulfillment item but preserves history.`))return;setSavingOrders(true);setOrderError(null);try{const result=await deleteFulfillmentBackorder({commandId:createSecureCommandId(),itemId:card.bookingId.slice(5),expectedRevision:card.revision??0,salesOrder:order});if(!result.ok){setOrderError(result.message);return;}onCardDeleted(card);}catch{setOrderError('Backorder fulfillment could not be deleted. Please try again.');}finally{setSavingOrders(false);}};
  const changeType=async(itemType:'delivery'|'customer_pickup')=>{if(savingOrders||itemType===card.calendarItemType)return;setSavingOrders(true);setOrderError(null);try{const result=await setFulfillmentItemType({commandId:createSecureCommandId(),itemId:card.bookingId.slice(5),expectedRevision:card.revision??0,itemType});if(!result.ok){setOrderError(result.message);return;}onCardUpdated({...card,calendarItemType:itemType,bookingKind:itemType,revision:Number(result.data.revision)});}catch{setOrderError('The fulfillment type could not be updated. Please try again.');}finally{setSavingOrders(false);}};
  const remove=async()=>{const label=card.recordKind==='calendar_item'?(card.calendarItemType==='customer_pickup'?'Customer Pickup':card.calendarItemType==='delivery'?'Delivery':'Note'):'Production';if(deleting||!window.confirm(`Delete this ${label}?`))return;setDeleting(true);setOrderError(null);try{const result=card.recordKind==='calendar_item'?await deleteCalendarItem({commandId:createSecureCommandId(),itemId:card.bookingId.slice(5),expectedRevision:card.revision??0}):card.allocation?.managed&&card.internalJobId?await changeProductionAllocation({commandId:createSecureCommandId(),jobId:card.internalJobId,expectedRevision:card.allocation.planRevision,operation:'retire',input:{jobRevision:card.allocation.jobRevision,bookingId:card.bookingId,updatedAt:card.updatedAt}}):card.updatedAt?await deleteCalendarProductionBooking({commandId:createSecureCommandId(),bookingId:card.bookingId,expectedProductionDate:card.productionDate,expectedUpdatedAt:card.updatedAt}):{ok:false as const,message:'This Production item is missing its concurrency version. Reopen Calendar and try again.'};if(!result.ok){setOrderError(result.message);return;}onCardDeleted(card);}catch{setOrderError(`This ${label} could not be deleted. Please try again.`);}finally{setDeleting(false);}};
  const toggleNoteCompletion=async()=>{if(noteCompletionPending||!noteCard)return;setNoteCompletionPending(true);setOrderError(null);const completed=!card.completedAt;const result=await setCalendarItemCompletion({commandId:createSecureCommandId(),itemId:card.bookingId.slice(5),expectedRevision:card.revision??0,completed}).catch(()=>({ok:false as const,message:'Calendar could not update this Note.',code:'unavailable'}));setNoteCompletionPending(false);if(!result.ok){setOrderError(result.message);return;}onCardUpdated({...card,completedAt:completed?new Date().toISOString():null,revision:(card.revision??0)+1});onClose();};
  return <aside role={phonePanel ? 'dialog' : undefined} aria-modal={phonePanel || undefined} aria-label="Calendar job actions" className="calendar-detail-panel" ref={panelRef} style={position ? { left: position.x, top: position.y } : undefined}>
    <header onPointerDown={(event) => { if (isPhoneCalendarViewport() || event.button !== 0 || (event.target as HTMLElement).closest('button')) return; const panel = panelRef.current?.getBoundingClientRect(); if (!panel) return; dragOffset.current = { x: event.clientX - panel.left, y: event.clientY - panel.top }; event.currentTarget.setPointerCapture(event.pointerId); }} onPointerCancel={() => { dragOffset.current = null; }} onLostPointerCapture={() => { dragOffset.current = null; }} onPointerMove={move} onPointerUp={(event) => { dragOffset.current = null; if (event.currentTarget.hasPointerCapture(event.pointerId)) event.currentTarget.releasePointerCapture(event.pointerId); }}>
      <strong>{card.recordKind==='calendar_item'?`${card.calendarItemType==='customer_pickup'?'Customer Pickup':card.calendarItemType==='delivery'?'Delivery':'Note'} details`:'Production details'}</strong><button aria-label="Close Calendar details" onClick={onClose} type="button">×</button>
    </header>
    <dl>
      <Detail label="Customer / name" value={identity.primary}/>
      {card.siteAddress?<Detail label="Site" value={card.siteAddress}/>:null}
      {identity.salesOrder?<Detail label="Sales Order" value={identity.salesOrder}/>:null}
      <Detail label="Salesperson" value={card.salesperson?.trim() || 'Unassigned'}/>
      {card.recordKind!=='calendar_item'?<Detail label="Shop Hours" value={card.shopHoursKnown ? formatHours(card.shopHours ?? 0) : 'TBD'}/>:null}
      <Detail label={card.recordKind==='calendar_item'?'Scheduled date':'Production date'} value={card.productionDate ? formatSearchDate(card.productionDate) : 'Needs Attention'}/>
      {card.timing?<Detail label="Timing" value={card.timing}/>:null}
      {card.fulfillmentNote?<Detail label="Fulfillment note" value={card.fulfillmentNote}/>:null}
      {card.details?<Detail label="Details" value={card.details}/>:null}
      <Detail label="Status" value={card.completedAt ? 'Completed' : card.productionDate ? 'Scheduled' : 'Needs Attention'}/>
    </dl>
    {canEdit&&!noteCard&&card.allocation?<ProductionAllocationControls card={card} onChanged={onAllocationChanged} onOperationChange={setAllocationOperation}/>:null}
    {canEdit&&!noteCard&&!card.allocation?<div className="calendar-note-actions"><button aria-busy={completionPending||undefined} disabled={completionPending || !card.productionDate || (card.recordKind!=='calendar_item'&&Boolean(getProductionScheduleCompletionBlockReason(card, false)))} onClick={onProductionCompletion} type="button">{completionPending ? card.completedAt?'Reopening…':'Completing…' : card.completedAt?'Reopen':'Complete'}</button></div>:null}
    {noteCard&&canDelete?<div className="calendar-note-actions"><button aria-busy={noteCompletionPending||undefined} disabled={noteCompletionPending} onClick={()=>void toggleNoteCompletion()} type="button">{noteCompletionPending?'Saving…':card.completedAt?'Reopen':'Complete'}</button><NoteDetailsActions card={card} onConvert={()=>onNoteAction('convert',card)} onEdit={()=>onNoteAction('edit',card)}/>{!card.completedAt?<button aria-busy={deleting||undefined} className="calendar-detail-delete" disabled={deleting} onClick={()=>void remove()} type="button">{deleting?'Deleting…':'Delete'}</button>:null}</div>:null}
    {canEdit&&!noteCard&&!card.allocation&&!card.completedAt?<div className="calendar-note-actions"><button onClick={()=>onEditOperational(card)} type="button">Edit</button></div>:null}
    {card.recordKind==='calendar_item'&&card.calendarItemType!=='note'?<section aria-busy={savingOrders||undefined} className="calendar-included-orders"><strong>{savingOrders?'Updating…':'Operational item'}</strong><div className="calendar-order-disposition">{card.nativeSalesOrder?<span>SO {card.nativeSalesOrder}</span>:null}<label>Type <select disabled={!canEdit||savingOrders||Boolean(card.completedAt)} onChange={(event)=>void changeType(event.target.value as 'delivery'|'customer_pickup')} value={card.calendarItemType}><option value="delivery">Delivery</option><option value="customer_pickup">Customer Pickup</option></select></label></div>{(card.availableFamilyOrders?.length??0)>1?<small>Related order family: {card.availableFamilyOrders?.join(', ')}</small>:null}{canDelete&&!card.completedAt&&card.currentPortionId&&card.nativeSalesOrder&&card.primarySalesOrder&&card.nativeSalesOrder!==card.primarySalesOrder?<button aria-busy={savingOrders||undefined} className="calendar-order-delete" disabled={savingOrders} onClick={()=>void deleteBackorder()} type="button">{savingOrders?'Deleting…':<>Delete Backorder {card.nativeSalesOrder}</>}</button>:null}{orderError?<p role="alert">{orderError}</p>:null}</section>:null}
    {!allocationOperation && card.internalJobId && canOpenJobs ? <Link className="calendar-detail-job-link dg-button" href={jobHref(card.internalJobId, calendarWeek)} onClick={onClose}><Icon name="jobs"/>Open Job</Link> : null}
    {!allocationOperation && card.internalJobId && canOpenJobs ? <ActionGroup label="Documents" icon="documents"><button type="button" onClick={() => onPrint('work-order')}><Icon name="print"/>Print Work Order</button><button type="button" onClick={() => onPrint('labels')}><Icon name="label"/>Print Labels</button></ActionGroup> : null}
    {canAddBackorders&&card.internalJobId&&card.primarySalesOrder&&card.recordKind==='calendar_item'&&card.calendarItemType!=='note'?<button className="calendar-detail-job-link" onClick={()=>setAddingBackorder(true)} type="button">Add Backorder Delivery / Pickup</button>:null}
    {!allocationOperation&&deleteAllowed&&!noteCard&&!card.completedAt&&!(card.recordKind==='calendar_item'&&card.currentPortionId&&card.nativeSalesOrder&&card.primarySalesOrder&&card.nativeSalesOrder!==card.primarySalesOrder)?<button aria-busy={deleting||undefined} className="calendar-detail-delete" disabled={deleting} onClick={()=>void remove()} type="button">{deleting?'Deleting…':'Delete'}</button>:null}
    {card.recordKind!=='calendar_item'&&orderError?<p role="alert">{orderError}</p>:null}
    {addingBackorder&&card.internalJobId&&card.primarySalesOrder?<AddBackorderDialog baseSalesOrder={card.primarySalesOrder} customer={card.customer||card.primarySalesOrder} linkedInternalJobId={card.internalJobId} onClose={()=>setAddingBackorder(false)} onCreated={onCardCreated}/>:null}
  </aside>;
}

function CapacityExceptionDetails({canEdit,card,onClose}:{canEdit:boolean;card:ProductionBoardCard;onClose:()=>void}){const year=card.productionDate?.slice(0,4)??String(new Date().getFullYear());return <div className="calendar-floating-backdrop"><aside aria-label="Closure or Special Day details" className="calendar-quick-add"><header><strong>{calendarItemTypeLabel(card)}</strong><button aria-label="Close details" onClick={onClose} type="button">×</button></header><div className="calendar-quick-add-form"><strong>{card.title}</strong><span>{card.capacityExceptionStartDate===card.capacityExceptionEndDate?formatSearchDate(card.capacityExceptionStartDate!):`${formatSearchDate(card.capacityExceptionStartDate!)} – ${formatSearchDate(card.capacityExceptionEndDate!)}`}</span><span>Production capacity · {card.capacityExceptionCapacity??0}h</span>{card.capacityExceptionStaff?.length?<span>Working · {card.capacityExceptionStaff.join(', ')}</span>:null}{card.details?<p>{card.details}</p>:null}{canEdit?<Link href={`/manager?year=${year}`}>Edit in Manager</Link>:null}</div></aside></div>;}

function Detail({ label, value }: { label: string; value: string }) {
  return <div><dt>{label}</dt><dd>{value}</dd></div>;
}

function QuickAddPicker({canUseCalendar,date,defaultSalesperson,onAwayChanged,onClose,onCreated,roster,today}:{canUseCalendar:boolean;date:string|null;defaultSalesperson:string;onAwayChanged:(dates:string[])=>void;onClose:()=>void;onCreated:(card:ProductionBoardCard)=>void;roster:NonNullable<ProductionBoardViewModel['staffAwayRoster']>;today:string}) {
  const panel=useRef<HTMLDivElement>(null);const {dragWindow,windowStyle}=useBookingWindowDrag(panel);const savingRef=useRef(false);const [kind,setKind]=useState<CalendarCreateInput['itemType']|'staff_away'|null>(null);
  const [form,setForm]=useState({find:'',linkedInternalJobId:null as string|null,linkedJobRevision:undefined as number|undefined,name:'',salesOrder:'',salesperson:defaultSalesperson,shopHours:'',timing:'',fulfillmentNote:'',title:'',details:''});
  const [saving,setSaving]=useState(false);const [error,setError]=useState<string|null>(null);const [highlightedJob,setHighlightedJob]=useState(0);
  const [hoursReview,setHoursReview]=useState<{prepared:Extract<Awaited<ReturnType<typeof prepareLinkedProduction>>,{ok:true}>;desired:number}|null>(null);
  const hoursResolution=useRef<((model:JobHeaderInput['productionModel']|null)=>void)|null>(null);const attempt=useRef<{key:string;id:string;model?:JobHeaderInput['productionModel']}|null>(null);const [closedAcknowledged,setClosedAcknowledged]=useState(false);
  useEffect(()=>{const pointer=(event:PointerEvent)=>{const target=event.target as Node;if(target instanceof Element&&target.closest('.production-confirmation-overlay'))return;const insideEditor=target instanceof Element&&Boolean(target.closest('.calendar-staff-away-editor'));if(shouldDismissQuickAdd(Boolean(panel.current?.contains(target)),insideEditor)){event.preventDefault();event.stopPropagation();onClose();}};const key=(event:KeyboardEvent)=>{if(event.key==='Escape'&&!document.querySelector('.production-confirmation-overlay'))onClose();};document.addEventListener('pointerdown',pointer,true);document.addEventListener('keydown',key);return()=>{document.removeEventListener('pointerdown',pointer,true);document.removeEventListener('keydown',key);};},[onClose]);
  const jobSearch = useCalendarJobSearch(form.find, kind && kind !== 'staff_away' ? kind : null, !form.linkedInternalJobId);
  const { items: matches, pending: searching } = jobSearch;
  const activeJob = Math.min(highlightedJob, matches.length - 1);
  const choose=(job:CalendarJobOption)=>{jobSearch.invalidate(true);setForm((current)=>({...current,find:[job.customer,job.salesOrder||job.doorGoReference].filter(Boolean).join(' · '),linkedInternalJobId:job.internalJobId,linkedJobRevision:job.revision,name:job.customer,salesOrder:job.salesOrder,salesperson:job.salesperson||current.salesperson,shopHours:job.shopHours==null?'':String(job.shopHours)}));};
  const submit=async(event:React.FormEvent)=>{event.preventDefault();if(!kind||kind==='staff_away'||savingRef.current)return;savingRef.current=true;setSaving(true);setError(null);const hours=form.shopHours.trim()===''?null:Number(form.shopHours);const boardStart=getMondayForDate(date??today);try{
    if(hours!==null&&(!Number.isFinite(hours)||hours<0||Math.round(hours*100)!==hours*100)){setError('Enter nonnegative hours with at most two decimal places.');return;}
    const key=JSON.stringify([form,date,closedAcknowledged]);
    let productionModel:JobHeaderInput['productionModel']=attempt.current?.key===key?attempt.current.model:undefined;
    if(kind==='production'&&form.linkedInternalJobId&&attempt.current?.key!==key){
      const prepared=await prepareLinkedProduction(form.linkedInternalJobId);
      if(!prepared.ok){setError(prepared.message);return;}
      if(hours!==null&&prepared.calculated===null){setError('A reliable manufacturing estimate is required. Your entered information has been kept.');return;}
      productionModel={calculated:prepared.calculated??0,rateRevision:prepared.rateRevision,planRevision:prepared.review.planRevision??undefined};
      if(hours!==null&&(prepared.review.total!==hours||prepared.review.items.some(item=>!item.known))){
        const confirmed=await new Promise<JobHeaderInput['productionModel']|null>(resolve=>{hoursResolution.current=resolve;setHoursReview({prepared,desired:hours});});
        if(!confirmed)return;productionModel={...confirmed,rateRevision:prepared.rateRevision};
      }
    }
    if(attempt.current?.key!==key)attempt.current={key,id:createSecureCommandId(),model:productionModel};
    const result=await createCalendarItem({commandId:attempt.current.id,expectedJobRevision:form.linkedJobRevision,productionModel,closedAcknowledged,itemType:kind,scheduledDate:date,linkedInternalJobId:form.linkedInternalJobId,name:kind==='note'?form.title:form.name,salesOrder:form.salesOrder,salesperson:form.salesperson,shopHours:hours===null||Number.isFinite(hours)?hours:null,timing:form.timing,fulfillmentNote:form.fulfillmentNote,title:form.title,details:form.details,boardStart,boardEndExclusive:addDaysToDateOnly(boardStart,7),weeks:1,today});if(!result.ok){setError(result.message);return;}onCreated(result.card);}finally{savingRef.current=false;setSaving(false);}};
  useCalendarActivity(saving ? 'Saving…' : searching && !matches.length ? 'Loading…' : null);
  if(kind==='staff_away'&&date)return <StaffAwayEditor canEdit initialDate={date} onChanged={onAwayChanged} onClose={onClose} roster={roster}/>;
  const label=date?`Add to ${formatSearchDate(date)}`:'Add to Needs Attention';
  return <div className="calendar-floating-backdrop">{hoursReview&&form.linkedInternalJobId?<ProductionHoursConfirmation jobId={form.linkedInternalJobId} review={hoursReview.prepared.review} calculated={hoursReview.prepared.calculated??0} desired={hoursReview.desired} initialDate={date??''} onCancel={()=>{setHoursReview(null);hoursResolution.current?.(null);}} onConfirm={model=>{setHoursReview(null);hoursResolution.current?.(model);}}/>:null}<div className="calendar-quick-add" style={windowStyle} ref={panel} role="dialog" aria-label={label}><header {...dragWindow} title="Drag booking window"><strong>{label}</strong><button aria-label="Close Add picker" onClick={onClose} type="button">×</button></header>
    {!kind?<div className="calendar-quick-add-types">{(['production','delivery','customer_pickup','note'] as const).map((value)=><button disabled={value==='production'&&!canUseCalendar} key={value} onClick={()=>setKind(value)} type="button"><Icon name={value}/><span>{value==='customer_pickup'?'Customer Pickup':value[0].toUpperCase()+value.slice(1)}</span></button>)}{date?<button disabled={!canUseCalendar||!roster.length} onClick={()=>setKind('staff_away')} type="button"><Icon name="staff_away"/><span>Staff Away</span></button>:null}</div>
    :<form className="calendar-quick-add-form" onSubmit={submit}>

      <label><span>Find job / Sales Order{kind==='note'?' (optional)':''}</span><input autoFocus aria-autocomplete="list" aria-controls="calendar-quick-add-job-results" aria-expanded={matches.length>0} onChange={(event)=>{jobSearch.invalidate(!event.target.value.trim());setForm({...form,find:event.target.value,linkedInternalJobId:null});setHighlightedJob(0);}} onKeyDown={(event)=>{if(!matches.length)return;if(event.key==='ArrowDown'){event.preventDefault();setHighlightedJob((value)=>(value+1)%matches.length);}else if(event.key==='ArrowUp'){event.preventDefault();setHighlightedJob((value)=>(value-1+matches.length)%matches.length);}else if(event.key==='Enter'){event.preventDefault();choose(matches[activeJob]);}}} placeholder="Customer, Sales Order, or DoorGo reference" role="combobox" value={form.find}/>{searching&&!matches.length?<small aria-live="polite" role="status">Searching DoorGo Jobs…</small>:null}{matches.length?<div className="calendar-quick-add-results" id="calendar-quick-add-job-results" role="listbox">{matches.map((job,index)=><button aria-selected={index===activeJob} key={job.internalJobId} onClick={()=>choose(job)} role="option" type="button"><strong>{job.customer||'Unnamed'}</strong><span>{job.salesOrder||job.doorGoReference}</span><small>{job.fulfillmentPlan||'Fulfillment unspecified'}</small></button>)}</div>:null}</label>
      {jobSearch.error ? <p role="alert">{jobSearch.error}</p> : null}
      {!searching&&form.find.trim()&&!form.linkedInternalJobId&&!matches.length&&!error&&!jobSearch.error?<p className="calendar-quick-add-empty">No matching DoorGo jobs.</p>:null}
      {kind==='note'?<label><span>Title *</span><input required value={form.title} onChange={(event)=>setForm({...form,title:event.target.value})}/></label>:<OperationalFields kind={kind} value={form} identityReadOnly={Boolean(form.linkedInternalJobId)} nameReadOnly={Boolean(form.linkedInternalJobId)} onChange={patch=>setForm(current=>({...current,...patch}))}/>}
      {kind==='note'?<label><span>Salesperson</span><CalendarSalespersonField value={form.salesperson} onChange={salesperson=>setForm({...form,salesperson})}/></label>:null}
      {error==='Confirm scheduling on this closed date.'?<label><input type="checkbox" checked={closedAcknowledged} onChange={e=>setClosedAcknowledged(e.target.checked)}/>Schedule on this closed date</label>:null}{kind==='note'?<label><span>Details</span><textarea value={form.details} onChange={(event)=>setForm({...form,details:event.target.value})}/></label>:null}{error?<p role="alert">{error}</p>:null}<footer><button disabled={saving} onClick={()=>setKind(null)} type="button">Back</button><button disabled={saving} type="submit">{saving?'Adding…':'Add'}</button></footer></form>}
  </div></div>;
}

// Retained for the historical reason-based schedule workflow; Calendar no longer renders it.
// eslint-disable-next-line @typescript-eslint/no-unused-vars
function ReopenPanel({ state, onCancel, onChange, onSubmit }: { state: ReopenState; onCancel: () => void; onChange: (reason: string) => void; onSubmit: () => void }) {
  return <div className="calendar-floating-backdrop"><form className="calendar-reopen-panel" onSubmit={(event) => { event.preventDefault(); onSubmit(); }}><h2>Reopen production booking?</h2><p>Reopening preserves its Production date and position.</p><label><span>Reason</span><textarea autoFocus disabled={state.pending} maxLength={500} onChange={(event) => onChange(event.target.value)} value={state.reason}/></label>{state.error ? <p role="alert">{state.error}</p> : null}<footer><button disabled={state.pending} onClick={onCancel} type="button">Cancel</button><button disabled={state.pending} type="submit">{state.pending ? 'Reopening…' : 'Reopen'}</button></footer></form></div>;
}

function ExceptionalMovePanel({ state, onCancel, onChange, onSubmit }: { state: CalendarMoveState; onCancel: () => void; onChange: (changes: Partial<CalendarMoveState>) => void; onSubmit: () => void }) {
  return <div className="calendar-floating-backdrop"><form className="calendar-move-panel" onSubmit={(event) => { event.preventDefault(); onSubmit(); }}><h2>{state.undoing ? 'Confirm undo move' : state.destinationDate ? `Move to ${formatSearchDate(state.destinationDate)}` : 'Move to Needs Attention'}</h2>
    {state.requiresClosedOverride ? <label className="calendar-move-check"><input checked={state.closedAcknowledged} disabled={state.pending} onChange={(event) => onChange({ closedAcknowledged: event.target.checked })} type="checkbox"/><span>Confirm scheduling this item on the closed date.</span></label> : null}
    {state.error ? <p role="alert">{state.error}</p> : null}
    <footer><button disabled={state.pending} onClick={onCancel} type="button">Cancel</button><button disabled={state.pending} type="submit">{state.pending ? 'Moving…' : state.undoing ? 'Undo move' : 'Move'}</button></footer>
  </form></div>;
}

function CalendarProductionCard({ card, canDrag, colorId, dropPosition, highlighted, onClick, onDetails, onDragEnd, onDragStart }: { card: ProductionBoardCard; canDrag: boolean;colorId?:CalendarLayerColorId; dropPosition: 'before' | 'after' | null; highlighted: boolean; onClick?: (interactiveChild:boolean) => void; onDetails?: () => void; onDragEnd: () => void; onDragStart: (event: React.DragEvent<HTMLElement>) => void }) {
  const color = calendarCardColor(card,colorId);
  const text = calendarCardText(card);
  const completed = card.completedAt !== null;
  return <div className="calendar-production-card" data-booking-id={card.bookingId} data-completed={completed || undefined} data-drop-position={dropPosition ?? undefined} data-highlighted={highlighted || undefined} draggable={canDrag || undefined} id={bookingElementId(card.bookingId)} onClick={(event)=>{event.stopPropagation();onClick?.(Boolean((event.target as HTMLElement).closest('button,a,input,select,textarea')));}} onDragEnd={onDragEnd} onDragStart={onDragStart} style={{ backgroundColor: color.background, color: color.foreground }} title={text}>
    <CalendarItemIcon card={card}/><span className="calendar-production-card-text">{text}</span>
    {showProductionStarted(card)?<span aria-label="Production started" title="Production started">▶</span>:null}{completed ? <span aria-label="Completed" className="calendar-completion-cue">✓</span> : null}
    {onDetails ? <button className="calendar-card-actions" aria-label={`Actions for ${card.customer?.trim() || card.title}`} onPointerDown={event=>event.stopPropagation()} onDragStart={event=>{event.preventDefault();event.stopPropagation();}} onClick={event=>{event.stopPropagation();onDetails();}} type="button">⋯</button> : null}
  </div>;
}

function CalendarItemIcon({card}:{card:ProductionBoardCard}){
  if(card.recordKind!=='calendar_item'&&card.recordKind!=='staff_away'&&card.recordKind!=='capacity_exception')return null;
  const name=card.recordKind==='capacity_exception'?'close':card.recordKind==='staff_away'?'staff_away':card.calendarItemType==='delivery'?'delivery':card.calendarItemType==='customer_pickup'?'customer_pickup':'note';
  return <span aria-hidden="true" className="calendar-item-icon"><Icon name={name}/></span>;
}

function ToolbarButton({ children, disabled, label, onClick }: { children: React.ReactNode; disabled: boolean; label: string; onClick: () => void }) {
  return <button aria-label={label} className="calendar-toolbar-button" disabled={disabled} onClick={onClick} type="button"><Icon name={label.toLowerCase().includes('previous')?'previous':label.toLowerCase().includes('next')?'next':'schedule'}/><span className="sr-only">{children}</span></button>;
}

function formatDay(dateText: string): string {
  const [year, month, day] = dateText.split('-').map(Number);
  return new Intl.DateTimeFormat('en-US', { weekday: 'short', day: 'numeric', timeZone: 'UTC' }).format(new Date(Date.UTC(year, month - 1, day))).toLocaleUpperCase();
}

function formatSearchDate(dateText: string): string {
  const [year, month, day] = dateText.split('-').map(Number);
  return new Intl.DateTimeFormat('en-US', { month: 'short', day: 'numeric', timeZone: 'UTC' }).format(new Date(Date.UTC(year, month - 1, day)));
}

function searchTargetTypeLabel(type:CalendarSearchTarget['calendarItemType']):string {
  return type==='production'?'Production':type==='delivery'?'Delivery':type==='customer_pickup'?'Pickup':'Note';
}

function bookingElementId(bookingId: string): string {
  return `calendar-booking-${bookingId}`;
}

function searchResultId(bookingId: string): string {
  return `calendar-search-result-${bookingId}`;
}

function jobHref(internalJobId: string, calendarWeek: string): string {
  return jobEditorHref(internalJobId, `/calendar?week=${calendarWeek}`);
}

function formatHours(value: number): string {
  return Number.isInteger(value) ? String(value) : value.toFixed(2).replace(/0+$/, '').replace(/\.$/, '');
}



function createSecureCommandId(): string {
  return crypto.randomUUID();
}
