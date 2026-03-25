import type { APIRoute } from 'astro';
import { createServerSupabase, jsonResponse } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import {
  toggleIntegrationSchema,
  toggleIntegration,
  canManageIntegrations,
} from '@lib/repositories/integrationRepository';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  try {
    const allowed = await canManageIntegrations(supabase, user.tenant_id, user.id);
    if (!allowed) {
      return jsonResponse({ error: 'No tienes permisos para gestionar integraciones' }, 403, headers);
    }

    const body = await request.json();
    const parsed = toggleIntegrationSchema.safeParse(body);
    if (!parsed.success) {
      const msg = parsed.error.issues.map((i) => i.message).join('; ');
      return jsonResponse({ error: msg }, 400, headers);
    }

    await toggleIntegration(supabase, user.tenant_id, parsed.data.integrationId, parsed.data.status);
    return jsonResponse({ ok: true }, 200, headers);
  } catch (err) {
    const msg = err instanceof Error ? err.message : 'Error al cambiar estado de integración';
    return jsonResponse({ error: msg }, 500, headers);
  }
};
