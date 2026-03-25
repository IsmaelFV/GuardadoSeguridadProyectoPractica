import type { APIRoute } from 'astro';
import { createServerSupabase, jsonResponse } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { preferencesSchema, updatePreferences } from '@lib/repositories/profileRepository';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  await requireUser(supabase);

  try {
    const body = await request.json();
    const parsed = preferencesSchema.safeParse(body);

    if (!parsed.success) {
      const msg = parsed.error.issues.map((i) => i.message).join('; ');
      return jsonResponse({ error: msg }, 400, headers);
    }

    await updatePreferences(supabase, parsed.data);

    return jsonResponse({ ok: true }, 200, headers);
  } catch (err) {
    const msg = err instanceof Error ? err.message : 'Error al guardar preferencias';
    return jsonResponse({ error: msg }, 500, headers);
  }
};
