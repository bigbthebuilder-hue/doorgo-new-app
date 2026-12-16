import { resolvedDoubleDoorLeaves } from './double-door-sizing-contract';
import { formatShopDimension } from './dimension-contract';
import {
  automaticSidelightTBar,
  availableSidelightWidthForRo,
  calculateGlassGeometry,
  glassDoorCoreHeaderWidth,
  glassConfigurationTopology,
  isGlassConfiguration,
  normalizeSidelightType,
  normalizeGlassTypeCode,
  normalizeTBarSize,
  numericDimension,
  isGlassDimensionMidpoint,
  sidelightSpecificationType,
  slabFor,
  type GlassGeometryResult,
} from './glass-geometry-contract';
import { orderedGlassUnitComponents, parseGlassUnitConfiguration } from './glass-unit-composition-contract';
import type { DoorLineInput, GlassIssue, GlassTBarSize, SidelightSpecification } from './job-intake-types';

export type SidelightIdentity = { side: 'left' | 'right'; index: number };
export type GlassDimensionAuthority = { kind: 'roWidth' } | { kind: 'transomWidth' } | ({ kind: 'sidelightWidth' } & SidelightIdentity);
export type GlassCommittedEdit =
  | { kind: 'roWidth'; value: unknown }
  | { kind: 'roHeight'; value: unknown }
  | { kind: 'transomWidth'; value: unknown }
  | ({ kind: 'sidelightWidth'; value: unknown } & SidelightIdentity)
  | ({ kind: 'sidelightTBar'; value: unknown } & SidelightIdentity);

export type GlassDimensionReconciliation = {
  sourcePatch: Pick<DoorLineInput, 'roWidth' | 'roHeight' | 'sidelightSpecifications' | 'dimensionReview'>;
  calculatedGeometry: GlassGeometryResult;
  blockers: GlassIssue[];
  warnings: GlassIssue[];
  informationalNotices: GlassIssue[];
};

const issue = (code: string, message: string): GlassIssue => ({ code, message });
const rounded = (value: number) => Math.round(value * 16) / 16;
const samePosition = (left: SidelightIdentity, right: SidelightIdentity) => left.side === right.side && left.index === right.index;

function orderedPositions(input: DoorLineInput): SidelightIdentity[] {
  const parsed = parseGlassUnitConfiguration(input.config);
  return parsed.ok
    ? orderedGlassUnitComponents(parsed.value).filter((entry): entry is { kind: 'sidelight'; side: 'left' | 'right'; index: number } => entry.kind === 'sidelight')
      .map(({ side, index }) => ({ side, index }))
    : [];
}

export function canonicalSidelightSpecifications(input: DoorLineInput, positions = orderedPositions(input)): SidelightSpecification[] {
  const supplied = Array.isArray(input.sidelightSpecifications) ? input.sidelightSpecifications : [];
  const type = normalizeSidelightType(input.sidelightType) ?? 'Glass';
  const shared = positions.map((position) => supplied.find((entry) => entry && samePosition(entry, position))).find(Boolean);
  const sharedPanelConstructionNotes = type === 'Panel'
    ? positions.map((position) => supplied.find((entry) => entry && samePosition(entry, position))?.panelConstructionNotes)
      .find((value) => value !== null && value !== undefined && value !== '') ?? null
    : null;
  return positions.map((position) => {
    const found = supplied.find((entry) => entry && samePosition(entry, position));
    const resolvedType = type;
    return {
      side: position.side,
      index: position.index,
      finishedWidth: shared?.finishedWidth ?? found?.finishedWidth ?? (resolvedType === 'Panel' ? String(input.panelSidelightWidth ?? '').trim() || null : null),
      ...(resolvedType === 'Glass' && (shared ?? found)?.glassWidthRoundedUp ? { glassWidthRoundedUp: true as const } : {}),
      tBarSize: normalizeTBarSize(shared?.tBarSize ?? found?.tBarSize) ?? automaticSidelightTBar(resolvedType),
      glassTypeCode: resolvedType === 'Glass' ? normalizeGlassTypeCode(shared?.glassTypeCode ?? found?.glassTypeCode ?? input.sidelightGlass ?? input.glass) : null,
      customGlassDescription: shared?.customGlassDescription?.trim() || found?.customGlassDescription?.trim() || null,
      panelSizeMode: resolvedType === 'Panel' ? shared?.panelSizeMode ?? found?.panelSizeMode ?? 'standard' : null,
      panelConstructionNotes: resolvedType === 'Panel' ? sharedPanelConstructionNotes : null,
    };
  });
}

function fixedHeaderWidth(input: DoorLineInput): { width: number; slabWidth: number; doorCount: 1 | 2; astragal: unknown; leaves: readonly number[] } | null {
  const slab = slabFor(input);
  if (!slab.ok || !isGlassConfiguration(input.config)) return null;
  const doorCount = glassConfigurationTopology(input.config).doorCount;
  const leaves = resolvedDoubleDoorLeaves(input.doubleDoorSizing, slab.width);
  return { width: glassDoorCoreHeaderWidth(slab.width, doorCount, input.doubleDoorAstragal, leaves), slabWidth: slab.width, doorCount, astragal: input.doubleDoorAstragal, leaves };
}

// Direct dimension commits synchronize the pair. A later door-core change uses
// the current RO, regardless of which dimension the user originally entered.
export function reconcileGlassDoorSetupChange(previous: DoorLineInput, next: DoorLineInput): DoorLineInput {
  if (!isGlassConfiguration(next.config) || !orderedPositions(next).length || !numericDimension(next.roWidth).ok) return next;
  const before = fixedHeaderWidth(previous);
  const after = fixedHeaderWidth(next);
  // Incomplete slab inputs already prevent authoritative geometry. Reconcile as
  // soon as the core becomes calculable; valid height-only changes leave it alone.
  if (!after || before?.width === after.width) return next;
  const result = reconcileGlassDimensionCommit(next, { kind: 'roWidth', value: next.roWidth });
  // Include invalid derived widths too, so existing validation blocks impossible
  // combinations instead of allowing the previous positive widths to survive.
  return { ...next, ...result.sourcePatch, roWidth: next.roWidth };
}

function availableSidelightWidth(roWidth: number, fixed: { slabWidth: number; doorCount: 1 | 2; astragal: unknown; leaves: readonly number[] }, specifications: SidelightSpecification[]): number {
  return availableSidelightWidthForRo(roWidth, fixed.slabWidth, fixed.doorCount, specifications.map((entry) => entry.tBarSize as GlassTBarSize), fixed.astragal, fixed.leaves);
}

function currentWidths(input: DoorLineInput, specifications: SidelightSpecification[], fixed: { slabWidth: number; doorCount: 1 | 2; astragal: unknown; leaves: readonly number[] }): number[] | null {
  const parsed = specifications.map((entry) => numericDimension(entry.finishedWidth));
  if (parsed.every((entry) => entry.ok)) return parsed.map((entry) => entry.ok ? entry.inches : 0);
  const legacyPanel = numericDimension(input.panelSidelightWidth);
  if (normalizeSidelightType(input.sidelightType) === 'Panel' && legacyPanel.ok) return specifications.map(() => legacyPanel.inches);
  const ro = numericDimension(input.roWidth);
  if (!ro.ok || !specifications.length) return null;
  const equal = rounded(availableSidelightWidth(ro.inches, fixed, specifications) / specifications.length);
  const widths = specifications.map(() => equal);
  widths[widths.length - 1] = rounded(availableSidelightWidth(ro.inches, fixed, specifications) - equal * (widths.length - 1));
  return widths;
}

function applyWidths(specifications: SidelightSpecification[], widths: number[], glassWidthRoundedUp = false): SidelightSpecification[] {
  return specifications.map((entry, index) => ({
    ...entry,
    finishedWidth: formatShopDimension(widths[index]),
    glassWidthRoundedUp: glassWidthRoundedUp ? true : undefined,
  }));
}

export function reconcileGlassDimensionCommit(input: DoorLineInput, edit: GlassCommittedEdit, preferredAuthority?: GlassDimensionAuthority | null): GlassDimensionReconciliation {
  const unchanged = (): GlassDimensionReconciliation => {
    const calculatedGeometry = calculateGlassGeometry(input);
    return { sourcePatch: {}, calculatedGeometry, blockers: [], warnings: calculatedGeometry.warnings, informationalNotices: [] };
  };
  if(edit.kind!=='roHeight')input={...input,dimensionReview:null};
  const positions = orderedPositions(input);
  const fixed = fixedHeaderWidth(input);
  const adjustableGlass=positions.length>0&&normalizeSidelightType(input.sidelightType)!=='Panel';
  const panelWidthsFixed=normalizeSidelightType(input.sidelightType)==='Panel'&&positions.length>0&&canonicalSidelightSpecifications(input).every(entry=>numericDimension(entry.finishedWidth).ok);
  const explicitSlabs=input.doubleDoorSizing?.kind==='custom-slabs'||input.doubleDoorSizing?.kind==='actual-leaves';
  if (edit.kind==='roWidth' && (panelWidthsFixed || input.customSlab==='RO'&&fixed?.doorCount===2&&!adjustableGlass)) {
    const width = numericDimension(edit.value);
    if (!width.ok) return { ...unchanged(), blockers: [issue('invalid_ro_width', 'Enter a valid RO width in inches.')] };
    const sourcePatch = { roWidth: width.formatted,dimensionReview:null as string|null,sidelightSpecifications:canonicalSidelightSpecifications(input) };
    const geometry=calculateGlassGeometry({...input,...sourcePatch});
    const required=numericDimension(geometry.glassCalc?.recommendedRoWidth);
    if(panelWidthsFixed&&required.ok&&required.inches!==width.inches)sourcePatch.dimensionReview=`Fixed sidelight panel dimensions require RO ${required.formatted}. Review the opening or permitted manufacturing adjustment; panel widths have been retained.`;
    if(explicitSlabs&&geometry.glassCalc?.widthCutDown&&numericDimension(geometry.glassCalc.widthCutDown).ok){
      sourcePatch.dimensionReview='This opening would change explicitly specified slab widths. Review the fixed slab and panel dimensions before applying a cut.';
    }
    const calculatedGeometry = calculateGlassGeometry({ ...input, ...sourcePatch });
    return { sourcePatch, calculatedGeometry, blockers: calculatedGeometry.blockers, warnings: calculatedGeometry.warnings, informationalNotices: [] };
  }
  if (edit.kind === 'roHeight') {
    const height = numericDimension(edit.value);
    if (!height.ok) return { ...unchanged(), blockers: [issue('invalid_ro_height', 'Enter a valid RO height in inches.')] };
    const patched = { ...input, roHeight: height.formatted };
    const calculatedGeometry = calculateGlassGeometry(patched);
    return { sourcePatch: { roHeight: height.formatted }, calculatedGeometry, blockers: calculatedGeometry.blockers, warnings: calculatedGeometry.warnings, informationalNotices: [] };
  }
  if (fixed === null) return unchanged();
  if (!positions.length) {
    if (edit.kind !== 'transomWidth' || !glassConfigurationTopology(String(input.config)).hasTransom) return unchanged();
    const width = numericDimension(edit.value);
    return { ...unchanged(), blockers: [issue(width.ok ? 'fixed_transom_width' : 'invalid_transom_width', width.ok ? 'This door-only transom width is fixed by the selected slab and door configuration.' : 'message' in width ? width.message : 'Enter a valid transom width.')] };
  }
  let specifications = canonicalSidelightSpecifications(input, positions);
  if(edit.kind==='transomWidth'&&panelWidthsFixed){
    const previous=calculateGlassGeometry(input),requested=numericDimension(edit.value),current=numericDimension(previous.glassCalc?.transomWidth);
    const sourcePatch={sidelightSpecifications:specifications,dimensionReview:requested.ok&&current.ok&&requested.inches===current.inches?null:'Transom width is constrained by the specified slab and fixed panel widths. Review these dimensions before applying a change.'};
    const calculatedGeometry=calculateGlassGeometry({...input,...sourcePatch});
    return {sourcePatch,calculatedGeometry,blockers:calculatedGeometry.blockers,warnings:calculatedGeometry.warnings,informationalNotices:[]};
  }
  const widths = currentWidths(input, specifications, fixed);
  if (!widths) return unchanged();
  const blockers: GlassIssue[] = [];
  const notices: GlassIssue[] = [];
  let nextRo: number | null = null;

  if (edit.kind === 'sidelightTBar') {
    const size = normalizeTBarSize(edit.value);
    const target = specifications.findIndex((entry) => samePosition(entry, edit));
    if (!size || target < 0) blockers.push(issue('invalid_t_bar', 'T-bar must be 1.5 or 2.25.'));
    else specifications[target] = { ...specifications[target], tBarSize: size };
  }

  const authority = edit.kind === 'sidelightTBar' ? preferredAuthority ?? { kind: 'roWidth' as const } : edit;
  if (!blockers.length && authority.kind === 'roWidth') {
    const ro = numericDimension(edit.kind === 'roWidth' ? edit.value : input.roWidth);
    if (!ro.ok) blockers.push(issue('invalid_ro_width', 'message' in ro ? ro.message : 'Enter a valid RO width.'));
    else {
      const targetTotal = availableSidelightWidth(ro.inches, fixed, specifications);
      const exactWidth = targetTotal / widths.length;
      const midpoint = adjustableGlass && isGlassDimensionMidpoint(exactWidth);
      const commonWidth = rounded(exactWidth);
      const adjusted = widths.map(() => commonWidth);
      if (adjusted.some((width) => width <= 0)) {
        // Preserve the authoritative RO and its invalid derived dimensions, never the
        // old positive widths. The existing geometry validator then blocks every consumer.
        const sourcePatch = { roWidth: ro.formatted, sidelightSpecifications: applyWidths(specifications, adjusted) };
        const calculatedGeometry = calculateGlassGeometry({ ...input, ...sourcePatch });
        return { sourcePatch, calculatedGeometry, blockers: [issue('nonpositive_sidelight_width', 'RO width would produce a zero or negative finished sidelight.')], warnings: [], informationalNotices: [] };
      }
      else if(adjustableGlass && input.customSlab==='RO' && !midpoint && Math.abs(commonWidth*widths.length-targetTotal)>1e-9){
        const suggestion=rounded(ro.inches+commonWidth*widths.length-targetTotal);
        const sourcePatch={roWidth:ro.formatted,sidelightSpecifications:applyWidths(specifications,adjusted),dimensionReview:`Equal sidelights cannot fit this RO on the existing 1/16-inch grid while retaining the specified slabs. Review RO ${formatShopDimension(suggestion)} or the manufacturing adjustment; no unequal widths or new tolerance have been applied.`};
        const calculatedGeometry=calculateGlassGeometry({...input,...sourcePatch});
        return {sourcePatch,calculatedGeometry,blockers:calculatedGeometry.blockers,warnings:[],informationalNotices:[]};
      }
      else { specifications = applyWidths(specifications, adjusted, midpoint); nextRo = ro.inches; notices.push(issue('ro_recalculated_sidelights', 'Sidelight widths were recalculated from the committed RO width.')); }
    }
  } else if (!blockers.length && authority.kind === 'transomWidth') {
    const transom = numericDimension(edit.kind === 'transomWidth' ? edit.value : input.glassCalc?.transomWidth);
    if (!transom.ok) blockers.push(issue('invalid_transom_width', 'message' in transom ? transom.message : 'Enter a valid transom width.'));
    else {
      const hasPanel = specifications.some((entry) => sidelightSpecificationType(entry, input.sidelightType) === 'Panel');
      const targetHeader = hasPanel ? transom.inches + 0.125 : null;
      nextRo = targetHeader === null ? rounded(transom.inches + 2.125) : rounded(targetHeader + 2);
      const targetTotal = targetHeader === null ? availableSidelightWidth(nextRo, fixed, specifications) : targetHeader - fixed.width - specifications.reduce((sum, entry) => sum + Number(entry.tBarSize) + 0.125, 0);
      const exactWidth = targetTotal / widths.length;
      const commonWidth = rounded(exactWidth);
      const adjusted = widths.map(() => commonWidth);
      if (adjusted.some((width) => width <= 0)) blockers.push(issue('nonpositive_sidelight_width', 'Transom width would produce a zero or negative finished sidelight.'));
      else { specifications = applyWidths(specifications, adjusted, !hasPanel && isGlassDimensionMidpoint(exactWidth)); notices.push(issue('transom_recalculated_ro', 'RO and sidelight widths were recalculated from the committed transom width.')); }
    }
  } else if (!blockers.length) {
    const sideAuthority = authority as Extract<GlassDimensionAuthority, { kind: 'sidelightWidth' }>;
    const target = specifications.findIndex((entry) => samePosition(entry, sideAuthority));
    const dimension = numericDimension(edit.kind === 'sidelightWidth' && samePosition(edit, sideAuthority) ? edit.value : specifications[target]?.finishedWidth);
    if (target < 0) blockers.push(issue('invalid_sidelight_width', 'The committed sidelight position is not part of this configuration.'));
    else if (!dimension.ok) blockers.push(issue('invalid_sidelight_width', 'message' in dimension ? dimension.message : 'Enter a valid sidelight width.'));
    else {
      widths.fill(dimension.inches);
      specifications = applyWidths(specifications, widths);
      nextRo = rounded(fixed.width + specifications.reduce((sum, entry) => sum + dimension.inches + Number(entry.tBarSize) + 0.125, 0) + 2);
      notices.push(issue('sidelight_recalculated_ro', 'Recommended RO and dependent frame geometry were recalculated from the committed sidelight width.'));
    }
  }

  if (blockers.length || nextRo === null) return { ...unchanged(), blockers };
  const sourcePatch = { roWidth: formatShopDimension(nextRo), sidelightSpecifications: specifications,dimensionReview:null };
  const calculatedGeometry = calculateGlassGeometry({ ...input, ...sourcePatch });
  return { sourcePatch, calculatedGeometry, blockers: calculatedGeometry.blockers, warnings: calculatedGeometry.warnings, informationalNotices: notices };
}
