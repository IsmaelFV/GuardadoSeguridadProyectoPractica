import type { APIRoute } from 'astro';
import { createServerSupabase, jsonResponse } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { getProject } from '@lib/repositories/projectRepository';
import { summarizeProject } from '@lib/services/aiService';
import { parseBody, schemas } from '@lib/security/validate';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const parsed = await parseBody(request, schemas.aiSummarize);
  if (!parsed.ok) return parsed.error;

  // Load project (RLS scopes to tenant)
  const project = await getProject(supabase, user.tenant_id, parsed.data.project_id);
  if (!project) {
    return new Response(JSON.stringify({ error: 'Proyecto no encontrado' }), {
      status: 404,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  // Load tasks for context
  const { data: tasks } = await supabase
    .from('tasks')
    .select('title, status, priority')
    .eq('project_id', parsed.data.project_id)
    .eq('tenant_id', user.tenant_id) as unknown as {
    data: { title: string; status: string; priority: string }[] | null;
  };

  // Count members
  const { count: memberCount } = await supabase
    .from('project_members')
    .select('user_id', { count: 'exact', head: true })
    .eq('project_id', parsed.data.project_id)
    .eq('tenant_id', user.tenant_id) as unknown as { count: number | null };

  try {
    const result = await summarizeProject(project, tasks ?? [], memberCount ?? 0);

    return jsonResponse(result, 200, headers);
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al generar resumen';
    return new Response(JSON.stringify({ error: message }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
