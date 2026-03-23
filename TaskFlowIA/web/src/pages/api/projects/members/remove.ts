import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { removeMember } from '@lib/repositories/projectMembersRepository';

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

  if (!projectId || !userId) {
    return new Response(JSON.stringify({ error: 'project_id y user_id son obligatorios' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  try {
    await removeMember(supabase, user.tenant_id, projectId, userId);

    const resHeaders = new Headers(headers);
    resHeaders.set('Content-Type', 'application/json');

    return new Response(JSON.stringify({ ok: true }), {
      status: 200,
      headers: resHeaders,
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al eliminar miembro';
    return new Response(JSON.stringify({ error: message }), {
      status: 422,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
