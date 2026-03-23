# Módulo de Tareas — Informe técnico

**Sesión:** 6  
**Fecha:** 2025  
**Estado:** ✅ Implementado y verificado (`flutter analyze` sin errores)

---

## 1. Visión general

El módulo de Tareas implementa la gestión completa de tareas a nivel de proyecto dentro del workspace multi-tenant de TaskFlowIA. Sigue la misma arquitectura en capas que los módulos anteriores:

```
Domain Model  →  Repository  →  Riverpod Providers  →  UI (Page + Dialog)
task.dart         task_repository.dart  task_provider.dart  tasks_page.dart
```

Cada tarea pertenece **a un proyecto** y **a un tenant** (workspace). El filtrado doble (`project_id` + `tenant_id`) garantiza el aislamiento multi-tenant tanto en la app como en la base de datos (RLS).

---

## 2. Modelo de dominio

**Archivo:** `lib/domain/models/task.dart`

| Campo | Tipo | Descripción |
|---|---|---|
| `id` | `String` (UUID) | Clave primaria |
| `tenantId` | `String` (UUID) | Workspace al que pertenece |
| `projectId` | `String` (UUID) | Proyecto al que pertenece |
| `parentTaskId` | `String?` | Subtarea (opcional) |
| `title` | `String` | Título de la tarea |
| `description` | `String?` | Descripción (⚠️ pendiente migración DB — no persiste aún) |
| `status` | `String` | `todo` \| `in_progress` \| `done` \| `blocked` \| `cancelled` |
| `priority` | `String` | `low` \| `medium` \| `high` \| `urgent` |
| `estimateMinutes` | `int?` | Estimación en minutos |
| `dueDate` | `DateTime?` | Fecha límite |
| `assigneeId` | `String?` | Usuario asignado (UUID) |
| `createdAt` | `DateTime` | Timestamp de creación |

**Métodos:** `fromMap()`, `toMap()`, `copyWith()`, `statusLabel`, `priorityLabel`

> **Nota:** El campo `description` existe en el modelo pero la tabla `public.tasks` no tiene columna homónima aún. Requiere migración `ALTER TABLE public.tasks ADD COLUMN description text;` para persistirse.

---

## 3. Repositorio

**Archivo:** `lib/data/repositories/task_repository.dart`

### Métodos

| Método | Descripción |
|---|---|
| `getTasksByProject(projectId)` | Lista tareas ordenadas por `created_at ASC`. Filtrado por `project_id` (RLS aplica `tenant_id` implícitamente). |
| `createTask({tenantId, projectId, title, description, priority, dueDate})` | INSERT with RETURNING. `description` se omite del payload hasta migración. |
| `updateTask(task)` | UPDATE con doble filtro `id = ? AND tenant_id = ?` para prevenir mutaciones cross-tenant. |
| `deleteTask(taskId)` | DELETE por `id`. RLS garantiza que solo el tenant owner puede eliminar. |

---

## 4. Proveedores Riverpod

**Archivo:** `lib/app/providers/task_provider.dart`

### `taskRepositoryProvider`
```dart
final taskRepositoryProvider = Provider<TaskRepository>(...);
```
Instancia singleton del repositorio.

### `tasksByProjectProvider`
```dart
final tasksByProjectProvider =
    FutureProvider.autoDispose.family<List<Task>, String>(
  (ref, projectId) async {
    final tenant = ref.watch(currentTenantProvider); // invalida al cambiar workspace
    if (tenant == null) return [];
    return ref.read(taskRepositoryProvider).getTasksByProject(projectId);
  },
);
```
- **`family`**: acepta `projectId` como parámetro, creando un provider aislado por proyecto.
- **`autoDispose`**: libera recursos al salir de `TasksPage`.
- **Dependencia implícita** de `currentTenantProvider`: si el usuario cambia de workspace, el provider se invalida y recarga.
- **Invalidación manual** tras mutaciones: controlador llama `ref.invalidate(tasksByProjectProvider(projectId))`.

### `taskControllerProvider`
```dart
final taskControllerProvider =
    StateNotifierProvider.autoDispose<TaskController, AsyncValue<void>>(...);
```
Expone `createTask`, `updateTask`, `deleteTask`. El estado `AsyncValue<void>` permite que la UI escuche el ciclo loading → data/error.

---

## 5. Interfaz de usuario

**Archivo:** `lib/features/workspace/tasks_page.dart`

### Árbol de widgets

```
TasksPage(projectId, projectName)           ConsumerWidget
├── Row: breadcrumb + _CreateTaskButton
└── tasksByProjectProvider.when(...)
    ├── loading  → CircularProgressIndicator
    ├── error    → _ErrorCard
    └── data
        ├── vacío → _EmptyState + botón crear
        └── lista → _TaskList → _TaskRow × N
                     ├── _StatusIcon (tap → cicla estado)
                     ├── título + descripción
                     ├── _PriorityBadge (coloreado)
                     ├── _DueDateChip (rojo si vencida)
                     ├── _AssigneeAvatar (initials UUID)
                     └── IconButton eliminar → confirm dialog
```

### Ciclo de estados (tap en ícono)
`todo` → `in_progress` → `done` → `todo` (ciclo de 3 estados; `blocked` y `cancelled` no participan del ciclo pero se visualizan correctamente).

### `CreateTaskDialog` (clase pública)
Diálogo modal con:
- `TextFormField` título — requerido, mínimo 3 caracteres
- `TextFormField` descripción — opcional, 2 líneas
- `DropdownButtonFormField` prioridad — low / medium / high / urgent
- `InkWell` + `DatePicker` — fecha límite opcional
- `FilledButton` "Crear tarea" — spinner mientras procesa

---

## 6. Navegación

### Ruta
```
/app/projects/:projectId/tasks
```
Registrada en `AppShellRoute` dentro de `app_router.dart`, **antes** de `/app/projects/:projectId` para que el path más específico tenga prioridad en GoRouter.

### Helper
```dart
// app_routes.dart
static String projectTasks(String projectId) =>
    '$projectDetailBase/$projectId/tasks';
```

### Activación desde ProjectsPage
`_ProjectCard` está envuelto en `InkWell` con:
```dart
onTap: () => context.push(
  AppRoutes.projectTasks(project.id),
  extra: project.name,
),
```
El router lee el nombre con `(state.extra as String?) ?? 'Proyecto'`.

---

## 7. Aislamiento multi-tenant

1. **RLS (Row Level Security)** en Supabase aplica `tenant_id = auth.jwt() ->> 'tenant_id'` automáticamente en todas las consultas.
2. `getTasksByProject` filtra solo por `project_id`; el RLS garantiza que el tenant es correcto.
3. `updateTask` añade filtro explícito `AND tenant_id = ?` como capa de seguridad adicional.
4. `tasksByProjectProvider` observa `currentTenantProvider` para invalidarse al cambiar workspace.

---

## 8. Pendientes

| Ítem | Descripción |
|---|---|
| **Migración `description`** | `ALTER TABLE public.tasks ADD COLUMN description text;` y descomentarizar campo en `createTask` payload |
| **Módulo de Miembros** | `_AssigneeAvatar` muestra 2 chars del UUID; reemplazar cuando existan nombres reales |
| **Detalle de tarea** | `TaskDetailPage` ya tiene ruta `/app/tasks/:taskId` en el router pero aún es un placeholder |
| **Drag & drop Kanban** | Vista alternativa (tablero) para el backlog |

---

## 9. Archivos modificados / creados

| Archivo | Acción | Descripción |
|---|---|---|
| `lib/domain/models/task.dart` | Creado | Modelo de dominio con 12 campos |
| `lib/data/repositories/task_repository.dart` | Creado | CRUD contra `public.tasks` |
| `lib/app/providers/task_provider.dart` | Creado | 3 providers Riverpod |
| `lib/features/workspace/tasks_page.dart` | Creado | UI completa + `CreateTaskDialog` |
| `lib/app/router/app_routes.dart` | Modificado | Helper `projectTasks(projectId)` |
| `lib/app/router/app_router.dart` | Modificado | Ruta `/app/projects/:projectId/tasks` + import |
| `lib/features/workspace/projects_page.dart` | Modificado | `InkWell` en `_ProjectCard` para navegar a tareas |
