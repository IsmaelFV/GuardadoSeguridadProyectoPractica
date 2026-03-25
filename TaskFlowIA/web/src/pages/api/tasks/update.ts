import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { updateTask } from '@lib/repositories/taskRepository';
import type { UpdateTaskInput } from '@lib/repositories/taskRepository';
import { parseBody, schemas } from '@lib/security/validate';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const parsed = await parseBody(request, schemas.taskUpdate);
  if (!parsed.ok) return parsed.error;

  const { id: taskId, ...fields } = parsed.data;

  const input: UpdateTaskInput = {};
  if (fields.title !== undefined) input.title = fields.title;
  if (fields.status !== undefined) input.status = fields.status;
  if (fields.priority !== undefined) input.priority = fields.priority;
  if (fields.estimate_minutes !== undefined) input.estimate_minutes = fields.estimate_minutes ?? null;
  if (fields.due_date !== undefined) input.due_date = fields.due_date ?? null;
  if (fields.assignee_id !== undefined) input.assignee_id = fields.assignee_id ?? null;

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
