import type { APIRoute } from 'astro';
import { createServerSupabase, jsonResponse } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { getTask, createTask } from '@lib/repositories/taskRepository';
import { generateSubtasks } from '@lib/services/aiService';
import type { CreateTaskInput } from '@lib/repositories/taskRepository';
import { parseBody, schemas } from '@lib/security/validate';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const parsed = await parseBody(request, schemas.aiSubtasks);
  if (!parsed.ok) return parsed.error;

  // Load parent task (RLS scopes to tenant)
  const task = await getTask(supabase, user.tenant_id, parsed.data.task_id);
  if (!task) {
    return new Response(JSON.stringify({ error: 'Tarea no encontrada' }), {
      status: 404,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  // Get project name for context
  const { data: proj } = await supabase
    .from('projects')
    .select('name')
    .eq('id', task.project_id)
    .single() as unknown as { data: { name: string } | null };
  const projectName = proj?.name ?? 'Desconocido';

  // Get existing subtasks to avoid duplicates
  const { data: existingSubs } = await supabase
    .from('tasks')
    .select('title')
    .eq('parent_task_id', parsed.data.task_id)
    .eq('tenant_id', user.tenant_id) as unknown as { data: { title: string }[] | null };
  const existingTitles = (existingSubs ?? []).map((s) => s.title);

  try {
    const result = await generateSubtasks(task, projectName, existingTitles);

    // Create subtasks in DB if requested
    let created = 0;
    if (parsed.data.apply === true) {
      for (const sub of result.subtasks) {
        const input: CreateTaskInput = {
          project_id: task.project_id,
          title: sub.title,
          priority: sub.priority,
          estimate_minutes: sub.estimate_minutes,
          parent_task_id: parsed.data.task_id,
        };
        await createTask(supabase, user.tenant_id, input);
        created++;
      }
    }

    return jsonResponse({ ...result, created }, 200, headers);
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al generar subtareas';
    return new Response(JSON.stringify({ error: message }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
