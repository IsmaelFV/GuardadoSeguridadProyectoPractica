import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { userIsAdminOrJefe } from '@lib/repositories/timeRepository';
import { getInvoiceDetail, renderInvoiceHtml } from '@lib/repositories/billingRepository';

export const GET: APIRoute = async ({ request, url }) => {
  const { supabase } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const allowed = await userIsAdminOrJefe(supabase, user.tenant_id, user.id);
  if (!allowed) {
    return new Response('Sin permisos', { status: 403 });
  }

  const invoiceId = url.searchParams.get('id');
  if (!invoiceId) {
    return new Response('Parámetro id requerido', { status: 400 });
  }

  const detail = await getInvoiceDetail(supabase, user.tenant_id, invoiceId);
  if (!detail) {
    return new Response('Factura no encontrada', { status: 404 });
  }

  const html = renderInvoiceHtml(detail);

  return new Response(html, {
    status: 200,
    headers: {
      'Content-Type': 'text/html; charset=utf-8',
      'Content-Disposition': `inline; filename="factura-${detail.id.slice(0, 8)}.html"`,
    },
  });
};
