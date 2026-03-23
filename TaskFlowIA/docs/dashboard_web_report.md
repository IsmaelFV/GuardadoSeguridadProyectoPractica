# Dashboard Web — Informe técnico

> **Rama:** `fix/web/dashboard`  
> **Base:** `fix/web/supabase` (commit 6b7d77a)

---

## 1. Resumen

Se implementa el dashboard principal de la aplicación web (`/app`), conectado a datos reales de Supabase. Todas las consultas están filtradas por `tenant_id` y protegidas por RLS como capa adicional de seguridad.

**Archivos creados / modificados:**

| Archivo | Acción |
|---------|--------|
| `web/src/lib/repositories/dashboardRepository.ts` | Nuevo |
| `web/src/components/dashboard/StatCard.astro` | Nuevo |
| `web/src/components/dashboard/ActivityFeed.astro` | Nuevo |
| `web/src/components/dashboard/TaskSummary.astro` | Nuevo |
| `web/src/pages/app/index.astro` | Modificado |

---

## 2. Repositorio de datos (`dashboardRepository.ts`)

### `getDashboardStats(supabase, tenantId): Promise<DashboardStats>`

Métricas agregadas consultadas en paralelo:

| Métrica | Tabla | Filtro |
|---------|-------|--------|
| `totalProjects` | `projects` | `tenant_id` (count) |
| `activeProjects` | `projects` | `tenant_id` + `status IN (active, paused)` (count) |
| `totalTasks` | `tasks` | `tenant_id` (count) |
| `completedTasks` | `tasks` | `tenant_id` + `status = done` (count) |
| `trackedMinutes` | `time_entries` | `tenant_id` → suma de `minutes` |
| `activeMembers` | `users` | `tenant_id` + `status = active` (count) |

### `getTaskBreakdown(supabase, tenantId): Promise<TaskBreakdown>`

Conteos por estado de tarea (`todo`, `in_progress`, `done`, `blocked`), cada uno como HEAD-count contra `tasks`.

### `getRecentActivity(supabase, tenantId, limit?): Promise<RecentActivityItem[]>`

Feed de actividad reciente sintetizado desde múltiples tablas:

| Fuente | Tipo | Orden |
|--------|------|-------|
| `tasks` (nuevas) | `task_created` | `created_at DESC` |
| `tasks` (completadas, `status=done`) | `task_completed` | `updated_at DESC` |
| `time_entries` | `time_logged` | `created_at DESC` |
| `projects` (nuevos) | `project_created` | `created_at DESC` |

Los resultados se mezclan, ordenan por fecha descendente y truncan al `limit` (default 10).

> **Brecha identificada:** No existe tabla `activity_log` en el esquema actual. El feed se construye a partir de filas recientes de `tasks`, `time_entries` y `projects`. Para producción se recomienda una tabla dedicada `activity_log` con campos `actor_id`, `action`, `entity_type`, `entity_id`, `payload`, `created_at`.

---

## 3. Componentes

### `StatCard.astro`

Tarjeta de métrica individual. Props: `label`, `value`, `icon` (SVG), `href` (opcional — convierte en enlace). Icono en círculo tintado, valor en negrita, etiqueta en gris.

### `TaskSummary.astro`

Barra horizontal apilada que muestra la distribución de estados de tareas (todo / in_progress / done / blocked) con leyenda y porcentajes. Estado vacío cuando `total = 0`.

### `ActivityFeed.astro`

Lista de actividad reciente con icono por tipo (color semántico), helper `timeAgo()` en español (ahora / hace Xm / Xh / Xd / fecha), y estado vacío.

---

## 4. Página (`/app/index.astro`)

### Flujo de autenticación

```
createServerSupabase(request) → getUser(supabase)
  → null → redirect /auth/login
  → user → user.tenant_id para scoping
```

> **Nota:** En esta rama no existe middleware ni `AppLayout`. La autenticación se realiza en línea en la página.

### Carga de datos

```typescript
const [stats, breakdown, activity] = await Promise.all([
  getDashboardStats(supabase, tenantId),
  getTaskBreakdown(supabase, tenantId),
  getRecentActivity(supabase, tenantId),
]);
```

### Layout

- Grid de 6 `StatCard` con auto-fill (`repeat(auto-fill, minmax(200px, 1fr))`)
- Sección de 2 columnas: `TaskSummary` (izquierda) + `ActivityFeed` (derecha)
- Responsive: 2 columnas → 1 columna a `768px`
- Banner de error inline con link de reintento si falla la carga de datos

---

## 5. Tipado

Las consultas Supabase usan `select('*')` con assertions de tipo explícitos (`as { data: Pick<Task, ...>[] | null }`) debido a que la interfaz `Database` manual no genera inferencia automática de columnas. Esto es un patterns conocido cuando los tipos no provienen de `supabase gen types`.

---

## 6. Validación

| Comando | Resultado |
|---------|-----------|
| `npm run lint` | 0 errores |
| `npx astro check` | 0 errores, 0 warnings |
| `npx tsc --noEmit` | Sin errores |
| `npm run test` | 13/13 tests pasados |
| `npm run build` | Build completo (server 2.52s) |

---

## 7. Mejoras futuras

1. **Tabla `activity_log`** — Crear tabla dedicada con trigger o función en el backend para registrar acciones.
2. **Cache / revalidación** — Implementar cache corto (30s) para las métricas del dashboard.
3. **AppLayout + middleware** — Cuando se integren las ramas posteriores, migrar a `AppLayout` y eliminar la autenticación inline.
4. **Skeleton loading** — Con la integración del UI kit, usar `Skeleton` para estados de carga.
5. **Filtros por rango de fechas** — Permitir selección de período para métricas y actividad.
