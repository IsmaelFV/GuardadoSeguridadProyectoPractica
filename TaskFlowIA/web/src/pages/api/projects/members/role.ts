import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { changeMemberRole } from '@lib/repositories/projectMembersRepository';
import type { ProjectRole } from '@lib/supabase/types';

const VALID_ROLES: ProjectRole[] = ['owner', 'manager', 'member', 'viewer'];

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

  const projectId = typeof body.project_id === 'string' ? body.project_id.trim() : '';
  const userId = typeof body.user_id === 'string' ? body.user_id.trim() : '';
  const role = typeof body.role === 'string' ? body.role.trim() : '';

  if (!projectId || !userId) {
    return new Response(JSON.stringify({ error: 'project_id y user_id son obligatorios' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  if (!VALID_ROLES.includes(role as ProjectRole)) {
    return new Response(JSON.stringify({ error: `Rol inválido. Valores válidos: ${VALID_ROLES.join(', ')}` }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  try {
    const member = await changeMemberRole(supabase, user.tenant_id, projectId, userId, role as ProjectRole);

    const resHeaders = new Headers(headers);
    resHeaders.set('Content-Type', 'application/json');

    return new Response(JSON.stringify({ ok: true, member }), {
      status: 200,
      headers: resHeaders,
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al cambiar rol';
    return new Response(JSON.stringify({ error: message }), {
      status: 422,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
