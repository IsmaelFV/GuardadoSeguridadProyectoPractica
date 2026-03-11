-- ============================================================
-- TaskFlowIA · Supabase Schema – AUTH SYNC TRIGGER
-- Ejecutar DESPUÉS de 002_schema_rls.sql
-- ============================================================
-- Propósito:
--   Sincroniza auth.users → public.users automáticamente.
--   Garantiza que public.users.id = auth.uid() para que
--   todas las policies RLS (get_my_tenant_id, user_has_role,
--   is_project_member) funcionen correctamente.
--
-- IMPORTANTE:
--   Al registrar un usuario vía Supabase Auth signup, se debe
--   incluir en user_metadata los campos: name, tenant_id.
--   Ejemplo desde el cliente:
--     supabase.auth.signUp({
--       email, password,
--       options: { data: { name: 'Juan', tenant_id: '<uuid>' } }
--     })
-- ============================================================

-- ────────────────────────────────────────────────────────────
-- SEGURIDAD: el signup DEBE originarse desde el servidor
-- (Edge Function con service_role) incluyendo un tenant_id
-- válido y verificado (p.ej. validando un token de invitación).
-- Nunca permitir que el cliente elija su propio tenant_id.
-- ────────────────────────────────────────────────────────────

-- ────────────────────────────────────────────────────────────
-- Función del trigger
-- ────────────────────────────────────────────────────────────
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
  -- Extraer tenant_id desde metadata del signup
  v_tenant_id := (new.raw_user_meta_data->>'tenant_id')::uuid;

  -- Guardia: sin tenant_id no se crea perfil (evita NULL constraint crash)
  if v_tenant_id is null then
    raise log 'handle_new_auth_user: tenant_id ausente para auth.user %. El signup debe incluir tenant_id en user_metadata.', new.id;
    return new;
  end if;

  -- Guardia: verificar que el tenant referenciado existe
  if not exists (select 1 from public.tenants where id = v_tenant_id) then
    raise log 'handle_new_auth_user: tenant % no encontrado para auth.user %. Registro ignorado.', v_tenant_id, new.id;
    return new;
  end if;

  -- Insertar perfil en public.users (id = auth.uid(), crítico para RLS)
  insert into public.users (id, tenant_id, name, email, status)
  values (
    new.id,
    v_tenant_id,
    coalesce(new.raw_user_meta_data->>'name', new.email),
    new.email,
    'active'
  )
  on conflict (id) do nothing;  -- idempotente

  -- Asignar rol por defecto:
  --   · Primer usuario del tenant  → admin_empresa
  --   · Siguientes                 → miembro
  -- Requiere que los roles base estén previamente insertados en public.roles.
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
    -- Nunca bloquear el signup de auth; loguear y continuar
    raise log 'handle_new_auth_user: error inesperado para auth.user % - %', new.id, sqlerrm;
    return new;
end;
$$;

-- ────────────────────────────────────────────────────────────
-- Trigger sobre auth.users
-- (Ejecutar con service_role o como superuser)
-- ────────────────────────────────────────────────────────────
create or replace trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function public.handle_new_auth_user();


-- ────────────────────────────────────────────────────────────
-- VERIFICACIÓN: Ejecutar para detectar desincronización
-- (Solo lectura, no modifica nada)
-- ────────────────────────────────────────────────────────────
-- select
--   au.id   as auth_id,
--   pu.id   as public_id,
--   pu.email,
--   (au.id = pu.id) as sincronizado
-- from auth.users au
-- full outer join public.users pu on pu.email = au.email;


-- ────────────────────────────────────────────────────────────
-- REPARACIÓN: Si ya hay usuarios desincronizados, ejecutar:
-- (Revisa y ajusta antes de correr en producción)
-- ────────────────────────────────────────────────────────────
-- update public.users pu
-- set id = au.id
-- from auth.users au
-- where au.email = pu.email
--   and au.id <> pu.id;
