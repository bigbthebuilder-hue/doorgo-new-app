'use client';

import { useEffect, useRef, useState } from 'react';
import type { NativeJobListCursor } from '@/lib/jobs/job-intake-types';
import { compressWorkOrder, createWorkOrderZip, zipEntrySize, ZIP_END_BYTES, type ZipEntry } from '@/lib/jobs/work-order-zip';

type Job = { id: string; label: string };
type Download = { name: string; url: string };
const maxZipBytes = 4_000_000;

async function request(body: object) {
  const response = await fetch('/manager/work-order-export', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  if (!response.ok) throw new Error(`Export request failed (${response.status})`);
  return response;
}

export function WorkOrderExport() {
  const [status, setStatus] = useState('');
  const [busy, setBusy] = useState(false);
  const [downloads, setDownloads] = useState<Download[]>([]);
  const urls = useRef<string[]>([]);
  const running = useRef(false);
  useEffect(() => () => urls.current.forEach(url => URL.revokeObjectURL(url)), []);

  async function exportWorkOrders() {
    if (running.current) return;
    running.current = true;
    setBusy(true);
    urls.current.forEach(url => URL.revokeObjectURL(url));
    urls.current = [];
    setDownloads([]);
    const files: Download[] = [];
    function addDownload(name: string, blob: Blob) {
      const url = URL.createObjectURL(blob);
      urls.current.push(url);
      files.push({ name, url });
    }
    try {
      setStatus('Finding saved Jobs…');
      const jobs = new Map<string, Job>();
      let cursor: NativeJobListCursor | null = null;
      do {
        const response = await request({ action: 'list', cursor });
        const page: { jobs: Job[]; nextCursor: NativeJobListCursor | null } = await response.json();
        for (const job of page.jobs) jobs.set(job.id, job);
        cursor = page.nextCursor;
      } while (cursor);

      let entries: ZipEntry[] = [];
      let partSize = ZIP_END_BYTES;
      let part = 0;
      let exported = 0;
      let processed = 0;
      const names = new Set<string>();
      const failures: string[] = [];
      function finishPart() {
        if (!entries.length) return;
        const name = `Work_Orders_Part_${String(++part).padStart(2, '0')}.zip`;
        addDownload(name, createWorkOrderZip(entries));
        entries = [];
        partSize = ZIP_END_BYTES;
      }

      const allJobs = Array.from(jobs.values());
      for (let start = 0; start < allJobs.length; start += 4) {
        const batch = allJobs.slice(start, start + 4);
        const results = await Promise.allSettled(batch.map(async job => {
          const response = await request({ action: 'pdf', id: job.id });
          const name = response.headers.get('X-Work-Order-Filename');
          if (!name) throw new Error('Missing PDF filename');
          return { name: decodeURIComponent(name), bytes: await response.arrayBuffer() };
        }));

        for (const [index, result] of results.entries()) {
          const job = batch[index];
          try {
            if (result.status === 'rejected') throw result.reason;
            const { name, bytes } = result.value;
            const stem = name.replace(/\.pdf$/i, '');
            let uniqueName = name;
            for (let suffix = 2; names.has(uniqueName.toLowerCase()); suffix++) uniqueName = `${stem}_${suffix}.pdf`;
            const entry = await compressWorkOrder(uniqueName, bytes);
            const size = zipEntrySize(entry);
            if (ZIP_END_BYTES + size > maxZipBytes) throw new Error('PDF exceeds the ZIP size limit');
            if (partSize + size > maxZipBytes) finishPart();
            entries.push(entry);
            partSize += size;
            names.add(uniqueName.toLowerCase());
            exported++;
          } catch (error) {
            failures.push(`${job.label} (${job.id}): ${error instanceof Error ? error.message : 'PDF unavailable'}`);
          }
          setStatus(`Processed ${++processed} of ${jobs.size} Jobs…`);
        }
      }
      finishPart();
      const summary = [
        `Exported ${exported} of ${jobs.size} saved Jobs across ${part} ZIP files.`,
        'Each PDF uses the latest saved revision when the Job was read.',
        ...files.map(file => file.name),
        ...(failures.length ? ['', 'Work Orders that could not be exported:', ...failures] : []),
      ].join('\n');
      addDownload('Work_Order_Export_Summary.txt', new Blob([summary], { type: 'text/plain' }));
      setDownloads(files);
      setStatus(`Exported ${exported} of ${jobs.size} Jobs. ${failures.length} failed.`);
    } catch {
      setStatus('Could not prepare the Work Order export. Try again.');
    } finally {
      running.current = false;
      setBusy(false);
    }
  }

  return <section className="app-workspace-panel mb-3 rounded-lg p-4">
    <button type="button" disabled={busy} onClick={exportWorkOrders} className="app-button app-button-secondary">
      Export All Work Orders
    </button>
    {status && <p role="status">{status}</p>}
    {downloads.length > 0 && <ul>{downloads.map(file => <li key={file.name}>
      <a className="underline" href={file.url} download={file.name}>{file.name}</a>
    </li>)}</ul>}
  </section>;
}
