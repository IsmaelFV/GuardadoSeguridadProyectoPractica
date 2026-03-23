import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { assignTask } from '@lib/repositories/taskRepository';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  let body: Record<string, unknown>;
  try {
    body = await request.json();
  } catch {
    return new Response(JSON.stringify({ error: 'JSON inválido' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  const taskId = typeof body.id === 'string' ? body.id.trim() : '';
  if (!taskId) {
    return new Response(JSON.stringify({ error: 'ID de tarea es obligatorio' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  const assigneeId = typeof body.assignee_id === 'string' && body.assignee_id ? body.assignee_id : null;

  try {
    const task = await assignTask(supabase, user.tenant_id, taskId, assigneeId);

    const resHeaders = new Headers(headers);
    resHeaders.set('Content-Type', 'application/json');

    return new Response(JSON.stringify({ ok: true, task }), {
      status: 200,
      headers: resHeaders,
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al asignar tarea';
    return new Response(JSON.stringify({ error: message }), {
      status: 422,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
