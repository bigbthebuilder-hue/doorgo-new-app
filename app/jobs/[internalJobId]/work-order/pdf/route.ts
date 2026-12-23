import { isBusinessSetupMode } from '@/lib/supabase/pilot-routing';
import { createAuthenticatedSupabaseServerClient } from '@/lib/supabase/server';
import { generateCurrentSavedWorkOrder } from '@/lib/jobs/work-order-generation-service';
import { renderWorkOrderPdf, workOrderPdfHeaders } from '@/lib/jobs/work-order-pdf-contract';
import { assertWorkOrderPreflight } from '@/lib/jobs/work-order-preflight-contract';

export const dynamic = 'force-dynamic';

export async function GET(request: Request, context: { params: Promise<{ internalJobId: string }> }) {
  try {
    const { internalJobId } = await context.params;
    const url = new URL(request.url);
    const expectedRevision = Number(url.searchParams.get('revision'));
    if (!Number.isSafeInteger(expectedRevision) || expectedRevision < 1) return new Response('A valid saved revision is required.', { status: 400 });
    const document = await generateCurrentSavedWorkOrder(internalJobId);
    if (document.internalCorrelation.sourceAggregateRevision !== expectedRevision) {
      return new Response('This saved job changed after the preview was opened. Return to the job and open a new work-order preview.', { status: 409, headers: { 'Cache-Control': 'private, no-store' } });
    }
    assertWorkOrderPreflight(document, url.searchParams.get('acknowledged') === '1');
    const mode = url.searchParams.get('download') === '1' ? 'attachment' : 'inline';
    let businessName: string | undefined;
    if (isBusinessSetupMode()) {
      const client = await createAuthenticatedSupabaseServerClient();
      const { data, error } = await client.rpc('dg_load_work_order_business_name');
      if (error) throw error;
      if (typeof data === 'string') businessName = data;
    }
    const bytes = await renderWorkOrderPdf(document, businessName);
    return new Response(Uint8Array.from(bytes).buffer, { status: 200, headers: workOrderPdfHeaders(document, mode) });
  } catch {
    return new Response('The saved work order is unavailable.', { status: 403, headers: { 'Cache-Control': 'private, no-store' } });
  }
}
