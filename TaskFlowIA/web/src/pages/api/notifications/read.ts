import type { APIRoute } from 'astro';
import { createServerSupabase, jsonResponse } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { markAsRead } from '@lib/repositories/notificationRepository';
import { parseBody, schemas } from '@lib/security/validate';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const parsed = await parseBody(request, schemas.notificationRead);
  if (!parsed.ok) return parsed.error;

  try {
    await markAsRead(supabase, user.tenant_id, user.id, parsed.data.id);
    return jsonResponse({ ok: true }, 200, headers);
  } catch (err) {
    const msg = err instanceof Error ? err.message : 'Error al marcar como leída';
    return jsonResponse({ error: msg }, 500, headers);
  }
};
