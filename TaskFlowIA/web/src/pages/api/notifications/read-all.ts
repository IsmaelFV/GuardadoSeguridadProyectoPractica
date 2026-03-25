import type { APIRoute } from 'astro';
import { createServerSupabase, jsonResponse } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { markAllAsRead } from '@lib/repositories/notificationRepository';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  try {
    const count = await markAllAsRead(supabase, user.tenant_id, user.id);
    return jsonResponse({ ok: true, marked: count }, 200, headers);
  } catch (err) {
    const msg = err instanceof Error ? err.message : 'Error al marcar todas como leídas';
    return jsonResponse({ error: msg }, 500, headers);
  }
};
