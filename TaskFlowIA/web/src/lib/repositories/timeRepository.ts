import type { SupabaseClient } from '@supabase/supabase-js';
import type { Database, Timer, TimeEntry } from '../supabase/types';

type Client = SupabaseClient<Database>;

// ── Return types ─────────────────────────────────────────────

export interface TimeEntryWithUser extends TimeEntry {
  user_name: string;
}

// ── Timer queries ────────────────────────────────────────────

/**
 * Get the user's active timer (stopped_at IS NULL).
 * Returns null if no timer is running.
 * The unique index `uq_active_timer_per_user` guarantees at most one.
 */
export async function getActiveTimer(
  supabase: Client,
  tenantId: string,
  userId: string,
): Promise<Timer | null> {
  const { data, error } = await supabase
    .from('timers')
    .select('*')
    .eq('tenant_id', tenantId)
    .eq('user_id', userId)
    .is('stopped_at', null)
    .maybeSingle() as unknown as { data: Timer | null; error: { message: string } | null };

  if (error) throw new Error(error.message ?? 'Error al obtener el timer activo');
  return data;
}

/**
 * Start a timer for a task.
 * Relies on the unique index to prevent multiple active timers.
 */
export async function startTimer(
  supabase: Client,
  tenantId: string,
  taskId: string,
  userId: string,
): Promise<Timer> {
  const { data, error } = await (supabase
    .from('timers') as ReturnType<Client['from']>)
    .insert({
      tenant_id: tenantId,
      task_id: taskId,
      user_id: userId,
    })
    .select('*')
    .single() as unknown as { data: Timer | null; error: { message: string } | null };

  if (error || !data) {
    const msg = error?.message ?? 'Error al iniciar el timer';
    // Unique constraint violation → already running
    if (msg.includes('uq_active_timer_per_user') || msg.includes('unique')) {
      throw new Error('Ya tienes un timer activo. Detén el actual antes de iniciar uno nuevo.');
    }
    throw new Error(msg);
  }
  return data;
}

/**
 * Stop an active timer and create the corresponding time_entry.
 * Calculates elapsed minutes from started_at to now.
 * Returns the created time_entry.
 */
export async function stopTimer(
  supabase: Client,
  tenantId: string,
  timerId: string,
  userId: string,
): Promise<TimeEntry> {
  // 1. Fetch the timer
  const { data: timer, error: fetchError } = await supabase
    .from('timers')
    .select('*')
    .eq('id', timerId)
    .eq('tenant_id', tenantId)
    .eq('user_id', userId)
    .is('stopped_at', null)
    .single() as unknown as { data: Timer | null; error: { message: string } | null };

  if (fetchError || !timer) {
    throw new Error(fetchError?.message ?? 'Timer no encontrado o ya detenido');
  }

  // 2. Calculate elapsed minutes (minimum 1)
  const started = new Date(timer.started_at).getTime();
  const now = Date.now();
  const elapsedMinutes = Math.max(1, Math.round((now - started) / 60000));

  // 3. Stop the timer
  const { error: updateError } = await (supabase
    .from('timers') as ReturnType<Client['from']>)
    .update({ stopped_at: new Date().toISOString() })
    .eq('id', timerId)
    .eq('tenant_id', tenantId) as { error: { message: string } | null };

  if (updateError) {
    throw new Error(updateError.message ?? 'Error al detener el timer');
  }

  // 4. Create time_entry with source='timer'
  const today = new Date().toISOString().split('T')[0];
  const { data: entry, error: insertError } = await (supabase
    .from('time_entries') as ReturnType<Client['from']>)
    .insert({
      tenant_id: tenantId,
      task_id: timer.task_id,
      user_id: userId,
      date: today,
      minutes: elapsedMinutes,
      source: 'timer',
      note: null,
    })
    .select('*')
    .single() as unknown as { data: TimeEntry | null; error: { message: string } | null };

  if (insertError || !entry) {
    throw new Error(insertError?.message ?? 'Error al registrar el tiempo');
  }

  return entry;
}

// ── Time entry queries ───────────────────────────────────────

/**
 * List time entries for a task, enriched with user names.
 * Admins/jefes see all entries; members see only their own (via RLS).
 */
export async function listTimeEntries(
  supabase: Client,
  tenantId: string,
  taskId: string,
): Promise<TimeEntryWithUser[]> {
  const { data: entries, error } = await supabase
    .from('time_entries')
    .select('*')
    .eq('task_id', taskId)
    .eq('tenant_id', tenantId)
    .order('date', { ascending: false }) as { data: TimeEntry[] | null; error: unknown };

  if (error || !entries || entries.length === 0) return [];

  const userIds = [...new Set(entries.map((e) => e.user_id))];
  const { data: users } = await supabase
    .from('users')
    .select('id, name')
    .in('id', userIds) as unknown as { data: { id: string; name: string }[] | null };

  const userMap = new Map((users ?? []).map((u) => [u.id, u.name]));

  return entries.map((e) => ({
    ...e,
    user_name: userMap.get(e.user_id) ?? 'Desconocido',
  }));
}

/**
 * Get total tracked minutes for a task.
 */
export async function getTaskTotalMinutes(
  supabase: Client,
  tenantId: string,
  taskId: string,
): Promise<number> {
  const { data, error } = await supabase
    .from('time_entries')
    .select('minutes')
    .eq('task_id', taskId)
    .eq('tenant_id', tenantId) as { data: { minutes: number }[] | null; error: unknown };

  if (error || !data) return 0;
  return data.reduce((sum, e) => sum + e.minutes, 0);
}

// ── Manual entry ─────────────────────────────────────────────

/**
 * Create a manual time entry for a task.
 */
export async function createManualEntry(
  supabase: Client,
  tenantId: string,
  taskId: string,
  userId: string,
  date: string,
  minutes: number,
  note: string | null,
): Promise<TimeEntry> {
  const { data, error } = await (supabase
    .from('time_entries') as ReturnType<Client['from']>)
    .insert({
      tenant_id: tenantId,
      task_id: taskId,
      user_id: userId,
      date,
      minutes,
      source: 'manual',
      note,
    })
    .select('*')
    .single() as unknown as { data: TimeEntry | null; error: { message: string } | null };

  if (error || !data) {
    throw new Error(error?.message ?? 'Error al registrar el tiempo');
  }
  return data;
}

// ── Timesheet queries ────────────────────────────────────────

export interface TimesheetEntry extends TimeEntry {
  task_title: string;
  project_name: string;
}

/**
 * List the current user's time entries within a date range,
 * enriched with task title and project name.
 * Admin/jefe can optionally view another user via `targetUserId`.
 */
export async function listEntriesByDateRange(
  supabase: Client,
  tenantId: string,
  userId: string,
  from: string,
  to: string,
  targetUserId?: string,
): Promise<TimesheetEntry[]> {
  const lookupUserId = targetUserId ?? userId;

  const { data: entries, error } = await supabase
    .from('time_entries')
    .select('*')
    .eq('tenant_id', tenantId)
    .eq('user_id', lookupUserId)
    .gte('date', from)
    .lte('date', to)
    .order('date', { ascending: true })
    .order('created_at', { ascending: true }) as { data: TimeEntry[] | null; error: unknown };

  if (error || !entries || entries.length === 0) return [];

  // Enrich with task titles and project names
  const taskIds = [...new Set(entries.map((e) => e.task_id))];
  const { data: tasks } = await supabase
    .from('tasks')
    .select('id, title, project_id')
    .in('id', taskIds) as unknown as { data: { id: string; title: string; project_id: string }[] | null };

  const taskMap = new Map((tasks ?? []).map((t) => [t.id, t]));

  const projectIds = [...new Set((tasks ?? []).map((t) => t.project_id))];
  let projectMap = new Map<string, string>();
  if (projectIds.length > 0) {
    const { data: projects } = await supabase
      .from('projects')
      .select('id, name')
      .in('id', projectIds) as unknown as { data: { id: string; name: string }[] | null };
    projectMap = new Map((projects ?? []).map((p) => [p.id, p.name]));
  }

  return entries.map((e) => {
    const task = taskMap.get(e.task_id);
    return {
      ...e,
      task_title: task?.title ?? 'Tarea eliminada',
      project_name: task ? (projectMap.get(task.project_id) ?? 'Proyecto eliminado') : '—',
    };
  });
}

/**
 * Update a time entry's minutes and/or note.
 * Enforces ownership: only the entry's creator can update (+ RLS).
 */
export async function updateTimeEntry(
  supabase: Client,
  tenantId: string,
  entryId: string,
  userId: string,
  updates: { minutes?: number; note?: string | null },
): Promise<TimeEntry> {
  const payload: Record<string, unknown> = {};
  if (updates.minutes !== undefined) payload.minutes = updates.minutes;
  if (updates.note !== undefined) payload.note = updates.note;

  if (Object.keys(payload).length === 0) {
    throw new Error('No hay cambios para guardar');
  }

  const { data, error } = await (supabase
    .from('time_entries') as ReturnType<Client['from']>)
    .update(payload)
    .eq('id', entryId)
    .eq('tenant_id', tenantId)
    .eq('user_id', userId)
    .select('*')
    .single() as unknown as { data: TimeEntry | null; error: { message: string } | null };

  if (error || !data) {
    throw new Error(error?.message ?? 'No se pudo actualizar el registro');
  }
  return data;
}

/**
 * Delete a time entry.
 * Enforces ownership at app level. Note: requires DELETE RLS policy on
 * `time_entries` to succeed at database level.
 */
export async function deleteTimeEntry(
  supabase: Client,
  tenantId: string,
  entryId: string,
  userId: string,
): Promise<void> {
  const { error } = await (supabase
    .from('time_entries') as ReturnType<Client['from']>)
    .delete()
    .eq('id', entryId)
    .eq('tenant_id', tenantId)
    .eq('user_id', userId) as { error: { message: string } | null };

  if (error) {
    throw new Error(error.message ?? 'No se pudo eliminar el registro');
  }
}

/**
 * Check if the authenticated user has an admin or jefe role within the tenant.
 * Used for RBAC decisions in the web layer.
 */
export async function userIsAdminOrJefe(
  supabase: Client,
  tenantId: string,
  userId: string,
): Promise<boolean> {
  const { data } = await supabase
    .from('user_roles')
    .select('role_id')
    .eq('user_id', userId)
    .eq('tenant_id', tenantId) as unknown as { data: { role_id: string }[] | null };

  if (!data || data.length === 0) return false;

  const roleIds = data.map((r) => r.role_id);
  const { data: roles } = await supabase
    .from('roles')
    .select('name')
    .in('id', roleIds)
    .eq('tenant_id', tenantId) as unknown as { data: { name: string }[] | null };

  return (roles ?? []).some((r) => r.name === 'admin_empresa' || r.name === 'jefe_proyecto');
}
