import { Icon } from '@/components/ui/Icon';
import { useCallback, useEffect, useRef, useState } from 'react';
import { MAX_LABEL_BATCH, prepareDoorLabels, type LabelSelection } from '@/lib/jobs/door-label-contract';
import type { NativeJobAggregate } from '@/lib/jobs/job-intake-types';

export function DoorLabelDialog({ job, onClose, onReady,embedded=false,verifyRevision }: { embedded?:boolean;verifyRevision?:()=>Promise<boolean>;job: NativeJobAggregate; onClose: () => void; onReady?: () => void }) {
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
    if(!embedded)dialog.current?.showModal();
  }, [embedded]);

  const fitPreview=useCallback(() => {
    const previewFrame = frame.current;
    const doc = previewFrame?.contentDocument;
    if (!previewFrame || !doc) return;
    let style = doc.getElementById('preview-fit');
    if (!style) { style = doc.createElement('style'); style.id = 'preview-fit'; doc.head.appendChild(style); }
    const scale = Math.max(.1, Math.min(1, (previewFrame.clientWidth - 20) / 384, (previewFrame.clientHeight - 24) / 576));
    // Screen-only zoom: label HTML, pagination and physical print dimensions stay authoritative.
    style.textContent = `@media screen { body { zoom: ${scale}; } }`;
  },[]);
  useEffect(()=>{const target=frame.current;if(!target)return;const observer=new ResizeObserver(fitPreview);observer.observe(target);return()=>observer.disconnect();},[fitPreview,preview.html]);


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
  const content = <>
      <header className="door-label-toolbar">
        <h2 className="text-lg font-semibold" id="door-label-title">Door Labels</h2>
        <nav aria-label="Label preview actions">{!embedded?<button className="app-button app-button-secondary" onClick={onClose} type="button"><Icon name="previous"/>Back</button>:null}<button className="app-button app-button-primary" disabled={!ready} onClick={async() => {if(!verifyRevision||await verifyRevision())frame.current?.contentWindow?.print();}} type="button"><Icon name="print"/>{printCount ? `Print ${printCount} ${printCount === 1 ? 'label' : 'labels'}` : 'Print labels'}</button></nav>
      </header>
      <div className="door-label-panes">
        <div className="door-label-selection">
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

        </div>
        {preview.html ? <iframe key={preview.html} className="door-label-preview" onLoad={() => {
          const pages = frame.current?.contentDocument?.querySelectorAll('article');
          if (!pages?.length) return;
          setChecked({ html: preview.html!, pages: pages.length, overflow: frame.current?.contentDocument?.body.dataset.labelsReady !== 'true' || Array.from(pages).some((page) => page.scrollHeight > page.clientHeight || page.scrollWidth > page.clientWidth) });
          fitPreview();
        }} ref={frame} srcDoc={preview.html} title="4 × 6 door label preview"/> : null}
      </div>
    </>;
  return embedded?<section aria-labelledby="door-label-title" className="door-label-workspace door-label-embedded">{content}</section>:<dialog aria-labelledby="door-label-title" className="door-label-workspace" onCancel={onClose} ref={dialog}>{content}</dialog>;
}
