# Módulo de Tareas — Web Frontend

## Resumen

Implementación de listas de tareas (global y por proyecto) con filtros, paginación y operaciones básicas (crear, actualizar, cambiar estado, asignar).

## Archivos creados / modificados

| Archivo | Tipo | Descripción |
|---------|------|-------------|
| `web/src/lib/repositories/taskRepository.ts` | **Nuevo** | Capa de acceso a datos para tareas |
| `web/src/pages/app/tasks/index.astro` | **Nuevo** | Página global de tareas con filtros y paginación |
| `web/src/pages/app/projects/[id]/tasks.astro` | **Nuevo** | Tareas por proyecto con creación inline |
| `web/src/pages/api/tasks/create.ts` | **Nuevo** | API: crear tarea |
| `web/src/pages/api/tasks/update.ts` | **Nuevo** | API: actualizar tarea |
| `web/src/pages/api/tasks/status.ts` | **Nuevo** | API: cambiar estado |
| `web/src/pages/api/tasks/assign.ts` | **Nuevo** | API: asignar responsable |
| `web/src/pages/app/projects/[id]/index.astro` | Modificado | Pestaña "Tareas" en tabs |
| `web/src/pages/app/projects/[id]/members.astro` | Modificado | Pestaña "Tareas" en tabs |

## Repositorio (`taskRepository.ts`)

### Tipos exportados

- **`TaskFilters`** — `{ status?, priority?, assignee_id?, project_id?, search? }`
- **`Paging`** — `{ page: number; pageSize: number }`
- **`TaskWithMeta`** — Extiende `Task` con `project_name` y `assignee_name`
- **`PaginatedTasks`** — `{ data: TaskWithMeta[]; total: number; page; pageSize }`
- **`CreateTaskInput`** / **`UpdateTaskInput`** — Inputs para crear y actualizar

### Funciones

| Función | Descripción |
|---------|-------------|
| `listTasks(supabase, tenantId, filters, paging)` | Lista global paginada con enriquecimiento |
| `listByProject(supabase, tenantId, projectId, filters)` | Lista por proyecto sin paginación |
| `getTask(supabase, tenantId, taskId)` | Obtener tarea individual |
| `createTask(supabase, tenantId, input)` | Crear nueva tarea |
| `updateTask(supabase, tenantId, taskId, input)` | Actualización parcial |
| `changeTaskStatus(supabase, tenantId, taskId, status)` | Cambiar estado |
| `assignTask(supabase, tenantId, taskId, assigneeId)` | Asignar/desasignar |

### Constantes exportadas

- `VALID_STATUSES`: `['todo', 'in_progress', 'done', 'blocked', 'cancelled']`
- `VALID_PRIORITIES`: `['low', 'medium', 'high', 'urgent']`

## Páginas

### `/app/tasks` — Lista global

- Filtros: estado, prioridad, búsqueda por texto
- Paginación server-side (20 por página)
- Tabla con columnas: título, proyecto (enlace), estado, prioridad, responsable, fecha límite
- Badges con color por estado y prioridad
- Breadcrumb y enlace a dashboard

### `/app/projects/[id]/tasks` — Tareas por proyecto

- Tabs: Detalle, **Tareas** (activa), Miembros, Editar
- Filtros: estado, prioridad, búsqueda
- Formulario inline para crear tarea (título, prioridad, responsable)
- Tabla con select inline para cambiar estado y responsable (JS client-side)
- Llamadas a API vía `fetch` con reload automático

## API Routes

Todas las rutas requieren autenticación (`requireUser`) y operan bajo el `tenant_id` del usuario.

| Ruta | Método | Body | Retorno |
|------|--------|------|---------|
| `/api/tasks/create` | POST | `{ project_id, title, priority?, assignee_id? }` | `{ ok, task }` 201 |
| `/api/tasks/update` | POST | `{ id, title?, status?, priority?, ... }` | `{ ok, task }` 200 |
| `/api/tasks/status` | POST | `{ id, status }` | `{ ok, task }` 200 |
| `/api/tasks/assign` | POST | `{ id, assignee_id }` | `{ ok, task }` 200 |

## Seguridad

- Todas las consultas filtran por `tenant_id` del usuario autenticado
- RLS de Supabase refuerza acceso: solo miembros del proyecto o admin_empresa
- Validación de inputs: título obligatorio, estados/prioridades contra listas permitidas
- JSON parsing con try/catch y error 400 para payloads inválidos

## Validación

- `npm run lint` → 0 errores
- `npx astro check` → 0 errores, 0 warnings, 0 hints
- `npm run build` → Complete!
