import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { listTimeEntries, getTaskTotalMinutes } from '@lib/repositories/timeRepository';

export const GET: APIRoute = async ({ request, url }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const taskId = url.searchParams.get('task_id')?.trim() ?? '';

  if (!taskId) {
    return new Response(JSON.stringify({ error: 'task_id es obligatorio' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  try {
    const [entries, totalMinutes] = await Promise.all([
      listTimeEntries(supabase, user.tenant_id, taskId),
      getTaskTotalMinutes(supabase, user.tenant_id, taskId),
    ]);

    const resHeaders = new Headers(headers);
    resHeaders.set('Content-Type', 'application/json');

    return new Response(JSON.stringify({ ok: true, entries, totalMinutes }), {
      status: 200,
      headers: resHeaders,
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al obtener registros';
    return new Response(JSON.stringify({ error: message }), {
      status: 422,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
