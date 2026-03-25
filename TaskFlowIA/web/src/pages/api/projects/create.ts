import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { createProject } from '@lib/repositories/projectRepository';
import type { CreateProjectInput } from '@lib/repositories/projectRepository';
import { parseBody, schemas } from '@lib/security/validate';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const parsed = await parseBody(request, schemas.projectCreate);
  if (!parsed.ok) return parsed.error;

  const { name, client_name, status, start_date, end_date_est, budget_hours } = parsed.data;

  const input: CreateProjectInput = {
    name,
    client_name: client_name ?? null,
    status,
    start_date: start_date ?? null,
    end_date_est: end_date_est ?? null,
    budget_hours: budget_hours ?? null,
  };

  try {
    const project = await createProject(supabase, user.tenant_id, input);

    // Merge set-cookie headers
    const resHeaders = new Headers(headers);
    resHeaders.set('Content-Type', 'application/json');

    return new Response(JSON.stringify({ ok: true, project }), {
      status: 201,
      headers: resHeaders,
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al crear el proyecto';
    return new Response(JSON.stringify({ error: message }), {
      status: 422,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
