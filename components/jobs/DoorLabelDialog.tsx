import { Icon } from '@/components/ui/Icon';
import { useEffect, useRef, useState } from 'react';
import { MAX_LABEL_BATCH, prepareDoorLabels, type LabelSelection } from '@/lib/jobs/door-label-contract';
import type { NativeJobAggregate } from '@/lib/jobs/job-intake-types';

export function DoorLabelDialog({ job, onClose, onReady }: { job: NativeJobAggregate; onClose: () => void; onReady?: () => void }) {
  const lines = job.lines.filter((line) => line.lineStatus === 'Active');
  const dialog = useRef<HTMLDialogElement>(null);
  const frame = useRef<HTMLIFrameElement>(null);
  const [selection, setSelection] = useState<LabelSelection>(() => Object.fromEntries(
    lines.map((line) => [line.lineId, { selected: true, quantity: String(line.qty), doorIds: line.individualDoorIds ?? [] }]),
  ));
  const [omitNotes, setOmitNotes] = useState(false);
  const [checked, setChecked] = useState<{ html: string; overflow: boolean; pages: number }>();
  const preview = prepareDoorLabels(job, selection, omitNotes);

  useEffect(() => {
    dialog.current?.showModal();
  }, []);

  function update(id: string, change: Partial<LabelSelection[string]>) {
    setSelection((previous) => ({ ...previous, [id]: { ...previous[id], ...change } }));
  }

  function selectAll(selected: boolean) {
    setSelection((previous) => Object.fromEntries(
      Object.entries(previous).map(([id, line]) => [id, { ...line, selected }]),
    ));
  }

  const overflow = Boolean(preview.html && checked?.html === preview.html && checked.overflow);
  const printCount = checked && checked.html === preview.html ? checked.pages : preview.count;
  const ready = Boolean(preview.html && checked?.html === preview.html && !overflow);
  useEffect(() => { if (ready) onReady?.(); }, [ready, onReady]);
  return (
    <dialog aria-labelledby="door-label-title" className="m-auto max-h-[90vh] w-[min(95vw,58rem)] overflow-auto rounded-xl bg-white p-4 text-slate-900 shadow-xl backdrop:bg-black/50" onCancel={onClose} ref={dialog}>
      <header className="mb-3 flex items-center justify-between gap-2">
        <h2 className="text-lg font-semibold" id="door-label-title">Door Labels</h2>
        <button className="app-button app-button-secondary" onClick={onClose} type="button"><Icon name="close"/>Close</button>
      </header>
      <div className="grid gap-4 md:grid-cols-2">
        <div className="grid content-start gap-2">
          {lines.length > 0 ? <div className="flex gap-2">
            <button className="app-button app-button-secondary" onClick={() => selectAll(true)} type="button">Select all</button>
            <button className="app-button app-button-secondary" onClick={() => selectAll(false)} type="button">Clear selection</button>
          </div> : <p>No active door lines.</p>}
          {lines.map((line) => {
            const current = selection[line.lineId];
            const quantity = Number(current.quantity);
            return <fieldset className="grid gap-2 rounded border border-slate-300 p-2" key={line.lineId}>
              <legend>Line {line.lineIndex} · {line.config} · {line.width} × {line.height}</legend>
              <div className="flex items-center gap-3">
                <label><input checked={current.selected} onChange={(event) => update(line.lineId, { selected: event.target.checked })} type="checkbox"/> Include</label>
                <label>Quantity <input className="w-20 rounded border px-1" disabled={!current.selected} min={1} max={MAX_LABEL_BATCH} onChange={(event) => update(line.lineId, { quantity: event.target.value })} type="number" value={current.quantity}/></label>
              </div>
              {current.selected && Number.isInteger(quantity) && quantity > 0 && quantity <= MAX_LABEL_BATCH ? <details>
                <summary className="cursor-pointer">Saved individual Door IDs</summary>
                <p className="text-sm">Edit and save individual IDs on the job door line before previewing.</p>
                {Array.from({ length: quantity }, (_, index) => <p key={index}>Label {index + 1}: {current.doorIds[index] || line.doorId || '—'}</p>)}
              </details> : null}
            </fieldset>;
          })}
          <label><input checked={omitNotes} onChange={(event) => setOmitNotes(event.target.checked)} type="checkbox"/> Omit line notes from this batch</label>
          {preview.error ? <p role="status">{preview.error}</p> : null}
          {overflow ? <p role="alert">The label layout could not be fitted safely. Review the preview and shorten the affected text before printing.</p> : null}
          {!overflow && checked && checked.html === preview.html && checked.pages > (preview.count ?? 0) ? <p role="status">Long content continues onto additional labels. Review all {checked.pages} labels before printing.</p> : null}
          <button className="app-button app-button-primary justify-self-start" disabled={!ready} onClick={() => frame.current?.contentWindow?.print()} type="button">
            <Icon name="print"/>{printCount ? 'Print ' + printCount + (printCount === 1 ? ' label' : ' labels') : 'Print labels'}
          </button>
        </div>
        {preview.html ? <iframe key={preview.html} className="h-[min(68vh,38rem)] min-h-64 w-full rounded border border-slate-300" onLoad={() => {
          const pages = frame.current?.contentDocument?.querySelectorAll('article');
          if (!pages?.length) return;
          setChecked({ html: preview.html!, pages: pages.length, overflow: frame.current?.contentDocument?.body.dataset.labelsReady !== 'true' || Array.from(pages).some((page) => page.scrollHeight > page.clientHeight || page.scrollWidth > page.clientWidth) });
        }} ref={frame} srcDoc={preview.html} title="4 × 6 door label preview"/> : null}
      </div>
    </dialog>
  );
}
