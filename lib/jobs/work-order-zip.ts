export type ZipEntry = { name: Uint8Array; bytes: Uint8Array; size: number; crc: number; method: number };

export async function compressWorkOrder(name: string, bytes: ArrayBuffer): Promise<ZipEntry> {
  let crc = 0xffffffff;
  const original = new Uint8Array(bytes);
  for (const byte of original) {
    crc ^= byte;
    for (let bit = 0; bit < 8; bit++) crc = (crc >>> 1) ^ (crc & 1 ? 0xedb88320 : 0);
  }
  const stream = new Blob([bytes]).stream().pipeThrough(new CompressionStream('deflate-raw'));
  const compressed = new Uint8Array(await new Response(stream).arrayBuffer());
  const useCompression = compressed.length < original.length;
  return { name: new TextEncoder().encode(name), bytes: useCompression ? compressed : original,
    size: original.length, crc: (crc ^ 0xffffffff) >>> 0, method: useCompression ? 8 : 0 };
}

export const ZIP_END_BYTES = 22;
export const zipEntrySize = (entry: ZipEntry) => 76 + 2 * entry.name.length + entry.bytes.length;

export function createWorkOrderZip(entries: ZipEntry[]): Blob {
  const size = ZIP_END_BYTES + entries.reduce((total, entry) => total + zipEntrySize(entry), 0);
  const buffer = new ArrayBuffer(size);
  const bytes = new Uint8Array(buffer);
  const view = new DataView(buffer);
  let offset = 0;
  let central = size - ZIP_END_BYTES - entries.reduce((total, entry) => total + 46 + entry.name.length, 0);
  const directoryStart = central;
  for (const entry of entries) {
    view.setUint32(offset, 0x04034b50, true);
    view.setUint16(offset + 4, 20, true);
    view.setUint16(offset + 6, 0x800, true);
    view.setUint16(offset + 8, entry.method, true);
    view.setUint16(offset + 12, 33, true);
    view.setUint32(offset + 14, entry.crc, true);
    view.setUint32(offset + 18, entry.bytes.length, true);
    view.setUint32(offset + 22, entry.size, true);
    view.setUint16(offset + 26, entry.name.length, true);
    bytes.set(entry.name, offset + 30);
    bytes.set(entry.bytes, offset + 30 + entry.name.length);

    view.setUint32(central, 0x02014b50, true);
    view.setUint16(central + 4, 20, true);
    bytes.copyWithin(central + 6, offset + 4, offset + 28);
    view.setUint32(central + 42, offset, true);
    bytes.set(entry.name, central + 46);
    central += 46 + entry.name.length;
    offset += 30 + entry.name.length + entry.bytes.length;
  }
  view.setUint32(central, 0x06054b50, true);
  view.setUint16(central + 8, entries.length, true);
  view.setUint16(central + 10, entries.length, true);
  view.setUint32(central + 12, central - directoryStart, true);
  view.setUint32(central + 16, directoryStart, true);
  return new Blob([buffer], { type: 'application/zip' });
}
