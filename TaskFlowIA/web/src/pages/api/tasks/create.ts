import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { createTask, VALID_STATUSES, VALID_PRIORITIES } from '@lib/repositories/taskRepository';
import type { CreateTaskInput } from '@lib/repositories/taskRepository';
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

  const title = typeof body.title === 'string' ? body.title.trim() : '';
  if (!title) {
    return new Response(JSON.stringify({ error: 'El título es obligatorio' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  const projectId = typeof body.project_id === 'string' ? body.project_id.trim() : '';
  if (!projectId) {
    return new Response(JSON.stringify({ error: 'project_id es obligatorio' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  const status: TaskStatus = typeof body.status === 'string' && VALID_STATUSES.includes(body.status as TaskStatus)
    ? (body.status as TaskStatus)
    : 'todo';

  const priority: TaskPriority = typeof body.priority === 'string' && VALID_PRIORITIES.includes(body.priority as TaskPriority)
    ? (body.priority as TaskPriority)
    : 'medium';

  const input: CreateTaskInput = {
    project_id: projectId,
    title,
    status,
    priority,
    estimate_minutes: typeof body.estimate_minutes === 'number' && body.estimate_minutes > 0 ? body.estimate_minutes : null,
    due_date: typeof body.due_date === 'string' && body.due_date ? body.due_date : null,
    assignee_id: typeof body.assignee_id === 'string' && body.assignee_id ? body.assignee_id : null,
    parent_task_id: typeof body.parent_task_id === 'string' && body.parent_task_id ? body.parent_task_id : null,
  };

  try {
    const task = await createTask(supabase, user.tenant_id, input);

    const resHeaders = new Headers(headers);
    resHeaders.set('Content-Type', 'application/json');

    return new Response(JSON.stringify({ ok: true, task }), {
      status: 201,
      headers: resHeaders,
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al crear la tarea';
    return new Response(JSON.stringify({ error: message }), {
      status: 422,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
