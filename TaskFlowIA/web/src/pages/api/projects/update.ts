import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { updateProject } from '@lib/repositories/projectRepository';
import type { UpdateProjectInput } from '@lib/repositories/projectRepository';
import { parseBody, schemas } from '@lib/security/validate';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const parsed = await parseBody(request, schemas.projectUpdate);
  if (!parsed.ok) return parsed.error;

  const { id: projectId, ...fields } = parsed.data;

  const input: UpdateProjectInput = {};
  if (fields.name !== undefined) input.name = fields.name;
  if (fields.client_name !== undefined) input.client_name = fields.client_name ?? null;
  if (fields.status !== undefined) input.status = fields.status;
  if (fields.start_date !== undefined) input.start_date = fields.start_date ?? null;
  if (fields.end_date_est !== undefined) input.end_date_est = fields.end_date_est ?? null;
  if (fields.budget_hours !== undefined) input.budget_hours = fields.budget_hours ?? null;

  try {
    const project = await updateProject(supabase, user.tenant_id, projectId, input);

    const resHeaders = new Headers(headers);
    resHeaders.set('Content-Type', 'application/json');

    return new Response(JSON.stringify({ ok: true, project }), {
      status: 200,
      headers: resHeaders,
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al actualizar el proyecto';
    return new Response(JSON.stringify({ error: message }), {
      status: 422,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
