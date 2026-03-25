import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { createTask } from '@lib/repositories/taskRepository';
import type { CreateTaskInput } from '@lib/repositories/taskRepository';
import { parseBody, schemas } from '@lib/security/validate';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const parsed = await parseBody(request, schemas.taskCreate);
  if (!parsed.ok) return parsed.error;

  const { project_id, title, status, priority, estimate_minutes, due_date, assignee_id, parent_task_id } = parsed.data;

  const input: CreateTaskInput = {
    project_id,
    title,
    status,
    priority,
    estimate_minutes: estimate_minutes ?? null,
    due_date: due_date ?? null,
    assignee_id: assignee_id ?? null,
    parent_task_id: parent_task_id ?? null,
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
