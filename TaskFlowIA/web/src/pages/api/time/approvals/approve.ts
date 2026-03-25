import type { APIRoute } from 'astro';
import { createServerSupabase, jsonResponse } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { userIsAdminOrJefe } from '@lib/repositories/timeRepository';
import { isApprovalSchemaReady, approveTimeEntry } from '@lib/repositories/timeApprovalRepository';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const allowed = await userIsAdminOrJefe(supabase, user.tenant_id, user.id);
  if (!allowed) {
    return jsonResponse({ error: 'Sin permisos para aprobar tiempos' }, 403, headers);
  }

  const ready = await isApprovalSchemaReady(supabase);
  if (!ready) {
    return jsonResponse(
      { error: 'El esquema de aprobaciones no está disponible. Se requiere migración.' },
      501,
      headers,
    );
  }

  const body = await request.json() as { entry_id?: string };
  if (!body.entry_id) {
    return jsonResponse({ error: 'entry_id requerido' }, 400, headers);
  }

  try {
    await approveTimeEntry(supabase, body.entry_id, user.id);
    return jsonResponse({ ok: true }, 200, headers);
  } catch (err) {
    const msg = err instanceof Error ? err.message : 'Error al aprobar';
    return jsonResponse({ error: msg }, 500, headers);
  }
};
