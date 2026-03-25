/**
 * Database type definitions — aligned with backend/supabase/migrations/*.sql
 *
 * These types mirror the Supabase-generated Database interface shape so that
 * `supabase.from('table')` returns proper Row/Insert/Update generics.
 *
 * Re-generate from the live DB with:
 *   npx supabase gen types typescript --project-id <id> > src/lib/supabase/types.ts
 */

// ── Enum literals ────────────────────────────────────────────

export type TenantPlan = 'free' | 'pro' | 'enterprise';
export type TenantStatus = 'active' | 'suspended' | 'cancelled';
export type UserStatus = 'active' | 'inactive' | 'suspended';
export type ProjectStatus = 'active' | 'paused' | 'completed' | 'archived';
export type ProjectRole = 'owner' | 'manager' | 'member' | 'viewer';
export type MilestoneStatus = 'pending' | 'in_progress' | 'done' | 'cancelled';
export type TaskStatus = 'todo' | 'in_progress' | 'done' | 'blocked' | 'cancelled';
export type TaskPriority = 'low' | 'medium' | 'high' | 'urgent';
export type TimeEntrySource = 'manual' | 'timer';
export type IntegrationProvider = 'github' | 'gitlab' | 'calendar';
export type IntegrationStatus = 'active' | 'paused' | 'error';

// ── Table Row types ──────────────────────────────────────────

export interface Tenant {
  id: string;
  name: string;
  plan: TenantPlan;
  status: TenantStatus;
  created_at: string;
}

export interface User {
  id: string;
  tenant_id: string;
  name: string;
  email: string;
  role?: string;
  status: UserStatus;
  created_at: string;
}

export interface Role {
  id: string;
  tenant_id: string;
  name: string;
}

export interface Permission {
  id: string;
  key: string;
  description: string | null;
}

export interface UserRole {
  user_id: string;
  role_id: string;
  tenant_id: string;
  created_at: string;
}

export interface RolePermission {
  role_id: string;
  permission_id: string;
  tenant_id: string;
}

export interface Project {
  id: string;
  tenant_id: string;
  name: string;
  client_name: string | null;
  status: ProjectStatus;
  start_date: string | null;
  end_date_est: string | null;
  budget_hours: number | null;
  created_at: string;
  updated_at: string;
}

export interface ProjectMember {
  project_id: string;
  user_id: string;
  tenant_id: string;
  project_role: ProjectRole;
  created_at: string;
}

export interface Milestone {
  id: string;
  tenant_id: string;
  project_id: string;
  title: string;
  due_date: string | null;
  status: MilestoneStatus;
}

export interface Task {
  id: string;
  tenant_id: string;
  project_id: string;
  parent_task_id: string | null;
  title: string;
  status: TaskStatus;
  priority: TaskPriority;
  estimate_minutes: number | null;
  due_date: string | null;
  assignee_id: string | null;
  created_at: string;
  updated_at: string;
}

export interface TaskComment {
  id: string;
  tenant_id: string;
  task_id: string;
  user_id: string;
  body: string;
  created_at: string;
  updated_at: string;
}

export interface TimeEntry {
  id: string;
  tenant_id: string;
  task_id: string;
  user_id: string;
  date: string;
  minutes: number;
  source: TimeEntrySource;
  note: string | null;
  created_at: string;
}

export interface Timer {
  id: string;
  tenant_id: string;
  task_id: string;
  user_id: string;
  started_at: string;
  stopped_at: string | null;
}

export interface Notification {
  id: string;
  tenant_id: string;
  user_id: string;
  type: string;
  payload_json: Record<string, unknown> | null;
  read_at: string | null;
  created_at: string;
}

export interface Integration {
  id: string;
  tenant_id: string;
  provider: IntegrationProvider;
  config_json: Record<string, unknown> | null;
  status: IntegrationStatus;
}

export interface Repo {
  id: string;
  tenant_id: string;
  project_id: string;
  provider: string;
  external_id: string;
  name: string;
  url: string | null;
}

export interface RepoEvent {
  id: string;
  tenant_id: string;
  repo_id: string;
  event_type: string;
  external_id: string;
  payload_json: Record<string, unknown> | null;
  received_at: string;
}

export interface Invoice {
  id: string;
  tenant_id: string;
  project_id: string;
  customer: string;
  period_start: string;
  period_end: string;
  total_amount: number;
  pdf_path: string | null;
}

export interface InvoiceLine {
  id: string;
  tenant_id: string;
  invoice_id: string;
  task_id: string;
  minutes: number;
  rate: number;
  amount: number;
}

export interface TaskAttachment {
  id: string;
  tenant_id: string;
  task_id: string;
  user_id: string;
  file_name: string;
  file_size: number;
  mime_type: string | null;
  storage_path: string;
  created_at: string;
}

// ── Supabase Database interface ──────────────────────────────

export interface Database {
  public: {
    Tables: {
      tenants: { Row: Tenant; Insert: Omit<Tenant, 'id' | 'created_at'> & Partial<Pick<Tenant, 'id' | 'created_at'>>; Update: Partial<Tenant> };
      users: { Row: User; Insert: Omit<User, 'created_at'> & Partial<Pick<User, 'created_at'>>; Update: Partial<User> };
      roles: { Row: Role; Insert: Omit<Role, 'id'> & Partial<Pick<Role, 'id'>>; Update: Partial<Role> };
      permissions: { Row: Permission; Insert: Omit<Permission, 'id'> & Partial<Pick<Permission, 'id'>>; Update: Partial<Permission> };
      user_roles: { Row: UserRole; Insert: Omit<UserRole, 'created_at'> & Partial<Pick<UserRole, 'created_at'>>; Update: Partial<UserRole> };
      role_permissions: { Row: RolePermission; Insert: RolePermission; Update: Partial<RolePermission> };
      projects: { Row: Project; Insert: Omit<Project, 'id' | 'created_at' | 'updated_at'> & Partial<Pick<Project, 'id' | 'created_at' | 'updated_at'>>; Update: Partial<Project> };
      project_members: { Row: ProjectMember; Insert: Omit<ProjectMember, 'created_at'> & Partial<Pick<ProjectMember, 'created_at'>>; Update: Partial<ProjectMember> };
      milestones: { Row: Milestone; Insert: Omit<Milestone, 'id'> & Partial<Pick<Milestone, 'id'>>; Update: Partial<Milestone> };
      tasks: { Row: Task; Insert: Omit<Task, 'id' | 'created_at' | 'updated_at'> & Partial<Pick<Task, 'id' | 'created_at' | 'updated_at'>>; Update: Partial<Task> };
      task_comments: { Row: TaskComment; Insert: Omit<TaskComment, 'id' | 'created_at' | 'updated_at'> & Partial<Pick<TaskComment, 'id' | 'created_at' | 'updated_at'>>; Update: Partial<TaskComment> };
      time_entries: { Row: TimeEntry; Insert: Omit<TimeEntry, 'id' | 'created_at'> & Partial<Pick<TimeEntry, 'id' | 'created_at'>>; Update: Partial<TimeEntry> };
      timers: { Row: Timer; Insert: Omit<Timer, 'id' | 'started_at'> & Partial<Pick<Timer, 'id' | 'started_at'>>; Update: Partial<Timer> };
      notifications: { Row: Notification; Insert: Omit<Notification, 'id' | 'created_at'> & Partial<Pick<Notification, 'id' | 'created_at'>>; Update: Partial<Notification> };
      integrations: { Row: Integration; Insert: Omit<Integration, 'id'> & Partial<Pick<Integration, 'id'>>; Update: Partial<Integration> };
      repos: { Row: Repo; Insert: Omit<Repo, 'id'> & Partial<Pick<Repo, 'id'>>; Update: Partial<Repo> };
      repo_events: { Row: RepoEvent; Insert: Omit<RepoEvent, 'id' | 'received_at'> & Partial<Pick<RepoEvent, 'id' | 'received_at'>>; Update: Partial<RepoEvent> };
      invoices: { Row: Invoice; Insert: Omit<Invoice, 'id'> & Partial<Pick<Invoice, 'id'>>; Update: Partial<Invoice> };
      invoice_lines: { Row: InvoiceLine; Insert: Omit<InvoiceLine, 'id'> & Partial<Pick<InvoiceLine, 'id'>>; Update: Partial<InvoiceLine> };
      task_attachments: { Row: TaskAttachment; Insert: Omit<TaskAttachment, 'id' | 'created_at'> & Partial<Pick<TaskAttachment, 'id' | 'created_at'>>; Update: Partial<TaskAttachment> };
    };
    Views: Record<string, never>;
    Functions: {
      get_my_tenant_id: { Args: Record<string, never>; Returns: string };
      user_has_role: { Args: { role_name: string }; Returns: boolean };
      is_project_member: { Args: { p_project_id: string }; Returns: boolean };
    };
    Enums: Record<string, never>;
  };
}
