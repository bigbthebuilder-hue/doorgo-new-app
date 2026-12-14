// Optional per-unit label price. Store canonical decimal text, never binary money.
export function sellingPrice(value: unknown): { ok: true; value: string | null } | { ok: false; message: string } {
  if (value === null || value === undefined || value === '') return { ok: true, value: null };
  const text = typeof value === 'string' ? value.trim() : '';
  if (!text) return typeof value === 'string' ? { ok: true, value: null } : { ok: false, message: 'Enter a selling price in dollars and cents.' };
  if (!/^\d{1,7}(?:\.\d{1,2})?$/.test(text)) return { ok: false, message: 'Enter a selling price from 0 to 9,999,999.99 with at most two decimal places.' };
  const [whole, fraction = ''] = text.split('.');
  return { ok: true, value: String(Number(whole)) + '.' + fraction.padEnd(2, '0') };
}
export function sellingPriceDisplay(value: unknown): string {
  const result = sellingPrice(value);
  if (!result.ok || result.value === null) return '';
  const [whole, cents] = result.value.split('.');
  return '$' + whole.replace(/\B(?=(\d{3})+(?!\d))/g, ',') + '.' + cents;
}
