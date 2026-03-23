import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { addMember } from '@lib/repositories/projectMembersRepository';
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
  const role = typeof body.role === 'string' && VALID_ROLES.includes(body.role as ProjectRole)
    ? (body.role as ProjectRole)
    : 'member';

  if (!projectId || !userId) {
    return new Response(JSON.stringify({ error: 'project_id y user_id son obligatorios' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  try {
    const member = await addMember(supabase, user.tenant_id, projectId, userId, role);

    const resHeaders = new Headers(headers);
    resHeaders.set('Content-Type', 'application/json');

    return new Response(JSON.stringify({ ok: true, member }), {
      status: 201,
      headers: resHeaders,
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al agregar miembro';
    return new Response(JSON.stringify({ error: message }), {
      status: 422,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
