import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { deleteTimeEntry } from '@lib/repositories/timeRepository';
import { parseBody, schemas } from '@lib/security/validate';

/**
 * DELETE /api/time/delete
 * Body: { entry_id }
 * Deletes a time entry (own entries only).
 * ⚠️ Requires DELETE RLS policy on time_entries — see gap docs.
 */
export const DELETE: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const parsed = await parseBody(request, schemas.timeDelete);
  if (!parsed.ok) return parsed.error;

  try {
    await deleteTimeEntry(supabase, user.tenant_id, parsed.data.entry_id, user.id);

    const resHeaders = new Headers(headers);
    resHeaders.set('Content-Type', 'application/json');

    return new Response(JSON.stringify({ ok: true }), {
      status: 200,
      headers: resHeaders,
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al eliminar el registro';
    return new Response(JSON.stringify({ error: message }), {
      status: 422,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
