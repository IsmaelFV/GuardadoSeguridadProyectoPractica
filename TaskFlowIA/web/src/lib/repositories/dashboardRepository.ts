import type { SupabaseClient } from '@supabase/supabase-js';
import type { Database, Task, TimeEntry, Project } from '../supabase/types';

type Client = SupabaseClient<Database>;

// ── Return types ─────────────────────────────────────────────

export interface DashboardStats {
  totalProjects: number;
  activeProjects: number;
  totalTasks: number;
  completedTasks: number;
  trackedMinutes: number;
  activeMembers: number;
}

export interface TaskBreakdown {
  todo: number;
  in_progress: number;
  done: number;
  blocked: number;
}

export interface RecentActivityItem {
  id: string;
  type: 'task_created' | 'task_completed' | 'time_logged' | 'project_created';
  title: string;
  detail: string | null;
  created_at: string;
}

// ── Queries ──────────────────────────────────────────────────

/**
 * Fetch aggregate stats for a tenant dashboard.
 * All counts are scoped to `tenant_id`; RLS adds an extra safety layer.
 */
export async function getDashboardStats(
  supabase: Client,
  tenantId: string,
): Promise<DashboardStats> {
  const [projects, tasks, time, members] = await Promise.all([
    supabase
      .from('projects')
      .select('status', { count: 'exact', head: true })
      .eq('tenant_id', tenantId),
    supabase
      .from('tasks')
      .select('status', { count: 'exact', head: true })
      .eq('tenant_id', tenantId),
    supabase
      .from('tasks')
      .select('status', { count: 'exact', head: true })
      .eq('tenant_id', tenantId)
      .eq('status', 'done'),
    supabase
      .from('users')
      .select('id', { count: 'exact', head: true })
      .eq('tenant_id', tenantId)
      .eq('status', 'active'),
  ]);

  // Active projects (not archived/completed)
  const { count: activeProjectCount } = await supabase
    .from('projects')
    .select('id', { count: 'exact', head: true })
    .eq('tenant_id', tenantId)
    .in('status', ['active', 'paused']);

  // Total tracked minutes (all time)
  const { data: timeData } = await supabase
    .from('time_entries')
    .select('*')
    .eq('tenant_id', tenantId) as { data: Pick<TimeEntry, 'minutes'>[] | null };

  const trackedMinutes = (timeData ?? []).reduce((sum, row) => sum + row.minutes, 0);

  return {
    totalProjects: projects.count ?? 0,
    activeProjects: activeProjectCount ?? 0,
    totalTasks: tasks.count ?? 0,
    completedTasks: time.count ?? 0,
    trackedMinutes,
    activeMembers: members.count ?? 0,
  };
}

/**
 * Count tasks grouped by status for a tenant.
 */
export async function getTaskBreakdown(
  supabase: Client,
  tenantId: string,
): Promise<TaskBreakdown> {
  const statuses = ['todo', 'in_progress', 'done', 'blocked'] as const;
  const results = await Promise.all(
    statuses.map((s) =>
      supabase
        .from('tasks')
        .select('id', { count: 'exact', head: true })
        .eq('tenant_id', tenantId)
        .eq('status', s),
    ),
  );

  return {
    todo: results[0].count ?? 0,
    in_progress: results[1].count ?? 0,
    done: results[2].count ?? 0,
    blocked: results[3].count ?? 0,
  };
}

/**
 * Build a "recent activity" feed from real data sources.
 *
 * IMPORTANT — No dedicated `activity_log` table exists in the schema.
 * We synthesise activity by fetching recent rows from tasks, time_entries,
 * and projects, then merging + sorting by `created_at` DESC.
 *
 * A proper `activity_log` table (with actor, action, entity, etc.) is
 * recommended for production use — see docs/dashboard_web_report.md.
 */
export async function getRecentActivity(
  supabase: Client,
  tenantId: string,
  limit = 10,
): Promise<RecentActivityItem[]> {
  const items: RecentActivityItem[] = [];

  // 1. Recently created tasks
  const { data: newTasks } = await supabase
    .from('tasks')
    .select('*')
    .eq('tenant_id', tenantId)
    .order('created_at', { ascending: false })
    .limit(limit) as { data: Pick<Task, 'id' | 'title' | 'created_at'>[] | null };

  for (const t of newTasks ?? []) {
    items.push({
      id: `task-new-${t.id}`,
      type: 'task_created',
      title: t.title,
      detail: null,
      created_at: t.created_at,
    });
  }

  // 2. Recently completed tasks
  const { data: doneTasks } = await supabase
    .from('tasks')
    .select('*')
    .eq('tenant_id', tenantId)
    .eq('status', 'done')
    .order('updated_at', { ascending: false })
    .limit(limit) as { data: Pick<Task, 'id' | 'title' | 'updated_at'>[] | null };

  for (const t of doneTasks ?? []) {
    items.push({
      id: `task-done-${t.id}`,
      type: 'task_completed',
      title: t.title,
      detail: null,
      created_at: t.updated_at,
    });
  }

  // 3. Recent time entries
  const { data: timeEntries } = await supabase
    .from('time_entries')
    .select('*')
    .eq('tenant_id', tenantId)
    .order('created_at', { ascending: false })
    .limit(limit) as { data: Pick<TimeEntry, 'id' | 'minutes' | 'note' | 'created_at'>[] | null };

  for (const te of timeEntries ?? []) {
    const hours = Math.floor(te.minutes / 60);
    const mins = te.minutes % 60;
    const duration = hours > 0 ? `${hours}h ${mins}m` : `${mins}m`;
    items.push({
      id: `time-${te.id}`,
      type: 'time_logged',
      title: `${duration} registrado`,
      detail: te.note,
      created_at: te.created_at,
    });
  }

  // 4. Recently created projects
  const { data: newProjects } = await supabase
    .from('projects')
    .select('*')
    .eq('tenant_id', tenantId)
    .order('created_at', { ascending: false })
    .limit(limit) as { data: Pick<Project, 'id' | 'name' | 'created_at'>[] | null };

  for (const p of newProjects ?? []) {
    items.push({
      id: `project-${p.id}`,
      type: 'project_created',
      title: p.name,
      detail: null,
      created_at: p.created_at,
    });
  }

  // Merge, sort DESC, take `limit`
  items.sort((a, b) => new Date(b.created_at).getTime() - new Date(a.created_at).getTime());
  return items.slice(0, limit);
}
