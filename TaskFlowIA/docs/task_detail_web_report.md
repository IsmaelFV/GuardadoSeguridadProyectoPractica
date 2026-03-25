# Task Detail Page — Web Report

## Resumen

Página de detalle de tarea individual (`/app/tasks/:id`) con visualización de campos principales y acciones inline para cambiar estado, prioridad y asignado.

## Archivos creados / modificados

| Archivo | Acción | Descripción |
|---------|--------|-------------|
| `web/src/pages/app/tasks/[id].astro` | **Creado** | Página de detalle de tarea |
| `web/src/pages/app/tasks/index.astro` | **Modificado** | Títulos de tareas ahora son enlaces al detalle |

## Funcionalidades

### Página de detalle (`/app/tasks/:id`)

- **Auth guard**: Redirige a `/auth/login` si no hay sesión activa
- **Tenant scope**: Solo carga tareas del tenant del usuario (vía `getTask`)
- **404**: Devuelve HTTP 404 si la tarea no existe o no pertenece al tenant
- **Enriquecimiento**: Carga nombre de proyecto, nombre de asignado y lista de miembros del proyecto en paralelo

### Campos mostrados

| Campo | Tipo | Interactivo |
|-------|------|-------------|
| Título | Texto | No (solo lectura) |
| Estado | Badge + dropdown | Sí — `POST /api/tasks/status` |
| Prioridad | Badge + dropdown | Sí — `POST /api/tasks/update` |
| Asignado | Dropdown con miembros del proyecto | Sí — `POST /api/tasks/assign` |
| Fecha de vencimiento | Texto formateado | No |
| Estimación | Horas/minutos | No |
| Fecha de creación | Texto formateado | No |
| Última actualización | Texto formateado | No |

### Acciones inline (client-side JS)

1. **Cambio de estado** — Select con los 5 estados válidos (`todo`, `in_progress`, `done`, `blocked`, `cancelled`). Llama `POST /api/tasks/status` y recarga la página.
2. **Cambio de prioridad** — Select con 4 prioridades (`low`, `medium`, `high`, `urgent`). Llama `POST /api/tasks/update`.
3. **Cambio de asignado** — Select con miembros del proyecto + opción "Sin asignar". Llama `POST /api/tasks/assign`.

Cada acción muestra un toast de confirmación o error.

### Enlaces desde lista de tareas

Los títulos en la tabla de `/app/tasks` ahora son enlaces clickeables que llevan a `/app/tasks/:id`.

## Patrones seguidos

- Layout `BaseLayout` con breadcrumb, `.page-wrapper`, `.detail-header`, `.info-grid`
- Badges con `--badge-color` y `color-mix`
- Labels en español (statusLabels, priorityLabels)
- Supabase pattern: `createServerSupabase(request)` → `getUser()` → redirect
- API routes existentes reutilizadas sin cambios

## Validación

- `npm run lint` → 0 errores
- `npm run build` → Complete (0 errores)
- No se requirieron cambios en API routes ni repositorios
