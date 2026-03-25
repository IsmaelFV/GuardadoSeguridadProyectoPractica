import type { APIRoute } from 'astro';
import { createServerSupabase, jsonResponse } from '@lib/supabase/server';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);

  try {
    const body = await request.json();
    const email = typeof body.email === 'string' ? body.email.trim() : '';
    const password = typeof body.password === 'string' ? body.password : '';
    const name = typeof body.name === 'string' ? body.name.trim() : '';

    if (!email || !password || !name) {
      return jsonResponse({ error: 'Nombre, email y contraseña son obligatorios.' }, 400, headers);
    }

    if (password.length < 8) {
      return jsonResponse({ error: 'La contraseña debe tener al menos 8 caracteres.' }, 400, headers);
    }

    const { error } = await supabase.auth.signUp({
      email,
      password,
      options: {
        data: { name },
      },
    });

    if (error) {
      return jsonResponse({ error: error.message }, 400, headers);
    }

    return jsonResponse({ ok: true }, 200, headers);
  } catch {
    return jsonResponse({ error: 'Error interno del servidor.' }, 500, headers);
  }
};
