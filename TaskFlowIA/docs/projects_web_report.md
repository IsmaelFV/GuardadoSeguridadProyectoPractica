# Projects Web — Informe técnico

> **Rama:** `fix/web/projects`  
> **Base:** `fix/web/dashboard` (commit 881e181)

---

## 1. Resumen

CRUD completo de proyectos para la aplicación web, con listado filtrable, formularios de creación y edición, y rutas API servidor. Todas las consultas están filtradas por `tenant_id` y protegidas por RLS.

**Archivos creados / modificados:**

| Archivo | Acción |
|---------|--------|
| `web/src/lib/repositories/projectRepository.ts` | Nuevo |
| `web/src/pages/api/projects/create.ts` | Nuevo |
| `web/src/pages/api/projects/update.ts` | Nuevo |
| `web/src/pages/app/projects/index.astro` | Nuevo |
| `web/src/pages/app/projects/new.astro` | Nuevo |
| `web/src/pages/app/projects/[id]/edit.astro` | Nuevo |

---

## 2. Repositorio de datos (`projectRepository.ts`)

### Tipos exportados

| Tipo | Descripción |
|------|-------------|
| `ProjectWithCounts` | Extiende `Project` con `taskCount` y `memberCount` |
| `CreateProjectInput` | Campos para crear: `name` (req), `client_name`, `status`, `start_date`, `end_date_est`, `budget_hours` |
| `UpdateProjectInput` | Campos opcionales para actualizar (mismos que Create) |

### Funciones

#### `listProjects(supabase, tenantId, mode)`

Lista proyectos del tenant, enriquecidos con conteos de tareas y miembros.

| Parámetro `mode` | Filtro de estado |
|-------------------|-----------------|
| `'active'` (default) | `status IN (active, paused)` |
| `'archived'` | `status IN (completed, archived)` |
| `'all'` | Sin filtro de estado |

Ordenados por `updated_at DESC`. Para cada proyecto se ejecutan 2 HEAD-count queries paralelos (`tasks`, `project_members`).

#### `getProject(supabase, tenantId, projectId)`

Devuelve un proyecto por ID o `null` si no existe / RLS lo oculta.

#### `getProjectMembers(supabase, tenantId, projectId)`

Lista los miembros del proyecto (`ProjectMember[]`).

#### `createProject(supabase, tenantId, input)`

Inserta un proyecto con `tenant_id` fijado del lado servidor. Retorna el proyecto creado o lanza error.
- RLS INSERT requiere rol `admin_empresa` o `jefe_proyecto`.

#### `updateProject(supabase, tenantId, projectId, input)`

Actualiza campos parciales. Solo actualiza los campos presentes en `input`.
- RLS UPDATE requiere rol `admin_empresa` o `jefe_proyecto`.

---

## 3. Rutas API

### `POST /api/projects/create`

| Campo | Tipo | Requerido |
|-------|------|-----------|
| `name` | string | ✅ |
| `client_name` | string | ❌ |
| `status` | `active\|paused\|completed\|archived` | ❌ (default: `active`) |
| `start_date` | string (date) | ❌ |
| `end_date_est` | string (date) | ❌ |
| `budget_hours` | number | ❌ |

**Respuestas:** `201` con `{ ok, project }` | `400` validación | `401` no autenticado | `422` error de DB.

### `POST /api/projects/update`

Mismos campos que create más `id` (requerido). Solo se actualizan campos presentes en el body.

**Respuestas:** `200` con `{ ok, project }` | `400` validación | `401` no autenticado | `422` error de DB.

Ambas rutas:
- Usan `requireUser()` que lanza `Response(401)` si no hay sesión.
- Validan inputs en servidor (trim, tipo, rango).
- `tenant_id` se inyecta desde `user.tenant_id` — nunca del body del cliente.

---

## 4. Páginas

### `/app/projects` — Listado

- Filtro por tabs: **Activos** | **Archivados** | **Todos** (query param `?mode=`)
- Grid responsivo de tarjetas con: status dot, nombre, cliente, conteo tareas/miembros, presupuesto
- Click en tarjeta navega a edición (`/app/projects/{id}/edit`)
- Botón "Nuevo proyecto" en header
- Estado vacío contextual según el filtro activo
- Banner de error con reintento

### `/app/projects/new` — Crear

- Formulario con validación client-side + server-side
- Campos: nombre (req), cliente, estado, fechas inicio/fin, horas presupuestadas
- Submit vía `fetch` a `/api/projects/create` (JSON)
- Feedback: loading state en botón, error banner
- Redirige a listado tras éxito

### `/app/projects/[id]/edit` — Editar

- Carga proyecto por ID en el servidor (SSR)
- Redirige a listado si no existe
- Mismos campos que crear, pre-poblados con valores actuales
- Submit vía `fetch` a `/api/projects/update`
- Mensaje de éxito inline + error inline

---

## 5. Seguridad y permisos

### RLS (Row Level Security)

| Operación | Política | Roles permitidos |
|-----------|----------|-----------------|
| SELECT | `projects_select` | `admin_empresa`, `jefe_proyecto`, o miembro del proyecto |
| INSERT | `projects_insert` | `admin_empresa`, `jefe_proyecto` |
| UPDATE | `projects_update` | `admin_empresa`, `jefe_proyecto` |

### Tenant scoping

- `tenant_id` siempre se inyecta desde `user.tenant_id` en el servidor.
- Nunca se acepta `tenant_id` del body del cliente.
- Las consultas SELECT filtran explícitamente por `tenant_id` + RLS como capa adicional.

### Validación de inputs

- Nombre: trim + required + maxlength 200
- Status: validado contra lista blanca `['active', 'paused', 'completed', 'archived']`
- Budget hours: solo si > 0
- Fechas: formato date string, sin validación de rango cruzado (futuro: start < end_est)

---

## 6. Tipado

Las queries `.insert()` y `.update()` de Supabase resuelven el tipo genérico como `never` con la interfaz `Database` manual. Se resuelve con:

```typescript
await (supabase.from('projects') as ReturnType<Client['from']>)
  .insert({...})
  .select('*')
  .single() as unknown as { data: Project | null; error: ... };
```

Las queries `.select('*')` usan assertions `as { data: Project[] | null; error: unknown }`.

> **Recomendación:** Regenerar tipos con `npx supabase gen types typescript` para obtener inferencia nativa.

---

## 7. Validación

| Comando | Resultado |
|---------|-----------|
| `npm run lint` | 0 errores (1 warning pre-existente) |
| `npx astro check` | 0 errores, 0 warnings |
| `npx tsc --noEmit` | Sin errores |
| `npm run build` | Complete (server 2.68s) |

---

## 8. Brechas y mejoras futuras

1. **Indexación** — `idx_projects_tenant` existe. Falta `idx_projects_status` compuesto para el filtro `(tenant_id, status)`. La query `listProjects` con `mode=active` se beneficiaría.
2. **Paginación** — Actualmente se cargan todos los proyectos. Añadir paginación offset-based o cursor.
3. **Gestión de miembros** — `getProjectMembers()` está implementado en el repo pero no se muestra en la UI de edición. Pendiente para una siguiente iteración.
4. **Eliminación / archivado** — No hay acción de delete/archivar en la UI. Se puede hacer cambiando status → `archived` via update.
5. **Validación cruzada de fechas** — Verificar que `start_date < end_date_est`.
6. **Middleware / AppLayout** — Cuando se integren las ramas, migrar a auth middleware + AppLayout compartido.
