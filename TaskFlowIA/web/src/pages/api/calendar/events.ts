import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { getUser } from '@lib/supabase/helpers';
import { dateRangeSchema, listCalendarEvents } from '@lib/repositories/calendarRepository';

export const POST: APIRoute = async ({ request }) => {
  const { supabase } = createServerSupabase(request);
  const user = await getUser(supabase);

  if (!user) {
    return new Response(JSON.stringify({ error: 'No autenticado' }), {
      status: 401,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  let body: unknown;
  try {
    body = await request.json();
  } catch {
    return new Response(JSON.stringify({ error: 'JSON inválido' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  const parsed = dateRangeSchema.safeParse(body);
  if (!parsed.success) {
    return new Response(
      JSON.stringify({ error: 'Datos inválidos', details: parsed.error.flatten() }),
      { status: 400, headers: { 'Content-Type': 'application/json' } },
    );
  }

  try {
    const events = await listCalendarEvents(supabase, user.tenant_id, parsed.data);
    return new Response(JSON.stringify({ events }), {
      status: 200,
      headers: { 'Content-Type': 'application/json' },
    });
  } catch (err) {
    const msg = err instanceof Error ? err.message : 'Error interno';
    return new Response(JSON.stringify({ error: msg }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
