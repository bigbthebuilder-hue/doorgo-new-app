import type { CalendarNoteConvertInput, CalendarNoteEditInput } from '@/lib/calendar/calendar-item-actions';
import type { ProductionBoardCard } from '@/lib/production-board/types';

export let lastNoteRequest: CalendarNoteEditInput | CalendarNoteConvertInput | null = null;
export async function searchCalendarLinkableJobs() { return { ok: true as const, options: [] }; }
export async function updateCalendarNote(input: CalendarNoteEditInput) {
  lastNoteRequest = input;
  return { ok: true as const, data: {}, card: { bookingId: `item:${input.itemId}`, title: input.title, productionDate: input.scheduledDate } as ProductionBoardCard };
}
export async function convertCalendarNote(input: CalendarNoteConvertInput) {
  lastNoteRequest = input;
  return { ok: true as const, data: {} };
}

export async function loadCalendarDateAvailability(month:string,_key:string,hours:number|null) { return Object.fromEntries(Array.from({length:31},(_,i)=>[month+'-'+String(i+1).padStart(2,'0'), i===3?'unavailable':i===4?'full':(hours??0)>4?'exceeds':'fits'])); }

export async function prepareLinkedProduction(){return {ok:false as const,message:'Not available in this component fixture.'};}
