import type { SupabaseClient } from '@supabase/supabase-js';
import type { Database, TaskAttachment } from '../supabase/types';

type Client = SupabaseClient<Database>;

// ── Return types ─────────────────────────────────────────────

export interface AttachmentWithUser extends TaskAttachment {
  user_name: string;
}

// ── Constants ────────────────────────────────────────────────

/** Maximum file size in bytes (10 MB). */
export const MAX_FILE_SIZE = 10 * 1024 * 1024;

/** Allowed MIME types for upload. */
export const ALLOWED_MIME_TYPES = [
  'image/jpeg',
  'image/png',
  'image/gif',
  'image/webp',
  'application/pdf',
  'text/plain',
  'text/csv',
  'application/msword',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'application/vnd.ms-excel',
  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'application/zip',
  'application/x-7z-compressed',
  'application/json',
];

const BUCKET = 'task-attachments';

// ── Queries ──────────────────────────────────────────────────

/**
 * List attachments for a task, enriched with uploader names.
 * RLS enforces tenant isolation on select.
 */
export async function listAttachments(
  supabase: Client,
  tenantId: string,
  taskId: string,
): Promise<AttachmentWithUser[]> {
  const { data: attachments, error } = await supabase
    .from('task_attachments')
    .select('*')
    .eq('task_id', taskId)
    .eq('tenant_id', tenantId)
    .order('created_at', { ascending: false }) as { data: TaskAttachment[] | null; error: unknown };

  if (error || !attachments || attachments.length === 0) return [];

  const userIds = [...new Set(attachments.map((a) => a.user_id))];
  const { data: users } = await supabase
    .from('users')
    .select('id, name')
    .in('id', userIds) as unknown as { data: { id: string; name: string }[] | null };

  const userMap = new Map((users ?? []).map((u) => [u.id, u.name]));

  return attachments.map((a) => ({
    ...a,
    user_name: userMap.get(a.user_id) ?? 'Desconocido',
  }));
}

// ── Mutations ────────────────────────────────────────────────

/**
 * Upload a file to Supabase Storage and insert a metadata row.
 * Path pattern: `<tenant_id>/<task_id>/<timestamp>_<sanitized_filename>`.
 */
export async function uploadAttachment(
  supabase: Client,
  tenantId: string,
  taskId: string,
  userId: string,
  file: File,
): Promise<TaskAttachment> {
  const sanitizedName = file.name.replace(/[^a-zA-Z0-9._-]/g, '_');
  const storagePath = `${tenantId}/${taskId}/${Date.now()}_${sanitizedName}`;

  // Upload to storage
  const { error: uploadError } = await supabase.storage
    .from(BUCKET)
    .upload(storagePath, file, {
      contentType: file.type || 'application/octet-stream',
      upsert: false,
    });

  if (uploadError) {
    throw new Error(uploadError.message ?? 'Error al subir el archivo');
  }

  // Insert metadata row
  const { data, error: insertError } = await (supabase
    .from('task_attachments') as ReturnType<Client['from']>)
    .insert({
      tenant_id: tenantId,
      task_id: taskId,
      user_id: userId,
      file_name: file.name,
      file_size: file.size,
      mime_type: file.type || null,
      storage_path: storagePath,
    })
    .select('*')
    .single() as unknown as { data: TaskAttachment | null; error: { message: string } | null };

  if (insertError || !data) {
    // Rollback: remove the uploaded file
    await supabase.storage.from(BUCKET).remove([storagePath]);
    throw new Error(insertError?.message ?? 'Error al registrar el adjunto');
  }

  return data;
}

/**
 * Delete an attachment: remove metadata row, then delete from storage.
 * RLS enforces author-only or admin deletion on the metadata table.
 */
export async function deleteAttachment(
  supabase: Client,
  tenantId: string,
  attachmentId: string,
): Promise<void> {
  // First, fetch the storage_path before deleting the row
  const { data: attachment, error: fetchError } = await supabase
    .from('task_attachments')
    .select('storage_path')
    .eq('id', attachmentId)
    .eq('tenant_id', tenantId)
    .single() as unknown as { data: { storage_path: string } | null; error: { message: string } | null };

  if (fetchError || !attachment) {
    throw new Error(fetchError?.message ?? 'Adjunto no encontrado');
  }

  // Delete metadata row
  const { error: deleteError } = await supabase
    .from('task_attachments')
    .delete()
    .eq('id', attachmentId)
    .eq('tenant_id', tenantId) as { error: { message: string } | null };

  if (deleteError) {
    throw new Error(deleteError.message ?? 'Error al eliminar el adjunto');
  }

  // Delete from storage (best-effort — row already deleted)
  await supabase.storage.from(BUCKET).remove([attachment.storage_path]);
}

/**
 * Generate a signed download URL for an attachment.
 * Default expiry: 1 hour (3600 seconds).
 */
export async function getSignedUrl(
  supabase: Client,
  storagePath: string,
  expiresIn = 3600,
): Promise<string> {
  const { data, error } = await supabase.storage
    .from(BUCKET)
    .createSignedUrl(storagePath, expiresIn);

  if (error || !data?.signedUrl) {
    throw new Error(error?.message ?? 'Error al generar la URL de descarga');
  }

  return data.signedUrl;
}
