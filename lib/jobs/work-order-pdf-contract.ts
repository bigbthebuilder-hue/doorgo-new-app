import { isBusinessSetupMode } from '@/lib/supabase/pilot-routing';
import { statusLabel } from './status-presentation';
import { PDFDocument, StandardFonts, rgb, type PDFFont, type PDFPage } from 'pdf-lib';
import type { WorkOrderDocument, WorkOrderPage, WorkOrderPrimaryRow, WorkOrderRowGroup } from './work-order-document-contract';
import { PAGE_WIDTH, PAGE_HEIGHT, MARGIN, CONTENT_WIDTH, WORK_ORDER_PDF_COLUMN_WIDTHS, FOOTER_CLEARANCE, WORK_ORDER_PDF_TEXT_SIZES, DIAGRAM_MAX_WIDTH, DIAGRAM_MAX_HEIGHT, GROUP_SPACING, TABLE_HEADER_HEIGHT, FIRST_HEADER_BOTTOM, CONTINUATION_HEADER_BOTTOM, normalizeWorkOrderPdfText, wrapText, measureWorkOrderGroup } from './work-order-layout';
export { WORK_ORDER_PDF_COLUMN_WIDTHS, WORK_ORDER_PDF_TEXT_SIZES, WORK_ORDER_PDF_UNSUPPORTED_CHARACTER_FALLBACK, normalizeWorkOrderPdfText, measureWorkOrderGroup, type WorkOrderGroupLayout } from './work-order-layout';
import type { WorkOrderOutputMode } from './work-order-preview-contract';

export function printedWorkOrderStatusLabel(status: WorkOrderPrimaryRow['status']): string {
  return status === 'Complete' || status === 'Manual Override' ? '' : statusLabel(status).toUpperCase();
}

function drawText(page: PDFPage, font: PDFFont, value: unknown, x: number, y: number, size = 8, color = rgb(0.08, 0.11, 0.16)) {
  page.drawText(normalizeWorkOrderPdfText(font, value), { x, y, size, font, color });
}

function drawInlineLabelValue(page: PDFPage, regular: PDFFont, bold: PDFFont, label: string, value: string, x: number, y: number, width: number) {
  const labelText = `${label}:`;
  drawText(page, bold, labelText, x, y, WORK_ORDER_PDF_TEXT_SIZES.headerLabel);
  const valueX = x + bold.widthOfTextAtSize(labelText, WORK_ORDER_PDF_TEXT_SIZES.headerLabel) + 5;
  wrapText(regular, value, WORK_ORDER_PDF_TEXT_SIZES.headerValue, Math.max(20, width - (valueX - x))).forEach((line, index) => drawText(page, regular, line, valueX, y - index * 11, WORK_ORDER_PDF_TEXT_SIZES.headerValue));
}

function drawFirstHeader(page: PDFPage, document: WorkOrderDocument, regular: PDFFont, bold: PDFFont, configuredBusinessName?: string): number {
  const header = document.header;
  const pilot = isBusinessSetupMode();
  const businessName = pilot
    ? configuredBusinessName || process.env.DOORGO_WORK_ORDER_BUSINESS_NAME?.trim() || (process.env.NEXT_PUBLIC_DOORGO_ENVIRONMENT === 'dedicated-business' ? 'DoorGo' : 'PILOT DOOR SHOP')
    : 'CENTRAL BUILDERS SUPPLY';
  const title = `${businessName} - DOOR WORK ORDER`;
  const titleSize = Math.min(17, 17 * (page.getWidth() - 2 * MARGIN) / bold.widthOfTextAtSize(normalizeWorkOrderPdfText(bold, title), 17));
  drawText(page, bold, title, MARGIN, PAGE_HEIGHT - 28, titleSize);
  const top = PAGE_HEIGHT - 42;
  const leftWidth = 500;
  const rightX = MARGIN + leftWidth + 8;
  const rightWidth = CONTENT_WIDTH - leftWidth - 8;
  page.drawRectangle({ x: MARGIN, y: top - 104, width: leftWidth, height: 104, borderColor: rgb(0.05, 0.05, 0.05), borderWidth: 1.2 });
  page.drawRectangle({ x: rightX, y: top - 104, width: rightWidth, height: 104, borderColor: rgb(0.05, 0.05, 0.05), borderWidth: 1.2 });
  drawInlineLabelValue(page, regular, bold, 'Customer', header.customer, MARGIN + 7, top - 15, 238);
  drawInlineLabelValue(page, regular, bold, 'Site / Address', header.siteAddress, MARGIN + 252, top - 15, 241);
  drawInlineLabelValue(page, regular, bold, 'Contact', `Phone ${header.phone || 'Not provided'} | Email ${header.email || 'Not provided'}`, MARGIN + 7, top - 39, 486);
  drawInlineLabelValue(page, regular, bold, 'Salesperson', header.salesperson || 'Not selected', MARGIN + 7, top - 63, 155);
  drawInlineLabelValue(page, regular, bold, 'Shop Hours', [header.shopHours, header.shopHoursSource].filter(Boolean).join(' - ') || 'Not set', MARGIN + 168, top - 63, 155);
  drawInlineLabelValue(page, regular, bold, 'Fulfillment', [header.fulfillmentType, header.fulfillmentDate].filter(Boolean).join(' - ') || 'Not set', MARGIN + 329, top - 63, 164);
  drawInlineLabelValue(page, regular, bold, 'Notes', header.notes || 'None', MARGIN + 7, top - 88, 486);
  drawText(page, bold, 'Sales Order / Job ID', rightX + 7, top - 14, 9);
  drawText(page, bold, header.visibleIdentifier, rightX + 7, top - 34, 16);
  drawInlineLabelValue(page, regular, bold, 'Printed', header.generatedDate, rightX + 7, top - 53, rightWidth - 14);
  drawInlineLabelValue(page, regular, bold, 'Shop Date', header.shopDate || 'Not set', rightX + 7, top - 76, rightWidth - 14);
  drawInlineLabelValue(page, regular, bold, 'PO Numbers', header.poDisplay || 'None', rightX + 7, top - 98, rightWidth - 14);
  return FIRST_HEADER_BOTTOM;
}

function drawContinuationHeader(page: PDFPage, modelPage: WorkOrderPage, bold: PDFFont): number {
  drawText(page, bold, 'DOORGO WORK ORDER - CONTINUED', MARGIN, PAGE_HEIGHT - 31, 13);
  drawText(page, bold, modelPage.visibleIdentifier, PAGE_WIDTH - MARGIN - 170, PAGE_HEIGHT - 31, 11);
  if (modelPage.continuationHeader?.customer) drawText(page, bold, modelPage.continuationHeader.customer, MARGIN, PAGE_HEIGHT - 47, WORK_ORDER_PDF_TEXT_SIZES.headerValue);
  return CONTINUATION_HEADER_BOTTOM;
}

function drawTableHeader(page: PDFPage, bold: PDFFont, y: number, columns: readonly string[]): number {
  const height = TABLE_HEADER_HEIGHT;
  page.drawRectangle({ x: MARGIN, y: y - height, width: CONTENT_WIDTH, height, color: rgb(0.9, 0.9, 0.9), borderColor: rgb(0.05, 0.05, 0.05), borderWidth: 1 });
  let x = MARGIN;
  columns.forEach((column, index) => {
    if (index) page.drawLine({ start: { x, y }, end: { x, y: y - height }, color: rgb(0.05, 0.05, 0.05), thickness: 0.7 });
    drawText(page, bold, column, x + 3, y - 14, WORK_ORDER_PDF_TEXT_SIZES.tableHeader);
    x += WORK_ORDER_PDF_COLUMN_WIDTHS[index];
  });
  return y - height;
}

export function calculateWorkOrderDiagramBounds(diagram: NonNullable<WorkOrderRowGroup['diagram']>, top: number, groupHeight: number) {
  const availableHeight = Math.max(8, Math.min(DIAGRAM_MAX_HEIGHT, groupHeight - 8));
  const scale = Math.min(DIAGRAM_MAX_WIDTH / diagram.width, availableHeight / diagram.height);
  const width = diagram.width * scale;
  const height = diagram.height * scale;
  const left = MARGIN + CONTENT_WIDTH - width - 8;
  const diagramBottom = top - 4 - height;
  return { left, bottom: diagramBottom, width, height, scale };
}

function drawDiagram(page: PDFPage, diagram: NonNullable<WorkOrderRowGroup['diagram']>, top: number, groupHeight: number) {
  const { left, bottom: diagramBottom, scale } = calculateWorkOrderDiagramBounds(diagram, top, groupHeight);
  for (const part of diagram.parts) {
    const x = left + part.x * scale;
    const y = diagramBottom + (diagram.height - part.y - part.height) * scale;
    const partWidth = part.width * scale;
    const partHeight = part.height * scale;
    const structural = part.kind === 'divider' || part.kind === 'transom-divider' || part.kind === 'mullion';
    const fill = structural ? rgb(0.2, 0.2, 0.2) : part.kind === 'glass' ? rgb(0.84, 0.84, 0.84) : rgb(0.97, 0.97, 0.97);
    page.drawRectangle({ x, y, width: partWidth, height: partHeight, color: fill, borderColor: rgb(0.05, 0.05, 0.05), borderWidth: 0.45 });
  }
}

function drawDoorGroup(page: PDFPage, group: WorkOrderRowGroup, regular: PDFFont, bold: PDFFont, y: number): number {
  const { primaryRow: row, detailRows: details, diagram } = group;
  const layout = measureWorkOrderGroup(row, details, regular, diagram);
  const bottom = y - layout.totalHeight;
  page.drawRectangle({ x: MARGIN, y: bottom, width: CONTENT_WIDTH, height: layout.totalHeight, borderColor: rgb(0.05, 0.05, 0.05), borderWidth: 0.9 });
  let x = MARGIN;
  layout.primaryLines.forEach((lines, index) => {
    if (index) page.drawLine({ start: { x, y }, end: { x, y: y - layout.primaryHeight }, color: rgb(0.1, 0.1, 0.1), thickness: 0.6 });
    lines.forEach((line, lineIndex) => drawText(page, regular, line, x + 3, y - 14 - lineIndex * 12, WORK_ORDER_PDF_TEXT_SIZES.primary));
    x += WORK_ORDER_PDF_COLUMN_WIDTHS[index];
  });
  let detailY = y - layout.primaryHeight - 10;
  for (const detail of layout.detailLayouts) {
    detail.lines.forEach((line, index) => {
      drawText(page, detail.exception && index === 0 ? bold : regular, line, MARGIN + 12, detailY, WORK_ORDER_PDF_TEXT_SIZES.detail);
      detailY -= 11;
    });
  }
  if (diagram) drawDiagram(page, diagram, y, layout.totalHeight);
  page.drawLine({ start: { x: MARGIN, y: bottom }, end: { x: PAGE_WIDTH - MARGIN, y: bottom }, color: rgb(0.05, 0.05, 0.05), thickness: 1.4 });
  return bottom;
}

function drawFooter(page: PDFPage, modelPage: WorkOrderPage, regular: PDFFont) {
  page.drawLine({ start: { x: MARGIN, y: 24 }, end: { x: PAGE_WIDTH - MARGIN, y: 24 }, color: rgb(0.7, 0.72, 0.76), thickness: 0.5 });
  drawText(page, regular, modelPage.footerText, MARGIN, 12, 7);
}

export async function renderWorkOrderPdf(document: WorkOrderDocument, businessName?: string): Promise<Uint8Array> {
  const pdf = await PDFDocument.create();
  const regular = await pdf.embedFont(StandardFonts.Helvetica);
  const bold = await pdf.embedFont(StandardFonts.HelveticaBold);
  const metadataDate = new Date(document.generatedAt);
  pdf.setTitle(document.pdfFilename.replace(/\.pdf$/i, ''));
  pdf.setSubject(`DoorGo work order ${document.visibleIdentifier}`);
  pdf.setCreator('DoorGo');
  pdf.setProducer('DoorGo');
  pdf.setCreationDate(metadataDate);
  pdf.setModificationDate(metadataDate);
  for (const modelPage of document.pages) {
    const page = pdf.addPage([PAGE_WIDTH, PAGE_HEIGHT]);
    page.drawRectangle({ x: 0, y: 0, width: PAGE_WIDTH, height: PAGE_HEIGHT, color: rgb(1, 1, 1) });
    let y = modelPage.kind === 'First'
      ? drawFirstHeader(page, document, regular, bold, businessName)
      : drawContinuationHeader(page, modelPage, bold);
    y = drawTableHeader(page, bold, y, document.columns);
    for (const group of modelPage.rowGroups) {
      y = drawDoorGroup(page, group, regular, bold, y);
      y -= GROUP_SPACING;
    }
    if (y < FOOTER_CLEARANCE) throw new Error(`J3A page ${modelPage.pageNumber} does not fit the printable work-order area.`);
    drawFooter(page, modelPage, regular);
  }
  return pdf.save({ useObjectStreams: false, addDefaultPage: false, updateFieldAppearances: false });
}

function asciiFilename(filename: string): string {
  return filename.replace(/[^\x20-\x7e]/g, '_').replace(/["\\]/g, '_');
}

export function workOrderPdfHeaders(document: Pick<WorkOrderDocument, 'pdfFilename'>, mode: WorkOrderOutputMode): Headers {
  const disposition = mode === 'attachment' ? 'attachment' : 'inline';
  const fallback = asciiFilename(document.pdfFilename);
  const encoded = encodeURIComponent(document.pdfFilename).replace(/['()]/g, (value) => `%${value.charCodeAt(0).toString(16).toUpperCase()}`);
  return new Headers({
    'Content-Type': 'application/pdf',
    'Content-Disposition': `${disposition}; filename="${fallback}"; filename*=UTF-8''${encoded}`,
    'Cache-Control': 'private, no-store, max-age=0',
    Pragma: 'no-cache',
    'X-Content-Type-Options': 'nosniff',
  });
}
