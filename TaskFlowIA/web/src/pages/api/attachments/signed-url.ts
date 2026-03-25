import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { getSignedUrl } from '@lib/repositories/attachmentRepository';
import type { TaskAttachment } from '@lib/supabase/types';

export const GET: APIRoute = async ({ request, url }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  const attachmentId = url.searchParams.get('id')?.trim() ?? '';

  if (!attachmentId) {
    return new Response(JSON.stringify({ error: 'id es obligatorio' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  // Fetch the attachment to verify ownership and get storage_path
  const { data: attachment, error } = await supabase
    .from('task_attachments')
    .select('storage_path')
    .eq('id', attachmentId)
    .eq('tenant_id', user.tenant_id)
    .single() as unknown as { data: Pick<TaskAttachment, 'storage_path'> | null; error: { message: string } | null };

  if (error || !attachment) {
    return new Response(JSON.stringify({ error: 'Adjunto no encontrado' }), {
      status: 404,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  try {
    const signedUrl = await getSignedUrl(supabase, attachment.storage_path);

    const resHeaders = new Headers(headers);
    resHeaders.set('Content-Type', 'application/json');

    return new Response(JSON.stringify({ ok: true, url: signedUrl }), {
      status: 200,
      headers: resHeaders,
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al generar URL';
    return new Response(JSON.stringify({ error: message }), {
      status: 422,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
