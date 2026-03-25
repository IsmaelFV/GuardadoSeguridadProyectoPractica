/**
 * Billing Repository — server-side queries for invoices & invoice_lines.
 *
 * READ operations use the user's Supabase client (RLS scoped: admin/jefe only).
 * WRITE operations use the service client (RLS bypass) because no INSERT policy
 * exists for invoices — the schema mandates backend-only creation.
 */

import type { SupabaseClient } from '@supabase/supabase-js';
import type { Database, Invoice, InvoiceLine } from '../supabase/types';
import { createServiceClient } from '../supabase/server';

type Client = SupabaseClient<Database>;

// ── Return types ─────────────────────────────────────────────

export interface InvoiceWithProject extends Invoice {
  project_name: string;
}

export interface InvoiceLineWithTask extends InvoiceLine {
  task_title: string;
}

export interface InvoiceDetail extends InvoiceWithProject {
  lines: InvoiceLineWithTask[];
}

export interface CreateInvoiceInput {
  project_id: string;
  customer: string;
  period_start: string; // YYYY-MM-DD
  period_end: string;   // YYYY-MM-DD
  rate_per_hour: number;
}

// ── Queries ──────────────────────────────────────────────────

/**
 * List invoices for a tenant, ordered by period_end desc.
 * RLS: only admin_empresa / jefe_proyecto can SELECT.
 */
export async function listInvoices(
  supabase: Client,
  tenantId: string,
): Promise<InvoiceWithProject[]> {
  const { data, error } = await supabase
    .from('invoices')
    .select('*')
    .eq('tenant_id', tenantId)
    .order('period_end', { ascending: false }) as {
    data: Invoice[] | null;
    error: unknown;
  };

  if (error || !data) return [];

  // Enrich with project names
  const projectIds = [...new Set(data.map((i) => i.project_id))];
  if (projectIds.length === 0) return [];

  const { data: projects } = await supabase
    .from('projects')
    .select('id, name')
    .in('id', projectIds) as unknown as { data: { id: string; name: string }[] | null };

  const projectMap = new Map((projects ?? []).map((p) => [p.id, p.name]));

  return data.map((inv) => ({
    ...inv,
    project_name: projectMap.get(inv.project_id) ?? 'Desconocido',
  }));
}

/**
 * Get a single invoice with all its line items.
 */
export async function getInvoiceDetail(
  supabase: Client,
  tenantId: string,
  invoiceId: string,
): Promise<InvoiceDetail | null> {
  // Fetch invoice (RLS enforced)
  const { data: inv, error } = await supabase
    .from('invoices')
    .select('*')
    .eq('id', invoiceId)
    .eq('tenant_id', tenantId)
    .single() as { data: Invoice | null; error: unknown };

  if (error || !inv) return null;

  // Fetch project name
  const { data: proj } = await supabase
    .from('projects')
    .select('name')
    .eq('id', inv.project_id)
    .single() as unknown as { data: { name: string } | null };

  // Fetch invoice lines (RLS SELECT policy covers admin/jefe roles)
  const { data: lines } = await supabase
    .from('invoice_lines')
    .select('*')
    .eq('invoice_id', invoiceId)
    .eq('tenant_id', tenantId) as { data: InvoiceLine[] | null; error: unknown };

  // Enrich lines with task titles
  const taskIds = [...new Set((lines ?? []).map((l) => l.task_id))];
  let taskMap = new Map<string, string>();
  if (taskIds.length > 0) {
    const { data: tasks } = await supabase
      .from('tasks')
      .select('id, title')
      .in('id', taskIds) as unknown as { data: { id: string; title: string }[] | null };
    taskMap = new Map((tasks ?? []).map((t) => [t.id, t.title]));
  }

  const enrichedLines: InvoiceLineWithTask[] = (lines ?? []).map((l) => ({
    ...l,
    task_title: taskMap.get(l.task_id) ?? 'Tarea eliminada',
  }));

  return {
    ...inv,
    project_name: proj?.name ?? 'Desconocido',
    lines: enrichedLines,
  };
}

// ── Mutations (service client — bypasses RLS) ────────────────

/**
 * Generate an invoice by aggregating approved time entries for a project
 * within the specified date range.
 *
 * Steps:
 * 1. Query time_entries for the project/period
 * 2. Group by task, calculate amounts
 * 3. Insert invoice + invoice_lines
 * 4. Return the created invoice
 */
export async function createInvoice(
  tenantId: string,
  input: CreateInvoiceInput,
): Promise<InvoiceDetail> {
  const svc = createServiceClient();

  // 1. Fetch time entries for the project within the date range
  const { data: entries, error: teError } = await svc
    .from('time_entries')
    .select('id, task_id, minutes')
    .eq('tenant_id', tenantId)
    .gte('date', input.period_start)
    .lte('date', input.period_end) as unknown as {
    data: { id: string; task_id: string; minutes: number }[] | null;
    error: unknown;
  };

  if (teError) throw new Error('Error al consultar registros de tiempo');

  // Filter entries by project — time_entries don't have project_id directly,
  // so we need to get tasks for this project first
  const { data: projectTasks } = await svc
    .from('tasks')
    .select('id, title')
    .eq('project_id', input.project_id)
    .eq('tenant_id', tenantId) as unknown as {
    data: { id: string; title: string }[] | null;
  };

  const taskMap = new Map((projectTasks ?? []).map((t) => [t.id, t.title]));
  const projectEntries = (entries ?? []).filter((e) => taskMap.has(e.task_id));

  if (projectEntries.length === 0) {
    throw new Error('No hay registros de tiempo en el período seleccionado para este proyecto');
  }

  // 2. Group by task
  const taskGroups = new Map<string, number>();
  for (const entry of projectEntries) {
    taskGroups.set(entry.task_id, (taskGroups.get(entry.task_id) ?? 0) + entry.minutes);
  }

  // 3. Calculate total
  let totalAmount = 0;
  const lineInputs: { task_id: string; minutes: number; rate: number; amount: number }[] = [];
  for (const [taskId, minutes] of taskGroups) {
    const amount = Math.round((minutes / 60) * input.rate_per_hour * 100) / 100;
    totalAmount += amount;
    lineInputs.push({ task_id: taskId, minutes, rate: input.rate_per_hour, amount });
  }
  totalAmount = Math.round(totalAmount * 100) / 100;

  // 4. Insert invoice
  const { data: invoice, error: invError } = await (svc
    .from('invoices') as ReturnType<Client['from']>)
    .insert({
      tenant_id: tenantId,
      project_id: input.project_id,
      customer: input.customer,
      period_start: input.period_start,
      period_end: input.period_end,
      total_amount: totalAmount,
      pdf_path: null,
    })
    .select('*')
    .single() as unknown as { data: Invoice | null; error: unknown };

  if (invError || !invoice) {
    throw new Error('Error al crear la factura');
  }

  // 5. Insert invoice lines
  const linesToInsert = lineInputs.map((l) => ({
    tenant_id: tenantId,
    invoice_id: invoice.id,
    task_id: l.task_id,
    minutes: l.minutes,
    rate: l.rate,
    amount: l.amount,
  }));

  const { error: linesError } = await (svc
    .from('invoice_lines') as ReturnType<Client['from']>)
    .insert(linesToInsert) as unknown as { error: unknown };

  if (linesError) {
    throw new Error('Error al crear líneas de factura');
  }

  // 6. Return enriched result
  const enrichedLines: InvoiceLineWithTask[] = lineInputs.map((l) => ({
    id: '', // Will be populated on detail fetch
    tenant_id: tenantId,
    invoice_id: invoice.id,
    task_id: l.task_id,
    minutes: l.minutes,
    rate: l.rate,
    amount: l.amount,
    task_title: taskMap.get(l.task_id) ?? 'Desconocido',
  }));

  return {
    ...invoice,
    project_name: '',
    lines: enrichedLines,
  };
}

// ── PDF HTML rendering ───────────────────────────────────────

/**
 * Generate a printable HTML document for an invoice.
 * This is used as the "PDF" download — rendered server-side and returned
 * as an HTML page with print-friendly styles.
 *
 * NOTE: A proper PDF generator (Puppeteer, wkhtmltopdf, or a cloud service)
 * would require an Edge Function. This server-side HTML is the interim solution.
 */
export function renderInvoiceHtml(detail: InvoiceDetail): string {
  const lines = detail.lines
    .map(
      (l) => `
    <tr>
      <td>${escapeHtml(l.task_title)}</td>
      <td class="num">${formatMinutesToHours(l.minutes)}</td>
      <td class="num">${l.rate.toFixed(2)}</td>
      <td class="num">${l.amount.toFixed(2)}</td>
    </tr>`,
    )
    .join('');

  return `<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <title>Factura — ${escapeHtml(detail.customer)}</title>
  <style>
    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', system-ui, sans-serif; color: #1f2937; padding: 2rem; max-width: 800px; margin: auto; }
    .header { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 2rem; border-bottom: 2px solid #6366f1; padding-bottom: 1rem; }
    .company { font-size: 1.5rem; font-weight: 700; color: #6366f1; }
    .meta { text-align: right; font-size: 0.875rem; color: #6b7280; }
    .meta strong { display: block; font-size: 1.125rem; color: #1f2937; }
    .section { margin-bottom: 1.5rem; }
    .section h2 { font-size: 0.875rem; font-weight: 600; text-transform: uppercase; letter-spacing: 0.05em; color: #6b7280; margin-bottom: 0.375rem; }
    .section p { font-size: 0.9375rem; }
    table { width: 100%; border-collapse: collapse; margin-bottom: 1.5rem; }
    th { text-align: left; font-size: 0.75rem; font-weight: 600; text-transform: uppercase; letter-spacing: 0.05em; color: #6b7280; padding: 0.5rem 0.75rem; border-bottom: 1px solid #e5e7eb; }
    td { padding: 0.5rem 0.75rem; border-bottom: 1px solid #f3f4f6; font-size: 0.875rem; }
    .num { text-align: right; font-variant-numeric: tabular-nums; }
    .total-row td { font-weight: 700; border-top: 2px solid #1f2937; font-size: 1rem; }
    .footer { margin-top: 2rem; font-size: 0.75rem; color: #9ca3af; text-align: center; }
    @media print { body { padding: 0; } .no-print { display: none; } }
  </style>
</head>
<body>
  <div class="header">
    <div class="company">TaskFlowAI</div>
    <div class="meta">
      <strong>Factura</strong>
      ${escapeHtml(detail.id.slice(0, 8).toUpperCase())}
    </div>
  </div>

  <div class="section">
    <h2>Cliente</h2>
    <p>${escapeHtml(detail.customer)}</p>
  </div>

  <div class="section">
    <h2>Proyecto</h2>
    <p>${escapeHtml(detail.project_name)}</p>
  </div>

  <div class="section">
    <h2>Período</h2>
    <p>${detail.period_start} — ${detail.period_end}</p>
  </div>

  <table>
    <thead>
      <tr>
        <th>Tarea</th>
        <th class="num">Horas</th>
        <th class="num">Tarifa/h</th>
        <th class="num">Subtotal</th>
      </tr>
    </thead>
    <tbody>
      ${lines}
      <tr class="total-row">
        <td colspan="3">Total</td>
        <td class="num">${detail.total_amount.toFixed(2)}</td>
      </tr>
    </tbody>
  </table>

  <div class="footer">
    Generado por TaskFlowAI · ${new Date().toLocaleDateString('es-ES')}
  </div>

  <div class="no-print" style="text-align:center;margin-top:1.5rem">
    <button onclick="window.print()" style="padding:0.5rem 1.5rem;border-radius:0.375rem;border:1px solid #6366f1;background:#6366f1;color:white;cursor:pointer;font-size:0.875rem">
      Imprimir / Guardar PDF
    </button>
  </div>
</body>
</html>`;
}

// ── Utilities ────────────────────────────────────────────────

function escapeHtml(str: string): string {
  return str
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function formatMinutesToHours(minutes: number): string {
  const h = (minutes / 60).toFixed(2);
  return `${h}h`;
}
