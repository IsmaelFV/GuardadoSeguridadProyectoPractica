import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { updateTask, VALID_STATUSES, VALID_PRIORITIES } from '@lib/repositories/taskRepository';
import type { UpdateTaskInput } from '@lib/repositories/taskRepository';
import type { TaskStatus, TaskPriority } from '@lib/supabase/types';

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

  const input: UpdateTaskInput = {};

  if (typeof body.title === 'string') {
    const title = body.title.trim();
    if (!title) {
      return new Response(JSON.stringify({ error: 'El título no puede estar vacío' }), {
        status: 400,
        headers: { 'Content-Type': 'application/json' },
      });
    }
    input.title = title;
  }

  if (typeof body.status === 'string') {
    if (!VALID_STATUSES.includes(body.status as TaskStatus)) {
      return new Response(JSON.stringify({ error: `Estado inválido. Valores: ${VALID_STATUSES.join(', ')}` }), {
        status: 400,
        headers: { 'Content-Type': 'application/json' },
      });
    }
    input.status = body.status as TaskStatus;
  }

  if (typeof body.priority === 'string') {
    if (!VALID_PRIORITIES.includes(body.priority as TaskPriority)) {
      return new Response(JSON.stringify({ error: `Prioridad inválida. Valores: ${VALID_PRIORITIES.join(', ')}` }), {
        status: 400,
        headers: { 'Content-Type': 'application/json' },
      });
    }
    input.priority = body.priority as TaskPriority;
  }

  if (body.estimate_minutes !== undefined) {
    input.estimate_minutes = typeof body.estimate_minutes === 'number' && body.estimate_minutes > 0 ? body.estimate_minutes : null;
  }
  if (body.due_date !== undefined) {
    input.due_date = typeof body.due_date === 'string' && body.due_date ? body.due_date : null;
  }
  if (body.assignee_id !== undefined) {
    input.assignee_id = typeof body.assignee_id === 'string' && body.assignee_id ? body.assignee_id : null;
  }
  if (body.parent_task_id !== undefined) {
    input.parent_task_id = typeof body.parent_task_id === 'string' && body.parent_task_id ? body.parent_task_id : null;
  }

  try {
    const task = await updateTask(supabase, user.tenant_id, taskId, input);

    const resHeaders = new Headers(headers);
    resHeaders.set('Content-Type', 'application/json');

    return new Response(JSON.stringify({ ok: true, task }), {
      status: 200,
      headers: resHeaders,
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al actualizar la tarea';
    return new Response(JSON.stringify({ error: message }), {
      status: 422,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
