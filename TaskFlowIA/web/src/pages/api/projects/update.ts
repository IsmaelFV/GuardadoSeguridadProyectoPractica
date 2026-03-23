import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { updateProject } from '@lib/repositories/projectRepository';
import type { UpdateProjectInput } from '@lib/repositories/projectRepository';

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

  // ── Validate project ID ───────────────────────────────────
  const projectId = typeof body.id === 'string' ? body.id.trim() : '';
  if (!projectId) {
    return new Response(JSON.stringify({ error: 'ID de proyecto es obligatorio' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  // ── Build update payload (only provided fields) ───────────
  const input: UpdateProjectInput = {};

  if (typeof body.name === 'string') {
    const name = body.name.trim();
    if (!name) {
      return new Response(JSON.stringify({ error: 'El nombre no puede estar vacío' }), {
        status: 400,
        headers: { 'Content-Type': 'application/json' },
      });
    }
    input.name = name;
  }

  if (body.client_name !== undefined) {
    input.client_name = typeof body.client_name === 'string' ? body.client_name.trim() || null : null;
  }

  if (typeof body.status === 'string') {
    if (!VALID_STATUSES.includes(body.status as typeof VALID_STATUSES[number])) {
      return new Response(JSON.stringify({ error: `Estado inválido. Valores: ${VALID_STATUSES.join(', ')}` }), {
        status: 400,
        headers: { 'Content-Type': 'application/json' },
      });
    }
    input.status = body.status as typeof VALID_STATUSES[number];
  }

  if (body.start_date !== undefined) {
    input.start_date = typeof body.start_date === 'string' && body.start_date ? body.start_date : null;
  }
  if (body.end_date_est !== undefined) {
    input.end_date_est = typeof body.end_date_est === 'string' && body.end_date_est ? body.end_date_est : null;
  }
  if (body.budget_hours !== undefined) {
    input.budget_hours = typeof body.budget_hours === 'number' && body.budget_hours > 0 ? body.budget_hours : null;
  }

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
