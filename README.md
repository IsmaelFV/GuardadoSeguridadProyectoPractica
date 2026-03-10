# TaskFlowIA

> **Nota sobre la tecnología de backend:**
> El dossier propone Laravel + MySQL, pero en este proyecto la capa backend se implementa sobre **Supabase**, manteniendo íntegramente los requisitos funcionales, de seguridad, multiempresa, trazabilidad e integraciones exigidos por el enunciado. Todas las decisiones de diseño (RLS, roles, aislamiento por tenant, auditoría, webhooks) son equivalentes o superiores a lo que se habría hecho con Laravel.

---

## Tabla de contenidos

1. [Descripción general](#1-descripción-general)
2. [Arquitectura y tecnologías](#2-arquitectura-y-tecnologías)
3. [Modelo de datos](#3-modelo-de-datos)
4. [Sistema multiempresa (multi-tenant)](#4-sistema-multiempresa-multi-tenant)
5. [Identidad, acceso y roles](#5-identidad-acceso-y-roles)
6. [Políticas RLS — aislamiento por recurso](#6-políticas-rls--aislamiento-por-recurso)
7. [Módulos funcionales](#7-módulos-funcionales)
8. [API — contratos y endpoints](#8-api--contratos-y-endpoints)
9. [Almacenamiento de archivos](#9-almacenamiento-de-archivos)
10. [Seguridad](#10-seguridad)
11. [Integraciones externas](#11-integraciones-externas)
12. [IA — estimación y planificación](#12-ia--estimación-y-planificación)
13. [Notificaciones](#13-notificaciones)
14. [Reporting y exportación](#14-reporting-y-exportación)
15. [Facturación y PDFs](#15-facturación-y-pdfs)
16. [Auditoría y trazabilidad](#16-auditoría-y-trazabilidad)
17. [Variables de entorno](#17-variables-de-entorno)
18. [Despliegue e instalación](#18-despliegue-e-instalación)
19. [Datos de demostración (seed)](#19-datos-de-demostración-seed)
20. [Pruebas y calidad](#20-pruebas-y-calidad)
21. [Trabajo pendiente y limitaciones conocidas](#21-trabajo-pendiente-y-limitaciones-conocidas)

---

## 1. Descripción general

**TaskFlowIA** es una plataforma SaaS de gestión de proyectos y tiempo orientada a agencias y equipos técnicos. Soporta múltiples empresas (tenants) en una única instancia, con aislamiento total de datos, control de acceso granular por roles y soporte nativo para IA, integraciones con repositorios y generación de informes/facturas PDF.

Características principales:

- Gestión completa de proyectos, tareas y subtareas
- Control horario con temporizador en tiempo real y entrada manual
- Roles por empresa y por proyecto
- Aislamiento estricto entre tenants mediante Row Level Security (RLS)
- Integraciones con GitHub/GitLab y calendarios
- Estimación y planificación asistida por IA
- Generación de facturas e informes en PDF
- Notificaciones in-app con sistema de eventos
- Auditoría completa de acciones sensibles

---

## 2. Arquitectura y tecnologías

| Capa | Tecnología |
|---|---|
| Base de datos | PostgreSQL (gestionado por Supabase) |
| Backend / BaaS | Supabase (Auth, Storage, Edge Functions, Realtime) |
| Autenticación | Supabase Auth (JWT, OAuth providers) |
| Autorización | Row Level Security (RLS) nativa de PostgreSQL |
| Edge Functions | Deno / TypeScript (webhooks, IA, PDF, notificaciones) |
| Almacenamiento | Supabase Storage (buckets privados por tenant) |
| Frontend (previsto) | Next.js / React + Supabase JS client |
| IA | OpenAI API (GPT-4o) vía Edge Function |
| PDF | Librería PDF en Edge Function (deno-pdf / puppeteer) |
| CI/CD | GitHub Actions |

### Diagrama ER

Disponible en [`taskflowia-erd.html`](taskflowia-erd.html) — abre en navegador para visualizar el diagrama interactivo completo.

### Archivos de esquema SQL

| Archivo | Contenido |
|---|---|
| [`001_schema_tables.sql`](001_schema_tables.sql) | Creación de las 20 tablas con índices y constraints |
| [`002_schema_rls.sql`](002_schema_rls.sql) | Funciones helper y todas las políticas RLS |
| [`003_auth_trigger.sql`](003_auth_trigger.sql) | Trigger de sincronización `auth.users` → `public.users` |

---

## 3. Modelo de datos

Las 20 tablas que componen el sistema, todas con `tenant_id` en las tablas de negocio para garantizar el aislamiento:

| # | Tabla | Descripción |
|---|---|---|
| 1 | `tenants` | Empresas registradas en la plataforma |
| 2 | `users` | Perfiles internos enlazados a `auth.users` (id = auth.uid()) |
| 3 | `roles` | Roles definidos por tenant (`admin_empresa`, `jefe_proyecto`, `miembro`, `cliente`) |
| 4 | `permissions` | Catálogo global de permisos atómicos |
| 5 | `user_roles` | Asignación N:M usuarios ↔ roles, con scope de tenant |
| 6 | `role_permissions` | Asignación N:M roles ↔ permisos, con scope de tenant |
| 7 | `projects` | Proyectos con estado, fechas, presupuesto en horas y cliente |
| 8 | `project_members` | Pivot N:M proyectos ↔ usuarios, con `tenant_id` explícito y rol en el proyecto |
| 9 | `milestones` | Hitos de proyecto con fecha de vencimiento y estado |
| 10 | `tasks` | Tareas y subtareas (`parent_task_id` self-ref), con prioridad, estado y estimación |
| 11 | `task_comments` | Comentarios en tareas |
| 12 | `time_entries` | Registros de tiempo (manual y timer), con validación `minutes > 0` |
| 13 | `timers` | Temporizador activo por usuario (único activo garantizado por unique index parcial) |
| 14 | `notifications` | Notificaciones in-app por usuario con payload JSON |
| 15 | `integrations` | Configuración de integraciones externas por tenant |
| 16 | `repos` | Repositorios vinculados a proyectos |
| 17 | `repo_events` | Eventos de webhooks de repositorios (deduplicados) |
| 18 | `invoices` | Facturas por proyecto y período |
| 19 | `invoice_lines` | Líneas de factura vinculadas a tareas y tiempo |
| 20 | `audit_logs` | Registro de auditoría de acciones sensibles |

### Constraints de integridad destacados

- `time_entries.minutes > 0` — impide registros de tiempo nulos o negativos
- `invoice_lines.minutes > 0`, `rate >= 0`, `amount >= 0` — integridad financiera en líneas de factura
- `tasks.estimate_minutes > 0` — las estimaciones deben ser positivas si se informan
- `invoices.total_amount >= 0` — importe de factura no puede ser negativo
- `unique index uq_active_timer_per_user WHERE stopped_at IS NULL` — garantiza máximo 1 timer activo por usuario
- `unique index uq_repo_events_external ON (repo_id, external_id)` — deduplicación idempotente de webhooks
- `unique index uq_repos_provider_external ON (tenant_id, provider, external_id)` — evita repos duplicados en retries
- `tasks.parent_task_id` self-referencia para subtareas ilimitadas
- `uq_users_email_per_tenant` — email único por tenant, no globalmente
- Checks de tipo enumerado en `tenants.plan/status`, `users.status`, `projects.status`, `tasks.status/priority`, `milestones.status`, `time_entries.source`, `integrations.provider/status`, `project_members.project_role`

---

## 4. Sistema multiempresa (multi-tenant)

El aislamiento multiempresa es **obligatorio** y se implementa en múltiples capas:

### Capa de datos
- Todas las tablas de negocio tienen columna `tenant_id uuid NOT NULL REFERENCES tenants(id) ON DELETE CASCADE`
- Índices sobre `tenant_id` en todas las tablas relevantes para rendimiento

### Capa de identidad
- `public.users.id` es siempre igual a `auth.uid()` (garantizado por el trigger `on_auth_user_created`)
- Cada usuario tiene exactamente un `tenant_id` en su perfil
- La función `get_my_tenant_id()` resuelve el tenant del usuario autenticado en cada request

### Capa de autorización (RLS)
- **RLS habilitado en las 20 tablas**
- Todas las políticas filtran por `tenant_id = get_my_tenant_id()` antes de cualquier otra condición
- Ningún usuario puede ver, editar ni eliminar datos de otro tenant, incluso conociendo los UUIDs

### Capa de backend (service_role)
- Jobs, webhooks y cron tasks que usan `service_role` bypassan RLS
- En esos casos el backend **filtra manualmente por `tenant_id`** en todas las queries
- La clave `service_role` **nunca se expone al cliente**

### Registro de un nuevo tenant

> **IMPORTANTE — Prevención de tenant spoofing:** el signup del primer usuario de un tenant **debe realizarse desde el servidor** (Edge Function con `service_role`), validando un token de invitación antes de construir el `user_metadata`. Si se permite al cliente elegir libremente `tenant_id`, cualquier persona puede registrarse como miembro de un tenant existente. El sistema de invitaciones está pendiente de implementar (ver sección 21).

```sql
-- 1. Crear tenant
INSERT INTO public.tenants (name, plan) VALUES ('Acme Corp', 'pro');

-- 2. Registrar usuario admin vía Supabase Auth (desde cliente o admin API)
-- Incluir metadata:
-- { "name": "Alice", "tenant_id": "<uuid-del-tenant>" }

-- El trigger on_auth_user_created crea automáticamente la fila en public.users
```

---

## 5. Identidad, acceso y roles

### Flujos de autenticación

| Flujo | Implementación |
|---|---|
| Registro | `supabase.auth.signUp()` con `user_metadata: { name, tenant_id }` |
| Login | `supabase.auth.signInWithPassword()` o OAuth |
| Logout / revocación | `supabase.auth.signOut()` — invalida el JWT en servidor |
| Recuperación de contraseña | `supabase.auth.resetPasswordForEmail()` — enlace por email |
| Gestión de sesión | JWT de corta duración + refresh token automático |
| Perfil | Tabla `public.users` vinculada a `auth.uid()` |

### Roles del sistema

| Rol | Descripción | Acceso |
|---|---|---|
| `superadmin` | Administrador de la plataforma (opcional) | Acceso total, bypasa RLS con service_role |
| `admin_empresa` | Administrador del tenant | Gestiona usuarios, roles, proyectos, integraciones, facturas y audit logs |
| `jefe_proyecto` | Responsable de proyecto | Crea/edita proyectos y tareas, gestiona miembros, ve informes |
| `miembro` | Miembro de equipo | Opera en proyectos asignados: tareas, tiempo, comentarios |
| `cliente` | Cliente de solo lectura | Ve proyectos e informes a los que está invitado, sin edición |

### Roles por proyecto (`project_members.project_role`)

Además de los roles de tenant, cada miembro tiene un rol específico por proyecto: `owner`, `manager`, `member`, `viewer`. Esto permite granularidad adicional sin romper el modelo de roles de empresa.

---

## 6. Políticas RLS — aislamiento por recurso

Las políticas están implementadas en [`002_schema_rls.sql`](002_schema_rls.sql). Resumen de la estrategia:

### Funciones helper (security definer)

```sql
-- Tenant del usuario actual
public.get_my_tenant_id() → uuid

-- Comprueba si el usuario tiene un rol en su tenant
public.user_has_role(role_name text) → boolean

-- Comprueba si el usuario es miembro de un proyecto concreto
public.is_project_member(p_project_id uuid) → boolean
```

### Resumen de políticas por tabla

| Tabla | SELECT | INSERT | UPDATE | DELETE |
|---|---|---|---|---|
| `tenants` | Propio tenant | — | Admin empresa | — |
| `users` | Mismo tenant | Admin | Self o admin | — |
| `roles` | Mismo tenant | Admin | Admin | Admin |
| `permissions` | Autenticados | — | — | — |
| `user_roles` | Mismo tenant | Admin | Admin | Admin |
| `role_permissions` | Mismo tenant | Admin | Admin | Admin |
| `projects` | Tenant + miembro/admin | Admin/jefe | Admin/jefe | — |
| `project_members` | Miembro/admin/jefe | Admin/jefe | Admin/jefe | Admin/jefe |
| `milestones` | Tenant + miembro | Admin/jefe | Admin/jefe | Admin/jefe |
| `tasks` | Tenant + miembro | Tenant + miembro | Tenant + miembro | Tenant + admin/miembro |
| `task_comments` | Tenant + miembro proyecto | Tenant + self | Tenant + self | — |
| `time_entries` | Self / admin / jefe | Tenant + self | Tenant + self | — |
| `timers` | Self | Tenant + self | Tenant + self | — |
| `notifications` | Tenant + self | service_role | Tenant + self (mark read) | — |
| `integrations` | Admin/jefe | Admin | Admin | Admin |
| `repos` | Tenant + miembro | Admin/jefe | Admin/jefe | Admin/jefe |
| `repo_events` | Mismo tenant | service_role | — | — |
| `invoices` | Admin/jefe | Admin | Admin | Admin |
| `invoice_lines` | Mismo tenant | Admin | Admin | Admin |
| `audit_logs` | Admin | service_role | — | — |

---

## 7. Módulos funcionales

### Proyectos
- Crear, editar, pausar, completar y archivar proyectos
- Asignación de miembros con rol en el proyecto
- Definición de horas presupuestadas (`budget_hours`)
- Estado: `active` | `paused` | `completed` | `archived`
- Hitos con fecha de vencimiento y estado de seguimiento

### Tareas
- CRUD completo de tareas
- Subtareas ilimitadas mediante self-referencia (`parent_task_id`)
- Prioridades: `low` | `medium` | `high` | `urgent`
- Estados: `todo` | `in_progress` | `done` | `blocked` | `cancelled`
- Asignación a usuario, fecha límite y estimación en minutos
- Comentarios por tarea, editables solo por el autor
- Adjuntos (ver sección de Almacenamiento)

### Control horario
- **Temporizador en tiempo real**: un timer activo por usuario, único garantizado por constraint SQL
- **Entrada manual**: registro de tiempo con fecha, minutos y nota
- Validación `minutes > 0` — sin tiempos nulos ni negativos
- Detección de solapamiento a implementar en Edge Function de inicio de timer _(ver trabajo pendiente)_
- Consulta y exportación de horas por proyecto/usuario/período

### Reporting
- Métricas estimado vs real por proyecto y tarea
- Dashboard de desviación horaria
- Exportación CSV de `time_entries`
- Generación de informes PDF por proyecto y período

### Notificaciones
- Notificaciones in-app almacenadas en `notifications` con payload JSON
- Eventos cubiertos: asignación de tarea, nuevo comentario, vencimiento, cambio de estado, desviación de estimación
- Marcado como leída por el propio usuario
- Tiempo real vía Supabase Realtime (canal filtrado por `user_id`)
- Push notifications: previsto para integración con PWA (Web Push API)

---

## 8. API — contratos y endpoints

Aunque se usa Supabase como backend, los contratos de datos son explícitos. El cliente interactúa mediante:

- **PostgREST** (API auto-generada sobre las tablas, filtrada por RLS)
- **Supabase Edge Functions** para lógica compleja (endpoints HTTP versionados)

### Naming y versionado

Las Edge Functions siguen el patrón: `/functions/v1/<recurso>/<acción>`

### Endpoints / Edge Functions principales

#### Autenticación (gestionado por Supabase Auth)
| Operación | Método |
|---|---|
| Registro | `supabase.auth.signUp()` |
| Login | `supabase.auth.signInWithPassword()` |
| Logout | `supabase.auth.signOut()` |
| Recuperar contraseña | `supabase.auth.resetPasswordForEmail()` |
| Perfil del usuario autenticado | `GET /rest/v1/users?id=eq.<uid>` |

#### Proyectos
| Operación | Endpoint |
|---|---|
| Listar proyectos del tenant | `GET /rest/v1/projects` |
| Crear proyecto | `POST /rest/v1/projects` |
| Editar proyecto | `PATCH /rest/v1/projects?id=eq.<id>` |
| Desactivar / archivar | `PATCH /rest/v1/projects?id=eq.<id>` (campo `status`) |
| Miembros del proyecto | `GET /rest/v1/project_members?project_id=eq.<id>` |
| Añadir miembro | `POST /rest/v1/project_members` |

#### Tareas
| Operación | Endpoint |
|---|---|
| Listar tareas del proyecto | `GET /rest/v1/tasks?project_id=eq.<id>` |
| CRUD de tarea | `POST / PATCH / DELETE /rest/v1/tasks` |
| Subtareas | `GET /rest/v1/tasks?parent_task_id=eq.<id>` |
| Comentarios | `GET / POST /rest/v1/task_comments?task_id=eq.<id>` |

#### Control horario
| Operación | Endpoint |
|---|---|
| Listar time entries | `GET /rest/v1/time_entries?user_id=eq.<uid>` |
| Registrar tiempo manual | `POST /rest/v1/time_entries` |
| Iniciar temporizador | `POST /functions/v1/timers/start` |
| Detener temporizador | `POST /functions/v1/timers/stop` |
| Timer activo | `GET /rest/v1/timers?user_id=eq.<uid>&stopped_at=is.null` |

#### Reporting
| Operación | Endpoint |
|---|---|
| Estimado vs real | `GET /functions/v1/reports/estimate-vs-real?project_id=<id>` |
| Exportar CSV | `GET /functions/v1/reports/export-csv?project_id=<id>` |

#### Integraciones
| Operación | Endpoint |
|---|---|
| Listar integraciones | `GET /rest/v1/integrations` |
| Webhook GitHub/GitLab | `POST /functions/v1/webhooks/git` |

#### IA
| Operación | Endpoint |
|---|---|
| Estimar tarea | `POST /functions/v1/ai/estimate` |
| Generar WBS/desglose | `POST /functions/v1/ai/plan` |
| Resumen de proyecto | `POST /functions/v1/ai/summary` |

#### Facturación
| Operación | Endpoint |
|---|---|
| Generar factura | `POST /functions/v1/invoices/generate` |
| Descargar PDF | `GET /functions/v1/invoices/<id>/pdf` |

### Formato de respuesta

Todas las Edge Functions devuelven respuestas con estructura consistente:

```json
// Éxito
{
  "data": { ... },
  "meta": { "page": 1, "per_page": 50, "total": 120 }
}

// Error
{
  "error": {
    "code": "INSUFFICIENT_PERMISSIONS",
    "message": "No tienes permisos para acceder a este recurso."
  }
}
```

### Paginación

Todos los listados soportan paginación via cabeceras PostgREST o parámetro `?limit=50&offset=0`.

---

## 9. Almacenamiento de archivos

Implementado con **Supabase Storage**:

| Bucket | Contenido | Acceso |
|---|---|---|
| `attachments` | Adjuntos de tareas | Privado — solo miembros del proyecto |
| `invoices` | PDFs de facturas generadas | Privado — solo admin/jefe del tenant |
| `exports` | CSVs e informes | Privado — solo admin/jefe del tenant |

### Organización de rutas

```
attachments/{tenant_id}/{project_id}/{task_id}/{filename}
invoices/{tenant_id}/{invoice_id}.pdf
exports/{tenant_id}/{timestamp}-report.csv
```

### Seguridad de Storage

- Los buckets son **privados** por defecto (no acceso público)
- Las políticas de Storage replican la lógica de tenant y rol definida en RLS
- Las URLs de descarga se generan con `createSignedUrl()` con TTL limitado
- Nunca se exponen rutas internas al cliente directamente

---

## 10. Seguridad

### Principios aplicados

- **Solo HTTPS** en todos los entornos de producción (enforced por Supabase)
- **Separación real por tenant**: RLS en todas las tablas, imposible acceso cruzado desde el cliente
- **Autorización por recurso**: no basta con estar autenticado; las policies comprueban rol y relación con el recurso concreto
- **Sin exposición de service_role**: la clave service_role solo se usa en el servidor (Edge Functions / backend), nunca en cliente
- **Validación de entrada**: constraints SQL, checks de enumerados y validación en Edge Functions
- **Rate limiting**: aplicado en endpoints de auth e IA (Supabase Auth tiene rate limiting nativo; Edge Functions implementan limitación por IP/tenant)
- **Auditoría de acciones sensibles**: tabla `audit_logs` — inserts via service_role en acciones críticas (login, cambio de rol, eliminación, exportación, acceso a factura)
- **Webhook seguro**: validación de firma HMAC-SHA256 en header `X-Hub-Signature-256` antes de procesar eventos; deduplicación por `uq_repo_events_external`
- **OWASP API Top 10 considerados**:
  - API1 (BOLA): prevenido por RLS — las queries filtran por tenant antes de cualquier predicado de ID
  - API2 (Auth rota): JWT de Supabase Auth, refresh tokens, revocación de sesión
  - API3 (Autorización a nivel de objeto rota): policies RLS por recurso, no solo por login
  - API4 (Consumo ilimitado): rate limiting en auth e IA
  - API7 (Auth de servidor rota): service_role no expuesta, JWT validado en cada request
  - API8 (Misconfiguration): buckets privados, RLS habilitado, variables en entorno
  - API9 (Gestión de activos): versionado de API, schema migrations numeradas

### Variables sensibles

Nunca comitear en el repositorio:
```
SUPABASE_SERVICE_ROLE_KEY
OPENAI_API_KEY
WEBHOOK_SECRET
```

---

## 11. Integraciones externas

### GitHub / GitLab

- Tabla `repos` para vincular repositorios a proyectos
- Webhook receptor en `/functions/v1/webhooks/git`
- Validación de firma HMAC antes de procesar el payload
- Deduplicación idempotente por `(repo_id, external_id)`
- Eventos almacenados en `repo_events` con payload completo en JSON
- Vinculación de commits/PRs a tareas por referencia en mensaje (`#task-uuid`)

### Calendar

- Integración básica: exportación de fechas de tareas y milestones a formato iCal
- Previsto: sincronización bidireccional con Google Calendar / Outlook via OAuth

### PDF

- Generación de facturas e informes como PDF desde Edge Function
- Las facturas incluyen: cabecera del tenant, cliente, período, líneas de tiempo por tarea, totales
- PDFs almacenados en bucket privado `invoices/`

---

## 12. IA — estimación y planificación

Las funciones de IA se exponen como Edge Functions que llaman a la API de OpenAI con respuestas estructuradas en JSON.

### Estimación de tarea — `POST /functions/v1/ai/estimate`

```json
// Request
{ "title": "Implementar login OAuth", "description": "...", "project_context": "..." }

// Response
{
  "data": {
    "estimate_minutes": 240,
    "confidence": "medium",
    "breakdown": ["Configurar provider: 60min", "Callback handling: 90min", "Tests: 90min"]
  }
}
```

### Generación de WBS — `POST /functions/v1/ai/plan`

```json
// Request
{ "project_name": "Portal cliente", "description": "...", "budget_hours": 200 }

// Response
{
  "data": {
    "phases": [
      { "name": "Diseño", "tasks": [...], "estimate_hours": 40 },
      { "name": "Backend", "tasks": [...], "estimate_hours": 80 }
    ]
  }
}
```

### Resumen de proyecto — `POST /functions/v1/ai/summary`

```json
// Response
{
  "data": {
    "status_summary": "El proyecto va con 15% de desviación en horas...",
    "risks": ["Tarea X bloquea el milestone Y"],
    "recommendations": ["Reasignar tarea Z al miembro más disponible"]
  }
}
```

### Seguridad y coste

- Rate limit de 10 llamadas por tenant/hora en endpoints de IA
- Los prompts no incluyen datos sensibles de otros tenants
- El contexto enviado a OpenAI se filtra y sanitiza en la Edge Function

---

## 13. Notificaciones

### Tipos de eventos

| Evento | Descripción |
|---|---|
| `task.assigned` | Tarea asignada al usuario |
| `comment.created` | Nuevo comentario en una tarea del proyecto |
| `task.due_soon` | Tarea con vencimiento en las próximas 24h |
| `task.status_changed` | Cambio de estado en una tarea asignada |
| `estimate.deviation` | Desviación superior al 20% respecto a la estimación |
| `project.status_changed` | Cambio de estado del proyecto |

### Flujo

1. Acción ocurre (insert/update en `tasks`, `task_comments`, etc.)
2. Edge Function o trigger de base de datos inserta en `notifications` con `payload_json`
3. Supabase Realtime notifica al cliente suscrito al canal `notifications:user_id=<uid>`
4. El cliente muestra la notificación in-app

### Estructura del payload

```json
{
  "event": "task.assigned",
  "task_id": "uuid",
  "task_title": "Implementar login",
  "project_id": "uuid",
  "actor_id": "uuid"
}
```

---

## 14. Reporting y exportación

### Estimado vs real

```sql
-- Vista resumen por proyecto
SELECT
  p.name                                           AS project,
  SUM(t.estimate_minutes)                          AS estimated_minutes,
  SUM(te.minutes)                                  AS logged_minutes,
  ROUND(SUM(te.minutes)::numeric / NULLIF(SUM(t.estimate_minutes), 0) * 100, 1) AS deviation_pct
FROM projects p
JOIN tasks t ON t.project_id = p.id
LEFT JOIN time_entries te ON te.task_id = t.id
WHERE p.tenant_id = get_my_tenant_id()
GROUP BY p.id, p.name;
```

### Exportación CSV

- Ruta: `GET /functions/v1/reports/export-csv?project_id=<id>&from=<date>&to=<date>`
- Incluye: usuario, tarea, fecha, minutos, fuente (manual/timer), nota
- Almacenado temporalmente en bucket `exports/` con URL firmada

---

## 15. Facturación y PDFs

| Campo | Descripción |
|---|---|
| `invoices.customer` | Nombre del cliente |
| `invoices.period_start / period_end` | Período de facturación |
| `invoices.total_amount` | Total calculado al generar |
| `invoices.pdf_path` | Ruta en Supabase Storage |
| `invoice_lines` | Una línea por tarea con minutos, tarifa y subtotal |

### Generación

1. `POST /functions/v1/invoices/generate` con `project_id` y rango de fechas
2. La Edge Function agrega `time_entries` del período, crea `invoices` + `invoice_lines`
3. Genera el PDF y lo guarda en `invoices/{tenant_id}/{invoice_id}.pdf`
4. Devuelve la URL firmada para descarga

---

## 16. Auditoría y trazabilidad

La tabla `audit_logs` registra acciones sensibles:

| Acción | Quién la registra |
|---|---|
| Login / logout | Edge Function de auth |
| Cambio de rol de usuario | Edge Function de roles |
| Eliminación de proyecto o tarea | Trigger de base de datos |
| Generación / descarga de factura | Edge Function de invoices |
| Exportación de datos | Edge Function de reports |
| Inicio / stop de timer | Edge Function de timers |

Solo `admin_empresa` puede consultar los audit logs de su tenant (RLS). Los inserts se hacen con `service_role`.

---

## 17. Variables de entorno

Crear fichero `.env.local` (nunca comitear):

```env
# Supabase
NEXT_PUBLIC_SUPABASE_URL=https://<project>.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=<anon-key>
SUPABASE_SERVICE_ROLE_KEY=<service-role-key>   # Solo en servidor

# OpenAI (solo en Edge Functions / servidor)
OPENAI_API_KEY=sk-...

# Webhooks
GITHUB_WEBHOOK_SECRET=<secret>
GITLAB_WEBHOOK_SECRET=<secret>

# App
APP_URL=https://app.taskflowia.com
```

Para Edge Functions de Supabase, las variables se configuran con:

```bash
supabase secrets set OPENAI_API_KEY=sk-... GITHUB_WEBHOOK_SECRET=...
```

---

## 18. Despliegue e instalación

### Prerequisitos

- Cuenta en [Supabase](https://supabase.com)
- Node.js 18+ y Supabase CLI instalado: `npm install -g supabase`

### Pasos

```bash
# 1. Clonar el repositorio
git clone https://github.com/<org>/taskflowia.git
cd taskflowia

# 2. Iniciar proyecto Supabase (si es nuevo)
supabase init
supabase link --project-ref <project-ref>

# 3. Aplicar migraciones en orden
supabase db push
# o manualmente en el SQL Editor de Supabase:
#   001_schema_tables.sql → 002_schema_rls.sql → 003_auth_trigger.sql

# 4. Configurar variables de entorno del servidor
supabase secrets set OPENAI_API_KEY=... GITHUB_WEBHOOK_SECRET=...

# 5. Desplegar Edge Functions
supabase functions deploy

# 6. Configurar variables locales del frontend
cp .env.example .env.local
# Editar .env.local con las claves de tu proyecto Supabase

# 7. Instalar dependencias del frontend e iniciar
npm install
npm run dev
```

### Despliegue en producción

```bash
# Frontend (Vercel recomendado)
vercel deploy --prod

# Edge Functions (se despliegan automáticamente con CI/CD)
supabase functions deploy --project-ref <ref>
```

---

## 19. Datos de demostración (seed)

> **Pendiente de implementar** — ver [trabajo pendiente](#21-trabajo-pendiente-y-limitaciones-conocidas).

El seed de demo debe crear:

- 2 tenants: `Acme Corp` (plan pro) y `Beta Agency` (plan free)
- 3 usuarios por tenant con roles variados (admin, jefe de proyecto, miembro)
- 3 proyectos por tenant con miembros asignados
- 10-20 tareas por proyecto, varias con subtareas
- Registros de tiempo distribuidos en los últimos 30 días
- Notificaciones de muestra
- Una factura PDF de demo por tenant

---

## 20. Pruebas y calidad

### Plan de pruebas (implementado / previsto)

| Tipo | Herramienta | Estado |
|---|---|---|
| Pruebas de RLS — aislamiento entre tenants | pgTAP / SQL tests | Previsto |
| Pruebas de constraints SQL (timer único, minutes > 0) | pgTAP | Previsto |
| Pruebas de Edge Functions (timers, IA, webhooks) | Deno test | Previsto |
| Pruebas de autenticación y recuperación | Supabase testing + Jest | Previsto |
| Pruebas de integridad de la API (endpoints críticos) | Postman / Bruno | Previsto |
| Pruebas de acceso indebido entre tenants | pgTAP + manual | Previsto |
| CI — lint y type-check del frontend | GitHub Actions | Previsto |

### Pruebas críticas de seguridad pendientes

- Verificar que usuario del tenant A **no puede** ver proyectos del tenant B con su JWT
- Verificar que un `miembro` no puede escalar a `admin_empresa` mediante la API
- Verificar que el webhook rechaza payloads con firma inválida
- Verificar que el timer único funciona ante inserciones concurrentes

---

## 21. Trabajo pendiente y limitaciones conocidas

### Implementado (base de datos y esquema)

- [x] 20 tablas con `tenant_id`, índices y constraints
- [x] Checks de enumerado en todos los campos de tipo texto (`plan`, `status`, `priority`, `project_role`, `provider`, etc.)
- [x] Checks numéricos: `minutes > 0` en `time_entries` e `invoice_lines`, `rate >= 0`, `amount >= 0`, `total_amount >= 0`, `estimate_minutes > 0`
- [x] `tenant_id` en `project_members` (aislamiento explícito en la tabla pivot)
- [x] `created_at` en `notifications`
- [x] `updated_at` en `task_comments`
- [x] `user_id` nullable en `audit_logs` (permite acciones del sistema sin usuario)
- [x] Índices compuestos: `time_entries(user_id, date)`, `tasks(project_id, status)`, `notifications(user_id) WHERE read_at IS NULL`
- [x] Unique index `uq_repos_provider_external` para evitar repos duplicados
- [x] Triggers automáticos de `updated_at` en `projects`, `tasks`, `task_comments`
- [x] RLS habilitado y policies en las 20 tablas
- [x] Funciones helper `get_my_tenant_id`, `user_has_role`, `is_project_member`
- [x] `pm_select` y `pm_manage` con `tenant_id = get_my_tenant_id()` explícito
- [x] `comments_insert` requiere membresía del proyecto
- [x] DELETE policy en `task_comments` (el autor puede borrar sus comentarios)
- [x] `invoice_lines_select` restringida a admin/jefe (protege datos de tarifa)
- [x] `repo_events_select` restringida a miembros del proyecto
- [x] Trigger de sincronización con NULL guard, tenant existence check y exception handler
- [x] Asignación de rol por defecto en signup (primer usuario → `admin_empresa`, resto → `miembro`)

### Pendiente de implementar

- [ ] **Sistema de invitaciones** (`invitations` table con token, tenant_id, email, expires_at) — P1: sin esto el tenant_id en signup puede ser manipulado por el cliente
- [ ] **Seed de roles base por tenant** (`admin_empresa`, `jefe_proyecto`, `miembro`, `cliente`) — necesario para que el trigger de signup asigne roles automáticamente
- [ ] **Edge Functions**: timers (start/stop), IA (estimate/plan/summary), webhooks (git), reports (estimate-vs-real, CSV), invoices (generate/pdf)
- [ ] **Validación de solapamiento de tiempo** en la Edge Function de `time_entries`
- [ ] **Generación de PDF** de facturas e informes
- [ ] **Notificaciones en tiempo real** vía Supabase Realtime
- [ ] **Integración con GitHub/GitLab**: configuración OAuth y vinculación de repos
- [ ] **Integración con Calendar**: exportación iCal y sincronización bidireccional
- [ ] **Rate limiting** explícito en Edge Functions de IA y auth
- [ ] **Datos seed** de demostración
- [ ] **Suite de pruebas** (pgTAP para RLS, Deno test para Edge Functions)
- [ ] **CI/CD** con GitHub Actions (migrations, lint, tests, deploy)
- [ ] **Frontend** Next.js con Supabase JS client
- [ ] **Push notifications** (Web Push API para PWA)
- [ ] **Superadmin** con acceso cross-tenant (para soporte/ops de la plataforma)
- [ ] **Exportación de datos del tenant** (GDPR/derecho al olvido)
- [ ] **Backups y retention policy** configurados en Supabase

### Limitaciones conocidas

- **Tenant spoofing en signup**: sin un sistema de invitaciones, el `tenant_id` en el signup viene del cliente y puede ser manipulado. Pendiente de implementar `invitations` table + Edge Function de registro.
- La validación de solapamiento de `time_entries` no está aún en la base de datos; debe implementarse en la Edge Function que recibe los registros.
- El campo `invoice.pdf_path` almacena la ruta pero la generación del PDF depende de la Edge Function pendiente.
- Las integraciones de Calendar son unidireccionales (exportación) en la versión actual.
- No existe aún un panel de superadmin para gestión cross-tenant.
- Los roles base por tenant (`admin_empresa`, `miembro`, etc.) deben insertarse mediante seed antes de que el trigger de signup pueda asignarlos automáticamente.

---

*Última actualización: marzo 2026*
