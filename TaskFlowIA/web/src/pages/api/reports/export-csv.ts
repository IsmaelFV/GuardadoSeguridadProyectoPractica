import type { APIRoute } from 'astro';
import { createServerSupabase, jsonResponse } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { getReport, reportToCsv } from '@lib/repositories/reportRepository';
import type { ReportFilters } from '@lib/repositories/reportRepository';

export const GET: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const url = new URL(request.url);
  const filters: ReportFilters = {};

  const projectId = url.searchParams.get('project')?.trim();
  if (projectId) filters.projectId = projectId;

  const userId = url.searchParams.get('user')?.trim();
  if (userId) filters.userId = userId;

  const from = url.searchParams.get('from')?.trim();
  if (from && /^\d{4}-\d{2}-\d{2}$/.test(from)) filters.from = from;

  const to = url.searchParams.get('to')?.trim();
  if (to && /^\d{4}-\d{2}-\d{2}$/.test(to)) filters.to = to;

  try {
    const data = await getReport(supabase, user.tenant_id, filters);
    const csv = reportToCsv(data);

    const ts = new Date().toISOString().slice(0, 10);
    const filename = `reporte-tiempo-${ts}.csv`;

    return new Response(csv, {
      status: 200,
      headers: (() => {
        const h = new Headers(headers);
        h.set('Content-Type', 'text/csv; charset=utf-8');
        h.set('Content-Disposition', `attachment; filename="${filename}"`);
        return h;
      })(),
    });
  } catch (err) {
    const msg = err instanceof Error ? err.message : 'Error al generar reporte';
    return jsonResponse({ error: msg }, 500, headers);
  }
};
