import type { APIRoute } from 'astro';
import { createServerSupabase, jsonResponse } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { userIsAdminOrJefe } from '@lib/repositories/timeRepository';
import { isApprovalSchemaReady, listPendingApprovals } from '@lib/repositories/timeApprovalRepository';

export const GET: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  // Only admins & PMs can view approval queue
  const allowed = await userIsAdminOrJefe(supabase, user.tenant_id, user.id);
  if (!allowed) {
    return jsonResponse({ error: 'Sin permisos para ver aprobaciones' }, 403, headers);
  }

  // Check if backend supports approvals
  const ready = await isApprovalSchemaReady(supabase);
  if (!ready) {
    return jsonResponse(
      { error: 'El esquema de aprobaciones no está disponible. Se requiere migración.', entries: [] },
      200,
      headers,
    );
  }

  const entries = await listPendingApprovals(supabase, user.tenant_id);
  return jsonResponse({ entries }, 200, headers);
};
