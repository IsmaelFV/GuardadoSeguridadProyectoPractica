import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { updateTimeEntry } from '@lib/repositories/timeRepository';
import { parseBody, schemas } from '@lib/security/validate';

/**
 * PATCH /api/time/update
 * Body: { entry_id, minutes?, note? }
 * Updates a time entry (own entries only via RLS + app-level check).
 */
export const PATCH: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const parsed = await parseBody(request, schemas.timeUpdate);
  if (!parsed.ok) return parsed.error;

  const { entry_id, minutes, note } = parsed.data;

  const updates: { minutes?: number; note?: string | null } = {};
  if (minutes !== undefined) updates.minutes = minutes;
  if (note !== undefined) updates.note = note ?? null;

  if (Object.keys(updates).length === 0) {
    return new Response(JSON.stringify({ error: 'No hay campos para actualizar' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  try {
    const entry = await updateTimeEntry(supabase, user.tenant_id, entry_id, user.id, updates);

    const resHeaders = new Headers(headers);
    resHeaders.set('Content-Type', 'application/json');

    return new Response(JSON.stringify({ ok: true, entry }), {
      status: 200,
      headers: resHeaders,
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al actualizar el registro';
    return new Response(JSON.stringify({ error: message }), {
      status: 422,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
