import type { APIRoute } from 'astro';
import { createServerSupabase, jsonResponse } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { listNotifications, getUnreadCount } from '@lib/repositories/notificationRepository';

export const GET: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const url = new URL(request.url);
  const limitParam = url.searchParams.get('limit')?.trim();
  const limit = limitParam ? Math.min(Math.max(parseInt(limitParam, 10) || 30, 1), 100) : 30;

  try {
    const [notifications, unreadCount] = await Promise.all([
      listNotifications(supabase, user.tenant_id, user.id, limit),
      getUnreadCount(supabase, user.tenant_id, user.id),
    ]);

    return jsonResponse({ notifications, unreadCount }, 200, headers);
  } catch (err) {
    const msg = err instanceof Error ? err.message : 'Error al obtener notificaciones';
    return jsonResponse({ error: msg }, 500, headers);
  }
};
