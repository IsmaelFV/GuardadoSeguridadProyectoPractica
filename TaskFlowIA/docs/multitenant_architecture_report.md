# Multi-Tenant Architecture — Implementation Report

**Fecha:** 2025  
**Scope:** `mobile/flutter_app/` — multi-tenancy foundation sobre Supabase + Riverpod

---

## 1. Resumen

Se implementó la capa multi-tenant del cliente Flutter que permite a un usuario autenticado pertenecer a una o varias empresas (tenants), seleccionar el espacio de trabajo activo y persistir esa selección entre sesiones.

---

## 2. Modelo de tenant

**Archivo:** `lib/domain/models/tenant.dart`

```dart
class Tenant {
  final String   id;        // UUID — clave primaria en public.tenants
  final String   name;      // Nombre visible (ej. "Atlas Studio")
  final String   slug;      // Identificador URL-friendly
  final String   role;      // Rol del usuario en este tenant (owner/admin/member)
  final DateTime createdAt;
}
```

El modelo se construye desde el mapa devuelto por Supabase mediante `Tenant.fromMap()`. Si la columna `slug` no existe aún en la base de datos, se deriva automáticamente del nombre.

El `role` se obtiene del join con `user_roles` → `roles` y representa el nivel de acceso del usuario **dentro de ese tenant específico**, no un rol global.

---

## 3. Modelo de datos (Supabase)

Las tablas relevantes son:

```
public.tenants
  id, name, plan, status, created_at

public.users
  id, tenant_id, name, email, status, created_at
  (tenant_id FK → tenants.id)

public.user_roles
  user_id, role_id, tenant_id
  (relación N:M usuarios ↔ roles POR tenant)

public.roles
  id, tenant_id, name
```

Un usuario puede tener filas en `users` y `user_roles` asociadas a **múltiples** tenants, permitiendo que la misma persona sea "admin" en empresa A y "member" en empresa B.

---

## 4. Repositorio de tenants

**Archivo:** `lib/data/repositories/tenant_repository.dart`

| Método | Descripción |
|--------|-------------|
| `getUserTenants()` | Lee todos los tenants del usuario via `users` + join con `user_roles`/`roles` |
| `getCurrentTenant()` | Lee el tenantId de SharedPreferences y lo valida contra Supabase |
| `setCurrentTenant(id)` | Persiste el tenantId en SharedPreferences |

La clave de SharedPreferences es `selected_tenant_id`. Si el tenant guardado ya no es válido (usuario perdió acceso), se limpia automáticamente.

---

## 5. Estado del tenant (`TenantState`)

**Archivo:** `lib/app/providers/tenant_provider.dart`

```dart
class TenantState {
  final List<Tenant> tenants;       // Todos los tenants del usuario
  final Tenant?      currentTenant; // Tenant activo seleccionado
  final bool         isLoading;
  final String?      error;
}
```

Propiedades derivadas:
- `hasMultipleTenants` → `true` si `tenants.length > 1`
- `hasTenant` → `true` si `currentTenant != null`

---

## 6. Providers Riverpod expuestos

| Provider | Tipo | Uso |
|----------|------|-----|
| `tenantRepositoryProvider` | `Provider<TenantRepository>` | Acceso al repositorio |
| `tenantProvider` | `StateNotifierProvider<TenantNotifier, TenantState>` | Estado completo del tenant |
| `userTenantsProvider` | `Provider<List<Tenant>>` | Lista de tenants del usuario |
| `currentTenantProvider` | `Provider<Tenant?>` | Tenant activo actual |
| `tenantSessionSyncProvider` | `Provider<void>` | Listener automático auth↔tenant |

---

## 7. Carga automática tras login

`tenantSessionSyncProvider` escucha los cambios de `authProvider` y dispara la carga de tenants automáticamente:

```
AuthAuthenticated → TenantNotifier.loadTenants()
AuthUnauthenticated → TenantNotifier.clear()
```

Flujo completo tras login exitoso:

```
authProvider → AuthAuthenticated
      │
      ▼ (via tenantSessionSyncProvider)
TenantNotifier.loadTenants()
      │
      ├── getUserTenants()  → Supabase: users + user_roles + roles
      │
      └── getCurrentTenant() → SharedPreferences → validar en Supabase
            │
            ├── Tenant guardado válido → usar ese
            └── Sin preferencia/inválido → usar tenants.first + guardar
```

Este provider se activa en `PracticasPmAiApp.build()` mediante `ref.watch(tenantSessionSyncProvider)`, manteniéndolo vivo mientras la app esté en pantalla.

---

## 8. Selección de tenant

`TenantNotifier.selectTenant(Tenant)`:
1. Persiste el nuevo `tenantId` en SharedPreferences.
2. Actualiza `TenantState.currentTenant` notificando a todos los widgets suscritos.
3. Los providers que filtren datos por `currentTenant.id` se recalculan automáticamente (reactivo).

---

## 9. UI del selector

**Widget:** `_TenantSelector` en `lib/app/ui/app_shell.dart`

Comportamiento:
- **Cargando / sin tenants:** muestra el nombre de reserva (`UserContextData.tenant`).
- **Un solo tenant:** muestra el nombre como texto estático.
- **Múltiples tenants:** muestra un `DropdownButton` con todos los tenants del usuario.

El selector se sitúa en el `_Sidebar`, justo bajo el logo "TASKFLOWIA", reemplazando el nombre de tenant hardcodeado anterior.

---

## 10. Aislamiento de datos (tenant isolation)

El aislamiento se produce en **dos capas**:

### Capa 1 — Row-Level Security (Supabase)
Todas las tablas tienen RLS policies que filtran por `tenant_id`. Un usuario autenticado solo puede leer/escribir filas donde `tenant_id` coincide con sus tenants permitidos. La app Flutter **nunca** necesita añadir filtros de seguridad manualmente — Supabase los aplica automáticamente basándose en el JWT.

### Capa 2 — Filtro explícito de cliente
Para consultas que mezclan datos de múltiples tenants (por ejemplo, al mostrar estadísticas cruzadas), los repositorios filtrarán usando `currentTenantProvider`:

```dart
// Ejemplo de uso en repositorios futuros:
final tenantId = ref.read(currentTenantProvider)?.id;
final rows = await client
    .from('projects')
    .select()
    .eq('tenant_id', tenantId!);
```

Al cambiar el tenant activo, todos los providers que observen `currentTenantProvider` se invalidarán y volverán a cargar sus datos con el nuevo contexto.

---

## 11. Persistencia entre sesiones

```
App cerrada → SharedPreferences guarda selected_tenant_id
App abierta → Supabase restaura JWT automáticamente
           → AuthAuthenticated emitido
           → loadTenants() lee SharedPreferences
           → Tenant correcto restaurado antes del primer frame de /app
```

---

## 12. Archivos creados/modificados

| Archivo | Cambio |
|---------|--------|
| `lib/domain/models/tenant.dart` | **Creado** — modelo de dominio `Tenant` |
| `lib/data/repositories/tenant_repository.dart` | **Creado** — `getUserTenants`, `getCurrentTenant`, `setCurrentTenant` |
| `lib/app/providers/tenant_provider.dart` | **Creado** — `TenantState`, `TenantNotifier`, providers + sync listener |
| `lib/app/app.dart` | Añadido `ref.watch(tenantSessionSyncProvider)` |
| `lib/app/ui/app_shell.dart` | `_Sidebar` → `ConsumerWidget` + `_TenantSelector` widget |
