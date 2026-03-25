/**
 * Report Repository — server-side aggregation queries for the reports module.
 *
 * Mirrors Flutter's report_repository.dart but executes on the Astro server.
 * All queries rely on Supabase RLS: admin/jefe see tenant-wide data,
 * miembro sees only own entries + assigned projects.
 */

import type { SupabaseClient } from '@supabase/supabase-js';
import type { Database } from '../supabase/types';

type Client = SupabaseClient<Database>;

// ── Return types ─────────────────────────────────────────────

export interface TaskTimeRow {
  task_id: string;
  task_title: string;
  task_status: string;
  estimate_minutes: number | null;
  total_minutes: number;
  entry_count: number;
}

export interface ProjectReportRow {
  project_id: string;
  project_name: string;
  budget_hours: number | null;
  total_minutes: number;
  entry_count: number;
  task_count: number;
  tasks: TaskTimeRow[];
}

export interface UserReportRow {
  user_id: string;
  user_name: string;
  user_email: string;
  total_minutes: number;
  entry_count: number;
}

export interface ReportFilters {
  projectId?: string;
  userId?: string;
  from?: string; // YYYY-MM-DD
  to?: string;   // YYYY-MM-DD
}

export interface ReportData {
  projects: ProjectReportRow[];
  users: UserReportRow[];
  totalMinutes: number;
  totalEntries: number;
  totalEstimateMinutes: number;
}

// ── Helpers ──────────────────────────────────────────────────

function sumBy<T>(arr: T[], fn: (item: T) => number): number {
  return arr.reduce((s, item) => s + fn(item), 0);
}

// ── Main query ───────────────────────────────────────────────

/**
 * Build a full report for the tenant with optional filters.
 * RLS handles visibility: admin/jefe see everything, miembro only own data.
 */
export async function getReport(
  supabase: Client,
  tenantId: string,
  filters: ReportFilters,
): Promise<ReportData> {
  // 1. Fetch time entries (RLS scoped)
  let teQuery = supabase
    .from('time_entries')
    .select('id, task_id, user_id, date, minutes')
    .eq('tenant_id', tenantId);

  if (filters.userId) teQuery = teQuery.eq('user_id', filters.userId);
  if (filters.from) teQuery = teQuery.gte('date', filters.from);
  if (filters.to) teQuery = teQuery.lte('date', filters.to);

  const { data: rawEntries, error: teErr } = await teQuery as unknown as {
    data: { id: string; task_id: string; user_id: string; date: string; minutes: number }[] | null;
    error: { message: string } | null;
  };
  if (teErr) throw new Error(teErr.message);
  const entries = rawEntries ?? [];

  // 2. Collect unique task & user IDs
  const taskIds = [...new Set(entries.map((e) => e.task_id))];
  const userIds = [...new Set(entries.map((e) => e.user_id))];

  // Early exit
  if (taskIds.length === 0) {
    return { projects: [], users: [], totalMinutes: 0, totalEntries: 0, totalEstimateMinutes: 0 };
  }

  // 3. Fetch tasks (with project_id, estimate_minutes)
  let taskQuery = supabase
    .from('tasks')
    .select('id, title, status, project_id, estimate_minutes')
    .eq('tenant_id', tenantId)
    .in('id', taskIds);

  if (filters.projectId) taskQuery = taskQuery.eq('project_id', filters.projectId);

  const { data: rawTasks, error: tErr } = await taskQuery as unknown as {
    data: { id: string; title: string; status: string; project_id: string; estimate_minutes: number | null }[] | null;
    error: { message: string } | null;
  };
  if (tErr) throw new Error(tErr.message);
  const tasks = rawTasks ?? [];

  const taskMap = new Map(tasks.map((t) => [t.id, t]));
  const projectIds = [...new Set(tasks.map((t) => t.project_id))];

  // Filter entries to only those whose task is in the result set (project filter may have excluded some)
  const validTaskIds = new Set(tasks.map((t) => t.id));
  const filteredEntries = entries.filter((e) => validTaskIds.has(e.task_id));

  // 4. Fetch projects
  const { data: rawProjects, error: pErr } = await (supabase
    .from('projects')
    .select('id, name, budget_hours')
    .eq('tenant_id', tenantId)
    .in('id', projectIds)) as unknown as {
    data: { id: string; name: string; budget_hours: number | null }[] | null;
    error: { message: string } | null;
  };
  if (pErr) throw new Error(pErr.message);
  const projects = rawProjects ?? [];
  const projectMap = new Map(projects.map((p) => [p.id, p]));

  // 5. Fetch users
  const { data: rawUsers, error: uErr } = await (supabase
    .from('users')
    .select('id, name, email')
    .eq('tenant_id', tenantId)
    .in('id', userIds)) as unknown as {
    data: { id: string; name: string; email: string }[] | null;
    error: { message: string } | null;
  };
  if (uErr) throw new Error(uErr.message);
  const users = rawUsers ?? [];
  const userMap = new Map(users.map((u) => [u.id, u]));

  // ── In-memory aggregation ──────────────────────────────────

  // Group entries by task
  const byTask = new Map<string, { minutes: number; count: number }>();
  for (const e of filteredEntries) {
    const cur = byTask.get(e.task_id) ?? { minutes: 0, count: 0 };
    cur.minutes += e.minutes;
    cur.count += 1;
    byTask.set(e.task_id, cur);
  }

  // Build task rows
  const taskRows: TaskTimeRow[] = [];
  for (const [taskId, agg] of byTask) {
    const t = taskMap.get(taskId);
    if (!t) continue;
    taskRows.push({
      task_id: taskId,
      task_title: t.title,
      task_status: t.status,
      estimate_minutes: t.estimate_minutes,
      total_minutes: agg.minutes,
      entry_count: agg.count,
    });
  }

  // Group task rows by project
  const byProject = new Map<string, TaskTimeRow[]>();
  for (const row of taskRows) {
    const t = taskMap.get(row.task_id);
    if (!t) continue;
    const list = byProject.get(t.project_id) ?? [];
    list.push(row);
    byProject.set(t.project_id, list);
  }

  const projectRows: ProjectReportRow[] = [];
  for (const [projId, taskList] of byProject) {
    const p = projectMap.get(projId);
    projectRows.push({
      project_id: projId,
      project_name: p?.name ?? 'Sin proyecto',
      budget_hours: p?.budget_hours ?? null,
      total_minutes: sumBy(taskList, (r) => r.total_minutes),
      entry_count: sumBy(taskList, (r) => r.entry_count),
      task_count: taskList.length,
      tasks: taskList.sort((a, b) => b.total_minutes - a.total_minutes),
    });
  }
  projectRows.sort((a, b) => b.total_minutes - a.total_minutes);

  // Group entries by user
  const byUser = new Map<string, { minutes: number; count: number }>();
  for (const e of filteredEntries) {
    const cur = byUser.get(e.user_id) ?? { minutes: 0, count: 0 };
    cur.minutes += e.minutes;
    cur.count += 1;
    byUser.set(e.user_id, cur);
  }

  const userRows: UserReportRow[] = [];
  for (const [uid, agg] of byUser) {
    const u = userMap.get(uid);
    userRows.push({
      user_id: uid,
      user_name: u?.name ?? '',
      user_email: u?.email ?? '',
      total_minutes: agg.minutes,
      entry_count: agg.count,
    });
  }
  userRows.sort((a, b) => b.total_minutes - a.total_minutes);

  return {
    projects: projectRows,
    users: userRows,
    totalMinutes: sumBy(projectRows, (r) => r.total_minutes),
    totalEntries: sumBy(projectRows, (r) => r.entry_count),
    totalEstimateMinutes: sumBy(
      taskRows,
      (r) => r.estimate_minutes ?? 0,
    ),
  };
}

// ── CSV generation ───────────────────────────────────────────

function csvEscape(value: string): string {
  if (/[",\r\n]/.test(value)) {
    return '"' + value.replace(/"/g, '""') + '"';
  }
  return value;
}

function fmtTime(minutes: number): string {
  const h = Math.floor(minutes / 60);
  const m = minutes % 60;
  return h > 0 ? `${h}h ${m}m` : `${m}m`;
}

export function reportToCsv(data: ReportData): string {
  const lines: string[] = [];

  // Header
  lines.push('Reporte de Tiempo');
  lines.push(`Total,${csvEscape(fmtTime(data.totalMinutes))},${data.totalEntries} registros`);
  lines.push(`Estimado,${csvEscape(fmtTime(data.totalEstimateMinutes))}`);
  lines.push('');

  // By project
  lines.push('Proyecto,Presupuesto,Tiempo Real,Estimado Tareas,Registros,Tareas');
  for (const p of data.projects) {
    const budget = p.budget_hours != null ? `${p.budget_hours}h` : '-';
    const estMin = sumBy(p.tasks, (t) => t.estimate_minutes ?? 0);
    lines.push([
      csvEscape(p.project_name),
      budget,
      fmtTime(p.total_minutes),
      fmtTime(estMin),
      String(p.entry_count),
      String(p.task_count),
    ].join(','));
  }
  lines.push('');

  // Task detail
  lines.push('Proyecto,Tarea,Estado,Estimado,Real,Registros');
  for (const p of data.projects) {
    for (const t of p.tasks) {
      lines.push([
        csvEscape(p.project_name),
        csvEscape(t.task_title),
        t.task_status,
        t.estimate_minutes != null ? fmtTime(t.estimate_minutes) : '-',
        fmtTime(t.total_minutes),
        String(t.entry_count),
      ].join(','));
    }
  }
  lines.push('');

  // By user
  lines.push('Usuario,Email,Tiempo Total,Registros');
  for (const u of data.users) {
    lines.push([
      csvEscape(u.user_name),
      csvEscape(u.user_email),
      fmtTime(u.total_minutes),
      String(u.entry_count),
    ].join(','));
  }

  return lines.join('\r\n');
}

// ── Dropdown helpers (for filter selects) ────────────────────

export async function listProjectsForFilter(
  supabase: Client,
  tenantId: string,
): Promise<{ id: string; name: string }[]> {
  const { data, error } = await (supabase
    .from('projects')
    .select('id, name')
    .eq('tenant_id', tenantId)
    .order('name')) as unknown as {
    data: { id: string; name: string }[] | null;
    error: { message: string } | null;
  };
  if (error) throw new Error(error.message);
  return data ?? [];
}

export async function listUsersForFilter(
  supabase: Client,
  tenantId: string,
): Promise<{ id: string; name: string; email: string }[]> {
  const { data, error } = await (supabase
    .from('users')
    .select('id, name, email')
    .eq('tenant_id', tenantId)
    .eq('status', 'active')
    .order('name')) as unknown as {
    data: { id: string; name: string; email: string }[] | null;
    error: { message: string } | null;
  };
  if (error) throw new Error(error.message);
  return data ?? [];
}
