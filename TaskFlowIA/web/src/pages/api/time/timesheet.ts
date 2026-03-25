import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { listEntriesByDateRange, userIsAdminOrJefe } from '@lib/repositories/timeRepository';

/**
 * GET /api/time/timesheet?from=YYYY-MM-DD&to=YYYY-MM-DD[&user_id=uuid]
 * Returns time entries grouped for the given date range.
 * Optional user_id parameter (admin/jefe only) to view another user's entries.
 */
export const GET: APIRoute = async ({ request, url }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const from = url.searchParams.get('from')?.trim() ?? '';
  const to = url.searchParams.get('to')?.trim() ?? '';
  const targetUserId = url.searchParams.get('user_id')?.trim() || undefined;

  const dateRe = /^\d{4}-\d{2}-\d{2}$/;

  if (!from || !dateRe.test(from)) {
    return new Response(JSON.stringify({ error: 'Parámetro "from" inválido (YYYY-MM-DD)' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  if (!to || !dateRe.test(to)) {
    return new Response(JSON.stringify({ error: 'Parámetro "to" inválido (YYYY-MM-DD)' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  // RBAC: only admin/jefe can view other users' entries
  if (targetUserId && targetUserId !== user.id) {
    const allowed = await userIsAdminOrJefe(supabase, user.tenant_id, user.id);
    if (!allowed) {
      return new Response(JSON.stringify({ error: 'No tienes permisos para ver entradas de otro usuario' }), {
        status: 403,
        headers: { 'Content-Type': 'application/json' },
      });
    }
  }

  try {
    const entries = await listEntriesByDateRange(
      supabase,
      user.tenant_id,
      user.id,
      from,
      to,
      targetUserId,
    );

    const resHeaders = new Headers(headers);
    resHeaders.set('Content-Type', 'application/json');

    return new Response(JSON.stringify({ ok: true, entries }), {
      status: 200,
      headers: resHeaders,
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al obtener el timesheet';
    return new Response(JSON.stringify({ error: message }), {
      status: 422,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
