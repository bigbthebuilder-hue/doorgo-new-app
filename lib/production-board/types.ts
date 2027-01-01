import type { CalendarSalesStaff } from '../calendar/salesperson-layers';
import type { DailyCapacitySource } from './capacity-types';
import type { ProductionBoardDayState } from './date-utils';

export type ProductionAllocationMeta={calculatedHours?:number|null;manualAdjustment?:number|null;managed:boolean;allocationCount?:number;combineEligible?:boolean;planRevision:number;jobRevision:number;totalHours:number;completedHours:number;outstandingHours:number;differenceHours:number;startedAt:string|null};

export type ProductionBookingRow = {
  legacy_assumed_completed?:boolean;
  linked_internal_job_id?:string|null;
  allocation?:ProductionAllocationMeta;
  booking_id: string;
  job_id: string | null;
  calendar_id: string | null;
  calendar_event_id: string | null;
  title: string | null;
  production_date: string | null;
  day_order?: number | string;
  shop_hours: number | string | null;
  salesperson: string | null;
  salesperson_staff_id?: string | null;
  status: string | null;
  schedule_status: string | null;
  booking_kind: string | null;
  board_visible: boolean | null;
  all_day: boolean | null;
  calendar_sync_state: string | null;
  source: string | null;
  source_system: string | null;
  locked: boolean | null;
  completed_at?: string | null;
  updated_at?: string | null;
};

export type DoorGoJobRow = {
  native_customer?: string | null;
  internal_job_id?: string | null;
  native_sales_order?: string | null;
  job_id: string;
  customer: string | null;
  site_address: string | null;
  salesperson: string | null;
  status: string | null;
  active: string | null;
  shop_hours: number | string | null;
  job_stage: string | null;
};

export type ProductionBoardCard = {
  allocation?:ProductionAllocationMeta;
  bookingId: string;
  recordKind?: 'production' | 'calendar_item' | 'staff_away' | 'capacity_exception';
  calendarItemType?: 'delivery' | 'customer_pickup' | 'note' | 'staff_away' | 'closure' | 'holiday' | 'special_day';
  revision?: number;
  type: 'doorgo_linked' | 'biztrack_only';
  typeLabel: 'DoorGo-linked' | 'Standalone booking';
  productionDate: string | null;
  dayOrder?: number;
  title: string;
  customer: string | null;
  siteAddress?: string | null;
  jobId: string | null;
  internalJobId?: string | null;
  nativeSalesOrder?: string | null;
  primarySalesOrder?: string | null;
  currentPortionId?: string | null;
  calendarId: string | null;
  calendarEventId: string | null;
  shopHours: number | null;
  shopHoursKnown: boolean;
  salesperson: string | null;
  salespersonStaffId?: string | null;
  source: string | null;
  sourceSystem: string | null;
  bookingKind: string | null;
  locked: boolean;
  completedAt: string | null;
  updatedAt?: string | null;
  timing?: string | null;
  fulfillmentNote?: string | null;
  details?: string | null;
  orderFamilyKey?: string | null;
  includedOrders?: string[];
  sendOrders?: string[];
  availableFamilyOrders?: string[];
  staffAwayCompanyLocation?: string;
  staffAwayInEditScope?: boolean;
  staffAwayPeriodId?: string;
  staffId?: string;
  staffAwayStartDate?: string;
  staffAwayEndDate?: string;
  staffAwayMode?: 'full_day' | 'partial';
  partialDragHours?: number | null;
  capacityExceptionId?:string;
  capacityExceptionStartDate?:string;
  capacityExceptionEndDate?:string;
  capacityExceptionCapacity?:number;
  capacityExceptionStaff?:string[];
};

export type StaffAwayRosterOption={staffId:string;displayName:string;companyLocation?:string};

export type ProductionBoardDay = {
  date: string;
  dateState: ProductionBoardDayState;
  totalKnownShopHours: number;
  bookingCount: number;
  missingShopHoursCount: number;
  availableHours: number | null;
  staffCapacityHours: number | null;
  deductionHours: number | null;
  capacitySource: DailyCapacitySource;
  capacityKnown: boolean;
  isClosed: boolean;
  isExplicitlyClosed: boolean;
  capacityNotes: string | null;
  remainingHours: number | null;
  overloadHours: number | null;
  plannedStarts: number | null;
  plannedStartsKnown: boolean;
  openingCarryIn: number | null;
  openingCarryKnown: boolean;
  calculatedOpeningCarry: number | null;
  actualOpeningCarry: number | null;
  authoritativeOpeningCarry: number | null;
  adjustmentHours: number | null;
  hasActualCarryCheckpoint: boolean;
  checkpointId: string | null;
  checkpointProductionDate: string | null;
  checkpointRevisionNumber: number | null;
  checkpointRecordedAt: string | null;
  checkpointRecordedByUserId: string | null;
  checkpointConfirmedAt: string | null;
  checkpointConfirmedByUserId: string | null;
  checkpointActorType: string | null;
  checkpointSourceSystem: string | null;
  checkpointNote: string | null;
  checkpointCalculationVersion: string | null;
  flowLoad: number | null;
  endingCarryOut: number | null;
  openFlowCapacity: number | null;
  flowStatus: 'resolved' | 'unresolved';
  flowUnresolvedReason: ProductionFlowUnresolvedReason | null;
  weekendBookingException: boolean;
  cards: ProductionBoardCard[];
};

export type ProductionFlowUnresolvedReason =
  | 'before_baseline'
  | 'missing_shop_hours'
  | 'unknown_capacity'
  | 'upstream_unresolved';

export type ProductionBoardWeekendException = {
  date: string;
  cards: ProductionBoardCard[];
  plannedStarts: number | null;
  plannedStartsKnown: boolean;
};

export type ProductionBoardSummary = {
  totalBookings: number;
  totalKnownShopHours: number;
  scheduledDays: number;
  doorGoLinkedCount: number;
  bizTrackOnlyCount: number;
  missingShopHoursCount: number;
};

export type ProductionBoardWeek = {
  weekIndex: number;
  startDate: string;
  endDateExclusive: string;
  weekdayEndExclusive: string;
  days: ProductionBoardDay[];
  bookingCount: number;
  totalKnownShopHours: number;
  missingShopHoursCount: number;
  totalAvailableHours: number;
  unknownCapacityDayCount: number;
  closureCount: number;
  dailyOverloadCount: number;
  capacityComplete: boolean;
  comparisonComplete: boolean;
  remainingHours: number | null;
  overloadHours: number | null;
  openingCarryIn: number | null;
  openingCarryKnown: boolean;
  plannedStarts: number | null;
  plannedStartsKnown: boolean;
  flowCapacity: number | null;
  endingCarryOut: number | null;
  unresolvedFlow: boolean;
  flowUnresolvedReason: ProductionFlowUnresolvedReason | null;
  carriesIntoNextShopDay: boolean | null;
  weekendBookingExceptionCount: number;
  weekendExceptions: ProductionBoardWeekendException[];
  checkpointCount: number;
  hasActualCarryReset: boolean;
};

export type ProductionBoardViewModel = {
  startDate: string;
  endDateExclusive: string;
  visibleWeekdayEndExclusive: string;
  weeks: number;
  days: ProductionBoardDay[];
  needsAttentionCards: ProductionBoardCard[];
  weekGroups: ProductionBoardWeek[];
  summary: ProductionBoardSummary;
  calculationStartDate: string;
  staffAwayRoster?: StaffAwayRosterOption[];
  calendarSalesRoster?: CalendarSalesStaff[];
};
