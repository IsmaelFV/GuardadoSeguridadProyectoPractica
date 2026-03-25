import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { deleteAttachment } from '@lib/repositories/attachmentRepository';
import { parseBody, schemas } from '@lib/security/validate';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const parsed = await parseBody(request, schemas.attachmentDelete);
  if (!parsed.ok) return parsed.error;

  try {
    await deleteAttachment(supabase, user.tenant_id, parsed.data.attachment_id);

    const resHeaders = new Headers(headers);
    resHeaders.set('Content-Type', 'application/json');

    return new Response(JSON.stringify({ ok: true }), {
      status: 200,
      headers: resHeaders,
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al eliminar el adjunto';
    return new Response(JSON.stringify({ error: message }), {
      status: 422,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
