-- ============================================================
-- TaskFlowIA · Migration 004 – Code Review Fixes
-- Aplicar DESPUÉS de 003_auth_trigger.sql
-- Incluye todos los fixes del code review (P1, P2, P3):
--   · CHECKs de enumerado y numéricos
--   · Columnas faltantes (tenant_id, created_at, updated_at)
--   · Índices de rendimiento y unicidad
--   · Trigger updated_at
--   · Políticas RLS corregidas
--   · Trigger auth mejorado con null guard y asignación de rol
-- ============================================================

-- ============================================================
-- BLOQUE 1: COLUMNAS FALTANTES
-- ============================================================

-- 1a. project_members: añadir tenant_id (aislamiento explícito)
alter table public.project_members
  add column if not exists tenant_id uuid references public.tenants(id) on delete cascade;

-- Rellenar tenant_id desde el proyecto para filas existentes
update public.project_members pm
   set tenant_id = p.tenant_id
  from public.projects p
 where pm.project_id = p.id
   and pm.tenant_id is null;

-- Hacer NOT NULL una vez relleno
alter table public.project_members
  alter column tenant_id set not null;

-- 1b. notifications: añadir created_at
alter table public.notifications
  add column if not exists created_at timestamptz not null default now();

-- 1c. task_comments: añadir updated_at
alter table public.task_comments
  add column if not exists updated_at timestamptz not null default now();

-- 1d. audit_logs: user_id nullable (para acciones del sistema sin usuario)
alter table public.audit_logs
  alter column user_id drop not null;

-- Si hay FK con ON DELETE CASCADE, hay que recrearla como nullable
-- Primero borramos la FK existente si existe
alter table public.audit_logs
  drop constraint if exists audit_logs_user_id_fkey;

alter table public.audit_logs
  add constraint audit_logs_user_id_fkey
    foreign key (user_id) references public.users(id) on delete set null;


-- ============================================================
-- BLOQUE 2: CHECKS NUMÉRICOS
-- ============================================================

alter table public.invoice_lines
  add constraint invoice_lines_minutes_check  check (minutes > 0),
  add constraint invoice_lines_rate_check     check (rate >= 0),
  add constraint invoice_lines_amount_check   check (amount >= 0);

alter table public.invoices
  add constraint invoices_total_amount_check  check (total_amount >= 0);

alter table public.tasks
  add constraint tasks_estimate_minutes_check check (estimate_minutes > 0);


-- ============================================================
-- BLOQUE 3: CHECKS DE ENUMERADO
-- ============================================================

alter table public.tenants
  add constraint tenants_plan_check
    check (plan in ('free','pro','enterprise')),
  add constraint tenants_status_check
    check (status in ('active','suspended','cancelled'));

alter table public.milestones
  add constraint milestones_status_check
    check (status in ('pending','in_progress','done','cancelled'));

alter table public.integrations
  add constraint integrations_provider_check
    check (provider in ('github','gitlab','calendar')),
  add constraint integrations_status_check
    check (status in ('active','paused','error'));

alter table public.project_members
  add constraint project_members_role_check
    check (project_role in ('owner','manager','member','viewer'));


-- ============================================================
-- BLOQUE 4: ÍNDICES DE RENDIMIENTO Y UNICIDAD
-- ============================================================

-- Timer único activo por usuario (P1 crítico – faltaba en BD)
create unique index if not exists uq_active_timer_per_user
  on public.timers(user_id)
  where stopped_at is null;

-- Reporting: time_entries por usuario y fecha
create index if not exists idx_time_entries_user_date
  on public.time_entries(user_id, date);

-- Notificaciones no leídas (query más frecuente del módulo)
create index if not exists idx_notifications_unread
  on public.notifications(user_id)
  where read_at is null;

-- Board kanban: tareas por proyecto y estado
create index if not exists idx_tasks_project_status
  on public.tasks(project_id, status);

-- Repos: evitar duplicados en retries del registro
create unique index if not exists uq_repos_provider_external
  on public.repos(tenant_id, provider, external_id);

-- project_members: índice en tenant_id para las nuevas policies
create index if not exists idx_pm_tenant
  on public.project_members(tenant_id);


-- ============================================================
-- BLOQUE 5: TRIGGER updated_at AUTOMÁTICO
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

-- projects
drop trigger if exists trg_projects_updated_at on public.projects;
create trigger trg_projects_updated_at
  before update on public.projects
  for each row execute function public.set_updated_at();

-- tasks
drop trigger if exists trg_tasks_updated_at on public.tasks;
create trigger trg_tasks_updated_at
  before update on public.tasks
  for each row execute function public.set_updated_at();

-- task_comments
drop trigger if exists trg_task_comments_updated_at on public.task_comments;
create trigger trg_task_comments_updated_at
  before update on public.task_comments
  for each row execute function public.set_updated_at();


-- ============================================================
-- BLOQUE 6: POLÍTICAS RLS CORREGIDAS
-- ============================================================

-- 6a. project_members: añadir tenant_id check (cross-tenant fix P1)
drop policy if exists "pm_select" on public.project_members;
create policy "pm_select"
  on public.project_members for select
  using (
    tenant_id = public.get_my_tenant_id()
    and (
      public.is_project_member(project_id)
      or public.user_has_role('admin_empresa')
      or public.user_has_role('jefe_proyecto')
    )
  );

drop policy if exists "pm_manage" on public.project_members;
create policy "pm_manage"
  on public.project_members for all
  using (
    tenant_id = public.get_my_tenant_id()
    and (
      public.user_has_role('admin_empresa')
      or public.user_has_role('jefe_proyecto')
    )
  );

-- 6b. task_comments: insert solo si eres miembro del proyecto (P1)
drop policy if exists "comments_insert" on public.task_comments;
create policy "comments_insert"
  on public.task_comments for insert
  with check (
    tenant_id = public.get_my_tenant_id()
    and user_id = auth.uid()
    and public.is_project_member(
      (select project_id from public.tasks where id = task_id)
    )
  );

-- 6c. task_comments: DELETE del propio autor (P2 - faltaba)
drop policy if exists "comments_delete_own" on public.task_comments;
create policy "comments_delete_own"
  on public.task_comments for delete
  using (
    tenant_id = public.get_my_tenant_id()
    and user_id = auth.uid()
  );

-- 6d. invoice_lines: restringido a admin/jefe (P1 - datos financieros)
drop policy if exists "invoice_lines_select" on public.invoice_lines;
create policy "invoice_lines_select"
  on public.invoice_lines for select
  using (
    tenant_id = public.get_my_tenant_id()
    and (
      public.user_has_role('admin_empresa')
      or public.user_has_role('jefe_proyecto')
    )
  );

-- 6e. repo_events: restringido a miembros del proyecto del repo (P2)
drop policy if exists "repo_events_select" on public.repo_events;
create policy "repo_events_select"
  on public.repo_events for select
  using (
    tenant_id = public.get_my_tenant_id()
    and (
      public.user_has_role('admin_empresa')
      or public.is_project_member(
        (select project_id from public.repos where id = repo_id)
      )
    )
  );

-- 6f. tasks: añadir DELETE policy (faltaba en BD)
drop policy if exists "tasks_delete" on public.tasks;
create policy "tasks_delete"
  on public.tasks for delete
  using (
    tenant_id = public.get_my_tenant_id()
    and (
      public.user_has_role('admin_empresa')
      or public.is_project_member(project_id)
    )
  );


-- ============================================================
-- BLOQUE 7: TRIGGER handle_new_auth_user MEJORADO
-- ============================================================
-- Mejoras:
--   · NULL guard en tenant_id (evita crash con OAuth/admin signup)
--   · Verificación de existencia del tenant
--   · Asignación de rol por defecto (primer usuario → admin_empresa, resto → miembro)
--   · EXCEPTION handler: nunca bloquea el signup de auth

create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_tenant_id   uuid;
  v_role_id     uuid;
  v_user_count  integer;
  v_role_name   text;
begin
  v_tenant_id := (new.raw_user_meta_data->>'tenant_id')::uuid;

  if v_tenant_id is null then
    raise log 'handle_new_auth_user: tenant_id ausente para auth.user %. El signup debe incluir tenant_id en user_metadata.', new.id;
    return new;
  end if;

  if not exists (select 1 from public.tenants where id = v_tenant_id) then
    raise log 'handle_new_auth_user: tenant % no encontrado para auth.user %. Registro ignorado.', v_tenant_id, new.id;
    return new;
  end if;

  insert into public.users (id, tenant_id, name, email, status)
  values (
    new.id,
    v_tenant_id,
    coalesce(new.raw_user_meta_data->>'name', new.email),
    new.email,
    'active'
  )
  on conflict (id) do nothing;

  select count(*) into v_user_count
    from public.users
   where tenant_id = v_tenant_id
     and id <> new.id;

  v_role_name := case when v_user_count = 0 then 'admin_empresa' else 'miembro' end;

  select id into v_role_id
    from public.roles
   where tenant_id = v_tenant_id
     and name = v_role_name
   limit 1;

  if v_role_id is not null then
    insert into public.user_roles (user_id, role_id, tenant_id)
    values (new.id, v_role_id, v_tenant_id)
    on conflict do nothing;
  end if;

  return new;

exception
  when others then
    raise log 'handle_new_auth_user: error inesperado para auth.user % - %', new.id, sqlerrm;
    return new;
end;
$$;

-- Recrear el trigger (por si ya existía con la función anterior)
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function public.handle_new_auth_user();
