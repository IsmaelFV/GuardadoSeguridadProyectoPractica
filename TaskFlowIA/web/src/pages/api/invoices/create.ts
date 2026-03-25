import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { userIsAdminOrJefe } from '@lib/repositories/timeRepository';
import { createInvoice } from '@lib/repositories/billingRepository';
import { parseBody, schemas } from '@lib/security/validate';

export const POST: APIRoute = async ({ request }) => {
  const { supabase } = createServerSupabase(request);
  const user = await requireUser(supabase);

  // Only admin_empresa / jefe_proyecto can create invoices
  const allowed = await userIsAdminOrJefe(supabase, user.tenant_id, user.id);
  if (!allowed) {
    return new Response(JSON.stringify({ error: 'Sin permisos' }), {
      status: 403,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  const parsed = await parseBody(request, schemas.invoiceCreate);
  if (!parsed.ok) return parsed.error;

  const { project_id, customer, period_start, period_end, rate_per_hour } = parsed.data;

  if (period_start > period_end) {
    return new Response(
      JSON.stringify({ error: 'La fecha de inicio debe ser anterior a la de fin' }),
      { status: 400, headers: { 'Content-Type': 'application/json' } },
    );
  }

  try {
    const invoice = await createInvoice(user.tenant_id, {
      project_id,
      customer,
      period_start,
      period_end,
      rate_per_hour,
    });

    return new Response(JSON.stringify({ ok: true, invoice }), {
      status: 201,
      headers: { 'Content-Type': 'application/json' },
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error interno';
    return new Response(JSON.stringify({ error: message }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
