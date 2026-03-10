  -- ============================================================
  -- TaskFlowIA · Supabase Schema – ROW LEVEL SECURITY (RLS)
  -- Ejecutar DESPUÉS de 001_schema_tables.sql
  -- ============================================================
  -- Estrategia:
  --   · Cada usuario autenticado tiene auth.uid() = users.id
  --   · Se resuelve el tenant_id del usuario para filtrar datos
  --   · Previene BOLA (OWASP API1:2023): aislamiento por tenant
  -- ============================================================

  -- ────────────────────────────────────────────────────────────
  -- Helper: función para obtener el tenant_id del usuario actual
  -- ────────────────────────────────────────────────────────────
  create or replace function public.get_my_tenant_id()
  returns uuid
  language sql
  stable
  security definer
  as $$
    select tenant_id from public.users where id = auth.uid();
  $$;

  -- ────────────────────────────────────────────────────────────
  -- Helper: función para comprobar si el usuario tiene un rol
  -- ────────────────────────────────────────────────────────────
  create or replace function public.user_has_role(role_name text)
  returns boolean
  language sql
  stable
  security definer
  as $$
    select exists (
      select 1
      from public.user_roles ur
      join public.roles r on r.id = ur.role_id
      where ur.user_id = auth.uid()
        and ur.tenant_id = public.get_my_tenant_id()
        and r.name = role_name
    );
  $$;

  -- ────────────────────────────────────────────────────────────
  -- Helper: comprobar si usuario es miembro de un proyecto
  -- ────────────────────────────────────────────────────────────
  create or replace function public.is_project_member(p_project_id uuid)
  returns boolean
  language sql
  stable
  security definer
  as $$
    select exists (
      select 1
      from public.project_members pm
      join public.projects p on p.id = pm.project_id
      where pm.project_id = p_project_id
        and pm.user_id    = auth.uid()
        and p.tenant_id   = public.get_my_tenant_id()  -- protege cross-tenant
    );
  $$;


  -- ============================================================
  -- 1. TENANTS
  -- ============================================================
  alter table public.tenants enable row level security;

  -- Solo ven su propio tenant
  create policy "tenants_select_own"
    on public.tenants for select
    using (id = public.get_my_tenant_id());

  -- Solo admin_empresa puede actualizar el tenant
  create policy "tenants_update_admin"
    on public.tenants for update
    using (id = public.get_my_tenant_id() and public.user_has_role('admin_empresa'));


  -- ============================================================
  -- 2. USERS
  -- ============================================================
  alter table public.users enable row level security;

  create policy "users_select_same_tenant"
    on public.users for select
    using (tenant_id = public.get_my_tenant_id());

  -- Solo el propio usuario o admin pueden actualizar
  create policy "users_update_self_or_admin"
    on public.users for update
    using (
      tenant_id = public.get_my_tenant_id()
      and (id = auth.uid() or public.user_has_role('admin_empresa'))
    );

  -- Solo admin puede crear usuarios (invitaciones)
  create policy "users_insert_admin"
    on public.users for insert
    with check (
      tenant_id = public.get_my_tenant_id()
      and public.user_has_role('admin_empresa')
    );


  -- ============================================================
  -- 3. ROLES
  -- ============================================================
  alter table public.roles enable row level security;

  create policy "roles_select_same_tenant"
    on public.roles for select
    using (tenant_id = public.get_my_tenant_id());

  create policy "roles_manage_admin"
    on public.roles for all
    using (
      tenant_id = public.get_my_tenant_id()
      and public.user_has_role('admin_empresa')
    );


  -- ============================================================
  -- 4. PERMISSIONS  (tabla global, lectura para todos autenticados)
  -- ============================================================
  alter table public.permissions enable row level security;

  create policy "permissions_select_authenticated"
    on public.permissions for select
    using (auth.uid() is not null);


  -- ============================================================
  -- 5. USER_ROLES
  -- ============================================================
  alter table public.user_roles enable row level security;

  create policy "user_roles_select_same_tenant"
    on public.user_roles for select
    using (tenant_id = public.get_my_tenant_id());

  create policy "user_roles_manage_admin"
    on public.user_roles for all
    using (
      tenant_id = public.get_my_tenant_id()
      and public.user_has_role('admin_empresa')
    );


  -- ============================================================
  -- 6. ROLE_PERMISSIONS
  -- ============================================================
  alter table public.role_permissions enable row level security;

  create policy "role_perms_select_same_tenant"
    on public.role_permissions for select
    using (tenant_id = public.get_my_tenant_id());

  create policy "role_perms_manage_admin"
    on public.role_permissions for all
    using (
      tenant_id = public.get_my_tenant_id()
      and public.user_has_role('admin_empresa')
    );


  -- ============================================================
  -- 7. PROJECTS
  -- ============================================================
  alter table public.projects enable row level security;

  -- Seleccionar: mismo tenant Y (admin/jefe O miembro del proyecto)
  create policy "projects_select"
    on public.projects for select
    using (
      tenant_id = public.get_my_tenant_id()
      and (
        public.user_has_role('admin_empresa')
        or public.user_has_role('jefe_proyecto')
        or public.is_project_member(id)
      )
    );

  -- Crear/editar: admin o jefe de proyecto
  create policy "projects_insert"
    on public.projects for insert
    with check (
      tenant_id = public.get_my_tenant_id()
      and (public.user_has_role('admin_empresa') or public.user_has_role('jefe_proyecto'))
    );

  create policy "projects_update"
    on public.projects for update
    using (
      tenant_id = public.get_my_tenant_id()
      and (public.user_has_role('admin_empresa') or public.user_has_role('jefe_proyecto'))
    );


  -- ============================================================
  -- 8. PROJECT_MEMBERS
  -- ============================================================
  alter table public.project_members enable row level security;

  -- Ver miembros: mismo tenant y (miembro del proyecto o admin/jefe)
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

  -- Gestionar miembros: mismo tenant y (admin o jefe)
  create policy "pm_manage"
    on public.project_members for all
    using (
      tenant_id = public.get_my_tenant_id()
      and (
        public.user_has_role('admin_empresa')
        or public.user_has_role('jefe_proyecto')
      )
    );


  -- ============================================================
  -- 9. MILESTONES
  -- ============================================================
  alter table public.milestones enable row level security;

  create policy "milestones_select"
    on public.milestones for select
    using (
      tenant_id = public.get_my_tenant_id()
      and (
        public.user_has_role('admin_empresa')
        or public.user_has_role('jefe_proyecto')
        or public.is_project_member(project_id)
      )
    );

  create policy "milestones_manage"
    on public.milestones for all
    using (
      tenant_id = public.get_my_tenant_id()
      and (public.user_has_role('admin_empresa') or public.user_has_role('jefe_proyecto'))
    );


  -- ============================================================
  -- 10. TASKS
  -- ============================================================
  alter table public.tasks enable row level security;

  -- Ver: si eres miembro del proyecto
  create policy "tasks_select"
    on public.tasks for select
    using (
      tenant_id = public.get_my_tenant_id()
      and (
        public.user_has_role('admin_empresa')
        or public.is_project_member(project_id)
      )
    );

  -- Crear/editar: miembros del proyecto (RF-05)
  create policy "tasks_insert"
    on public.tasks for insert
    with check (
      tenant_id = public.get_my_tenant_id()
      and public.is_project_member(project_id)
    );

  create policy "tasks_update"
    on public.tasks for update
    using (
      tenant_id = public.get_my_tenant_id()
      and public.is_project_member(project_id)
    );

  -- Borrar: admin o miembro del proyecto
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
  -- 11. TASK_COMMENTS
  -- ============================================================
  alter table public.task_comments enable row level security;

  -- Solo miembros del proyecto al que pertenece la tarea pueden ver comentarios
  create policy "comments_select"
    on public.task_comments for select
    using (
      tenant_id = public.get_my_tenant_id()
      and (
        public.user_has_role('admin_empresa')
        or public.is_project_member(
          (select project_id from public.tasks where id = task_id)
        )
      )
    );

  -- Solo miembros del proyecto al que pertenece la tarea pueden comentar
  create policy "comments_insert"
    on public.task_comments for insert
    with check (
      tenant_id = public.get_my_tenant_id()
      and user_id = auth.uid()
      and public.is_project_member(
        (select project_id from public.tasks where id = task_id)
      )
    );

  -- Solo el autor puede editar su comentario
  create policy "comments_update_own"
    on public.task_comments for update
    using (
      tenant_id = public.get_my_tenant_id()
      and user_id = auth.uid()
    );

  -- Solo el autor puede eliminar su comentario
  create policy "comments_delete_own"
    on public.task_comments for delete
    using (
      tenant_id = public.get_my_tenant_id()
      and user_id = auth.uid()
    );


  -- ============================================================
  -- 12. TIME_ENTRIES
  -- ============================================================
  alter table public.time_entries enable row level security;

  -- Cada usuario ve las suyas; admin y jefe ven todas del tenant
  create policy "time_entries_select"
    on public.time_entries for select
    using (
      tenant_id = public.get_my_tenant_id()
      and (
        user_id = auth.uid()
        or public.user_has_role('admin_empresa')
        or public.user_has_role('jefe_proyecto')
      )
    );

  -- Solo el propio usuario puede insertar sus entradas
  create policy "time_entries_insert"
    on public.time_entries for insert
    with check (
      tenant_id = public.get_my_tenant_id()
      and user_id = auth.uid()
    );

  -- Solo editar las propias
  create policy "time_entries_update_own"
    on public.time_entries for update
    using (
      tenant_id = public.get_my_tenant_id()
      and user_id = auth.uid()
    );


  -- ============================================================
  -- 13. TIMERS
  -- ============================================================
  alter table public.timers enable row level security;

  create policy "timers_select_own"
    on public.timers for select
    using (
      tenant_id = public.get_my_tenant_id()
      and user_id = auth.uid()
    );

  create policy "timers_insert_own"
    on public.timers for insert
    with check (
      tenant_id = public.get_my_tenant_id()
      and user_id = auth.uid()
    );

  create policy "timers_update_own"
    on public.timers for update
    using (
      tenant_id = public.get_my_tenant_id()
      and user_id = auth.uid()
    );


  -- ============================================================
  -- 14. NOTIFICATIONS
  -- ============================================================
  alter table public.notifications enable row level security;

  -- Solo el destinatario ve sus notificaciones
  create policy "notifications_select_own"
    on public.notifications for select
    using (
      tenant_id = public.get_my_tenant_id()
      and user_id = auth.uid()
    );

  -- Solo el sistema (service_role) inserta; el usuario marca como leída
  create policy "notifications_update_own"
    on public.notifications for update
    using (
      tenant_id = public.get_my_tenant_id()
      and user_id = auth.uid()
    );


  -- ============================================================
  -- 15. INTEGRATIONS
  -- ============================================================
  alter table public.integrations enable row level security;

  create policy "integrations_select"
    on public.integrations for select
    using (
      tenant_id = public.get_my_tenant_id()
      and (public.user_has_role('admin_empresa') or public.user_has_role('jefe_proyecto'))
    );

  create policy "integrations_manage_admin"
    on public.integrations for all
    using (
      tenant_id = public.get_my_tenant_id()
      and public.user_has_role('admin_empresa')
    );


  -- ============================================================
  -- 16. REPOS
  -- ============================================================
  alter table public.repos enable row level security;

  create policy "repos_select"
    on public.repos for select
    using (
      tenant_id = public.get_my_tenant_id()
      and (
        public.user_has_role('admin_empresa')
        or public.is_project_member(project_id)
      )
    );

  create policy "repos_manage"
    on public.repos for all
    using (
      tenant_id = public.get_my_tenant_id()
      and (public.user_has_role('admin_empresa') or public.user_has_role('jefe_proyecto'))
    );


  -- ============================================================
  -- 17. REPO_EVENTS
  -- ============================================================
  alter table public.repo_events enable row level security;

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

  -- Inserts vienen del backend (service_role), no del cliente


  -- ============================================================
  -- 18. INVOICES
  -- ============================================================
  alter table public.invoices enable row level security;

  create policy "invoices_select"
    on public.invoices for select
    using (
      tenant_id = public.get_my_tenant_id()
      and (
        public.user_has_role('admin_empresa')
        or public.user_has_role('jefe_proyecto')
      )
    );

  create policy "invoices_manage"
    on public.invoices for all
    using (
      tenant_id = public.get_my_tenant_id()
      and public.user_has_role('admin_empresa')
    );


  -- ============================================================
  -- 19. INVOICE_LINES
  -- ============================================================
  alter table public.invoice_lines enable row level security;

  create policy "invoice_lines_select"
    on public.invoice_lines for select
    using (
      tenant_id = public.get_my_tenant_id()
      and (
        public.user_has_role('admin_empresa')
        or public.user_has_role('jefe_proyecto')
      )
    );

  create policy "invoice_lines_manage"
    on public.invoice_lines for all
    using (
      tenant_id = public.get_my_tenant_id()
      and public.user_has_role('admin_empresa')
    );


  -- ============================================================
  -- 20. AUDIT_LOGS
  -- ============================================================
  alter table public.audit_logs enable row level security;

  -- Solo admin puede leer audit logs
  create policy "audit_logs_select_admin"
    on public.audit_logs for select
    using (
      tenant_id = public.get_my_tenant_id()
      and public.user_has_role('admin_empresa')
    );

  -- Inserts vienen del backend (service_role / triggers)


  -- ============================================================
  -- NOTA IMPORTANTE PARA EL BACKEND (Laravel / service_role):
  -- ============================================================
  -- Las operaciones del backend (webhooks, notificaciones, audit,
  -- jobs de cola) deben usar la clave service_role de Supabase,
  -- que BYPASEA RLS. Nunca exponer esta clave al cliente.
  --
  -- Para Edge Functions / service_role:
  --   1. Requests del usuario → usan el JWT de Supabase Auth (anon key)
  --      → las RLS filtran automáticamente por tenant/user
  --   2. Jobs, webhooks, cron → usan service_role key
  --      → RLS no aplica, el backend filtra manualmente por tenant_id
  -- ============================================================
