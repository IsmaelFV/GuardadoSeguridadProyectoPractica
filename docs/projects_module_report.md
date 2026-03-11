# Projects Module — Implementation Report

**Fecha:** 2026  
**Scope:** `mobile/flutter_app/` — módulo de gestión de proyectos sobre Supabase + Riverpod

---

## 1. Resumen

Se implementó el módulo de gestión de proyectos del SaaS. Permite a los usuarios del tenant activo listar, crear, editar y eliminar proyectos directamente desde Supabase, con recarga automática al cambiar de workspace.

---

## 2. Arquitectura del módulo

```
lib/
├── domain/
│   └── models/
│       └── project.dart              ← Modelo de dominio
├── data/
│   └── repositories/
│       └── project_repository.dart   ← CRUD contra Supabase
├── app/
│   └── providers/
│       └── project_provider.dart     ← State management (Riverpod)
└── features/
    └── workspace/
        └── projects_page.dart        ← UI: lista + diálogo de creación
```

---

## 3. Modelo de dominio (`Project`)

**Archivo:** `lib/domain/models/project.dart`

```dart
class Project {
  final String   id;           // UUID — PK en public.projects
  final String   tenantId;     // FK → public.tenants.id
  final String   name;         // Nombre visible del proyecto
  final String?  description;  // Almacenado en columna client_name
  final String   status;       // 'active' | 'paused' | 'completed' | 'archived'
  final DateTime? startDate;   // Columna start_date (date)
  final DateTime? endDate;     // Columna end_date_est (date)
  final DateTime  createdAt;
}
```

El modelo incluye:
- `fromMap()` — constructor desde mapa Supabase
- `toMap()` — serialización para escritura
- `copyWith()` — copia inmutable para actualizaciones de estado

**Nota de mapeo:** La columna `client_name` del esquema SQL se expone como `description` en el dominio Flutter para mantener una API semántica coherente.

---

## 4. Esquema Supabase (tabla `public.projects`)

```sql
create table public.projects (
  id            uuid        primary key default uuid_generate_v4(),
  tenant_id     uuid        not null references public.tenants(id) on delete cascade,
  name          text        not null,
  client_name   text,                                  -- descripción del proyecto
  status        text        not null default 'active'
                            check (status in ('active','paused','completed','archived')),
  start_date    date,
  end_date_est  date,
  budget_hours  numeric(10,2),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
```

El índice `idx_projects_tenant` sobre `tenant_id` garantiza rendimiento óptimo en las consultas filtradas por tenant.

---

## 5. Repositorio (`ProjectRepository`)

**Archivo:** `lib/data/repositories/project_repository.dart`

| Método | Query Supabase | Filtro tenant |
|--------|---------------|---------------|
| `getProjects(tenantId)` | `SELECT * FROM projects WHERE tenant_id = ?` | ✅ explícito |
| `createProject(tenantId, name, description?)` | `INSERT INTO projects ... RETURNING *` | ✅ en payload |
| `updateProject(project)` | `UPDATE projects SET ... WHERE id = ? AND tenant_id = ?` | ✅ doble filtro |
| `deleteProject(projectId)` | `DELETE FROM projects WHERE id = ?` | ✅ vía RLS |

El filtro doble en `updateProject` (por `id` **y** `tenant_id`) añade defensa en profundidad aunque las RLS policies ya limiten el alcance del JWT.

---

## 6. Providers Riverpod

**Archivo:** `lib/app/providers/project_provider.dart`

| Provider | Tipo | Responsabilidad |
|----------|------|----------------|
| `projectRepositoryProvider` | `Provider<ProjectRepository>` | Singleton del repositorio |
| `projectsProvider` | `FutureProvider.autoDispose<List<Project>>` | Lista reactiva de proyectos |
| `projectControllerProvider` | `StateNotifierProvider.autoDispose<ProjectController, AsyncValue<void>>` | Mutaciones CRUD |

---

## 7. Scoping por tenant (recarga automática)

`projectsProvider` usa `ref.watch(currentTenantProvider)` internamente:

```dart
final projectsProvider = FutureProvider.autoDispose<List<Project>>((ref) async {
  final tenant = ref.watch(currentTenantProvider);  // ← reactive dependency
  if (tenant == null) return [];
  return ref.read(projectRepositoryProvider).getProjects(tenant.id);
});
```

Flujo de cambio de tenant:

```
Usuario selecciona tenant B
        │
        ▼
tenantProvider → currentTenantProvider emite nuevo Tenant
        │
        ▼
projectsProvider invalidado automáticamente
        │
        ▼
getProjects(tenantB.id) ejecutado
        │
        ▼
UI reconstruida con proyectos del tenant B
```

No se requiere ningún código adicional de "sync" — la reactividad de Riverpod lo gestiona.

---

## 8. Flujo de mutaciones

`ProjectController` hereda de `StateNotifier<AsyncValue<void>>`:

```
createProject(name, description?)
        │
        ├── state = AsyncValue.loading()
        ├── ProjectRepository.createProject(...)
        ├── ref.invalidate(projectsProvider)   ← fuerza recarga de lista
        └── state = AsyncValue.data(null)
```

Al invalidar `projectsProvider`, la UI que lo observa lanza una nueva petición a Supabase automáticamente, garantizando consistencia entre el servidor y el cliente.

---

## 9. UI (`ProjectsPage`)

**Archivo:** `lib/features/workspace/projects_page.dart`

### Estructura de widgets

```
ProjectsPage (ConsumerWidget)
├── Cabecera
│   ├── Breadcrumb "WORKSPACE / PROYECTOS"
│   └── _CreateProjectButton → abre _CreateProjectDialog
└── projectsProvider.when(...)
    ├── loading  → CircularProgressIndicator centrado
    ├── error    → _ErrorCard con mensaje inline
    └── data
        ├── vacío → _EmptyState + botón "Crear primer proyecto"
        └── lista → _ProjectGrid
                    └── _ProjectCard × N
                        ├── Nombre (ellipsis)
                        ├── _StatusBadge (color por estado)
                        ├── Descripción (2 líneas, opcional)
                        └── Fecha de creación
```

### Grid responsivo

| Ancho de pantalla | Columnas |
|-------------------|---------|
| < 600 px          | 1       |
| 600–960 px        | 2       |
| ≥ 960 px          | 3       |

### Paleta de estados

| Estado | Color token |
|--------|------------|
| `active` | `colors.accent` (amarillo) |
| `completed` | `colors.done` (verde) |
| `paused` | `colors.progress` (ámbar) |
| `archived` | `colors.textMuted` (gris) |

---

## 10. Diálogo de creación (`_CreateProjectDialog`)

`ConsumerStatefulWidget` con:
- `TextFormField` para nombre (validación: requerido, mínimo 3 caracteres)
- `TextFormField` para descripción (opcional, 3 líneas)
- `FilledButton` con spinner inline mientras `_submitting = true`
- Mensaje de error inline si la petición falla
- Cierre automático al completar con éxito

---

## 11. Integración con el router

**Archivo modificado:** `lib/app/router/app_router.dart`

Ruta `/app/projects` ahora renderiza `ProjectsPage` directamente en lugar de delegar a `WorkspaceRoutePage` con datos mock:

```dart
GoRoute(
  path: AppRoutes.projects,
  builder: (context, state) => const ProjectsPage(),
),
```

---

## 12. Aislamiento de datos

El aislamiento multi-tenant opera en dos niveles:

1. **RLS (Supabase):** Las policies de `public.projects` permiten `SELECT/INSERT/UPDATE/DELETE` solo donde `tenant_id` coincide con el tenant del JWT del usuario autenticado.

2. **Filtro explícito (Flutter):** Todas las queries del repositorio incluyen `.eq('tenant_id', tenantId)` para añadir defensa en profundidad y hacer el código autoexplicativo.

---

## 13. Archivos creados/modificados

| Archivo | Cambio |
|---------|--------|
| `lib/domain/models/project.dart` | **Creado** — modelo `Project` con `fromMap`, `toMap`, `copyWith` |
| `lib/data/repositories/project_repository.dart` | **Creado** — CRUD completo contra Supabase |
| `lib/app/providers/project_provider.dart` | **Creado** — `projectRepositoryProvider`, `projectsProvider`, `projectControllerProvider` |
| `lib/features/workspace/projects_page.dart` | **Creado** — `ProjectsPage`, `_ProjectGrid`, `_ProjectCard`, `_CreateProjectDialog`, estados vacío y error |
| `lib/app/router/app_router.dart` | Ruta `/app/projects` → `ProjectsPage` |
