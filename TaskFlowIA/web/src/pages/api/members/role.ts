import type { APIRoute } from 'astro';
import { createServerSupabase, createServiceClient, jsonResponse } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { isAdmin, changeRole } from '@lib/repositories/memberRepository';
import { parseBody, schemas } from '@lib/security/validate';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  try {
    // RBAC: only admin_empresa / jefe_proyecto
    const admin = await isAdmin(supabase, user.tenant_id, user.id);
    if (!admin) {
      return jsonResponse({ error: 'No tienes permisos para cambiar roles' }, 403, headers);
    }

    const parsed = await parseBody(request, schemas.memberRole);
    if (!parsed.ok) return parsed.error;

    const serviceClient = createServiceClient();
    await changeRole(serviceClient, user.tenant_id, parsed.data.user_id, parsed.data.role);

    return jsonResponse({ ok: true }, 200, headers);
  } catch (err) {
    const msg = err instanceof Error ? err.message : 'Error al cambiar rol';
    return jsonResponse({ error: msg }, 500, headers);
  }
};
