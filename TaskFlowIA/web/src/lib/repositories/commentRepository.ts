import type { SupabaseClient } from '@supabase/supabase-js';
import type { Database, TaskComment } from '../supabase/types';

type Client = SupabaseClient<Database>;

// ── Return types ─────────────────────────────────────────────

export interface CommentWithUser extends TaskComment {
  user_name: string;
}

// ── Queries ──────────────────────────────────────────────────

/**
 * List comments for a task, enriched with user names.
 * RLS enforces tenant + project-member access on select.
 */
export async function listComments(
  supabase: Client,
  tenantId: string,
  taskId: string,
): Promise<CommentWithUser[]> {
  const { data: comments, error } = await supabase
    .from('task_comments')
    .select('*')
    .eq('task_id', taskId)
    .eq('tenant_id', tenantId)
    .order('created_at', { ascending: true }) as { data: TaskComment[] | null; error: unknown };

  if (error || !comments || comments.length === 0) return [];

  const userIds = [...new Set(comments.map((c) => c.user_id))];
  const { data: users } = await supabase
    .from('users')
    .select('id, name')
    .in('id', userIds) as unknown as { data: { id: string; name: string }[] | null };

  const userMap = new Map((users ?? []).map((u) => [u.id, u.name]));

  return comments.map((c) => ({
    ...c,
    user_name: userMap.get(c.user_id) ?? 'Desconocido',
  }));
}

// ── Mutations ────────────────────────────────────────────────

/**
 * Create a comment on a task.
 * RLS INSERT requires project membership + user_id = auth.uid().
 */
export async function createComment(
  supabase: Client,
  tenantId: string,
  taskId: string,
  userId: string,
  body: string,
): Promise<TaskComment> {
  const { data, error } = await (supabase
    .from('task_comments') as ReturnType<Client['from']>)
    .insert({
      tenant_id: tenantId,
      task_id: taskId,
      user_id: userId,
      body,
    })
    .select('*')
    .single() as unknown as { data: TaskComment | null; error: { message: string } | null };

  if (error || !data) {
    throw new Error(error?.message ?? 'Error al crear el comentario');
  }
  return data;
}

/**
 * Delete a comment. RLS enforces author-only deletion.
 */
export async function deleteComment(
  supabase: Client,
  tenantId: string,
  commentId: string,
): Promise<void> {
  const { error } = await supabase
    .from('task_comments')
    .delete()
    .eq('id', commentId)
    .eq('tenant_id', tenantId) as { error: { message: string } | null };

  if (error) {
    throw new Error(error.message ?? 'Error al eliminar el comentario');
  }
}
