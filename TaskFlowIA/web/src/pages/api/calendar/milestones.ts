import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { getUser } from '@lib/supabase/helpers';
import {
  milestoneCreateSchema,
  milestoneUpdateSchema,
  milestoneDeleteSchema,
  createMilestone,
  updateMilestone,
  deleteMilestone,
  canManageCalendar,
} from '@lib/repositories/calendarRepository';

export const POST: APIRoute = async ({ request }) => {
  const { supabase } = createServerSupabase(request);
  const user = await getUser(supabase);

  if (!user) {
    return new Response(JSON.stringify({ error: 'No autenticado' }), {
      status: 401,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  const canManage = await canManageCalendar(supabase, user.tenant_id, user.id);
  if (!canManage) {
    return new Response(JSON.stringify({ error: 'Sin permisos' }), {
      status: 403,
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

  const { action, ...payload } = body as { action?: string; [key: string]: unknown };

  try {
    if (action === 'create') {
      const parsed = milestoneCreateSchema.safeParse(payload);
      if (!parsed.success) {
        return new Response(
          JSON.stringify({ error: 'Datos inválidos', details: parsed.error.flatten() }),
          { status: 400, headers: { 'Content-Type': 'application/json' } },
        );
      }
      const milestone = await createMilestone(supabase, user.tenant_id, parsed.data);
      return new Response(JSON.stringify({ milestone }), {
        status: 201,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    if (action === 'update') {
      const parsed = milestoneUpdateSchema.safeParse(payload);
      if (!parsed.success) {
        return new Response(
          JSON.stringify({ error: 'Datos inválidos', details: parsed.error.flatten() }),
          { status: 400, headers: { 'Content-Type': 'application/json' } },
        );
      }
      const milestone = await updateMilestone(supabase, user.tenant_id, parsed.data);
      return new Response(JSON.stringify({ milestone }), {
        status: 200,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    if (action === 'delete') {
      const parsed = milestoneDeleteSchema.safeParse(payload);
      if (!parsed.success) {
        return new Response(
          JSON.stringify({ error: 'Datos inválidos', details: parsed.error.flatten() }),
          { status: 400, headers: { 'Content-Type': 'application/json' } },
        );
      }
      await deleteMilestone(supabase, user.tenant_id, parsed.data.id);
      return new Response(JSON.stringify({ ok: true }), {
        status: 200,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    return new Response(
      JSON.stringify({ error: 'Acción no válida. Usa: create, update, delete' }),
      { status: 400, headers: { 'Content-Type': 'application/json' } },
    );
  } catch (err) {
    const msg = err instanceof Error ? err.message : 'Error interno';
    return new Response(JSON.stringify({ error: msg }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
