# Módulo de Gestión de Miembros — Informe de Implementación

## Resumen

Se implementó la gestión de miembros del workspace de TaskFlowIA, permitiendo visualizar la lista de usuarios, invitar nuevos miembros por email, cambiar roles y eliminar miembros. El módulo opera sobre las tablas `users`, `roles` y `user_roles` con aislamiento multi-tenant.

## Arquitectura

```
domain/models/member.dart                → Modelo Member
data/repositories/member_repository.dart → Queries Supabase (CRUD)
app/providers/member_provider.dart       → Providers + Controller
features/workspace/members_page.dart     → UI completa
```

### Flujo de datos

```
Supabase (users + roles + user_roles)
  ↓
MemberRepository (join manual por tenant_id)
  ↓
membersProvider (FutureProvider.autoDispose)
  ↓
MembersPage (lista + invitación + cambio de rol + eliminación)
  ↓
MemberController (inviteMember / removeMember / changeRole → invalidate)
```

## Tablas de base de datos utilizadas

| Tabla | Uso |
|-------|-----|
| `users` | Datos del miembro (nombre, email, status) |
| `roles` | Definición de roles por tenant |
| `user_roles` | Asignación N:M usuario ↔ rol por tenant |

## Archivos creados

### 1. `lib/domain/models/member.dart`

Modelo `Member` con:
- Campos: `id`, `tenantId`, `userId`, `name`, `email`, `role`, `status`, `createdAt`
- Helpers: `roleLabel`, `statusLabel`, `initials`
- Factory `fromMap()` que combina datos de `users` con rol asignado
- Método `toMap()` para serialización

### 2. `lib/data/repositories/member_repository.dart`

Extiende `BaseRepository`:
- `getMembers(tenantId)` — Join manual de `users` + `roles` + `user_roles`
- `inviteMember(tenantId, email, name)` — Crea usuario con status 'invited' y asigna rol 'member'
- `removeMember(tenantId, userId)` — Elimina asignaciones de rol y usuario
- `changeRole(tenantId, userId, newRole)` — Reemplaza rol existente por el nuevo
- Helper `_getOrCreateRole()` — Busca o crea rol por nombre en el tenant

### 3. `lib/app/providers/member_provider.dart`

- `memberRepositoryProvider` — Singleton del repositorio
- `membersProvider` — `FutureProvider.autoDispose` reactivo al tenant activo
- `MemberController` — Mutaciones con invalidación automática:
  - `inviteMember(email, name)`
  - `removeMember(userId)`
  - `changeRole(userId, newRole)`

### 4. `lib/features/workspace/members_page.dart`

Página `MembersPage` (ConsumerWidget):
- **Header**: Título con icono + botón "Invitar miembro"
- **Tabla de miembros**: Columnas MIEMBRO / ROL / ESTADO / ACCIONES
  - Avatar con iniciales (`AvatarBadge`)
  - Selector de rol dropdown (admin/member) — deshabilitado para owners
  - Badge de estado con color semántico (activo/invitado/inactivo/suspendido)
  - Menú contextual con opción "Eliminar miembro" (con confirmación)
- **Diálogo de invitación**: Formulario con validación de email + nombre opcional
- **Estados**: loading, error, vacío, con datos

## Archivos modificados

### `lib/app/router/app_router.dart`

- Añadido import de `MembersPage`
- Ruta `AppRoutes.settingsUsersRoles` (`/app/settings/users-roles`) ahora apunta a `MembersPage`

## Roles soportados

| Rol | Etiqueta | Permisos UI |
|-----|----------|-------------|
| `owner` | Propietario | No editable, no eliminable |
| `admin` | Administrador | Editable vía dropdown |
| `member` | Miembro | Editable vía dropdown, eliminable |

## Estados de miembro

| Estado | Etiqueta | Color |
|--------|----------|-------|
| `active` | Activo | `done` (verde) |
| `invited` | Invitado | `progress` (amber) |
| `inactive` | Inactivo | `textMuted` (gris) |
| `suspended` | Suspendido | `urgent` (rojo) |

## Convenciones seguidas

- **Multi-tenant**: Todas las queries filtran por `tenant_id`
- **autoDispose**: `FutureProvider` con `.autoDispose`
- **Design tokens**: `AppColorTokens`, `AppSpacing`, `AppRadius` consistentes
- **Componentes reutilizados**: `AvatarBadge` del sistema existente
- **Confirmación destructiva**: Eliminación requiere diálogo de confirmación
- **Validación**: Email validado con regex en el formulario de invitación

## Estado

- ✅ Modelo de dominio (`Member`)
- ✅ Repositorio con CRUD completo
- ✅ Providers reactivos al tenant
- ✅ UI de lista con tabla de miembros
- ✅ Invitación de miembros con diálogo y validación
- ✅ Cambio de rol con dropdown inline
- ✅ Eliminación con confirmación
- ✅ Ruta conectada en GoRouter
- ✅ Compilación sin errores
