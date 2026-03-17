-- ============================================================
-- TaskFlowIA · Supabase Schema – TABLES
-- Ejecutar en el SQL Editor de Supabase (o vía migration)
-- ============================================================

-- 0. Extensiones necesarias
create extension if not exists "uuid-ossp";

-- ============================================================
-- 1. TENANTS
-- ============================================================
create table public.tenants (
  id          uuid primary key default uuid_generate_v4(),
  name        text    not null,
  plan        text    not null default 'free'   check (plan   in ('free','pro','enterprise')),
  status      text    not null default 'active' check (status in ('active','suspended','cancelled')),
  created_at  timestamptz not null default now()
);

-- ============================================================
-- 2. USERS
-- ============================================================
create table public.users (
  id         uuid primary key,  -- DEBE coincidir con auth.users.id (ver 003_auth_trigger.sql)
  tenant_id  uuid not null references public.tenants(id) on delete cascade,
  name       text not null,
  email      text not null,
  status     text not null default 'active' check (status in ('active','inactive','suspended')),
  created_at timestamptz not null default now(),

  constraint uq_users_email_per_tenant unique (tenant_id, email)
);

create index idx_users_tenant on public.users(tenant_id);

-- ============================================================
-- 3. ROLES
-- ============================================================
create table public.roles (
  id        uuid primary key default uuid_generate_v4(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  name      text not null,

  constraint uq_roles_name_per_tenant unique (tenant_id, name)
);

create index idx_roles_tenant on public.roles(tenant_id);

-- ============================================================
-- 4. PERMISSIONS  (tabla global, sin tenant_id)
-- ============================================================
create table public.permissions (
  id          uuid primary key default uuid_generate_v4(),
  key         text not null unique,
  description text
);

-- ============================================================
-- 5. USER_ROLES  (N:M users ↔ roles)
-- ============================================================
create table public.user_roles (
  user_id    uuid        not null references public.users(id) on delete cascade,
  role_id    uuid        not null references public.roles(id) on delete cascade,
  tenant_id  uuid        not null references public.tenants(id) on delete cascade,
  created_at timestamptz not null default now(),

  primary key (tenant_id, user_id, role_id)
);

create index idx_user_roles_user   on public.user_roles(user_id);
create index idx_user_roles_role   on public.user_roles(role_id);
create index idx_user_roles_tenant on public.user_roles(tenant_id);

-- ============================================================
-- 6. ROLE_PERMISSIONS  (N:M roles ↔ permissions)
-- ============================================================
create table public.role_permissions (
  role_id       uuid not null references public.roles(id) on delete cascade,
  permission_id uuid not null references public.permissions(id) on delete cascade,
  tenant_id     uuid not null references public.tenants(id) on delete cascade,

  primary key (tenant_id, role_id, permission_id)
);

create index idx_role_perms_role on public.role_permissions(role_id);
create index idx_role_perms_perm on public.role_permissions(permission_id);

-- ============================================================
-- 7. PROJECTS
-- ============================================================
create table public.projects (
  id            uuid        primary key default uuid_generate_v4(),
  tenant_id     uuid        not null references public.tenants(id) on delete cascade,
  name          text        not null,
  client_name   text,
  status        text        not null default 'active' check (status in ('active','paused','completed','archived')),
  start_date    date,
  end_date_est  date,
  budget_hours  numeric(10,2),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create index idx_projects_tenant on public.projects(tenant_id);

-- ============================================================
-- 8. PROJECT_MEMBERS  (pivot N:M projects ↔ users)
-- ============================================================
create table public.project_members (
  project_id   uuid        not null references public.projects(id) on delete cascade,
  user_id      uuid        not null references public.users(id)    on delete cascade,
  tenant_id    uuid        not null references public.tenants(id)  on delete cascade,
  project_role text        not null default 'member' check (project_role in ('owner','manager','member','viewer')),
  created_at   timestamptz not null default now(),

  primary key (project_id, user_id)
);

create index idx_pm_user on public.project_members(user_id);

-- ============================================================
-- 9. MILESTONES
-- ============================================================
create table public.milestones (
  id          uuid primary key default uuid_generate_v4(),
  tenant_id   uuid not null references public.tenants(id)   on delete cascade,
  project_id  uuid not null references public.projects(id)  on delete cascade,
  title       text not null,
  due_date    date,
  status      text not null default 'pending' check (status in ('pending','in_progress','done','cancelled'))
);

create index idx_milestones_project on public.milestones(project_id);
create index idx_milestones_tenant  on public.milestones(tenant_id);

-- ============================================================
-- 10. TASKS
-- ============================================================
create table public.tasks (
  id               uuid        primary key default uuid_generate_v4(),
  tenant_id        uuid        not null references public.tenants(id)  on delete cascade,
  project_id       uuid        not null references public.projects(id) on delete cascade,
  parent_task_id   uuid                 references public.tasks(id)    on delete set null,  -- self-ref subtasks
  title            text        not null,
  status           text        not null default 'todo'   check (status   in ('todo','in_progress','done','blocked','cancelled')),
  priority         text        not null default 'medium' check (priority in ('low','medium','high','urgent')),
  estimate_minutes integer     check (estimate_minutes > 0),
  due_date         date,
  assignee_id      uuid                 references public.users(id)    on delete set null,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

create index idx_tasks_project  on public.tasks(project_id);
create index idx_tasks_tenant   on public.tasks(tenant_id);
create index idx_tasks_assignee on public.tasks(assignee_id);
create index idx_tasks_parent   on public.tasks(parent_task_id);

-- ============================================================
-- 11. TASK_COMMENTS
-- ============================================================
create table public.task_comments (
  id         uuid        primary key default uuid_generate_v4(),
  tenant_id  uuid        not null references public.tenants(id) on delete cascade,
  task_id    uuid        not null references public.tasks(id)   on delete cascade,
  user_id    uuid        not null references public.users(id)   on delete cascade,
  body       text        not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index idx_task_comments_task on public.task_comments(task_id);

-- ============================================================
-- 12. TIME_ENTRIES
-- ============================================================
create table public.time_entries (
  id         uuid        primary key default uuid_generate_v4(),
  tenant_id  uuid        not null references public.tenants(id) on delete cascade,
  task_id    uuid        not null references public.tasks(id)   on delete cascade,
  user_id    uuid        not null references public.users(id)   on delete cascade,
  date       date        not null,
  minutes    integer     not null check (minutes > 0),
  source     text        not null default 'manual' check (source in ('manual','timer')),
  note       text,
  created_at timestamptz not null default now()
);

create index idx_time_entries_task on public.time_entries(task_id);
create index idx_time_entries_user on public.time_entries(user_id);

-- ============================================================
-- 13. TIMERS  (0-1 activo por usuario)
-- ============================================================
create table public.timers (
  id         uuid primary key default uuid_generate_v4(),
  tenant_id  uuid        not null references public.tenants(id) on delete cascade,
  task_id    uuid        not null references public.tasks(id)   on delete cascade,
  user_id    uuid        not null references public.users(id)   on delete cascade,
  started_at timestamptz not null default now(),
  stopped_at timestamptz
);

create index idx_timers_user on public.timers(user_id);
-- Garantiza máximo 1 timer activo por usuario (stopped_at IS NULL = activo)
create unique index uq_active_timer_per_user
  on public.timers(user_id)
  where stopped_at is null;

-- ============================================================
-- 14. NOTIFICATIONS
-- ============================================================
create table public.notifications (
  id           uuid primary key default uuid_generate_v4(),
  tenant_id    uuid        not null references public.tenants(id) on delete cascade,
  user_id      uuid        not null references public.users(id)   on delete cascade,
  type         text        not null,
  payload_json jsonb,
  read_at      timestamptz,
  created_at   timestamptz not null default now()
);

create index idx_notifications_user on public.notifications(user_id);

-- ============================================================
-- 15. INTEGRATIONS
-- ============================================================
create table public.integrations (
  id          uuid primary key default uuid_generate_v4(),
  tenant_id   uuid not null references public.tenants(id) on delete cascade,
  provider    text not null check (provider in ('github','gitlab','calendar')),
  config_json jsonb,
  status      text not null default 'active' check (status in ('active','paused','error'))
);

create index idx_integrations_tenant on public.integrations(tenant_id);

-- ============================================================
-- 16. REPOS
-- ============================================================
create table public.repos (
  id          uuid primary key default uuid_generate_v4(),
  tenant_id   uuid not null references public.tenants(id)  on delete cascade,
  project_id  uuid not null references public.projects(id) on delete cascade,
  provider    text not null,
  external_id text not null,
  name        text not null,
  url         text
);

create index idx_repos_project on public.repos(project_id);

-- ============================================================
-- 17. REPO_EVENTS
-- ============================================================
create table public.repo_events (
  id           uuid primary key default uuid_generate_v4(),
  tenant_id    uuid        not null references public.tenants(id) on delete cascade,
  repo_id      uuid        not null references public.repos(id)   on delete cascade,
  event_type   text        not null,
  external_id  text        not null,
  payload_json jsonb,
  received_at  timestamptz not null default now()
);

create index idx_repo_events_repo on public.repo_events(repo_id);
-- Índice para deduplicación idempotente de webhooks
create unique index uq_repo_events_external on public.repo_events(repo_id, external_id);

-- ============================================================
-- 18. INVOICES
-- ============================================================
create table public.invoices (
  id           uuid primary key default uuid_generate_v4(),
  tenant_id    uuid        not null references public.tenants(id)  on delete cascade,
  project_id   uuid        not null references public.projects(id) on delete cascade,
  customer     text        not null,
  period_start date        not null,
  period_end   date        not null,
  total_amount numeric(12,2) not null default 0 check (total_amount >= 0),
  pdf_path     text
);

create index idx_invoices_project on public.invoices(project_id);

-- ============================================================
-- 19. INVOICE_LINES
-- ============================================================
create table public.invoice_lines (
  id         uuid primary key default uuid_generate_v4(),
  tenant_id  uuid        not null references public.tenants(id)   on delete cascade,
  invoice_id uuid        not null references public.invoices(id)  on delete cascade,
  task_id    uuid        not null references public.tasks(id)     on delete cascade,
  minutes    integer       not null check (minutes > 0),
  rate       numeric(10,2) not null check (rate >= 0),
  amount     numeric(12,2) not null check (amount >= 0)
);

create index idx_invoice_lines_invoice on public.invoice_lines(invoice_id);

-- ============================================================
-- 20. AUDIT_LOGS
-- ============================================================
create table public.audit_logs (
  id          uuid primary key default uuid_generate_v4(),
  tenant_id   uuid not null references public.tenants(id) on delete cascade,
  user_id     uuid          references public.users(id)   on delete set null,  -- nullable: permite acciones del sistema (webhooks, cron)
  action      text not null,
  entity_type text not null,
  entity_id   uuid,
  meta_json   jsonb
);

create index idx_audit_logs_tenant on public.audit_logs(tenant_id);
create index idx_audit_logs_user   on public.audit_logs(user_id);

-- ============================================================
-- ÍNDICES ADICIONALES (rendimiento en queries frecuentes)
-- ============================================================

-- time_entries: reporting por usuario y rango de fechas
create index idx_time_entries_user_date on public.time_entries(user_id, date);

-- notifications: filtro de no leídas es la query más frecuente del módulo
create index idx_notifications_unread   on public.notifications(user_id)
  where read_at is null;

-- tasks: board kanban filtra siempre por proyecto + estado
create index idx_tasks_project_status   on public.tasks(project_id, status);

-- repos: deduplicación en registro de repositorios (evita dobles en retries)
create unique index uq_repos_provider_external
  on public.repos(tenant_id, provider, external_id);

-- ============================================================
-- FUNCIÓN Y TRIGGERS: mantener updated_at automáticamente
-- ============================================================

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger trg_projects_updated_at
  before update on public.projects
  for each row execute function public.set_updated_at();

create trigger trg_tasks_updated_at
  before update on public.tasks
  for each row execute function public.set_updated_at();

create trigger trg_task_comments_updated_at
  before update on public.task_comments
  for each row execute function public.set_updated_at();
