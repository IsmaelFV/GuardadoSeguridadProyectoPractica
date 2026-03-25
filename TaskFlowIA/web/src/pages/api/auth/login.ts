import type { APIRoute } from 'astro';
import { createServerSupabase, jsonResponse } from '@lib/supabase/server';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);

  try {
    const body = await request.json();
    const email = typeof body.email === 'string' ? body.email.trim() : '';
    const password = typeof body.password === 'string' ? body.password : '';

    if (!email || !password) {
      return jsonResponse({ error: 'Email y contraseña son obligatorios.' }, 400, headers);
    }

    const { error } = await supabase.auth.signInWithPassword({ email, password });

    if (error) {
      return jsonResponse({ error: error.message }, 401, headers);
    }

    return jsonResponse({ ok: true }, 200, headers);
  } catch {
    return jsonResponse({ error: 'Error interno del servidor.' }, 500, headers);
  }
};
