import { getCurrentDoorGoAccess } from '@/lib/auth/current-access';
import { canExportPilotWorkOrders } from '@/lib/jobs/work-order-export-access';
import { createJobIntakeRepository } from '@/lib/jobs/job-intake-repository';
import type { NativeJobListCursor } from '@/lib/jobs/job-intake-types';
import { generateSavedWorkOrderWithAccess } from '@/lib/jobs/work-order-generation-service-contract';
import { renderWorkOrderPdf } from '@/lib/jobs/work-order-pdf-contract';
import { isUuid } from '@/lib/jobs/job-intake-contract';
import { createAuthenticatedSupabaseServerClient } from '@/lib/supabase/server';

export const runtime = 'nodejs';
export const dynamic = 'force-dynamic';
export const maxDuration = 60;

const headers = { 'Cache-Control': 'private, no-store' };

export async function POST(request: Request) {
  if (request.headers.get('content-type')?.split(';')[0] !== 'application/json') {
    return new Response('JSON is required.', { status: 415, headers });
  }
  const access = await getCurrentDoorGoAccess();
  if (!canExportPilotWorkOrders(access)) {
    return new Response('Developer access is required.', { status: 403, headers });
  }

  try {
    const repository = createJobIntakeRepository();
    const input = await request.json();
    if (input?.action === 'list') {
      const cursor: NativeJobListCursor | undefined = input.cursor ?? undefined;
      if (cursor && (!isUuid(cursor.internalJobId) || typeof cursor.updatedAt !== 'string'
        || !Number.isFinite(Date.parse(cursor.updatedAt)))) {
        return new Response('Invalid export cursor.', { status: 400, headers });
      }
      const page = await repository.listPage({ includeArchived: true, limit: 100, cursor });
      return Response.json({
        jobs: page.items.map(job => ({
          id: job.internalJobId,
          label: job.visibleIdentifier ?? job.doorGoReference ?? job.internalJobId,
        })),
        nextCursor: page.page.nextCursor,
      }, { headers });
    }
    if (input?.action !== 'pdf' || typeof input.id !== 'string' || !isUuid(input.id)) {
      return new Response('Invalid export request.', { status: 400, headers });
    }

    const client = await createAuthenticatedSupabaseServerClient();
    const { data: businessName, error } = await client.rpc('dg_load_work_order_business_name');
    if (error) throw error;
    const document = await generateSavedWorkOrderWithAccess(access, input.id, {
      findById: id => repository.findById(id, { includeArchived: true }),
    });
    const bytes = await renderWorkOrderPdf(document, typeof businessName === 'string' ? businessName : undefined);
    return new Response(Uint8Array.from(bytes).buffer, {
      headers: { ...headers, 'Content-Type': 'application/pdf',
        'X-Work-Order-Filename': encodeURIComponent(document.pdfFilename) },
    });
  } catch {
    return new Response('The Work Order export request failed.', { status: 500, headers });
  }
}
