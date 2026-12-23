import { getCurrentDoorGoAccess } from '@/lib/auth/current-access';
import { canExportPilotWorkOrders } from '@/lib/jobs/work-order-export-access';
import { createJobIntakeRepository } from '@/lib/jobs/job-intake-repository';
import type { NativeJobListCursor } from '@/lib/jobs/job-intake-types';
import { generateSavedWorkOrderWithAccess } from '@/lib/jobs/work-order-generation-service-contract';
import { renderWorkOrderPdf } from '@/lib/jobs/work-order-pdf-contract';
import { createWorkOrderZip } from '@/lib/jobs/work-order-zip';
import { createAuthenticatedSupabaseServerClient } from '@/lib/supabase/server';

export const runtime = 'nodejs';
export const dynamic = 'force-dynamic';
export const maxDuration = 60;

const headers = { 'Cache-Control': 'private, no-store' };
const maxArchiveBytes = 4_000_000;

export async function POST() {
  const access = await getCurrentDoorGoAccess();
  if (!canExportPilotWorkOrders(access)) {
    return new Response('Developer access is required.', { status: 403, headers });
  }

  try {
    const repository = createJobIntakeRepository();
    const client = await createAuthenticatedSupabaseServerClient();
    const { data: businessName, error } = await client.rpc('dg_load_work_order_business_name');
    if (error) throw error;

    const entries: { name: string; bytes: Uint8Array }[] = [];
    const names = new Set<string>();
    const seen = new Set<string>();
    const failures: string[] = [];
    let totalBytes = 0;
    let cursor: NativeJobListCursor | undefined;
    do {
      const page = await repository.listPage({ includeArchived: true, limit: 25, cursor });
      for (const item of page.items) {
        if (seen.has(item.internalJobId)) continue;
        seen.add(item.internalJobId);
        try {
          const document = await generateSavedWorkOrderWithAccess(access, item.internalJobId, {
            findById: id => repository.findById(id, { includeArchived: true }),
          });
          const bytes = await renderWorkOrderPdf(document, typeof businessName === 'string' ? businessName : undefined);
          const stem = document.pdfFilename.replace(/\.pdf$/i, '');
          let name = document.pdfFilename;
          for (let suffix = 2; names.has(name.toLowerCase()); suffix++) name = `${stem}_${suffix}.pdf`;
          names.add(name.toLowerCase());
          entries.push({ name, bytes });
          totalBytes += bytes.length + 76 + 2 * Buffer.byteLength(name);
        } catch {
          failures.push(`${item.visibleIdentifier ?? item.doorGoReference ?? 'Job'} (${item.internalJobId})`);
        }
        if (totalBytes > maxArchiveBytes) {
          return new Response('This export exceeds the Pilot download limit.', { status: 413, headers });
        }
      }
      cursor = page.page.nextCursor ?? undefined;
    } while (cursor);

    entries.push({ name: 'Export summary.txt', bytes: Buffer.from([
      `Exported ${entries.length} of ${seen.size} saved Jobs.`,
      'Each PDF represents the latest saved Job revision when it was read.',
      ...(failures.length ? ['', 'Work Orders that could not be generated:', ...failures] : []),
    ].join('\n')) });
    const zip = createWorkOrderZip(entries);
    if (zip.length > maxArchiveBytes) {
      return new Response('This export exceeds the Pilot download limit.', { status: 413, headers });
    }
    return new Response(Uint8Array.from(zip).buffer, {
      headers: { ...headers, 'Content-Type': 'application/zip', 'Content-Disposition': 'attachment; filename="DoorGo_Work_Orders.zip"' },
    });
  } catch {
    return new Response('The Work Order export could not be generated.', { status: 500, headers });
  }
}
