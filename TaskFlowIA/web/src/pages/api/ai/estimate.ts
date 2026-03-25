import type { APIRoute } from 'astro';
import { createServerSupabase, jsonResponse } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { getTask } from '@lib/repositories/taskRepository';
import { updateTask } from '@lib/repositories/taskRepository';
import { estimateTask } from '@lib/services/aiService';
import { parseBody, schemas } from '@lib/security/validate';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const parsed = await parseBody(request, schemas.aiEstimate);
  if (!parsed.ok) return parsed.error;

  // Load task (RLS scopes to tenant)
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

  try {
    const result = await estimateTask(task, projectName);

    // Optionally apply the estimate if requested
    if (parsed.data.apply === true) {
      await updateTask(supabase, user.tenant_id, parsed.data.task_id, {
        estimate_minutes: result.estimate_minutes,
      });
    }

    return jsonResponse(result, 200, headers);
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al generar estimación';
    return new Response(JSON.stringify({ error: message }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
