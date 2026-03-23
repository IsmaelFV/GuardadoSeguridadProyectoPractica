import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { createProject } from '@lib/repositories/projectRepository';
import type { CreateProjectInput } from '@lib/repositories/projectRepository';

const VALID_STATUSES = ['active', 'paused', 'completed', 'archived'] as const;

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

  // ── Validate required fields ──────────────────────────────
  const name = typeof body.name === 'string' ? body.name.trim() : '';
  if (!name) {
    return new Response(JSON.stringify({ error: 'El nombre es obligatorio' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  const status = typeof body.status === 'string' && VALID_STATUSES.includes(body.status as typeof VALID_STATUSES[number])
    ? (body.status as typeof VALID_STATUSES[number])
    : 'active';

  const input: CreateProjectInput = {
    name,
    client_name: typeof body.client_name === 'string' ? body.client_name.trim() || null : null,
    status,
    start_date: typeof body.start_date === 'string' && body.start_date ? body.start_date : null,
    end_date_est: typeof body.end_date_est === 'string' && body.end_date_est ? body.end_date_est : null,
    budget_hours: typeof body.budget_hours === 'number' && body.budget_hours > 0 ? body.budget_hours : null,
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
