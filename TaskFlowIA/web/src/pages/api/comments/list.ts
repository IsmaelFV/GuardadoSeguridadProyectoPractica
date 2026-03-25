import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { listComments } from '@lib/repositories/commentRepository';
import { parseQuery, schemas } from '@lib/security/validate';

export const GET: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const url = new URL(request.url);
  const parsed = parseQuery(url, schemas.commentList);
  if (!parsed.ok) return parsed.error;

  try {
    const comments = await listComments(supabase, user.tenant_id, parsed.data.task_id);

    const resHeaders = new Headers(headers);
    resHeaders.set('Content-Type', 'application/json');

    return new Response(JSON.stringify({ ok: true, comments }), {
      status: 200,
      headers: resHeaders,
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al listar comentarios';
    return new Response(JSON.stringify({ error: message }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
