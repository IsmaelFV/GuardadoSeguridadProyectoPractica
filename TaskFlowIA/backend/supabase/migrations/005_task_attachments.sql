-- ============================================================
-- TaskFlowIA · Migración 005 – TASK ATTACHMENTS
-- Tabla de metadatos + bucket de Supabase Storage
-- ============================================================

-- ============================================================
-- 1. TABLA DE METADATOS
-- ============================================================
create table public.task_attachments (
  id           uuid        primary key default uuid_generate_v4(),
  tenant_id    uuid        not null references public.tenants(id) on delete cascade,
  task_id      uuid        not null references public.tasks(id)   on delete cascade,
  user_id      uuid        not null references public.users(id)   on delete cascade,
  file_name    text        not null,
  file_size    integer     not null check (file_size > 0),
  mime_type    text,
  storage_path text        not null,
  created_at   timestamptz not null default now()
);

create index idx_task_attachments_task   on public.task_attachments(task_id);
create index idx_task_attachments_tenant on public.task_attachments(tenant_id);

-- ============================================================
-- 2. RLS POLICIES
-- ============================================================
alter table public.task_attachments enable row level security;

-- Usuarios autenticados pueden leer adjuntos de su tenant.
create policy "task_attachments_select"
  on public.task_attachments
  for select
  using (
    tenant_id in (
      select u.tenant_id from public.users u where u.id = auth.uid()
    )
  );

-- Usuarios autenticados pueden insertar adjuntos en su tenant.
create policy "task_attachments_insert"
  on public.task_attachments
  for insert
  with check (
    tenant_id in (
      select u.tenant_id from public.users u where u.id = auth.uid()
    )
    and user_id = auth.uid()
  );

-- Solo el autor o rol admin puede eliminar adjuntos.
create policy "task_attachments_delete"
  on public.task_attachments
  for delete
  using (
    user_id = auth.uid()
    or tenant_id in (
      select ur.tenant_id
      from public.user_roles ur
      join public.roles r on r.id = ur.role_id
      where ur.user_id = auth.uid()
        and r.name = 'admin'
    )
  );

-- ============================================================
-- 3. STORAGE BUCKET  (ejecutar desde el Dashboard o vía SQL)
-- ============================================================
-- Crear el bucket (privado por defecto):
insert into storage.buckets (id, name, public)
  values ('task-attachments', 'task-attachments', false)
  on conflict (id) do nothing;

-- Policy: usuarios autenticados pueden subir archivos dentro de su tenant.
-- La ruta esperada es: <tenant_id>/<task_id>/<timestamp>_<filename>
create policy "storage_task_attachments_insert"
  on storage.objects
  for insert
  with check (
    bucket_id = 'task-attachments'
    and auth.role() = 'authenticated'
    and (storage.foldername(name))[1] in (
      select u.tenant_id::text from public.users u where u.id = auth.uid()
    )
  );

-- Policy: usuarios autenticados pueden leer archivos de su tenant.
create policy "storage_task_attachments_select"
  on storage.objects
  for select
  using (
    bucket_id = 'task-attachments'
    and auth.role() = 'authenticated'
    and (storage.foldername(name))[1] in (
      select u.tenant_id::text from public.users u where u.id = auth.uid()
    )
  );

-- Policy: usuarios autenticados pueden eliminar archivos de su tenant.
create policy "storage_task_attachments_delete"
  on storage.objects
  for delete
  using (
    bucket_id = 'task-attachments'
    and auth.role() = 'authenticated'
    and (storage.foldername(name))[1] in (
      select u.tenant_id::text from public.users u where u.id = auth.uid()
    )
  );
