# Comments Module (Task Thread) — Web Report

## Resumen

Módulo de comentarios para tareas. Permite a los miembros del proyecto listar, crear y eliminar comentarios en el hilo de cada tarea, con renderizado servidor + hidratación cliente para interactividad sin recarga.

## Archivos creados / modificados

| Archivo | Acción | Descripción |
|---------|--------|-------------|
| `web/src/lib/repositories/commentRepository.ts` | **Creado** | Repositorio: listComments, createComment, deleteComment |
| `web/src/pages/api/comments/list.ts` | **Creado** | API GET — lista comentarios por task_id |
| `web/src/pages/api/comments/create.ts` | **Creado** | API POST — crea comentario (max 5000 chars) |
| `web/src/pages/api/comments/delete.ts` | **Creado** | API POST — elimina comentario por id |
| `web/src/components/comments/TaskComments.astro` | **Creado** | Componente de hilo de comentarios |
| `web/src/pages/app/tasks/[id].astro` | **Modificado** | Integra TaskComments en el detalle de tarea |

## Esquema analizado

```sql
-- task_comments
id         uuid PK
tenant_id  uuid FK → tenants  NOT NULL
task_id    uuid FK → tasks    NOT NULL
user_id    uuid FK → users    NOT NULL
body       text NOT NULL
created_at timestamptz
updated_at timestamptz
```

### Políticas RLS (ya existentes, completas)

| Operación | Política | Condición |
|-----------|----------|-----------|
| SELECT | `comments_select` | Mismo tenant + (admin_empresa OR miembro del proyecto vía subselect task→project) |
| INSERT | `comments_insert` | Mismo tenant + user_id = auth.uid() + miembro del proyecto |
| UPDATE | `comments_update_own` | Mismo tenant + user_id = auth.uid() (solo autor) |
| DELETE | `comments_delete_own` | Mismo tenant + user_id = auth.uid() (solo autor) |

**Conclusión:** No faltan políticas ni campos. El esquema está completo para este módulo.

## Repositorio (`commentRepository.ts`)

### Tipos exportados

- `CommentWithUser` — extiende `TaskComment` con `user_name: string`

### Funciones

| Función | Firma | Descripción |
|---------|-------|-------------|
| `listComments` | `(supabase, tenantId, taskId) → CommentWithUser[]` | Lista comentarios ordenados por fecha (ASC), enriquecidos con nombre de usuario |
| `createComment` | `(supabase, tenantId, taskId, userId, body) → TaskComment` | Crea comentario. RLS valida membresía |
| `deleteComment` | `(supabase, tenantId, commentId) → void` | Elimina comentario. RLS valida autoría |

## API Routes

### `GET /api/comments/list?task_id=<uuid>`
- Auth: `requireUser`
- Response: `{ ok: true, comments: CommentWithUser[] }`

### `POST /api/comments/create`
- Auth: `requireUser`
- Body: `{ task_id: string, body: string }`
- Validación: body no vacío, máximo 5000 caracteres
- Response: `201 { ok: true, comment: TaskComment }`

### `POST /api/comments/delete`
- Auth: `requireUser`
- Body: `{ id: string }`
- Response: `200 { ok: true }`
- RLS restringe eliminación al autor del comentario

## Componente `TaskComments.astro`

### Props

| Prop | Tipo | Descripción |
|------|------|-------------|
| `taskId` | `string` | ID de la tarea |
| `currentUserId` | `string` | ID del usuario actual (para mostrar botón eliminar) |
| `initialComments` | `CommentWithUser[]` | Comentarios pre-cargados del servidor |

### Funcionalidad

- **Server-render** de comentarios iniciales (SEO + primera carga rápida)
- **Formulario de nuevo comentario** con contador de caracteres (0/5000)
- **Creación sin recarga**: POST a API → re-fetch para obtener user_name → append al DOM
- **Eliminación sin recarga**: confirm() → POST a API → remove del DOM
- **Toast de feedback** para éxito/error
- **Sanitización**: `escapeHtml()` tanto en servidor (Astro) como en cliente (DOM `textContent`)
- **Botón eliminar** solo visible para comentarios del usuario actual

## Seguridad

- Input sanitizado con `escapeHtml` en renderizado servidor y cliente
- Body limitado a 5000 caracteres (validación servidor)
- RLS en DB garantiza aislamiento por tenant y acceso por membresía de proyecto
- Solo el autor puede eliminar sus propios comentarios (RLS `comments_delete_own`)
- `requireUser` en todas las API routes

## Validación

- `npm run lint` → 0 errores
- `npm run build` → Complete (0 errores)
- No se requirieron cambios en el esquema SQL ni en las políticas RLS
