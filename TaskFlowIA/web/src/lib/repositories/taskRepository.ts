import type { SupabaseClient } from '@supabase/supabase-js';
import type { Database, Task, TaskStatus, TaskPriority } from '../supabase/types';

type Client = SupabaseClient<Database>;

// ── Filter / paging types ────────────────────────────────────

export interface TaskFilters {
  status?: TaskStatus;
  priority?: TaskPriority;
  assignee_id?: string;
  project_id?: string;
  search?: string;
}

export interface Paging {
  page: number;
  pageSize: number;
}

export interface TaskWithMeta extends Task {
  project_name: string;
  assignee_name: string | null;
}

export interface PaginatedTasks {
  data: TaskWithMeta[];
  total: number;
  page: number;
  pageSize: number;
}

export interface CreateTaskInput {
  project_id: string;
  title: string;
  status?: TaskStatus;
  priority?: TaskPriority;
  estimate_minutes?: number | null;
  due_date?: string | null;
  assignee_id?: string | null;
  parent_task_id?: string | null;
}

export interface UpdateTaskInput {
  title?: string;
  status?: TaskStatus;
  priority?: TaskPriority;
  estimate_minutes?: number | null;
  due_date?: string | null;
  assignee_id?: string | null;
  parent_task_id?: string | null;
}

// ── Helpers ──────────────────────────────────────────────────

const VALID_STATUSES: TaskStatus[] = ['todo', 'in_progress', 'done', 'blocked', 'cancelled'];
const VALID_PRIORITIES: TaskPriority[] = ['low', 'medium', 'high', 'urgent'];

export { VALID_STATUSES, VALID_PRIORITIES };

// ── Queries ──────────────────────────────────────────────────

/**
 * List tasks for a tenant with optional filters and pagination.
 * Enriches each task with project_name and assignee_name via
 * secondary lookups (hand-written DB types don't support nested selects).
 */
export async function listTasks(
  supabase: Client,
  tenantId: string,
  filters: TaskFilters = {},
  paging: Paging = { page: 1, pageSize: 20 },
): Promise<PaginatedTasks> {
  const { page, pageSize } = paging;
  const from = (page - 1) * pageSize;
  const to = from + pageSize - 1;

  let query = supabase
    .from('tasks')
    .select('*', { count: 'exact' })
    .eq('tenant_id', tenantId)
    .order('updated_at', { ascending: false })
    .range(from, to);

  if (filters.status) query = query.eq('status', filters.status);
  if (filters.priority) query = query.eq('priority', filters.priority);
  if (filters.assignee_id) query = query.eq('assignee_id', filters.assignee_id);
  if (filters.project_id) query = query.eq('project_id', filters.project_id);
  if (filters.search) query = query.ilike('title', `%${filters.search}%`);

  const { data, count, error } = await query as {
    data: Task[] | null;
    count: number | null;
    error: unknown;
  };

  if (error || !data) return { data: [], total: 0, page, pageSize };

  // Enrich with project names and assignee names
  const projectIds = [...new Set(data.map((t) => t.project_id))];
  const assigneeIds = [...new Set(data.filter((t) => t.assignee_id).map((t) => t.assignee_id!))];

  const [projectsRes, usersRes] = await Promise.all([
    projectIds.length > 0
      ? supabase.from('projects').select('id, name').in('id', projectIds) as unknown as { data: { id: string; name: string }[] | null }
      : { data: [] as { id: string; name: string }[] },
    assigneeIds.length > 0
      ? supabase.from('users').select('id, name').in('id', assigneeIds) as unknown as { data: { id: string; name: string }[] | null }
      : { data: [] as { id: string; name: string }[] },
  ]);

  const projectMap = new Map((projectsRes.data ?? []).map((p) => [p.id, p.name]));
  const userMap = new Map((usersRes.data ?? []).map((u) => [u.id, u.name]));

  const enriched: TaskWithMeta[] = data.map((t) => ({
    ...t,
    project_name: projectMap.get(t.project_id) ?? 'Desconocido',
    assignee_name: t.assignee_id ? (userMap.get(t.assignee_id) ?? null) : null,
  }));

  return { data: enriched, total: count ?? 0, page, pageSize };
}

/**
 * List tasks for a specific project (no pagination, simpler).
 */
export async function listByProject(
  supabase: Client,
  tenantId: string,
  projectId: string,
  filters: Pick<TaskFilters, 'status' | 'priority' | 'assignee_id' | 'search'> = {},
): Promise<TaskWithMeta[]> {
  let query = supabase
    .from('tasks')
    .select('*')
    .eq('tenant_id', tenantId)
    .eq('project_id', projectId)
    .order('updated_at', { ascending: false });

  if (filters.status) query = query.eq('status', filters.status);
  if (filters.priority) query = query.eq('priority', filters.priority);
  if (filters.assignee_id) query = query.eq('assignee_id', filters.assignee_id);
  if (filters.search) query = query.ilike('title', `%${filters.search}%`);

  const { data, error } = await query as { data: Task[] | null; error: unknown };
  if (error || !data) return [];

  // Enrich with assignee names
  const assigneeIds = [...new Set(data.filter((t) => t.assignee_id).map((t) => t.assignee_id!))];
  let userMap = new Map<string, string>();

  if (assigneeIds.length > 0) {
    const { data: users } = await supabase
      .from('users')
      .select('id, name')
      .in('id', assigneeIds) as { data: { id: string; name: string }[] | null };
    userMap = new Map((users ?? []).map((u) => [u.id, u.name]));
  }

  // Get project name once
  const { data: proj } = await supabase
    .from('projects')
    .select('name')
    .eq('id', projectId)
    .single() as { data: { name: string } | null; error: unknown };

  const projectName = proj?.name ?? 'Desconocido';

  return data.map((t) => ({
    ...t,
    project_name: projectName,
    assignee_name: t.assignee_id ? (userMap.get(t.assignee_id) ?? null) : null,
  }));
}

/**
 * Get a single task by ID, scoped to tenant.
 */
export async function getTask(
  supabase: Client,
  tenantId: string,
  taskId: string,
): Promise<Task | null> {
  const { data, error } = await supabase
    .from('tasks')
    .select('*')
    .eq('id', taskId)
    .eq('tenant_id', tenantId)
    .single() as { data: Task | null; error: unknown };

  if (error || !data) return null;
  return data;
}

// ── Mutations ────────────────────────────────────────────────

/**
 * Create a task. RLS INSERT requires is_project_member.
 */
export async function createTask(
  supabase: Client,
  tenantId: string,
  input: CreateTaskInput,
): Promise<Task> {
  const { data, error } = await (supabase
    .from('tasks') as ReturnType<Client['from']>)
    .insert({
      tenant_id: tenantId,
      project_id: input.project_id,
      title: input.title,
      status: input.status ?? 'todo',
      priority: input.priority ?? 'medium',
      estimate_minutes: input.estimate_minutes ?? null,
      due_date: input.due_date ?? null,
      assignee_id: input.assignee_id ?? null,
      parent_task_id: input.parent_task_id ?? null,
    })
    .select('*')
    .single() as unknown as { data: Task | null; error: { message: string } | null };

  if (error || !data) {
    throw new Error(error?.message ?? 'Error al crear la tarea');
  }
  return data;
}

/**
 * Update an existing task. RLS UPDATE requires is_project_member.
 */
export async function updateTask(
  supabase: Client,
  tenantId: string,
  taskId: string,
  input: UpdateTaskInput,
): Promise<Task> {
  const payload: Record<string, unknown> = {};
  if (input.title !== undefined) payload.title = input.title;
  if (input.status !== undefined) payload.status = input.status;
  if (input.priority !== undefined) payload.priority = input.priority;
  if (input.estimate_minutes !== undefined) payload.estimate_minutes = input.estimate_minutes;
  if (input.due_date !== undefined) payload.due_date = input.due_date;
  if (input.assignee_id !== undefined) payload.assignee_id = input.assignee_id;
  if (input.parent_task_id !== undefined) payload.parent_task_id = input.parent_task_id;

  const { data, error } = await (supabase
    .from('tasks') as ReturnType<Client['from']>)
    .update(payload)
    .eq('id', taskId)
    .eq('tenant_id', tenantId)
    .select('*')
    .single() as unknown as { data: Task | null; error: { message: string } | null };

  if (error || !data) {
    throw new Error(error?.message ?? 'Error al actualizar la tarea');
  }
  return data;
}

/**
 * Change task status. Convenience wrapper.
 */
export async function changeTaskStatus(
  supabase: Client,
  tenantId: string,
  taskId: string,
  status: TaskStatus,
): Promise<Task> {
  return updateTask(supabase, tenantId, taskId, { status });
}

/**
 * Assign a task to a user (or un-assign with null).
 */
export async function assignTask(
  supabase: Client,
  tenantId: string,
  taskId: string,
  assigneeId: string | null,
): Promise<Task> {
  return updateTask(supabase, tenantId, taskId, { assignee_id: assigneeId });
}
