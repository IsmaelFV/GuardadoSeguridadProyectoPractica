import type { SupabaseClient } from '@supabase/supabase-js';
import type { Database, Notification } from '../supabase/types';

type Client = SupabaseClient<Database>;

// ── Return types ─────────────────────────────────────────────

export interface NotificationItem extends Notification {
  title: string;
  message: string;
}

function toItem(n: Notification): NotificationItem {
  const payload = (n.payload_json ?? {}) as Record<string, unknown>;
  return {
    ...n,
    title: typeof payload.title === 'string' ? payload.title : n.type,
    message: typeof payload.message === 'string' ? payload.message : '',
  };
}

// ── Queries ──────────────────────────────────────────────────

export async function listNotifications(
  supabase: Client,
  tenantId: string,
  userId: string,
  limit = 30,
): Promise<NotificationItem[]> {
  const { data, error } = await supabase
    .from('notifications')
    .select('*')
    .eq('tenant_id', tenantId)
    .eq('user_id', userId)
    .order('created_at', { ascending: false })
    .limit(limit) as unknown as { data: Notification[] | null; error: { message: string } | null };

  if (error) throw new Error(error.message);
  return (data ?? []).map(toItem);
}

export async function getUnreadCount(
  supabase: Client,
  tenantId: string,
  userId: string,
): Promise<number> {
  const { count, error } = await supabase
    .from('notifications')
    .select('id', { count: 'exact', head: true })
    .eq('tenant_id', tenantId)
    .eq('user_id', userId)
    .is('read_at', null) as unknown as { count: number | null; error: { message: string } | null };

  if (error) throw new Error(error.message);
  return count ?? 0;
}

export async function markAsRead(
  supabase: Client,
  tenantId: string,
  userId: string,
  notificationId: string,
): Promise<void> {
  const { error } = await (supabase
    .from('notifications') as ReturnType<Client['from']>)
    .update({ read_at: new Date().toISOString() })
    .eq('id', notificationId)
    .eq('tenant_id', tenantId)
    .eq('user_id', userId)
    .is('read_at', null) as { error: { message: string } | null };

  if (error) throw new Error(error.message);
}

export async function markAllAsRead(
  supabase: Client,
  tenantId: string,
  userId: string,
): Promise<number> {
  const { data, error } = await (supabase
    .from('notifications') as ReturnType<Client['from']>)
    .update({ read_at: new Date().toISOString() })
    .eq('tenant_id', tenantId)
    .eq('user_id', userId)
    .is('read_at', null)
    .select('id') as unknown as { data: { id: string }[] | null; error: { message: string } | null };

  if (error) throw new Error(error.message);
  return data?.length ?? 0;
}
