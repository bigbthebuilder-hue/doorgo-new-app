import { sellingPrice } from './selling-price';
import { LEGACY_SHOP_TIME_RATES, type ShopTimeItem, type ShopTimeLineBreakdown, type ShopTimeRates } from './shop-time-rates';
import { combineDoorIds, canCombineDoorIds } from './individual-door-ids';
import { unitTBarControl, withUnitTBarControl } from './unit-tbar-contract';
import { usesInteriorBottomGap, gapUnderDoor } from './interior-ro-sizing';
import { isSlabOnly, SLAB_DRILLING } from './slab-only-contract';
import { intakeChange } from './mobile-intake';
import { customSlabAxis, hasCustomSlabAxis, slabAxisInput, SLAB_SIZING_MODES } from './slab-sizing-contract';
import { normalizeConstruction, validConstruction, sillChoice } from './construction-contract';
import {
  JobIntakeFailure,
  type DoorLineInput,
  type DoorLineMode,
  type JobHeaderInput,
  type NativeDoorLine,
} from './job-intake-types';
import { customDoubleDoorSlabs, validateDoubleDoorSizing } from './double-door-sizing-contract';
import { SHOP_DIMENSION_FORMAT_HELP, parseStoredShopDimension } from './dimension-contract';
import { isGlassConfiguration, normalizeGlassDomainFields } from './glass-geometry-contract';
import { calculateNonGlassFrameCut } from './non-glass-frame-cut-contract';
import { usesCustomRo } from './custom-ro-contract';
import { normalizeHingeType } from './hinge-contract';
import { parseGlassUnitConfiguration, totalSidelightCount } from './glass-unit-composition-contract';
import { hasDoubleDoorCore, normalizeDoubleDoorAstragal } from './double-door-astragal-contract';

export const INTERIOR_WIDTHS = [
  `1'6"`, `2'0"`, `2'2"`, `2'4"`, `2'6"`, `2'8"`, `2'10"`, `3'0"`,
  `1'2"`, `1'4"`, `1'8"`, `1'10"`, `3'6"`, `4'0"`,
] as const;
export const EXTERIOR_WIDTHS = [
  `2'0"`, `2'4"`, `2'6"`, `2'8"`, `2'10"`, `3'0"`, `3'6"`, `4'0"`,
] as const;
export const DOOR_HEIGHTS = [`6'8"`, `7'0"`, `8'0"`] as const;
export const JAMB_WIDTHS = [`4-9/16"`, `4-13/16"`, `6-9/16"`, `7-1/4"`, `8-7/8"`] as const;

export const INTERIOR_ONLY_STOCK_JAMB = '4-13/16"';

export function jambWidthChoices(mode: DoorLineMode): readonly string[] {
  return mode === 'Interior' ? JAMB_WIDTHS : JAMB_WIDTHS.filter(width => width !== INTERIOR_ONLY_STOCK_JAMB);
}
export const J2A_CONFIGS = {
  Interior: ['D', 'DD', 'PKT', 'B.P.'],
  Exterior: ['D', 'DD'],
} as const;
export const J2B_CONFIGS = ['SD', 'DS', 'SDS', 'SDDS', 'T/D', 'T/DD', 'T/SD', 'T/DS', 'T/SDS', 'T/SDDS'] as const;
export const PKT_PREPS = ['Round Weiser', 'Reg Emtek', 'LRG Emtek'] as const;
export const CONFIRMED_JOB_LINE_MESSAGE = 'A Confirmed Job must keep at least one valid active door line. Return the job to Draft or add another valid line first.';

type CoreDoorLine = Omit<NativeDoorLine,
  'lineId' | 'lineIndex' | 'lineStatus' | 'createdAt' | 'updatedAt' |
  'createdByUserId' | 'updatedByUserId'
>;

export type DoorLineValidation =
  | { ok: true; value: CoreDoorLine }
  | { ok: false; message: string; fieldErrors: Record<string, string> };

function text(value: unknown): string | null {
  if (value === null || value === undefined) return null;
  const trimmed = String(value).trim();
  return trimmed || null;
}

export function parseDoorInches(value: unknown): number {
  let source = String(value ?? '').trim().replace(/inches|inch|in/gi, '').replace(/["″]/g, '');
  if (!source) return Number.NaN;
  let feet = 0;
  if (source.includes("'")) {
    const parts = source.split("'");
    if (parts.length !== 2 || !/^\d+$/.test(parts[0].trim())) return Number.NaN;
    feet = Number(parts[0].trim()) * 12;
    source = parts[1].trim();
  }
  const pieces = source.replace(/-/g, ' ').split(/\s+/).filter(Boolean);
  let inches = 0;
  for (const piece of pieces) {
    if (/^\d+\/\d+$/.test(piece)) {
      const [numerator, denominator] = piece.split('/').map(Number);
      if (!denominator) return Number.NaN;
      inches += numerator / denominator;
    } else if (/^\d+(?:\.\d+)?$/.test(piece)) {
      inches += Number(piece);
    } else {
      return Number.NaN;
    }
  }
  return feet + inches;
}

export function prepChoices(mode: DoorLineMode, config: string): readonly string[] {
  if (mode === 'Exterior') return hasDoubleDoorCore(config) ? ['NO', 'STD', 'SINGLE', 'MULTI'] : ['STD', 'SINGLE', 'MULTI'];
  if (config === 'D') return ['YES', 'NO'];
  if (config === 'DD') return ['NO', 'BOTH'];
  if (config === 'PKT') return PKT_PREPS;
  if (config === 'B.P.') return ['NO', 'HALF'];
  return [];
}

export function prepAfterHeightChange(
  mode: DoorLineMode,
  config: string,
  currentPrep: unknown,
  nextHeight: unknown,
  source: unknown = 'manual',
): string {
  const choices = prepChoices(mode, config);
  const current = String(currentPrep ?? '');
  // Missing provenance is historical/manual, never permission to reinterpret a saved choice.
  if (source !== 'automatic') return current;
  if (hasDoubleDoorCore(config) && current === 'NO') return 'NO';
  if (mode === 'Exterior') {
    const height = parseStoredShopDimension(nextHeight);
    return height.ok && Math.abs(height.inches - 96) < 0.001 ? 'MULTI' : 'STD';
  }
  return choices.includes(current) ? current : (choices[0] ?? '');
}

export function defaultDoorLine(mode: DoorLineMode = 'Exterior'): DoorLineInput {
  return {
    mode,
    doorType: '',
    config: 'D',
    width: mode === 'Exterior' ? `3'0"` : `2'6"`,
    height: `6'8"`,
    customSlab: 'No', customSlabWidth: '', customSlabHeight: '',
    hand: 'LH', prep: mode === 'Exterior' ? 'STD' : 'YES', prepSource: 'automatic',
    jambWidth: mode === 'Exterior' ? `6-9/16"` : `4-9/16"`,
    jambType: 'Primed', sill: mode === 'Interior' ? 'NONE' : 'STD',
    weatherstrip: mode === 'Exterior' ? 'WHT' : '',
    hingeType: mode === 'Exterior' ? 'BB' : 'REG',
    notes: '', qty: 1, material: mode === 'Exterior' ? 'fiberglass' : 'wood',
    doorThickness: '', ripJamb: '', roWidth: '', roHeight: '',
    glass: '', glassCalcStatus: 'Ready', glassWorkorderDetail: '',
    glassWarnings: [], glassBlockers: [], glassOverride: null,
    glassUnits: [], glassCalc: null, vendorCopyText: '',
    sidelightType: 'Glass', sidelightGlass: '', transomGlass: '',
    sidelightMeasurementLeft: '', sidelightMeasurementRight: '',
    panelSidelightWidth: '', panelSidelights: [], sidelightSpecifications: [],
    transomTBarSize: null, transomGlassTypeCode: null, transomCustomGlassDescription: null,
    construction: 'standard', doubleDoorAstragal: null, doubleDoorSizing: null,
    // No preference until glass is initialized; saved explicit false remains meaningful.
    includeDiagramOnWorkOrder: undefined,
  };
}

export function normalizeDoorLineInput(input: DoorLineInput): DoorLineValidation {
  if(input.dimensionReview)return {ok:false,message:'Review the highlighted sizing condition.',fieldErrors:{roWidth:input.dimensionReview}};
  if (input.unitTBarControl) input = withUnitTBarControl(input);
  const mode = text(input.mode) as DoorLineMode | null;
  const submittedConfig = text(input.config);
  const parsedConfig = mode === 'Exterior' ? parseGlassUnitConfiguration(submittedConfig) : null;
  const config = parsedConfig?.ok ? parsedConfig.canonicalConfig : submittedConfig;
  const width = text(input.width);
  const height = text(input.height);
  const errors: Record<string, string> = {};
  const price = sellingPrice(input.sellingPrice);
  if (price.ok === false) errors.sellingPrice = price.message;
  const slabOnly = isSlabOnly(input);
  const bottomGap = gapUnderDoor(input.gapUnderDoor);
  if (usesInteriorBottomGap(input) && !bottomGap.ok) errors.gapUnderDoor = 'Enter a valid Gap Under Door in inches.';
  if (input.supplyType !== undefined && !['prehung', 'slab-only'].includes(String(input.supplyType))) errors.supplyType = 'Choose a supply type.';
  if (slabOnly && mode === 'Exterior' && config && isGlassConfiguration(config)) errors.config = 'Choose D or DD for replacement slabs; framed sidelights and transoms require a complete door.';
  if (!slabOnly && !validConstruction(input.construction)) errors.construction = 'Choose a Sill: STD, DARK, LOW-PRO, NONE, or J-4-S.';
  const sizingError = validateDoubleDoorSizing({ ...input, config: config ?? undefined });
  if (sizingError) errors.doubleDoorSizing = sizingError;
  const patio = input.doubleDoorSizing?.kind === 'patio';

  if (mode !== 'Interior' && mode !== 'Exterior') errors.mode = 'Choose Interior or Exterior.';
  const supported = mode && config
    ? (J2A_CONFIGS[mode] as readonly string[]).includes(config) || (mode === 'Exterior' && isGlassConfiguration(config))
    : false;
  if (!config) errors.config = 'Choose a configuration.';
  else if (!supported) errors.config = 'That configuration is not available for the selected mode.';
  const allowedWidths = mode === 'Interior' ? INTERIOR_WIDTHS : EXTERIOR_WIDTHS;
  if (!width || !(allowedWidths as readonly string[]).includes(width)) errors.width = 'Choose an available slab width for this mode.';
  if (!height || !(DOOR_HEIGHTS as readonly string[]).includes(height)) errors.height = 'Choose an available slab height.';

  if (input.individualDoorIds !== undefined && (!Array.isArray(input.individualDoorIds) || input.individualDoorIds.length > 500 || input.individualDoorIds.some((id) => typeof id !== 'string'))) errors.individualDoorIds = 'Use at most 500 individual Door IDs.';
  const quantity = Number(input.qty);
  if (!Number.isInteger(quantity) || quantity <= 0) errors.qty = 'Quantity must be a positive whole number.';

  const noJamb = mode === 'Interior' && (config === 'PKT' || config === 'B.P.');
  const material = mode === 'Interior' ? 'wood' : (text(input.material)?.toLowerCase() ?? 'fiberglass');
  if (mode === 'Exterior' && !['fiberglass', 'wood'].includes(material)) errors.material = 'Choose Fiberglass or Wood.';

  let customSlab = text(input.customSlab) ?? 'No';
  if (patio) customSlab = 'No';
  if (['CustomWidth', 'CustomHeight'].includes(customSlab) && hasDoubleDoorCore(config)) errors.customSlab = 'Use Custom DD active width, inactive width, and shared height.';
  if (customSlab === 'Yes') customSlab = 'WoodCustom';
  if (noJamb && !slabOnly) customSlab = 'No';
  if (!(SLAB_SIZING_MODES as readonly string[]).includes(customSlab)) errors.customSlab = 'Choose Standard sizing, Custom Slab, or Fit to RO.';
  if (hasCustomSlabAxis({ customSlab }) && !hasDoubleDoorCore(config)) {
    if (material !== 'wood') errors.customSlab = 'Custom slab dimensions are available for Wood only.';
    if (customSlabAxis({ customSlab }, 'width') && !parseStoredShopDimension(input.customSlabWidth).ok) errors.customSlabWidth = text(input.customSlabWidth) ? `Enter a valid actual slab width. ${SHOP_DIMENSION_FORMAT_HELP}` : 'Actual slab width is required.';
    if (customSlabAxis({ customSlab }, 'height') && !parseStoredShopDimension(input.customSlabHeight).ok) errors.customSlabHeight = text(input.customSlabHeight) ? `Enter a valid actual slab height. ${SHOP_DIMENSION_FORMAT_HELP}` : 'Actual slab height is required.';
  }

  const allowedPreps = mode && config ? prepChoices(mode, config) : [];
  let prep = text(input.prep);
  if (prep === 'Round') prep = 'Round Weiser';
  if (!slabOnly && !patio && mode && config && height) prep = prepAfterHeightChange(mode, config, prep, height, input.prepSource);
  if (!(slabOnly && (prep === null || prep === 'MTM')) && (!prep || !allowedPreps.includes(prep))) errors.prep = 'Choose an available prep option.';

  const hand = noJamb && !slabOnly ? null : text(input.hand);
  const slabDrilling = slabOnly && prep === 'MTM' ? text(input.slabDrilling) : null;
  if (slabDrilling && (!SLAB_DRILLING.includes(slabDrilling as typeof SLAB_DRILLING[number]) || !allowedPreps.includes(slabDrilling))) errors.slabDrilling = 'Choose an applicable drilling option.';
  const handOptions = mode === 'Exterior' ? ['LH', 'RH', 'LHOUT', 'RHOUT']
    : [...(config === 'DD' ? [null] : []), 'LH', 'RH', ...(normalizeConstruction(input.construction) === 'low-profile-quarter-sill' ? ['LHOUT', 'RHOUT'] : [])];
  if ((!noJamb || slabOnly) && !(slabOnly && hand === null) && !handOptions.includes(hand)) errors.hand = 'Choose an available swing.';

  const jambWidth = noJamb && !slabOnly ? null : text(input.jambWidth);
  const ripJamb = noJamb && !slabOnly ? null : (String(input.ripJamb ?? '').trim().toLowerCase() === 'yes' ? 'Yes' : null);
  if (!slabOnly && !noJamb && (!jambWidth || jambWidth === 'None')) errors.jambWidth = 'Choose or enter a jamb width.';
  if (!slabOnly && !noJamb && (jambWidth === 'RIP' || (ripJamb === 'Yes' && !(parseDoorInches(jambWidth) > 0)))) {
    errors.jambWidth = 'Enter the completed RIP jamb size before saving.';
  }
  if (!slabOnly && !noJamb && !text(input.jambType)) errors.jambType = 'Choose a jamb type.';
  const hingeType = normalizeHingeType(mode, config, input.hingeType);
  if (!slabOnly && hingeType.ok === false) errors.hingeType = hingeType.message;

  let roHeight = patio ? null : text(input.roHeight);
  if (!slabOnly && config === 'B.P.' && roHeight && height) {
    const finishedOpening = parseDoorInches(roHeight);
    const slabHeight = parseDoorInches(height);
    if (!Number.isFinite(finishedOpening)) errors.roHeight = 'Enter a valid Finished Opening height.';
    else if (finishedOpening - 2.75 >= slabHeight - 0.001) roHeight = null;
  }

  const glassDomain = mode === 'Exterior' && config && isGlassConfiguration(config)
    ? normalizeGlassDomainFields(input)
    : null;
  if (glassDomain?.glassCalcStatus === 'Blocked' || glassDomain?.glassCalcStatus === 'Unsupported') {
    errors.glass = glassDomain.glassBlockers.map((entry) => entry.message).join(' ');
  }

  const sizingInput = { ...input, material, customSlab, config: config ?? undefined };
  if (!slabOnly && usesCustomRo(sizingInput)) {
    for (const blocker of calculateNonGlassFrameCut(sizingInput).blockers) {
      errors[blocker.field ?? 'customSlab'] = blocker.message;
    }
  }
  if (Object.keys(errors).length) return { ok: false, message: 'Review the highlighted door-line fields.', fieldErrors: errors };

  return {
    ok: true,
    value: {
      supplyType: slabOnly ? 'slab-only' : 'prehung', slabDrilling,
      slabPreparation: input.slabPreparation ? { hand: text(input.slabPreparation.hand), prep: text(input.slabPreparation.prep), slabDrilling: text(input.slabPreparation.slabDrilling) } : null,
      framePreparation: input.framePreparation ? { hand: text(input.framePreparation.hand), prep: text(input.framePreparation.prep), prepSource: input.framePreparation.prepSource === 'automatic' ? 'automatic' : 'manual' } : null,
      construction: noJamb && !slabOnly ? 'standard' : normalizeConstruction(input.construction),
      mode: mode as DoorLineMode,
      doorType: text(input.doorType), config: config as string, width: width as string, height: height as string,
      gapUnderDoor: bottomGap.ok ? bottomGap.formatted : text(input.gapUnderDoor),
      customSlab, customSlabWidth: customSlabAxis({ customSlab }, 'width') ? text(input.customSlabWidth) : null,
      customSlabHeight: customSlabAxis({ customSlab }, 'height') ? text(input.customSlabHeight) : null,
      intakeChange: intakeChange(input.intakeChange),
      unitTBarControl: input.unitTBarControl || isGlassConfiguration(input.config) ? unitTBarControl(input) : null,
      hand, prep, prepSource: input.prepSource === 'automatic' ? 'automatic' : 'manual', glass: null, jambWidth, ripJamb,
      jambType: noJamb && !slabOnly ? null : text(input.jambType),
      // Keep legacy standard text until staff explicitly select a replacement.
      // Presentation uses sillChoice; only construction can select special geometry.
      sill: noJamb && !slabOnly ? null : normalizeConstruction(input.construction) === 'standard' ? text(input.sill) ?? 'STD' : sillChoice(input),
      weatherstrip: mode === 'Interior' ? null : text(input.weatherstrip),
      hingeType: slabOnly ? text(input.hingeType) : hingeType.ok ? hingeType.value : null, notes: text(input.notes), individualDoorIds: Array.isArray(input.individualDoorIds) ? [...input.individualDoorIds] : [], doorId: text(input.doorId), productCode: typeof input.productCode === 'string' ? input.productCode || null : null, sellingPrice: price.ok ? price.value : null, sellingPriceExpected: input.sellingPriceExpected ?? null, doorSlabSku: typeof input.doorSlabSku === 'string' ? input.doorSlabSku || null : null, qty: quantity,
      roWidth: !slabOnly && (noJamb || patio) ? null : text(input.roWidth), roHeight: !slabOnly && config === 'PKT' ? null : roHeight,
      material, doorThickness: text(input.doorThickness),
      doubleDoorSizing: input.doubleDoorSizing ? structuredClone(input.doubleDoorSizing) : null,
      doubleDoorAstragal: hasDoubleDoorCore(config) ? normalizeDoubleDoorAstragal(input.doubleDoorAstragal) : null,
      includeDiagramOnWorkOrder: Boolean(mode === 'Exterior' && config && isGlassConfiguration(config) && input.includeDiagramOnWorkOrder !== false),
      ...(glassDomain ?? {
        glassCalcStatus: 'Ready' as const, glassWorkorderDetail: null, glassWarnings: [], glassBlockers: [],
        glassOverride: null, glassUnits: [], glassCalc: hasDoubleDoorCore(config) ? { doubleDoorAstragal: normalizeDoubleDoorAstragal(input.doubleDoorAstragal), ...(input.doubleDoorSizing ? { doubleDoorSizing: structuredClone(input.doubleDoorSizing) } : {}) } : null, vendorCopyText: null, sidelightType: null,
        sidelightGlass: null, transomGlass: null, sidelightMeasurementLeft: null,
        sidelightMeasurementRight: null, panelSidelightWidth: null, panelSidelights: [], sidelightSpecifications: [],
        transomTBarSize: null, transomGlassTypeCode: null, transomCustomGlassDescription: null,
      }),
    },
  };
}

export function hasValidActiveDoorLine(lines: DoorLineInput[]): boolean {
  return lines.some((line) => (line.lineStatus ?? 'Active') === 'Active' && normalizeDoorLineInput(line).ok);
}

export function assertConfirmedJobActiveLineInvariant(lifecycleStage: unknown, lines: DoorLineInput[]): void {
  if (lifecycleStage === 'Confirmed Job' && !hasValidActiveDoorLine(lines)) {
    throw new JobIntakeFailure('validation_failed', CONFIRMED_JOB_LINE_MESSAGE, { lines: CONFIRMED_JOB_LINE_MESSAGE });
  }
}

export function isValidActiveDoorLine(line: DoorLineInput): boolean {
  return normalizeDoorLineInput(line).ok;
}

/** Shared J2 consumer for the authoritative non-glass frame/cut domain result. */
export function calculateJ2NonGlassFrameCut(line: NativeDoorLine) {
  return calculateNonGlassFrameCut(line);
}

const INTERIOR_SHOP_TIME_ITEMS: Readonly<Partial<Record<string, ShopTimeItem>>> = {
  D: 'interiorSingle', DD: 'interiorDouble', PKT: 'pocket', 'B.P.': 'bypass',
};

export function calculateShopTimeBreakdown(
  lines: DoorLineInput[],
  rates: ShopTimeRates = LEGACY_SHOP_TIME_RATES,
): {
  shopHours: number | null;
  shopHoursSource: 'Estimated' | 'Estimate incomplete' | null;
  unknown: string[];
  breakdown: ShopTimeLineBreakdown[];
} {
  const breakdown: ShopTimeLineBreakdown[] = [];
  const unknown: string[] = [];
  const active = lines.filter(line => (line.lineStatus ?? 'Active') === 'Active');

  active.forEach((line, index) => {
    const mode = String(line.mode ?? '').trim();
    const config = String(line.config ?? '').trim();
    const slabOnly = isSlabOnly(line);
    const composition = !slabOnly && mode === 'Exterior' ? parseGlassUnitConfiguration(config) : null;
    const exterior = composition?.ok ? composition.value : null;
    const baseItem = mode === 'Interior'
      ? (slabOnly ? 'slabOnlyInterior' : INTERIOR_SHOP_TIME_ITEMS[config])
      : slabOnly && mode === 'Exterior' ? 'slabOnlyExterior'
      : exterior ? (exterior.door === 'DD' ? 'exteriorDouble' : 'exteriorSingle') : undefined;

    if (!baseItem || !Object.hasOwn(rates, baseItem)) {
      unknown.push(`Line ${index + 1}: ${mode || 'Unknown mode'} ${config || 'Unknown configuration'}`);
      return;
    }

    const components: ShopTimeLineBreakdown['components'] = [];
    const add = (item: ShopTimeItem, count = 1) => {
      components.push({ item, count, minutes: rates[item] * count });
    };
    add(baseItem);
    // Reuse stored shop dimensions; custom slab height takes precedence over the preset.
    // Quantity is applied below, once, after counting the leaves in each unit.
    const doorHeight = parseStoredShopDimension(line.customSlab === 'RO' ? calculateNonGlassFrameCut(line).values?.finalSlabHeight.inches : customDoubleDoorSlabs(line.doubleDoorSizing)?.height ?? slabAxisInput(line, 'height'));
    if (doorHeight.ok && doorHeight.inches === 96 && String(line.doorType ?? '').trim().toLowerCase() !== 'frame only') {
      add('eightFootDoor', hasDoubleDoorCore(config) || config === 'B.P.' ? 2 : 1);
    }
    if (exterior) {
      const sides = totalSidelightCount(exterior);
      if (sides > 0) add('firstSidelight');
      if (sides > 1) add('additionalSidelight', sides - 1);
      if (exterior.hasTransom) add(sides ? 'transomWithSidelights' : 'transom');
    }
    const prep = String(line.prep ?? '').toUpperCase();
    if (slabOnly) {
      const drilling = prep === 'MTM' ? String(line.slabDrilling ?? '').toUpperCase() : prep;
      if (drilling === 'MULTI') add('slabOnlyMultipoint');
    } else {
      if (prep === 'MULTI') add(exterior?.door === 'DD' ? 'multipointDouble' : 'multipointSingle');
      if (exterior && prep === 'STD' && rates.doubleDrill) add('doubleDrill');
      if (exterior && prep === 'SINGLE' && rates.singleDrill) add('singleDrill');
      if (line.customSlab === 'RO' && config === 'D') add('cutToRoSingle');
      if (line.customSlab === 'RO' && config === 'DD') add('cutToRoDouble');
      if (String(line.ripJamb ?? '').toLowerCase() === 'yes') add('ripJamb');
    }
    const quantity = Math.max(1, Number(line.qty) || 1);
    const minutes = components.reduce((sum, component) => sum + component.minutes, 0) * quantity;
    breakdown.push({ lineNumber: index + 1, quantity, components, minutes });
  });

  if (unknown.length) return { shopHours: null, shopHoursSource: 'Estimate incomplete', unknown, breakdown };
  if (!active.length) return { shopHours: null, shopHoursSource: null, unknown, breakdown };
  const minutes = breakdown.reduce((sum, line) => sum + line.minutes, 0);
  return { shopHours: Math.round(minutes / 15) / 4, shopHoursSource: 'Estimated', unknown, breakdown };
}

export function calculateJ2AShopHours(lines: DoorLineInput[], rates?: ShopTimeRates) {
  const { shopHours, shopHoursSource, unknown } = calculateShopTimeBreakdown(lines, rates);
  return { shopHours, shopHoursSource, unknown };
}

export function withEffectiveShopHours<T extends JobHeaderInput>(
  input: T,
  lines: DoorLineInput[],
  rates?: ShopTimeRates,
): T & { shopHours: number | null; shopHoursSource: string | null } {
  const estimate=calculateJ2AShopHours(lines,rates);
  if(typeof input.productionAdjustment==='number' && Number.isFinite(input.productionAdjustment) && estimate.shopHours!==null){
    const total=Math.round((estimate.shopHours+input.productionAdjustment)*100)/100;
    return {...input,shopHours:total,shopHoursSource:input.productionAdjustment===0?'Estimated':'Manual',productionCalculatedHours:estimate.shopHours};
  }
  const manual = String(input.shopHoursSource ?? '').trim() === 'Manual';
  const manualHours=input.shopHours===null||input.shopHours===undefined||String(input.shopHours).trim()===''?null:Number(input.shopHours);
  if(manual&&Number.isFinite(manualHours)&&manualHours!==null&&manualHours>=0)return {...input,shopHours:manualHours,shopHoursSource:'Manual',productionCalculatedHours:estimate.shopHours};
  return {...input,shopHours:estimate.shopHours,shopHoursSource:estimate.shopHoursSource,productionCalculatedHours:estimate.shopHours};
}

const DEPLOYED_MERGE_FIELDS = [
  'mode', 'doorType', 'config', 'width', 'height', 'customSlab', 'customSlabWidth',
  'customSlabHeight', 'hand', 'prep', 'glass', 'jambWidth', 'ripJamb', 'jambType',
  'sill', 'weatherstrip', 'hingeType', 'notes', 'roWidth', 'roHeight', 'material',
  'doorThickness', 'glassCalcStatus', 'glassWorkorderDetail', 'glassWarnings',
  'vendorCopyText', 'sidelightType', 'sidelightGlass', 'transomGlass',
  'sidelightMeasurementLeft', 'sidelightMeasurementRight', 'panelSidelightWidth',
  'sidelightSpecifications', 'transomTBarSize', 'transomGlassTypeCode', 'transomCustomGlassDescription', 'doubleDoorAstragal',
] as const;

export function doorLineEquivalenceKey(line: DoorLineInput): string {
  const comparable: Record<string, string> = {};
  for (const field of DEPLOYED_MERGE_FIELDS) comparable[field] = typeof line[field] === 'object' && line[field] !== null ? JSON.stringify(line[field]) : String(line[field] ?? '').trim();
  const parsedConfig = parseGlassUnitConfiguration(line.config);
  if (parsedConfig.ok) comparable.config = parsedConfig.canonicalConfig;
  const bottomGap = gapUnderDoor(line.gapUnderDoor);
  return JSON.stringify({
    ...comparable,
    gapUnderDoor: bottomGap.ok ? bottomGap.formatted : String(line.gapUnderDoor ?? ''),
    supplyType: line.supplyType ?? 'prehung', slabDrilling: line.slabDrilling ?? '', framePreparation: line.framePreparation ?? null, slabPreparation: line.slabPreparation ?? null,
    unitTBarControl: unitTBarControl(line),
    prepSource: line.prepSource === 'automatic' ? 'automatic' : 'manual',
    sellingPrice: (() => { const price = sellingPrice(line.sellingPrice); return price.ok ? price.value : String(line.sellingPrice); })(),
    productCode: line.productCode ?? '',
    doorSlabSku: line.doorSlabSku ?? '',
    construction: normalizeConstruction(line.construction),
    glassWarnings: JSON.stringify(line.glassWarnings ?? []),
    glassBlockers: JSON.stringify(line.glassBlockers ?? []),
    glassOverride: JSON.stringify(line.glassOverride ?? null),
    glassUnits: JSON.stringify(line.glassUnits ?? []),
    doubleDoorSizing: JSON.stringify(line.doubleDoorSizing ?? null),
    glassCalc: JSON.stringify(line.glassCalc ?? null),
    panelSidelights: JSON.stringify(line.panelSidelights ?? []),
  });
}

export function mergeEquivalentActiveLines<T extends DoorLineInput>(lines: readonly T[]): {
  lines: T[];
  mergedCount: number;
} {
  const result = lines.map((line) => structuredClone(line));
  const keepers = new Map<string, T>();
  let mergedCount = 0;
  for (const line of result.filter((item) => (item.lineStatus ?? 'Active') === 'Active').sort((a, b) => (a.lineIndex ?? 0) - (b.lineIndex ?? 0))) {
    const key = doorLineEquivalenceKey(line);
    const keeper = keepers.get(key);
    if (!keeper || !canCombineDoorIds(keeper, line)) keepers.set(key, line);
    else {
      keeper.individualDoorIds = combineDoorIds(keeper, line);
      keeper.doorId = null;
      keeper.qty = Number(keeper.qty) + Number(line.qty);
      keeper.includeDiagramOnWorkOrder = keeper.includeDiagramOnWorkOrder !== false || line.includeDiagramOnWorkOrder !== false;
      line.lineStatus = 'Merged';
      mergedCount += 1;
    }
  }
  return { lines: result, mergedCount };
}
