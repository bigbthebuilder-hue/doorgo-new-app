'use client';
import {doorLineIssues,type DoorLineIssue} from '@/lib/jobs/door-line-validation-presentation';
import {normalizeJobHeaderInput} from '@/lib/jobs/job-intake-contract';
import {Icon} from '../ui/Icon';
import {reviewProductionAssociation,type ProductionAssociationCandidate} from '@/lib/jobs/production-association-actions';
import {loadProductionHourReview} from '@/lib/production-bookings/hour-review-actions';
import {ProductionHoursConfirmation} from '../calendar/ProductionHoursConfirmation';
import {ManualHoursIndicator} from '../calendar/ManualHoursIndicator';

import type { ShopTimeRates } from '@/lib/jobs/shop-time-rates';

import { useRouter } from 'next/navigation';
import { useEffect, useMemo, useRef, useState, useTransition, type ReactNode } from 'react';
import { archiveDraftJobAction, checkSalesOrderAction, createDraftJobAction, createTransferredJobAction, deleteDraftJobAction, loadShopDateAvailabilityAction, updateDraftJobAction } from '@/lib/jobs/job-intake-actions';
import { CONFIRMED_JOB_LINE_MESSAGE, hasValidActiveDoorLine, mergeEquivalentActiveLines, withEffectiveShopHours } from '@/lib/jobs/door-line-contract';
import { jobAggregateDirtySnapshot, jobFailureMessage, normalizePoNumbers } from '@/lib/jobs/job-intake-contract';
import type { DoorLineInput, JobHeaderInput, JobLifecycleStage, NativeJobAggregate } from '@/lib/jobs/job-intake-types';
import type { LegacyTransferIssue, UnifiedTransferIdentifier } from '@/lib/jobs/legacy-transfer-types';
import { unresolvedTransferBlockers } from '@/lib/jobs/legacy-transfer-import-contract';
import { workOrderOutputDecision, type WorkOrderOutputIntent } from '@/lib/jobs/work-order-preview-contract';
import { jobSpecificationSnapshot, pendingDoorLabelSaves, retainPendingDoorLabelEdits } from '@/lib/jobs/door-label-save-contract';
import { intakeChangeText, lastSavedIntakeChange, stampIntakeChange, type IntakeMutation } from '@/lib/jobs/mobile-intake';
import { DoorLineWorkspace } from './DoorLineWorkspace';
import { JobArchiveControl, jobArchiveTarget } from './JobArchiveControl';
import { JobDeleteControl, jobDeleteTarget } from './JobDeleteControl';
import { WorkOrderSendEntryButton } from './WorkOrderSendEntryButton';
import { LegacyTransferEvidenceSummary } from './LegacyTransferEvidenceSummary';
import { DateOnlyPicker } from './DateOnlyPicker';
import { ContextTopBar } from '@/components/app-shell/ContextTopBar';
import { ContextBottomBar } from '@/components/app-shell/ContextBottomBar';
import { Workspace, WorkspaceSurface } from '@/components/app-shell/Workspace';
import { useGuardedNavigation, useUnsavedChanges } from '@/components/app-shell/UnsavedChangesGuard';
import { loadJobFulfillmentFamily } from '@/lib/calendar/fulfillment-actions';
import { jobEditorPostSaveNavigation, type JobEditorReturnTarget } from '@/lib/jobs/job-editor-navigation';

type FormValues = {
  bizTrackSalesOrder: string;
  customer: string;
  siteAddress: string;
  phone: string;
  email: string;
  salesperson: string;
  notes: string;
  hingeColor: string;
  shopHours: string;
  shopHoursSource: string;
  productionAdjustment?:number;
  poNumbers: string[];
  fulfillmentPlan: string;
  deliveryDate: string;
  customerPickupDate: string;
  shopDate: string;
};

function JobEditorWorkspaceFrame({ children, inAppShell }: { children: ReactNode; inAppShell: boolean }) {
  return inAppShell ? <Workspace className="job-editor-workspace" width="fluid">{children}</Workspace> : <div>{children}</div>;
}

function JobEditorSurface({ children, inAppShell }: { children: ReactNode; inAppShell: boolean }) {
  const className = 'job-editor-surface rounded-lg border border-slate-200 bg-white p-2.5 shadow-sm dark:border-slate-700 dark:bg-slate-900';
  return inAppShell ? <WorkspaceSurface className={className}>{children}</WorkspaceSurface> : <section className={className}>{children}</section>;
}

function initialValues(job: NativeJobAggregate | null, defaultSalesperson: string, draft?: JobHeaderInput): FormValues {
  const source = job ?? draft;
  return {
    bizTrackSalesOrder: typeof source?.bizTrackSalesOrder === 'string' ? source.bizTrackSalesOrder : '',
    customer: typeof source?.customer === 'string' ? source.customer : '', siteAddress: typeof source?.siteAddress === 'string' ? source.siteAddress : '',
    phone: typeof source?.phone === 'string' ? source.phone : '', email: typeof source?.email === 'string' ? source.email : '',
    salesperson: typeof source?.salesperson === 'string' ? source.salesperson : defaultSalesperson,
    notes: typeof source?.notes === 'string' ? source.notes : '', hingeColor: typeof source?.hingeColor === 'string' ? source.hingeColor : '',
    shopHours: source?.shopHours === null || source?.shopHours === undefined ? '' : String(source.shopHours),
    shopHoursSource: typeof source?.shopHoursSource === 'string' ? source.shopHoursSource : '',
    ...(typeof source?.productionAdjustment==='number'?{productionAdjustment:source.productionAdjustment}:{}),
    poNumbers: Array.isArray(source?.poNumbers) ? source.poNumbers.filter((value): value is string => typeof value === 'string') : [],
    fulfillmentPlan: typeof source?.fulfillmentPlan === 'string' ? source.fulfillmentPlan : '',
    deliveryDate: typeof source?.deliveryDate === 'string' ? source.deliveryDate : '', customerPickupDate: typeof source?.customerPickupDate === 'string' ? source.customerPickupDate : '',
    shopDate: typeof source?.shopDate === 'string' ? source.shopDate : '',
  };
}

function initialLifecycle(job: NativeJobAggregate | null, draft?: JobHeaderInput): JobLifecycleStage {
  if (job) return job.lifecycleStage;
  if (draft?.lifecycleStage === 'Draft' || draft?.lifecycleStage === 'Confirmed Job') return draft.lifecycleStage;
  return 'Confirmed Job';
}

function poNumberText(values: string[]): string {
  return values.join(', ');
}

function poNumbersFromText(value: string): string[] {
  return value.split(/[\s,]+/).filter(Boolean);
}

export type LegacyTransferReviewContext = {
  rawPayload: string; primaryIdentifier: UnifiedTransferIdentifier; sourceSavedAt: string; exportedAt: string;
  warnings: LegacyTransferIssue[]; blockers: LegacyTransferIssue[]; unsupportedFields: string[];
};

const inputClass = 'min-h-9 w-full border-0 bg-transparent px-2 py-1 text-sm outline-none disabled:cursor-not-allowed disabled:opacity-70';
const fieldClass = 'job-intake-field grid overflow-hidden rounded-md border border-slate-300 bg-white focus-within:border-sky-600 focus-within:ring-1 focus-within:ring-sky-200 dark:border-slate-600 dark:bg-slate-950';

function Field({ label, name, children, error }: { label: string; name: string; children: React.ReactNode; error?: string }) {
  return (
    <div>
      <label className={`${fieldClass} ${error ? 'border-rose-500' : ''}`} htmlFor={name}>
        <span className="px-3 pt-2 text-xs font-bold uppercase tracking-wide text-slate-500 dark:text-slate-400 sm:pr-0">{label}</span>
        {children}
      </label>
      {error ? <p className="mt-1 text-sm text-rose-700 dark:text-rose-300">{error}</p> : null}
    </div>
  );
}

export function JobHeaderForm({ productionAllocated=false,
  initialJob,
  canEdit,
  canPermanentlyDelete = false,
  defaultSalesperson,
  shopTimeRates,shopTimeRevision,
  salespersonChoices,
  initialDraft,
  transferReview,
  inAppShell = false,
  returnTo = '/jobs',
}: {
  initialJob: NativeJobAggregate | null;
  canEdit: boolean;
  canPermanentlyDelete?: boolean;
  defaultSalesperson: string;
  salespersonChoices?: string[];
  productionAllocated?:boolean;
  shopTimeRates?: ShopTimeRates;
  shopTimeRevision?:number;
  initialDraft?: { header: JobHeaderInput; lines: DoorLineInput[] };
  transferReview?: LegacyTransferReviewContext;
  inAppShell?: boolean;
  returnTo?: JobEditorReturnTarget;
}) {
  const [associationReview,setAssociationReview]=useState<{candidate:ProductionAssociationCandidate;calculated:number}|null>(null);
  const associationResolution=useRef<((choice:'scheduled'|'calculated'|null)=>void)|null>(null);
  const associationAttempt=useRef<{key:string;id:string}|null>(null);
  const pendingAssociation=useRef<{key:string;input:JobHeaderInput & {shopHours:number|null;shopHoursSource:string|null};association:NonNullable<JobHeaderInput['productionModel']>['association']}|null>(null);
  const [hourReview,setHourReview]=useState<{review:NonNullable<Awaited<ReturnType<typeof loadProductionHourReview>>>;calculated:number;desired:number}|null>(null);
  const hourResolution=useRef<((model:JobHeaderInput['productionModel']|null)=>void)|null>(null);
  const router = useRouter();
  const requestNavigation = useGuardedNavigation();
  const [job, setJob] = useState(initialJob);
  const [jobDetailsOpen, setJobDetailsOpen] = useState(false);
  const [intakeSaving, setIntakeSaving] = useState(false);
  const saveLock = useRef(false);
  const pendingIntakeMutation = useRef<IntakeMutation | null>(null);
  const intakeAttempt = useRef<{ key: string; id: string } | null>(null);
  const lastIntakeChange = useMemo(() => lastSavedIntakeChange(job), [job]);
  const [values, setValues] = useState(() => initialValues(initialJob, defaultSalesperson, initialDraft?.header));
  const [lines, setLines] = useState<DoorLineInput[]>(() => initialJob?.lines ?? initialDraft?.lines ?? []);
  const [lifecycleStage, setLifecycleStage] = useState<JobLifecycleStage>(() => initialLifecycle(initialJob, initialDraft?.header));
  const [pendingPoNumber, setPendingPoNumber] = useState(() => poNumberText(initialValues(initialJob, defaultSalesperson, initialDraft?.header).poNumbers));
  const [hasUnappliedLineChanges, setHasUnappliedLineChanges] = useState(false);
  const snapshot = (nextValues = values, nextLines = lines, nextStage = lifecycleStage, nextPendingPo = pendingPoNumber) => jobAggregateDirtySnapshot({ values: nextValues, lines: nextLines, lifecycleStage: nextStage, pendingPoNumber: nextPendingPo });
  const [baseline, setBaseline] = useState(() => { const initial = initialValues(initialJob, defaultSalesperson, initialDraft?.header); return jobAggregateDirtySnapshot({ values: initial, lines: initialJob?.lines ?? initialDraft?.lines ?? [], lifecycleStage: initialLifecycle(initialJob, initialDraft?.header), pendingPoNumber: poNumberText(initial.poNumbers) }); });
  const [message, setMessage] = useState<{ kind: 'success' | 'error'; text: string } | null>(null);
  const [lineIssues,setLineIssues]=useState<DoorLineIssue[]>([]);
  const [validationTarget,setValidationTarget]=useState<{token:number;issue:DoorLineIssue}|null>(null);
  const validationToken=useRef(0);
  const [fieldErrors, setFieldErrors] = useState<Record<string, string>>({});
  const [salesOrderChecking, setSalesOrderChecking] = useState(false);
  const [earlySalesOrderError, setEarlySalesOrderError] = useState(false);
  const salesOrderFieldMessage = earlySalesOrderError && fieldErrors.bizTrackSalesOrder === jobFailureMessage('duplicate_biztrack_sales_order')
    ? 'Sales Order already belongs to another job.' : fieldErrors.bizTrackSalesOrder;
  const salesOrderRequest = useRef(0);
  const [, startSalesOrderCheck] = useTransition();
  const [isPending, startTransition] = useTransition();
  const [pendingSaveIntent,setPendingSaveIntent]=useState<'save'|'exit'|null>(null);
  const pilot = process.env.NEXT_PUBLIC_DOORGO_ENVIRONMENT === 'blank-pilot';
  const [fulfillmentFamily,setFulfillmentFamily]=useState<{familyKey:string|null;orders:string[]}|null>(null);
  const [openBottomMenu, setOpenBottomMenu] = useState<'documents' | 'job-actions' | null>(null);
  const documentsMenu = useRef<HTMLDetailsElement | null>(null);
  const jobActionsMenu = useRef<HTMLDetailsElement | null>(null);
  const commandId = useRef<string | null>(null);
  const dirty = snapshot() !== baseline;
  const navigationDirty = dirty || hasUnappliedLineChanges || intakeSaving;
  const visibleIdentifier = transferReview?.primaryIdentifier.value || values.bizTrackSalesOrder.trim() || job?.visibleIdentifier || job?.doorGoReference || 'New Job';
  useUnsavedChanges(navigationDirty);
  useEffect(()=>{const internalJobId=job?.internalJobId;if(pilot||!internalJobId)return;let cancelled=false;void loadJobFulfillmentFamily(internalJobId).then((result)=>{if(!cancelled&&result.ok)setFulfillmentFamily({familyKey:result.familyKey,orders:result.orders});});return()=>{cancelled=true;};},[job?.internalJobId, pilot]);
  useEffect(() => {
    if (!openBottomMenu) return;
    function closeBottomMenuOnOutsidePointer(event: PointerEvent) {
      const target = event.target;
      if (!(target instanceof Node)) return;
      if (!documentsMenu.current?.contains(target) && !jobActionsMenu.current?.contains(target)) setOpenBottomMenu(null);
    }
    document.addEventListener('pointerdown', closeBottomMenuOnOutsidePointer);
    return () => document.removeEventListener('pointerdown', closeBottomMenuOnOutsidePointer);
  }, [openBottomMenu]);

  const input = useMemo<JobHeaderInput>(() => withEffectiveShopHours({
    ...values,
    productionRateRevision:shopTimeRevision,
    productionAdjustment:values.productionAdjustment??(job&&job.shopHoursSource==='Manual'&&job.shopHours!==null?job.shopHours-(withEffectiveShopHours({shopHoursSource:''},job.lines,shopTimeRates).shopHours??job.shopHours):0),
    poNumbers: poNumbersFromText(pendingPoNumber),
    lifecycleStage,
    shopHoursSource: values.shopHoursSource || null,
    deliveryDate: values.fulfillmentPlan === 'Delivery' ? values.deliveryDate : null,
    customerPickupDate: values.fulfillmentPlan === 'Customer Pickup' ? values.customerPickupDate : null,
    shopDateSource: values.shopDate.trim() ? 'Manual' : null,
  }, lines, shopTimeRates), [values, lifecycleStage, lines, pendingPoNumber, shopTimeRates,shopTimeRevision,job]);
  const [hoursDraft,setHoursDraft]=useState<string|null>(null);
  const effectiveShopHours = hoursDraft ?? (input.shopHours === null || input.shopHours === undefined ? '' : String(input.shopHours));
  const effectiveShopHoursSource = input.shopHoursSource ?? '';
  const shopDateCapacity = {
    estimatedHours: typeof input.shopHours === 'number' ? input.shopHours : null,
    internalJobId: job?.internalJobId ?? null,
    loadAvailability: loadShopDateAvailabilityAction,
  };

  function update(name: keyof FormValues, value: string) {
    if(name==='shopHours'){setHoursDraft(value);if(!value.trim())return;}
    if (name === 'bizTrackSalesOrder') {
      setEarlySalesOrderError(false);
      salesOrderRequest.current += 1;
      setSalesOrderChecking(false);
    }
    setValues((current) => ({ ...current, [name]: value, ...(name === 'shopHours' ? { shopHoursSource: value.trim() ? 'Manual' : '', productionAdjustment:value.trim()?Number(value)-Number(input.productionCalculatedHours??0):0 } : {}) }));
    setFieldErrors((current) => ({ ...current, [name]: '' }));
    setMessage(null);
  }

  function checkSalesOrder() {
    if (!canEdit || transferReview) return;
    const request = ++salesOrderRequest.current;
    if (!values.bizTrackSalesOrder.trim()) return;
    setSalesOrderChecking(true);
    startSalesOrderCheck(async () => {
      let error = '';
      try {
        const result = await checkSalesOrderAction(values.bizTrackSalesOrder, job?.internalJobId);
        error = result.ok ? (result.duplicate ? jobFailureMessage('duplicate_biztrack_sales_order') : '') : result.message;
      } catch {
        error = 'Could not check Sales Order. Leave the field again to retry.';
      }
      if (request !== salesOrderRequest.current) return;
      setEarlySalesOrderError(Boolean(error));
      setSalesOrderChecking(false);
      setFieldErrors((current) => ({ ...current, bizTrackSalesOrder: error }));
    });
  }

  function leave() {
    requestNavigation(returnTo);
  }

  function outputPath(internalJobId: string, intent: WorkOrderOutputIntent) {
    const query = intent === 'preview' ? '' : `?action=${intent}`;
    return `/jobs/${internalJobId}/work-order${query}`;
  }

  function validateAggregateBeforeSave(submittedLines = lines): boolean {
    if(hoursDraft!==null&&(!hoursDraft.trim()||!Number.isFinite(Number(hoursDraft))||Number(hoursDraft)<0)){setFieldErrors(current=>({...current,shopHours:'Enter zero or positive Shop Hours.'}));setMessage({kind:'error',text:'Enter zero or positive Shop Hours before saving.'});return false;}
    if (salesOrderChecking || fieldErrors.bizTrackSalesOrder) {
      setJobDetailsOpen(true);
      setMessage({ kind: 'error', text: salesOrderChecking ? 'Wait for the Sales Order check.' : fieldErrors.bizTrackSalesOrder });
      return false;
    }
    const header=normalizeJobHeaderInput(input,defaultSalesperson);
    if(!header.ok){setFieldErrors(header.fieldErrors);setJobDetailsOpen(true);setMessage({kind:'error',text:header.message});return false;}
    const issues=doorLineIssues(submittedLines);
    setLineIssues(issues);
    if(issues.length){setMessage({kind:'error',text:'Correct the listed door-line fields before saving.'});setValidationTarget({token:++validationToken.current,issue:issues[0]});return false;}
    const normalizedPoNumbers = normalizePoNumbers(poNumbersFromText(pendingPoNumber));
    if (!normalizedPoNumbers.ok) {
      setFieldErrors((current) => ({ ...current, poNumbers: normalizedPoNumbers.message }));
      setJobDetailsOpen(true);
      setMessage({ kind: 'error', text: 'Review the PO Numbers entry.' });
      return false;
    }
    if (lifecycleStage === 'Confirmed Job' && !hasValidActiveDoorLine(submittedLines)) {
      setMessage({ kind: 'error', text: CONFIRMED_JOB_LINE_MESSAGE });
      return false;
    }
    return true;
  }

  async function persistAggregate(submittedLines = lines, finalConsolidation = false) {
    if (saveLock.current) return null;
    saveLock.current = true;
    try {
      let prepared = submittedLines;
      const mutation = submittedLines === lines ? pendingIntakeMutation.current : null;
      if (mutation && submittedLines.some(line => line.lineId === mutation.lineId && Number(line.qty) === mutation.quantity && line.lineStatus === 'Active')) {
        const key = JSON.stringify([job?.internalJobId, job?.revision, input, submittedLines, mutation]);
        if (intakeAttempt.current?.key !== key) intakeAttempt.current = { key, id: globalThis.crypto.randomUUID() };
        prepared = stampIntakeChange(submittedLines, mutation, (job?.revision ?? 0) + 1, intakeAttempt.current.id);
      }
      if (finalConsolidation) prepared = mergeEquivalentActiveLines(prepared).lines;
      const saved = await persistAggregateUnlocked(prepared, submittedLines);
      if (saved) { pendingIntakeMutation.current = null; }
      return saved;
    } finally { saveLock.current = false; }
  }

  async function persistAggregateUnlocked(lines: DoorLineInput[], submittedLines: DoorLineInput[]) {
    if(hoursDraft!==null&&!hoursDraft.trim()){validateAggregateBeforeSave(lines);return null;}
    // One transaction covers the aggregate and all existing-line label CAS changes.
    const specificationsChanged = jobSpecificationSnapshot(snapshot(values, lines)) !== jobSpecificationSnapshot(baseline);
    const atomicLabels = job ? pendingDoorLabelSaves(job, lines).map(({ lineId, changes }) => ({ lineId, changes })) : [];
    if (job && !specificationsChanged && !atomicLabels.length) return job;
    if (!validateAggregateBeforeSave(lines)) return null;
    if (!job && transferReview && unresolvedTransferBlockers(transferReview.blockers).length) {
      setMessage({ kind: 'error', text: 'Resolve all legacy-transfer blockers before saving.' });
      return null;
    }
    setMessage(null); setFieldErrors({}); commandId.current ??= globalThis.crypto.randomUUID();
    let saveInput=withEffectiveShopHours(input,lines,shopTimeRates);
    let association:NonNullable<JobHeaderInput['productionModel']>['association'];
    const associationKey=JSON.stringify([job?.internalJobId,job?.revision,saveInput,lines]);
    if(pendingAssociation.current?.key===associationKey){association=pendingAssociation.current.association;saveInput={...saveInput,...pendingAssociation.current.input};}
    else if(!pilot&&!transferReview&&saveInput.bizTrackSalesOrder&&String(saveInput.bizTrackSalesOrder).trim()!==job?.bizTrackSalesOrder){
      const found=await reviewProductionAssociation(String(saveInput.bizTrackSalesOrder).trim(),job?.internalJobId);
      if(!found.ok){setMessage({kind:'error',text:found.message});return null;}
      if(found.candidate){
        const candidate=found.candidate,calculated=saveInput.productionCalculatedHours;
        if(typeof calculated!=='number'){setMessage({kind:'error',text:'A reliable calculated estimate is required to associate production. Your edits have been kept.'});return null;}
        const choice=await new Promise<'scheduled'|'calculated'|null>(resolve=>{associationResolution.current=resolve;setAssociationReview({candidate,calculated});});
        if(!choice)return null;
        const desired=choice==='calculated'?calculated:candidate.hours;
        if(desired===null)return null;
        const key=JSON.stringify([job?.internalJobId,job?.revision,saveInput,lines,candidate,choice]);
        if(associationAttempt.current?.key!==key)associationAttempt.current={key,id:crypto.randomUUID()};
        association={commandId:associationAttempt.current.id,bookingId:candidate.bookingId,updatedAt:candidate.updatedAt,hoursChoice:choice};
        saveInput={...saveInput,shopHours:desired,productionAdjustment:desired-calculated,shopDate:candidate.date,shopDateSource:candidate.date?'Manual':null};
        pendingAssociation.current={key:associationKey,input:saveInput,association};
      }
    }
    let productionModel:JobHeaderInput['productionModel'];
    if(job&&!association&&!pilot){
      let review:Awaited<ReturnType<typeof loadProductionHourReview>>;
      try{review=await loadProductionHourReview(job.internalJobId);}catch{setMessage({kind:'error',text:'Production review is unavailable. Your edits have been kept.'});return null;}
      if(!review){setMessage({kind:'error',text:'Production could not be reviewed. No changes saved.'});return null;}
      productionModel={calculated:Number(saveInput.productionCalculatedHours),rateRevision:shopTimeRevision,planRevision:review.planRevision??undefined};
      if(review.planRevision!==null && review.total!==Number(saveInput.shopHours)){
        const confirmed=await new Promise<JobHeaderInput['productionModel']|null>(resolve=>{hourResolution.current=resolve;setHourReview({review,calculated:Number(saveInput.productionCalculatedHours),desired:Number(saveInput.shopHours)});});
        if(!confirmed)return null;productionModel={...confirmed,rateRevision:shopTimeRevision};
      }
    }
    if(association)productionModel={calculated:Number(saveInput.productionCalculatedHours),rateRevision:shopTimeRevision,association};
    const result = job
      ? await updateDraftJobAction({ internalJobId: job.internalJobId, expectedRevision: job.revision, input: {...saveInput,productionModel}, lines, ...(atomicLabels.length ? { labelChanges: atomicLabels } : {}) })
      : transferReview
        ? await createTransferredJobAction({ commandId: commandId.current as string, rawPayload: transferReview.rawPayload, input: withEffectiveShopHours(input, lines, shopTimeRates), lines })
        : await createDraftJobAction({ commandId: commandId.current as string, input: {...saveInput,productionModel}, lines });
    if (!result.ok) {
      setEarlySalesOrderError(false);
      setMessage({ kind: 'error', text: result.message });
      setFieldErrors(result.fieldErrors ?? {});
      const issues=doorLineIssues(lines,result.fieldErrors);setLineIssues(issues);
      if(issues.length)setValidationTarget({token:++validationToken.current,issue:issues[0]});
      if (Object.keys(result.fieldErrors ?? {}).length) setJobDetailsOpen(true);
      return null;
    }
    pendingAssociation.current=null;
    setJob(result.job);
    const savedValues = initialValues(result.job, defaultSalesperson);
    const savedPoNumberText = poNumberText(savedValues.poNumbers);
    setValues(savedValues); setLines((current) => retainPendingDoorLabelEdits(result.job.lines, submittedLines, current)); setLifecycleStage(result.job.lifecycleStage); setPendingPoNumber(savedPoNumberText);
    setBaseline(jobAggregateDirtySnapshot({ values: savedValues, lines: result.job.lines, lifecycleStage: result.job.lifecycleStage, pendingPoNumber: savedPoNumberText }));
    return result.job;
  }

  async function persistIntakeLines(nextLines: DoorLineInput[], mutation: IntakeMutation): Promise<boolean> {
    if (!canEdit || saveLock.current || isPending || intakeSaving) return false;
    const key = JSON.stringify([job?.internalJobId, job?.revision, input, nextLines, mutation]);
    if (intakeAttempt.current?.key !== key) intakeAttempt.current = { key, id: globalThis.crypto.randomUUID() };
    const id = intakeAttempt.current.id;
    const submitted = stampIntakeChange(nextLines, mutation, (job?.revision ?? 0) + 1, id);
    setIntakeSaving(true);
    try {
      const saved = await persistAggregate(submitted);
      if (!saved) return false;
      const confirmed = lastSavedIntakeChange(saved);
      if (!confirmed || confirmed.id !== id) {
        setMessage({ kind: 'error', text: 'The save response could not confirm this door change. Reopen the job and verify it before retrying.' });
        return false;
      }
      intakeAttempt.current = null;
      setMessage({ kind: 'success', text: intakeChangeText(confirmed) });
      if (!job) router.replace(`/jobs/${saved.internalJobId}/edit`);
      return true;
    } catch {
      setMessage({ kind: 'error', text: 'The door could not be confirmed saved. Your input is retained. If the connection was interrupted, reopen the job and check before retrying.' });
      return false;
    } finally { setIntakeSaving(false); }
  }

  function openWorkOrder(intent: Exclude<WorkOrderOutputIntent, 'send'>) {
    if (isPending || intakeSaving || saveLock.current) return;
    const decision = workOrderOutputDecision({ hasSavedJob: Boolean(job), dirty, canEdit, hasUnappliedLineChanges });
    if (!decision.ok) {
      setMessage({ kind: 'error', text: decision.message });
      return;
    }
    if (!decision.saveRequired) { router.push(outputPath(job!.internalJobId, intent)); return; }
    startTransition(async () => {
      const saved = await persistAggregate();
      if (saved) router.push(outputPath(saved.internalJobId, intent));
    });
  }

  function save(exitAfterSave: boolean) {
    if (!canEdit || isPending || intakeSaving || saveLock.current) return;
    if (hasUnappliedLineChanges) { setMessage({ kind: 'error', text: 'Apply or cancel the door editor changes before saving the job.' }); return; }
    setPendingSaveIntent(exitAfterSave?'exit':'save');
    startTransition(async () => {
      try {
        const saved = await persistAggregate(lines, true);
        if (!saved) return;
        setMessage(null);
        const navigation=jobEditorPostSaveNavigation({exitAfterSave,hadJobBeforeSave:Boolean(job),internalJobId:saved.internalJobId,returnTo});
        if(navigation)router[navigation.method](navigation.href);
      } catch {
        setMessage({ kind: 'error', text: 'DoorGo could not save this Job. Please try again.' });
      } finally { setPendingSaveIntent(null); }
    });
  }

  const bottomStatus = intakeSaving ? 'Saving door…' : message?.text ?? null;
  const archiveTarget = jobArchiveTarget(job, canEdit && !pilot);
  const deleteTarget = jobDeleteTarget(job, canPermanentlyDelete);
  const bottomActions = <>
    <button className="app-button app-button-secondary" onClick={leave} type="button"><Icon name="exit"/>Exit</button>
    {job ? <details className="job-work-order-menu relative" open={openBottomMenu === 'documents'} ref={documentsMenu}><summary className="app-button app-button-secondary cursor-pointer list-none" onClick={(event) => { event.preventDefault(); setOpenBottomMenu((current) => current === 'documents' ? null : 'documents'); }}><Icon name="documents"/>Documents <Icon name="chevron"/></summary><div className="absolute bottom-full right-0 z-20 mb-1 grid min-w-44 gap-1 rounded-md border border-slate-200 bg-white p-1.5 shadow-xl dark:border-slate-700 dark:bg-slate-900"><span className="px-2 py-1 text-[10px] font-bold uppercase tracking-wide text-slate-500">Work Order</span><button className="app-button app-button-secondary justify-start" disabled={isPending || intakeSaving} onClick={() => openWorkOrder('preview')} type="button"><Icon name="documents"/>Preview</button><button className="app-button app-button-secondary justify-start" disabled={isPending || intakeSaving} onClick={() => openWorkOrder('download')} type="button"><Icon name="download"/>Download</button><button className="app-button app-button-secondary justify-start" disabled={isPending || intakeSaving} onClick={() => openWorkOrder('print')} type="button"><Icon name="print"/>Print Work Order</button><button className="app-button app-button-secondary justify-start" disabled={isPending || intakeSaving} onClick={() => {
      setOpenBottomMenu(null);
      if (hasUnappliedLineChanges) {
        setMessage({ kind: 'error', text: 'Apply or cancel the door editor changes before printing door labels.' });
        return;
      }
      if (!dirty) { router.push(`/jobs/${job.internalJobId}/work-order?action=labels`); return; }
      if (!canEdit) { setMessage({ kind: 'error', text: 'You do not have permission to save these changes.' }); return; }
      startTransition(async () => {
        try {
          const saved = await persistAggregate();
          if (saved) router.push(`/jobs/${saved.internalJobId}/work-order?action=labels`);
        } catch {
          setMessage({ kind: 'error', text: 'DoorGo could not save this Job. Please try again.' });
        }
      });
    }} type="button"><Icon name="label"/>Print Door Labels</button><WorkOrderSendEntryButton dirty={dirty} disabled={isPending || intakeSaving} hasSavedJob={Boolean(job)} hasUnappliedLineChanges={hasUnappliedLineChanges} onBlocked={(text) => setMessage({ kind: 'error', text })} onOpen={() => router.push(outputPath(job.internalJobId, 'send'))}/></div></details> : null}
    {archiveTarget || deleteTarget ? <details className="job-actions-menu relative" aria-busy={isPending||intakeSaving||undefined} open={!isPending && !intakeSaving && openBottomMenu === 'job-actions'} ref={jobActionsMenu}><summary aria-disabled={isPending||intakeSaving} tabIndex={isPending||intakeSaving?-1:0} className="app-button app-button-secondary cursor-pointer list-none" onClick={(event) => { event.preventDefault(); if(isPending||intakeSaving)return;setOpenBottomMenu((current) => current === 'job-actions' ? null : 'job-actions'); }}><Icon name="menu"/>Job Actions <Icon name="chevron"/></summary><div className="absolute right-0 z-20 grid min-w-52 gap-1 rounded-md border border-slate-200 bg-white p-1.5 shadow-xl dark:border-slate-700 dark:bg-slate-900"><span className="px-2 py-1 text-[10px] font-bold uppercase tracking-wide text-slate-500">Job Actions</span><JobArchiveControl onArchive={archiveDraftJobAction} onNavigate={(path) => router.push(path)} target={archiveTarget}/><JobDeleteControl onDelete={deleteDraftJobAction} onNavigate={(path) => router.push(path)} target={deleteTarget}/></div></details> : null}
    {canEdit ? <><span className="job-unsaved-hint" style={{visibility:navigationDirty?'visible':'hidden'}} aria-hidden={!navigationDirty} role="status">Save to apply changes</span><button aria-busy={pendingSaveIntent==='save'||undefined} className="app-button app-button-primary job-save-button" disabled={isPending || intakeSaving || salesOrderChecking || Boolean(fieldErrors.bizTrackSalesOrder) || Boolean(transferReview && unresolvedTransferBlockers(transferReview.blockers).length)} onClick={() => save(false)} type="button"><Icon name="save"/>{pendingSaveIntent==='save' ? 'Saving…' : transferReview ? 'Save as Native Job' : 'Save'}</button>{!transferReview ? <button aria-busy={pendingSaveIntent==='exit'||undefined} className="app-button app-button-dark job-save-exit-button" disabled={isPending || intakeSaving || salesOrderChecking || Boolean(fieldErrors.bizTrackSalesOrder)} onClick={() => save(true)} type="button"><Icon name="exit"/>{pendingSaveIntent==='exit'?'Saving…':'Save and Exit'}</button> : null}</> : null}
  </>;
  return (
    <>
    {associationReview?<div className="production-confirmation-overlay" role="dialog" aria-modal="true" aria-label="Associate existing production"><section className="production-controls production-confirmation"><h2>Associate existing production</h2><p>Keep the existing booking on {associationReview.candidate.date??'Needs Attention'} with {associationReview.candidate.salesperson??'its saved salesperson'}. Its history will be retained.</p><p>Scheduled {associationReview.candidate.hours??'unknown'}h · Calculated {associationReview.calculated}h</p><div className="production-confirmation-actions"><button type="button" onClick={()=>{setAssociationReview(null);associationResolution.current?.(null);}}>Cancel</button><button type="button" disabled={associationReview.candidate.hours===null} onClick={()=>{setAssociationReview(null);associationResolution.current?.('scheduled');}}>{associationReview.candidate.hours===associationReview.calculated?'Associate production':'Retain scheduled hours'}</button>{associationReview.candidate.hours!==associationReview.calculated?<button type="button" onClick={()=>{setAssociationReview(null);associationResolution.current?.('calculated');}}>Accept calculated hours</button>:null}</div></section></div>:null}
    {inAppShell ? <ContextTopBar
      title={visibleIdentifier}
      phoneTitle={`${visibleIdentifier} · ${values.customer || 'New customer'}`}
      secondary={<div className="mobile-job-summary"><strong>{values.customer || 'New customer'}</strong><span>{lines.filter(line => line.lineStatus !== 'Archived' && line.lineStatus !== 'Merged').reduce((count, line) => count + (Number(line.qty) || 0), 0)} doors</span><button type="button" aria-expanded={jobDetailsOpen} onClick={() => setJobDetailsOpen(open => !open)}>Job details {jobDetailsOpen ? '▴' : '▾'}</button></div>}
      status={<span className="job-shell-identity-status"><select aria-label="Job lifecycle" disabled={!canEdit || intakeSaving} onChange={(event) => setLifecycleStage(event.target.value as JobLifecycleStage)} value={lifecycleStage}><option value="Draft">Draft</option><option disabled={lifecycleStage !== 'Confirmed Job' && !hasValidActiveDoorLine(lines)} value="Confirmed Job">Confirmed</option></select><span data-mobile-expanded={jobDetailsOpen}>{job ? `Rev ${job.revision}` : 'New'}{!canEdit ? ' · Read only' : ''}</span></span>}
      controls={<div data-mobile-expanded={jobDetailsOpen} className="app-job-context-fields app-job-shell-fields">
        <label className="app-job-context-field job-shell-customer" htmlFor="customer"><span>Customer</span><input aria-invalid={fieldErrors.customer ? true : undefined} disabled={!canEdit || intakeSaving} id="customer" onChange={(event) => update('customer', event.target.value)} placeholder="Not entered" title={fieldErrors.customer || undefined} value={values.customer}/></label>
        <label className="app-job-context-field job-shell-site" htmlFor="siteAddress"><span>Site / Address</span><input aria-invalid={fieldErrors.siteAddress ? true : undefined} disabled={!canEdit || intakeSaving} id="siteAddress" onChange={(event) => update('siteAddress', event.target.value)} placeholder="Not entered" title={fieldErrors.siteAddress || undefined} value={values.siteAddress}/></label>
        <label className="app-job-context-field job-shell-salesperson" htmlFor="salesperson"><span>Salesperson</span><select disabled={!canEdit || intakeSaving} id="salesperson" onChange={event => update('salesperson', event.target.value)} value={values.salesperson}>
          <option value="">Not assigned</option>
          {values.salesperson && !salespersonChoices?.includes(values.salesperson) && <option value={values.salesperson}>{values.salesperson}</option>}
          {salespersonChoices?.map(name => <option key={name} value={name}>{name}</option>)}
        </select></label>
        <label className="app-job-context-field job-shell-sales-order" htmlFor="bizTrackSalesOrder"><span>Sales Order Number (optional)</span><input aria-invalid={fieldErrors.bizTrackSalesOrder ? true : undefined} disabled={!canEdit || intakeSaving || Boolean(transferReview)} aria-describedby={fieldErrors.bizTrackSalesOrder || salesOrderChecking ? "sales-order-check" : undefined} className={fieldErrors.bizTrackSalesOrder ? "outline outline-2 outline-rose-600" : undefined} id="bizTrackSalesOrder" onBlur={checkSalesOrder} onChange={(event) => update('bizTrackSalesOrder', event.target.value)} placeholder="Optional" title={salesOrderFieldMessage || undefined} value={values.bizTrackSalesOrder}/>{fieldErrors.bizTrackSalesOrder || salesOrderChecking ? <span id="sales-order-check" role="status" className="job-sales-order-message">{salesOrderChecking ? "Checking Sales Order..." : salesOrderFieldMessage}</span> : null}</label>
        <label className="app-job-context-field job-shell-phone" htmlFor="phone"><span>Phone</span><input autoComplete="tel" disabled={!canEdit || intakeSaving} id="phone" onChange={(event) => update('phone', event.target.value)} placeholder="Not entered" type="tel" value={values.phone}/></label>
        <label className="app-job-context-field job-shell-email" htmlFor="email"><span>Email</span><input aria-invalid={fieldErrors.email ? true : undefined} autoComplete="email" disabled={!canEdit || intakeSaving} id="email" onChange={(event) => update('email', event.target.value)} placeholder="Not entered" title={fieldErrors.email || undefined} type="email" value={values.email}/></label>
        <label className="app-job-context-field job-shell-hours" htmlFor="shopHours"><span>Shop Hours</span><input aria-invalid={fieldErrors.shopHours ? true : undefined} disabled={!canEdit || intakeSaving} id="shopHours" onBlur={()=>{if(hoursDraft?.trim())setHoursDraft(null);}} min="0" onChange={(event) => update('shopHours', event.target.value)} step="0.25" type="number" value={effectiveShopHours}/></label>
        <label className="app-job-context-field job-shell-fulfillment" htmlFor="fulfillmentPlan"><span>Fulfillment Plan</span><span className="job-shell-fulfillment-controls"><select disabled={!canEdit || intakeSaving} id="fulfillmentPlan" onChange={(event) => update('fulfillmentPlan', event.target.value)} value={values.fulfillmentPlan}><option value="">Not selected</option><option value="Delivery">Delivery</option><option value="Customer Pickup">Customer Pickup</option></select>{values.fulfillmentPlan === 'Delivery' ? <DateOnlyPicker ariaLabel="Delivery Date" disabled={!canEdit || intakeSaving} id="deliveryDate" onChange={(value)=>update('deliveryDate',value)} value={values.deliveryDate}/> : null}{values.fulfillmentPlan === 'Customer Pickup' ? <DateOnlyPicker ariaLabel="Customer Pickup Date" disabled={!canEdit || intakeSaving} id="customerPickupDate" onChange={(value)=>update('customerPickupDate',value)} value={values.customerPickupDate}/> : null}</span></label>
        <label className="app-job-context-field job-shell-shop-date" htmlFor="shopDate"><span>{productionAllocated?'Production dates in Calendar':'Shop Date'}</span><DateOnlyPicker ariaLabel="Shop Date" capacity={shopDateCapacity} disabled={pilot || !canEdit || intakeSaving || productionAllocated} id="shopDate" onChange={(value)=>update('shopDate',value)} value={values.shopDate}/></label>
        <label className="app-job-context-field job-shell-po" htmlFor="poNumbers"><span>PO Number(s)</span><input aria-describedby={fieldErrors.poNumbers ? 'poNumbers-error' : undefined} aria-invalid={fieldErrors.poNumbers ? true : undefined} disabled={!canEdit || intakeSaving} id="poNumbers" inputMode="numeric" onChange={(event) => { setPendingPoNumber(event.target.value); setFieldErrors((current) => ({ ...current, poNumbers: '' })); setMessage(null); }} placeholder="Optional · comma separated" title={fieldErrors.poNumbers || undefined} value={pendingPoNumber}/></label>
        <label className="app-job-context-field job-shell-notes" htmlFor="notes"><span>Job Notes</span><textarea disabled={!canEdit || intakeSaving} id="notes" onChange={(event) => update('notes', event.target.value)} placeholder="Job notes" rows={1} value={values.notes}/></label>
      </div>}
    /> : null}
    <JobEditorWorkspaceFrame inAppShell={inAppShell}>
    <JobEditorSurface inAppShell={inAppShell}>
      {!inAppShell ? (
      <div className="flex flex-wrap items-start justify-between gap-3 border-b border-slate-200 pb-4 dark:border-slate-700">
        <div>
          <p className="text-xs font-bold uppercase tracking-widest text-slate-500 dark:text-slate-400">Current Job</p>
          <h1 className="mt-1 text-2xl font-semibold sm:text-3xl">{visibleIdentifier}</h1>
          <p className="mt-1 text-sm text-slate-600 dark:text-slate-300">
            {lifecycleStage} · {job ? `Revision ${job.revision}` : 'Not saved yet'}
          </p>
        </div>
        <span className="rounded-full bg-amber-100 px-3 py-1 text-sm font-bold text-amber-900 dark:bg-amber-950 dark:text-amber-100">
          {canEdit ? lifecycleStage : `${lifecycleStage} · Read only`}
        </span>
      </div>
      ) : null}

      {!canEdit ? <p className="mt-4 rounded-xl bg-sky-50 p-3 text-sm text-sky-900 dark:bg-sky-950 dark:text-sky-100">You have jobs = view access. This draft is read-only.</p> : null}
      {transferReview ? <section className="mt-4 rounded-xl border border-sky-200 bg-sky-50 p-4 text-sm text-sky-950 dark:border-sky-900 dark:bg-sky-950 dark:text-sky-100" aria-labelledby="legacy-transfer-review-heading">
        <h2 className="font-bold" id="legacy-transfer-review-heading">Imported legacy job — review before saving</h2>
        <p className="mt-2">{transferReview.primaryIdentifier.label}: <strong>{transferReview.primaryIdentifier.value}</strong></p>
        <p>Source saved: {transferReview.sourceSavedAt} · Exported: {transferReview.exportedAt}</p>
        <p className="mt-2">No native job, UUID, revision, or new DoorGo reference exists until you select Save as Native Job.</p>
        <p>The legacy source must be archived manually only after the saved native job is reopened and verified.</p>
        <LegacyTransferEvidenceSummary blockers={transferReview.blockers} unsupportedFields={transferReview.unsupportedFields} warnings={transferReview.warnings}/>
      </section> : null}
      {!inAppShell ? <p className="job-confirmation-note mt-1.5 flex min-h-7 items-center rounded bg-slate-100 px-2 text-[11px] text-slate-700 dark:bg-slate-800 dark:text-slate-200"><span aria-hidden="true" className="mr-1.5 font-bold text-sky-700">i</span>Confirmation requires at least one valid active door line. Saving or confirming does not schedule production or create fulfillment or Calendar records.</p> : null}

      {!hasValidActiveDoorLine(lines) ? <p className="mt-1 text-[11px] text-slate-500">Add a valid active line before confirming.</p> : null}

      <div data-mobile-expanded={inAppShell ? jobDetailsOpen : true} className="job-operational-strip mt-1 grid gap-1.5">
        {job&&fulfillmentFamily?.orders.length?<section className="rounded-md border border-slate-200 px-2 py-1.5 text-xs" aria-label="Order family"><strong>Order family {fulfillmentFamily.familyKey}</strong><span className="ml-2">Actual orders: {fulfillmentFamily.orders.join(', ')}</span></section>:null}
        <section aria-label="Job header validation">
          {fieldErrors.bizTrackSalesOrder && !earlySalesOrderError ? <p className="text-sm text-rose-700" role="alert">Sales Order Number: {fieldErrors.bizTrackSalesOrder}</p> : null}
          {fieldErrors.email ? <p className="text-sm text-rose-700" role="alert">Email: {fieldErrors.email}</p> : null}
          {inAppShell && fieldErrors.customer ? <p className="mt-2 text-sm text-rose-700" role="alert">Customer: {fieldErrors.customer}</p> : null}
          {inAppShell && fieldErrors.siteAddress ? <p className="mt-2 text-sm text-rose-700" role="alert">Site / Address: {fieldErrors.siteAddress}</p> : null}
        </section>

        {!inAppShell ? <section className="job-production-strip rounded-md border border-slate-200 p-1.5 dark:border-slate-700" aria-label="Production Setup"><div className="job-production-fields grid gap-1.5 md:grid-cols-3 xl:grid-cols-5"><Field error={fieldErrors.shopHours} label={`Shop Hours${effectiveShopHoursSource ? ` · ${effectiveShopHoursSource}` : ''}`} name="shopHours"><input className={inputClass} disabled={!canEdit || intakeSaving} id="shopHours" onBlur={()=>{if(hoursDraft?.trim())setHoursDraft(null);}} min="0" onChange={(event) => update('shopHours', event.target.value)} step="0.25" type="number" value={effectiveShopHours}/></Field><Field label="Fulfillment Plan" name="fulfillmentPlan"><select className={inputClass} disabled={!canEdit || intakeSaving} id="fulfillmentPlan" onChange={(event) => update('fulfillmentPlan', event.target.value)} value={values.fulfillmentPlan}><option value="">Not selected</option><option value="Delivery">Delivery</option><option value="Customer Pickup">Customer Pickup</option></select></Field>{values.fulfillmentPlan === 'Delivery' ? <Field label="Delivery Date" name="deliveryDate"><DateOnlyPicker ariaLabel="Delivery Date" className={inputClass} disabled={!canEdit || intakeSaving} id="deliveryDate" onChange={(value)=>update('deliveryDate',value)} value={values.deliveryDate}/></Field> : null}{values.fulfillmentPlan === 'Customer Pickup' ? <Field label="Customer Pickup Date" name="customerPickupDate"><DateOnlyPicker ariaLabel="Customer Pickup Date" className={inputClass} disabled={!canEdit || intakeSaving} id="customerPickupDate" onChange={(value)=>update('customerPickupDate',value)} value={values.customerPickupDate}/></Field> : null}<Field label="Shop Date" name="shopDate"><DateOnlyPicker ariaLabel="Shop Date" capacity={shopDateCapacity} className={inputClass} disabled={pilot || !canEdit || intakeSaving || productionAllocated} id="shopDate" onChange={(value)=>update('shopDate',value)} value={values.shopDate}/></Field></div></section> : null}

        {!inAppShell ? <div className="job-details-strip">
          <div className="job-po-numbers"><Field error={fieldErrors.poNumbers} label="PO Number(s)" name="poNumbers"><input aria-describedby={fieldErrors.poNumbers ? 'poNumbers-error' : undefined} className={inputClass} disabled={!canEdit || intakeSaving} id="poNumbers" inputMode="numeric" onChange={(event) => { setPendingPoNumber(event.target.value); setFieldErrors((current) => ({ ...current, poNumbers: '' })); setMessage(null); }} placeholder="Optional · separate multiple numbers with commas" value={pendingPoNumber}/></Field></div>
          <Field label="Job Notes" name="notes"><textarea className={`${inputClass} job-notes-compact resize-y`} disabled={!canEdit || intakeSaving} id="notes" onChange={(e) => update('notes', e.target.value)} placeholder="Job notes" rows={1} value={values.notes}/></Field>
        </div> : null}
      </div>

      <div className="mt-3"><DoorLineWorkspace validationIssues={lineIssues} validationTarget={validationTarget} onValidationTarget={issue=>setValidationTarget({token:++validationToken.current,issue})} shopTimeRates={shopTimeRates} onLineMutation={(mutation) => { pendingIntakeMutation.current = mutation; }} onPersistLines={transferReview ? undefined : persistIntakeLines} savePending={isPending || intakeSaving} lastSavedChange={lastIntakeChange} canEdit={canEdit} hingeColor={values.hingeColor} lifecycleStage={lifecycleStage} lines={lines} onChange={next=>{setLines(next);if(lineIssues.length)setLineIssues(doorLineIssues(next));}} onHingeColorChange={(value) => update('hingeColor', value)} onUnappliedChange={setHasUnappliedLineChanges}/></div>

      {!inAppShell && message ? <p className={`mt-5 rounded-xl p-3 text-sm ${message.kind === 'success' ? 'bg-emerald-50 text-emerald-900 dark:bg-emerald-950 dark:text-emerald-100' : 'bg-rose-50 text-rose-900 dark:bg-rose-950 dark:text-rose-100'}`} role="status">{message.text}</p> : null}
      {!inAppShell ? <div className="job-editor-actions flex flex-wrap gap-1 border-t border-slate-200 py-1.5">{bottomActions}</div> : null}

    </JobEditorSurface>
      {!inAppShell ? <JobArchiveControl
        onArchive={archiveDraftJobAction}
        onNavigate={(path) => router.push(path)}
        target={jobArchiveTarget(job, canEdit)}
      /> : null}
    </JobEditorWorkspaceFrame>
    {inAppShell ? <ContextBottomBar label="Job actions" status={<span className={message?.kind === 'error' ? 'text-rose-700' : undefined}>{bottomStatus}</span>} context="Confirmation requires one valid active door line · saving does not schedule production" actions={bottomActions}/> : null}
      <ManualHoursIndicator calculated={input.productionCalculatedHours} adjustment={input.productionAdjustment}/>
      {hourReview?<ProductionHoursConfirmation jobId={job!.internalJobId} {...hourReview} onCancel={()=>{setHourReview(null);hourResolution.current?.(null);}} onConfirm={model=>{setHourReview(null);hourResolution.current?.(model);}}/>:null}
    </>
  );
}
