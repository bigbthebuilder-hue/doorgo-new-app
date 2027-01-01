import { normalizeCalendarLayerColors, type CalendarLayer, type CalendarLayerColorId } from './presentation';

export type LayerPreferences = {
  visibility: Record<string, boolean>;
  colors: Record<string, CalendarLayerColorId>;
  /** Old positive-only list cannot distinguish hidden from never encountered. */
  legacyVisible: string[] | null;
};

const validLegacyVisible = (value: unknown): string[] | null =>
  Array.isArray(value) ? value.filter((key): key is string => typeof key === 'string') : null;

export function readLayerPreferences(stored: unknown, legacyVisible: unknown, legacyColors: unknown): LayerPreferences {
  if (stored && typeof stored === 'object' && !Array.isArray(stored)) {
    const value = stored as Partial<LayerPreferences>;
    return {
      visibility: Object.fromEntries(Object.entries(value.visibility ?? {}).filter(([, visible]) => typeof visible === 'boolean')),
      colors: normalizeCalendarLayerColors(value.colors),
      legacyVisible: validLegacyVisible(value.legacyVisible),
    };
  }
  return { visibility: {}, colors: normalizeCalendarLayerColors(legacyColors), legacyVisible: validLegacyVisible(legacyVisible) };
}

/** Keep preferences for unloaded layers, and copy unambiguous old names to staff IDs. */
export function materializeLayerPreferences(preferences: LayerPreferences, layers: CalendarLayer[]): LayerPreferences {
  const visibility = { ...preferences.visibility };
  const colors = { ...preferences.colors };
  for (const layer of layers) {
    if (!Object.prototype.hasOwnProperty.call(visibility, layer.key)) {
      const keys = [layer.key, ...(layer.legacyKeys ?? [])];
      visibility[layer.key] = preferences.legacyVisible === null || keys.some(key => preferences.legacyVisible!.includes(key));
    }
    if (!colors[layer.key]) {
      const oldKey = layer.legacyKeys?.find(key => colors[key]);
      if (oldKey) colors[layer.key] = colors[oldKey];
    }
  }
  return { ...preferences, visibility, colors };
}
