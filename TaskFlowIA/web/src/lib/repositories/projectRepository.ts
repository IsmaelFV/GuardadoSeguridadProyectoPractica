import type { SupabaseClient } from '@supabase/supabase-js';
import type { Database, Project, ProjectMember } from '../supabase/types';

type Client = SupabaseClient<Database>;

// ── Return types ─────────────────────────────────────────────

export interface ProjectWithCounts extends Project {
  taskCount: number;
  memberCount: number;
}

export interface CreateProjectInput {
  name: string;
  client_name?: string | null;
  status?: Project['status'];
  start_date?: string | null;
  end_date_est?: string | null;
  budget_hours?: number | null;
}

export interface UpdateProjectInput {
  name?: string;
  client_name?: string | null;
  status?: Project['status'];
  start_date?: string | null;
  end_date_est?: string | null;
  budget_hours?: number | null;
}

// ── Queries ──────────────────────────────────────────────────

/**
 * List projects for a tenant.
 * `mode` filters by status group:
 *   - 'active'   → status IN (active, paused)
 *   - 'archived' → status IN (completed, archived)
 *   - 'all'      → no status filter
 *
 * RLS on `projects` ensures the caller can only see projects they
 * are a member of (or all if admin_empresa / jefe_proyecto).
 */
export async function listProjects(
  supabase: Client,
  tenantId: string,
  mode: 'active' | 'archived' | 'all' = 'active',
): Promise<ProjectWithCounts[]> {
  let query = supabase
    .from('projects')
    .select('*')
    .eq('tenant_id', tenantId)
    .order('updated_at', { ascending: false });

  if (mode === 'active') {
    query = query.in('status', ['active', 'paused']);
  } else if (mode === 'archived') {
    query = query.in('status', ['completed', 'archived']);
  }

  const { data, error } = await query as { data: Project[] | null; error: unknown };
  if (error || !data) return [];

  // Fetch counts per project in parallel
  const enriched = await Promise.all(
    data.map(async (p) => {
      const [tasks, members] = await Promise.all([
        supabase
          .from('tasks')
          .select('id', { count: 'exact', head: true })
          .eq('project_id', p.id)
          .eq('tenant_id', tenantId),
        supabase
          .from('project_members')
          .select('user_id', { count: 'exact', head: true })
          .eq('project_id', p.id)
          .eq('tenant_id', tenantId),
      ]);
      return {
        ...p,
        taskCount: tasks.count ?? 0,
        memberCount: members.count ?? 0,
      };
    }),
  );

  return enriched;
}

/**
 * Get a single project by ID, scoped to tenant.
 * Returns `null` if not found or not accessible (RLS).
 */
export async function getProject(
  supabase: Client,
  tenantId: string,
  projectId: string,
): Promise<Project | null> {
  const { data, error } = await supabase
    .from('projects')
    .select('*')
    .eq('id', projectId)
    .eq('tenant_id', tenantId)
    .single() as { data: Project | null; error: unknown };

  if (error || !data) return null;
  return data;
}

/**
 * Get members of a project.
 */
export async function getProjectMembers(
  supabase: Client,
  tenantId: string,
  projectId: string,
): Promise<ProjectMember[]> {
  const { data } = await supabase
    .from('project_members')
    .select('*')
    .eq('project_id', projectId)
    .eq('tenant_id', tenantId) as { data: ProjectMember[] | null };

  return data ?? [];
}

/**
 * Create a new project. The caller must have admin_empresa or jefe_proyecto
 * role — RLS INSERT policy enforces this.
 *
 * Returns the created project or throws on error.
 */
export async function createProject(
  supabase: Client,
  tenantId: string,
  input: CreateProjectInput,
): Promise<Project> {
  const { data, error } = await (supabase
    .from('projects') as ReturnType<Client['from']>)
    .insert({
      tenant_id: tenantId,
      name: input.name,
      client_name: input.client_name ?? null,
      status: input.status ?? 'active',
      start_date: input.start_date ?? null,
      end_date_est: input.end_date_est ?? null,
      budget_hours: input.budget_hours ?? null,
    })
    .select('*')
    .single() as unknown as { data: Project | null; error: { message: string } | null };

  if (error || !data) {
    throw new Error(error?.message ?? 'Error al crear el proyecto');
  }
  return data;
}

/**
 * Update an existing project. Scoped to tenant + RLS UPDATE policy
 * (admin_empresa / jefe_proyecto only).
 *
 * Returns the updated project or throws on error.
 */
export async function updateProject(
  supabase: Client,
  tenantId: string,
  projectId: string,
  input: UpdateProjectInput,
): Promise<Project> {
  const payload: Record<string, unknown> = {};
  if (input.name !== undefined) payload.name = input.name;
  if (input.client_name !== undefined) payload.client_name = input.client_name;
  if (input.status !== undefined) payload.status = input.status;
  if (input.start_date !== undefined) payload.start_date = input.start_date;
  if (input.end_date_est !== undefined) payload.end_date_est = input.end_date_est;
  if (input.budget_hours !== undefined) payload.budget_hours = input.budget_hours;

  const { data, error } = await (supabase
    .from('projects') as ReturnType<Client['from']>)
    .update(payload)
    .eq('id', projectId)
    .eq('tenant_id', tenantId)
    .select('*')
    .single() as unknown as { data: Project | null; error: { message: string } | null };

  if (error || !data) {
    throw new Error(error?.message ?? 'Error al actualizar el proyecto');
  }
  return data;
}
