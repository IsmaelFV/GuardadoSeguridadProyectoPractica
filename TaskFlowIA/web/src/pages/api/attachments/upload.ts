import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';
import { requireUser } from '@lib/supabase/helpers';
import { uploadAttachment, MAX_FILE_SIZE, ALLOWED_MIME_TYPES } from '@lib/repositories/attachmentRepository';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await requireUser(supabase);

  let formData: FormData;
  try {
    formData = await request.formData();
  } catch {
    return new Response(JSON.stringify({ error: 'Se esperaba multipart/form-data' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  const taskId = formData.get('task_id');
  const file = formData.get('file');

  if (!taskId || typeof taskId !== 'string') {
    return new Response(JSON.stringify({ error: 'task_id es obligatorio' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  if (!file || !(file instanceof File) || file.size === 0) {
    return new Response(JSON.stringify({ error: 'Archivo no proporcionado o vacío' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  if (file.size > MAX_FILE_SIZE) {
    const maxMB = MAX_FILE_SIZE / (1024 * 1024);
    return new Response(JSON.stringify({ error: `El archivo supera el límite de ${maxMB} MB` }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  if (file.type && !ALLOWED_MIME_TYPES.includes(file.type)) {
    return new Response(JSON.stringify({ error: 'Tipo de archivo no permitido' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  try {
    const attachment = await uploadAttachment(supabase, user.tenant_id, taskId.trim(), user.id, file);

    const resHeaders = new Headers(headers);
    resHeaders.set('Content-Type', 'application/json');

    return new Response(JSON.stringify({ ok: true, attachment: { ...attachment, user_name: user.name } }), {
      status: 201,
      headers: resHeaders,
    });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'Error al subir el archivo';
    return new Response(JSON.stringify({ error: message }), {
      status: 422,
      headers: { 'Content-Type': 'application/json' },
    });
  }
};
