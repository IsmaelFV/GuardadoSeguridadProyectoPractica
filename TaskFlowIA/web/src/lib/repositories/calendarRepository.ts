import type { SupabaseClient } from '@supabase/supabase-js';
import type {
  Database,
  Task,
  TaskStatus,
  TaskPriority,
  Milestone,
  MilestoneStatus,
  Project,
} from '../supabase/types';
import { z } from 'zod';

type Client = SupabaseClient<Database>;

// ── Zod schemas ──────────────────────────────────────────

export const dateRangeSchema = z.object({
  from: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
  to: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
});

export const milestoneCreateSchema = z.object({
  project_id: z.string().uuid(),
  title: z.string().min(1).max(200),
  due_date: z
    .string()
    .regex(/^\d{4}-\d{2}-\d{2}$/)
    .nullable()
    .optional(),
  status: z.enum(['pending', 'in_progress', 'done', 'cancelled']).optional(),
});

export const milestoneUpdateSchema = z.object({
  id: z.string().uuid(),
  title: z.string().min(1).max(200).optional(),
  due_date: z
    .string()
    .regex(/^\d{4}-\d{2}-\d{2}$/)
    .nullable()
    .optional(),
  status: z.enum(['pending', 'in_progress', 'done', 'cancelled']).optional(),
});

export const milestoneDeleteSchema = z.object({
  id: z.string().uuid(),
});

export type DateRangeInput = z.infer<typeof dateRangeSchema>;
export type MilestoneCreateInput = z.infer<typeof milestoneCreateSchema>;
export type MilestoneUpdateInput = z.infer<typeof milestoneUpdateSchema>;

// ── Calendar event types ─────────────────────────────────

export type CalendarEventKind = 'task' | 'milestone' | 'project_start' | 'project_end';

export interface CalendarEvent {
  id: string;
  date: string; // YYYY-MM-DD
  title: string;
  kind: CalendarEventKind;
  projectId: string;
  projectName: string;
  /** Only for tasks */
  status?: TaskStatus;
  priority?: TaskPriority;
  assigneeName?: string | null;
  /** Only for milestones */
  milestoneStatus?: MilestoneStatus;
}

// ── Label / colour maps ─────────────────────────────────

export const KIND_LABELS: Record<CalendarEventKind, string> = {
  task: 'Tarea',
  milestone: 'Hito',
  project_start: 'Inicio proyecto',
  project_end: 'Fin proyecto',
};

export const KIND_COLORS: Record<CalendarEventKind, string> = {
  task: 'var(--color-primary)',
  milestone: 'var(--color-warning, #e9a820)',
  project_start: 'var(--color-success, #22c55e)',
  project_end: 'var(--color-danger, #ef4444)',
};

export const MILESTONE_STATUS_LABELS: Record<MilestoneStatus, string> = {
  pending: 'Pendiente',
  in_progress: 'En progreso',
  done: 'Completado',
  cancelled: 'Cancelado',
};

export const MILESTONE_STATUS_COLORS: Record<MilestoneStatus, string> = {
  pending: 'var(--color-text-muted, #94a3b8)',
  in_progress: 'var(--color-primary)',
  done: 'var(--color-success, #22c55e)',
  cancelled: 'var(--color-danger, #ef4444)',
};

// ── Queries ──────────────────────────────────────────────

/**
 * Fetch all calendar events for a date range within a tenant.
 * Aggregates: tasks (due_date), milestones (due_date),
 * projects (start_date, end_date_est).
 */
export async function listCalendarEvents(
  supabase: Client,
  tenantId: string,
  range: DateRangeInput,
): Promise<CalendarEvent[]> {
  const { from, to } = range;

  // Parallel fetch all three sources
  const [tasksRes, milestonesRes, projectsRes] = await Promise.all([
    supabase
      .from('tasks')
      .select('*')
      .eq('tenant_id', tenantId)
      .not('due_date', 'is', null)
      .gte('due_date', from)
      .lte('due_date', to)
      .order('due_date') as unknown as { data: Task[] | null; error: unknown },

    supabase
      .from('milestones')
      .select('*')
      .eq('tenant_id', tenantId)
      .not('due_date', 'is', null)
      .gte('due_date', from)
      .lte('due_date', to)
      .order('due_date') as unknown as { data: Milestone[] | null; error: unknown },

    supabase
      .from('projects')
      .select('*')
      .eq('tenant_id', tenantId)
      .or(
        `and(start_date.gte.${from},start_date.lte.${to}),and(end_date_est.gte.${from},end_date_est.lte.${to})`,
      ) as unknown as { data: Project[] | null; error: unknown },
  ]);

  const tasks = tasksRes.data ?? [];
  const milestones = milestonesRes.data ?? [];
  const projects = projectsRes.data ?? [];

  // Collect project IDs for enrichment (tasks + milestones need project name)
  const projectIds = [
    ...new Set([
      ...tasks.map((t) => t.project_id),
      ...milestones.map((m) => m.project_id),
    ]),
  ];

  // Build project name map (projects already fetched may not cover all task projects)
  const allProjectIds = [...new Set([...projectIds, ...projects.map((p) => p.id)])];
  let projectMap = new Map<string, string>();

  if (allProjectIds.length > 0) {
    const { data: pRows } = (await supabase
      .from('projects')
      .select('id, name')
      .in('id', allProjectIds)) as unknown as {
      data: { id: string; name: string }[] | null;
    };
    projectMap = new Map((pRows ?? []).map((p) => [p.id, p.name]));
  }

  // Resolve assignee names for tasks
  const assigneeIds = [
    ...new Set(tasks.filter((t) => t.assignee_id).map((t) => t.assignee_id!)),
  ];
  let userMap = new Map<string, string>();

  if (assigneeIds.length > 0) {
    const { data: uRows } = (await supabase
      .from('users')
      .select('id, name')
      .in('id', assigneeIds)) as unknown as {
      data: { id: string; name: string }[] | null;
    };
    userMap = new Map((uRows ?? []).map((u) => [u.id, u.name]));
  }

  // Assemble events
  const events: CalendarEvent[] = [];

  for (const t of tasks) {
    events.push({
      id: `task-${t.id}`,
      date: t.due_date!,
      title: t.title,
      kind: 'task',
      projectId: t.project_id,
      projectName: projectMap.get(t.project_id) ?? 'Desconocido',
      status: t.status,
      priority: t.priority,
      assigneeName: t.assignee_id ? (userMap.get(t.assignee_id) ?? null) : null,
    });
  }

  for (const m of milestones) {
    events.push({
      id: `milestone-${m.id}`,
      date: m.due_date!,
      title: m.title,
      kind: 'milestone',
      projectId: m.project_id,
      projectName: projectMap.get(m.project_id) ?? 'Desconocido',
      milestoneStatus: m.status,
    });
  }

  for (const p of projects) {
    if (p.start_date && p.start_date >= from && p.start_date <= to) {
      events.push({
        id: `project-start-${p.id}`,
        date: p.start_date,
        title: p.name,
        kind: 'project_start',
        projectId: p.id,
        projectName: p.name,
      });
    }
    if (p.end_date_est && p.end_date_est >= from && p.end_date_est <= to) {
      events.push({
        id: `project-end-${p.id}`,
        date: p.end_date_est,
        title: p.name,
        kind: 'project_end',
        projectId: p.id,
        projectName: p.name,
      });
    }
  }

  // Sort by date
  events.sort((a, b) => a.date.localeCompare(b.date));

  return events;
}

// ── Milestones CRUD ──────────────────────────────────────

export async function listMilestones(
  supabase: Client,
  tenantId: string,
  projectId?: string,
): Promise<(Milestone & { project_name: string })[]> {
  let query = supabase
    .from('milestones')
    .select('*')
    .eq('tenant_id', tenantId)
    .order('due_date', { ascending: true });

  if (projectId) query = query.eq('project_id', projectId);

  const { data, error } = (await query) as {
    data: Milestone[] | null;
    error: unknown;
  };

  if (error || !data) return [];

  const pIds = [...new Set(data.map((m) => m.project_id))];
  let pMap = new Map<string, string>();

  if (pIds.length > 0) {
    const { data: pRows } = (await supabase
      .from('projects')
      .select('id, name')
      .in('id', pIds)) as unknown as {
      data: { id: string; name: string }[] | null;
    };
    pMap = new Map((pRows ?? []).map((p) => [p.id, p.name]));
  }

  return data.map((m) => ({
    ...m,
    project_name: pMap.get(m.project_id) ?? 'Desconocido',
  }));
}

export async function createMilestone(
  supabase: Client,
  tenantId: string,
  input: MilestoneCreateInput,
): Promise<Milestone> {
  const { data, error } = await (
    supabase.from('milestones') as ReturnType<Client['from']>
  )
    .insert({
      tenant_id: tenantId,
      project_id: input.project_id,
      title: input.title,
      due_date: input.due_date ?? null,
      status: input.status ?? 'pending',
    })
    .select('*')
    .single() as unknown as {
    data: Milestone | null;
    error: { message: string } | null;
  };

  if (error || !data) {
    throw new Error(error?.message ?? 'Error al crear hito');
  }
  return data;
}

export async function updateMilestone(
  supabase: Client,
  tenantId: string,
  input: MilestoneUpdateInput,
): Promise<Milestone> {
  const payload: Record<string, unknown> = {};
  if (input.title !== undefined) payload.title = input.title;
  if (input.due_date !== undefined) payload.due_date = input.due_date;
  if (input.status !== undefined) payload.status = input.status;

  const { data, error } = await (
    supabase.from('milestones') as ReturnType<Client['from']>
  )
    .update(payload)
    .eq('id', input.id)
    .eq('tenant_id', tenantId)
    .select('*')
    .single() as unknown as {
    data: Milestone | null;
    error: { message: string } | null;
  };

  if (error || !data) {
    throw new Error(error?.message ?? 'Error al actualizar hito');
  }
  return data;
}

export async function deleteMilestone(
  supabase: Client,
  tenantId: string,
  milestoneId: string,
): Promise<void> {
  const { error } = await (
    supabase.from('milestones') as ReturnType<Client['from']>
  )
    .delete()
    .eq('id', milestoneId)
    .eq('tenant_id', tenantId) as unknown as {
    error: { message: string } | null;
  };

  if (error) {
    throw new Error(error.message ?? 'Error al eliminar hito');
  }
}

// ── RBAC helper ──────────────────────────────────────────

/**
 * Returns true if the user can manage milestones (admin_empresa or jefe_proyecto).
 */
export async function canManageCalendar(
  supabase: Client,
  tenantId: string,
  userId: string,
): Promise<boolean> {
  const { data } = (await supabase
    .from('user_roles')
    .select('role_id, roles(name)')
    .eq('user_id', userId)
    .eq('tenant_id', tenantId)) as unknown as {
    data: { role_id: string; roles: { name: string } }[] | null;
  };

  if (!data) return false;
  return data.some(
    (r) =>
      r.roles?.name === 'admin_empresa' || r.roles?.name === 'jefe_proyecto',
  );
}
