# TaskFlowIA 🚀

> Plataforma SaaS multiempresa de gestión de proyectos, control de tiempo e inteligencia artificial

[![Supabase](https://img.shields.io/badge/Backend-Supabase-3ECF8E?logo=supabase)](https://supabase.com)
[![React](https://img.shields.io/badge/Frontend-React-61DAFB?logo=react)](https://react.dev)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)
[![CI/CD](https://img.shields.io/badge/CI%2FCD-GitHub%20Actions-2088FF?logo=github-actions)](https://github.com/features/actions)

---

## 📋 Índice

- [Descripción general](#-descripción-general)
- [Funcionalidades](#-funcionalidades)
- [Arquitectura y stack](#-arquitectura-y-stack)
- [Multi-tenancy](#-multi-tenancy)
- [Base de datos](#-base-de-datos)
- [API REST y Edge Functions](#-api-rest-y-edge-functions)
- [Autenticación y autorización](#-autenticación-y-autorización)
- [Integraciones](#-integraciones)
- [Inteligencia Artificial](#-inteligencia-artificial)
- [Seguridad](#-seguridad)
- [Plan de sprints](#-plan-de-sprints)
- [Pruebas](#-pruebas)
- [Despliegue y CI/CD](#-despliegue-y-cicd)

---

## 📌 Descripción general

**TaskFlowIA** es una plataforma SaaS **multi-tenant** (multiempresa) para la gestión de proyectos y control de tiempo, orientada a equipos de desarrollo. Incorpora automatización inteligente mediante IA (estimaciones asistidas, generación de desglose de tareas, resúmenes ejecutivos) e integraciones con herramientas clave del ecosistema de desarrollo (GitHub/GitLab, FCM, Google Calendar, facturación en PDF).

El backend está construido íntegramente sobre **Supabase**, aprovechando su base de datos PostgreSQL gestionada, autenticación integrada, Row Level Security (RLS), Edge Functions (Deno/TypeScript) y Realtime para eventos en tiempo real.

> Proyecto de prácticas de 2º DAM — Victoria Institute of Technology

### Objetivos

- Diseñar una arquitectura cliente-servidor con API REST, autenticación y autorización granular usando Supabase.
- Implementar multi-tenancy con aislamiento real por empresa (tenant) mediante RLS en PostgreSQL.
- Integrar APIs externas: repositorios Git, calendario, push notifications y LLM.
- Desarrollar un sistema de notificaciones multicanal con Edge Functions y colas asíncronas (pg_cron / Supabase Queues).
- Aplicar testing (unit, integración, E2E) y un pipeline CI/CD con GitHub Actions.

---

## ✨ Funcionalidades

### MVP (obligatorio)

| Área | Descripción |
|------|-------------|
| **Identidad** | Registro/login, recuperación de contraseña, perfil, multiempresa |
| **Proyectos** | CRUD proyectos, gestión de miembros, estados |
| **Tareas** | CRUD tareas/subtareas, asignación, prioridades, comentarios |
| **Control de tiempo** | Timer en vivo + entrada manual, imputación por tarea, cierres semanales |
| **Reporting** | Estimado vs real, dashboards básicos, export CSV |
| **Notificaciones** | In-app + push (FCM) vía Edge Functions |
| **Integraciones** | GitHub/GitLab básico, Google Calendar, PDF factura |
| **IA** | Estimación de tareas, resumen de proyecto |

### Funcionalidades avanzadas

| Área | Descripción |
|------|-------------|
| **Identidad** | SSO (OAuth providers de Supabase Auth), auditoría avanzada |
| **Proyectos** | Portfolios, plantillas de proyecto, OKR/KPI |
| **Tareas** | Dependencias, Kanban + Gantt, workload automático |
| **Tiempo** | Aprobación de horas, reglas de empresa, detección de anomalías |
| **Reporting** | BI: cohortes, eficiencia, predicción, alertas por desviación |
| **Integraciones** | Webhooks completos, sincronización bidireccional, branding |
| **IA** | Generación de WBS, análisis de riesgos, asistente PM conversacional |

---

## 🏗 Arquitectura y stack

```
┌─────────────────────────────────────────────────────────────┐
│                          CLIENTES                           │
│  Web React (SPA)  │   React Native    │  Flutter (opc.)    │
└──────────────────────────┬──────────────────────────────────┘
                           │ HTTPS / Supabase Client SDK
┌──────────────────────────▼──────────────────────────────────┐
│                         SUPABASE                            │
│  ├── Auth (JWT + RLS — multiempresa)                        │
│  ├── PostgreSQL (multi-tenant con RLS por tenant_id)        │
│  ├── Edge Functions (Deno/TS — lógica de negocio, IA, PDF)  │
│  ├── Realtime (WebSocket — notificaciones en vivo)          │
│  ├── Storage (adjuntos, PDFs generados)                     │
│  └── pg_cron / Supabase Queues (jobs asíncronos)            │
└──────────────────────────────────────────────────────────────┘
           │
┌──────────▼──────────────────────────────────────────────────┐
│                      INTEGRACIONES                          │
│  GitHub / GitLab (REST + Webhooks)                          │
│  FCM Push Notifications                                     │
│  Google Calendar API                                        │
│  OpenAI Responses API + Structured Outputs                  │
│  Dompdf / Puppeteer (PDF engine en Edge Function)           │
└─────────────────────────────────────────────────────────────┘
```

### Stack tecnológico

| Capa | Tecnología |
|------|-----------|
| **Backend** | Supabase (PostgreSQL + Edge Functions Deno/TypeScript) |
| **Autenticación** | Supabase Auth (JWT, OAuth providers, Magic Link) |
| **Autorización** | PostgreSQL Row Level Security (RLS) por tenant |
| **Colas / Scheduler** | Supabase Queues + pg_cron |
| **Realtime** | Supabase Realtime (WebSocket) |
| **Storage** | Supabase Storage (adjuntos, PDFs) |
| **Frontend web** | React (SPA / SSR opcional con Next.js) |
| **App móvil** | React Native _(recomendado)_ / Flutter _(alternativa)_ |
| **PDF** | Edge Function con Puppeteer o generación HTML→PDF |
| **Push** | Firebase Cloud Messaging (FCM HTTP v1) |
| **IA** | OpenAI Responses API + Structured Outputs |
| **CI/CD** | GitHub Actions |
| **Testing web** | React Testing Library + Cypress (E2E) |
| **Testing backend** | Jest / Deno test (Edge Functions) + pgTAP (SQL) |

### Por qué Supabase

- **PostgreSQL nativo**: RLS como primera línea de defensa para multi-tenancy; triggers y funciones PL/pgSQL para lógica de negocio.
- **Auth integrado**: gestión de sesiones JWT, refresh tokens, OAuth (GitHub, Google…) y Magic Link sin infraestructura adicional.
- **Edge Functions**: lógica serverless en TypeScript/Deno ejecutada en el edge, ideal para integrar con OpenAI, FCM, Google Calendar y generar PDFs sin servidor propio.
- **Realtime**: suscripciones a cambios en tablas PostgreSQL por WebSocket — notificaciones in-app sin polling.
- **Storage**: bucket gestionado para adjuntos y PDFs con permisos integrados con RLS.
- **SDK oficial**: `@supabase/supabase-js` para web y React Native; `supabase-flutter` para Flutter.

### Justificación React Native vs Flutter

**React Native** — recomendado si el equipo ya construye el frontend en React. Permite reutilizar modelo mental (componentes, hooks, estado) y facilitar la movilidad entre web y móvil.

**Flutter** — recomendado si se prioriza una única base de código para múltiples plataformas y UI consistente. Se ofrece como _rama avanzada_ opcional.

---

## 🏢 Multi-tenancy

El aislamiento entre empresas se implementa directamente en la base de datos PostgreSQL mediante **Row Level Security (RLS)**, sin depender de filtros en el backend.

### Estrategia

1. **`tenant_id` en todas las tablas de negocio** — FK a `tenants.id`.
2. **RLS habilitado en cada tabla** — las políticas comprueban que `auth.jwt() ->> 'tenant_id'` coincide con el `tenant_id` del registro.
3. **Claim `tenant_id` en el JWT** — se inyecta al crear la sesión mediante un hook de Supabase Auth (`custom_access_token` hook).
4. **Tenant resolver** — por subdominio (`empresa.tuapp.com`) o cabecera `X-Tenant`; la Edge Function o el cliente resuelve el tenant antes de autenticar.

### Ejemplo de política RLS

```sql
-- Política: los usuarios solo ven proyectos de su tenant
CREATE POLICY "tenant_isolation" ON projects
  FOR ALL
  USING (tenant_id = (auth.jwt() ->> 'tenant_id')::uuid);
```

Este enfoque previene **BOLA (OWASP API1:2023)** a nivel de base de datos, incluso ante errores en la capa de aplicación.

---

## 🗄 Base de datos

Todas las tablas de negocio incluyen `tenant_id` y tienen RLS habilitado. El esquema es PostgreSQL gestionado por Supabase con migraciones versionadas.

```
tenants ─── users ─── projects ─── tasks ─── task_comments
              │            │            └── time_entries
              │            └── milestones
              │            └── project_members
              │            └── repos ──── repo_events
              └── notifications
              └── timers
              └── integrations
              └── invoices ──── invoice_lines
              └── audit_logs
```

| Tabla | Campos clave |
|-------|-------------|
| `tenants` | id, name, plan, status, created_at |
| `users` | id, tenant_id, name, email, status _(extiende `auth.users` de Supabase)_ |
| `roles` | id, tenant_id, name |
| `projects` | id, tenant_id, name, status, start_date, end_date_est, budget_hours |
| `project_members` | project_id, user_id, project_role _(pivot)_ |
| `milestones` | id, tenant_id, project_id, title, due_date, status |
| `tasks` | id, tenant_id, project_id, parent_task_id, title, status, priority, estimate_minutes, assignee_id |
| `task_comments` | id, tenant_id, task_id, user_id, body |
| `time_entries` | id, tenant_id, task_id, user_id, date, minutes, source (timer/manual), note |
| `timers` | id, tenant_id, task_id, user_id, started_at, stopped_at |
| `notifications` | id, tenant_id, user_id, type, payload_json, read_at |
| `integrations` | id, tenant_id, provider (github/gitlab/calendar), config_json, status |
| `repos` | id, tenant_id, project_id, provider, external_id, name, url |
| `repo_events` | id, tenant_id, repo_id, event_type, external_id, payload_json, received_at |
| `invoices` | id, tenant_id, project_id, period_start, period_end, total_amount, pdf_path |
| `invoice_lines` | id, tenant_id, invoice_id, task_id, minutes, rate, amount |
| `audit_logs` | id, tenant_id, user_id, action, entity_type, entity_id, meta_json |

### Migraciones

Las migraciones se gestionan con el CLI de Supabase (`supabase migration new`, `supabase db push`) y se versionan en `supabase/migrations/`.

---

## 🔌 API REST y Edge Functions

Con Supabase, la API de datos se expone de dos formas complementarias:

- **PostgREST (auto-generada):** CRUD directo sobre tablas/vistas protegido por RLS. Ideal para operaciones estándar desde el cliente.
- **Edge Functions (Deno/TypeScript):** lógica de negocio compleja, integraciones externas (IA, FCM, Git, Calendar, PDF). Se despliegan con `supabase functions deploy`.

### Endpoints principales (Edge Functions + PostgREST)

| Método | Ruta / Función | Descripción |
|--------|---------------|-------------|
| `POST` | `/auth/v1/token` | Login → JWT (Supabase Auth) |
| `POST` | `/auth/v1/logout` | Cierre de sesión |
| `GET` | `/rest/v1/projects` | Listar proyectos (paginado, RLS) |
| `POST` | `/rest/v1/projects` | Crear proyecto |
| `GET` | `/rest/v1/tasks?project_id=eq.{id}` | Tareas de un proyecto |
| `POST` | `/rest/v1/time_entries` | Registrar tiempo manual |
| `POST` | `/functions/v1/timers-start` | Iniciar temporizador |
| `POST` | `/functions/v1/timers-stop` | Detener temporizador → time_entry |
| `GET` | `/functions/v1/reports-estimate-vs-real` | Reporte estimado vs real |
| `POST` | `/functions/v1/git-connect` | Conectar repo Git (OAuth) |
| `POST` | `/functions/v1/git-webhook/{provider}` | Receptor de webhooks |
| `POST` | `/functions/v1/ai-estimate` | Estimación IA de tarea |
| `POST` | `/functions/v1/ai-plan` | Generación de WBS |
| `GET` | `/functions/v1/ai-summary` | Resumen ejecutivo de proyecto |
| `POST` | `/functions/v1/invoices-generate` | Generar factura PDF |
| `GET` | `/storage/v1/object/invoices/{path}` | Descargar PDF (Storage) |

### Convenciones

- **Paginación:** obligatoria en todos los listados (`range` header en PostgREST o `page`/`limit` en Edge Functions).
- **Respuestas consistentes:** `{ data, meta, error }`.
- **Versionado de Edge Functions:** por nombre de función; breaking changes → nueva función con sufijo `v2`.

<details>
<summary>Ejemplo de respuesta: detalle de proyecto</summary>

```json
{
  "data": {
    "id": 42,
    "name": "Plataforma PM + IA",
    "status": "active",
    "budget_hours": 240,
    "hours_logged": 98.5,
    "estimate_vs_real": {
      "budget_used_pct": 41.0,
      "top_overruns": [
        { "task_id": 701, "title": "RBAC multi-tenant", "estimate_min": 600, "real_min": 980 }
      ]
    },
    "members": [
      { "user_id": 5, "name": "Ana", "project_role": "pm" },
      { "user_id": 8, "name": "Luis", "project_role": "dev" }
    ]
  },
  "meta": { "generated_at": "2026-03-02T10:00:00+01:00" }
}
```
</details>

---

## 🔐 Autenticación y autorización

### Supabase Auth

| Flujo | Descripción |
|-------|-------------|
| **Email + password** | Login estándar con JWT y refresh token |
| **OAuth providers** | GitHub, Google (útil para SSO empresarial) |
| **Magic Link** | Login sin contraseña por email |
| **JWT custom claims** | `tenant_id` y `role` inyectados en el token vía hook |
| **Refresh tokens** | Rotación automática; revocación desde el dashboard o API |

### Row Level Security (RLS)

RLS es la primera y más robusta línea de defensa. Cada tabla tiene políticas que evalúan el JWT del usuario:

```sql
-- Solo puedes ver/modificar registros de tu propio tenant
CREATE POLICY "tenant_isolation" ON tasks
  FOR ALL
  USING (tenant_id = (auth.jwt() ->> 'tenant_id')::uuid);

-- Los miembros solo ven tareas de proyectos en los que participan
CREATE POLICY "project_membership" ON tasks
  FOR SELECT
  USING (
    project_id IN (
      SELECT project_id FROM project_members
      WHERE user_id = auth.uid()
    )
  );
```

### Roles y permisos

| Acción | Admin empresa | Jefe proyecto | Miembro | Cliente (lectura) |
|--------|:---:|:---:|:---:|:---:|
| Gestionar empresa | ✅ | ❌ | ❌ | ❌ |
| Crear/editar proyectos | ✅ | ✅ | ❌ | ❌ |
| Ver proyectos del tenant | ✅ | ✅ (asignados) | ❌ | ❌ |
| Crear/editar tareas | ✅ | ✅ | ✅ (asignados) | ❌ |
| Registrar tiempo | ✅ | ✅ | ✅ | ❌ |
| Ver reportes avanzados | ✅ | ✅ | 🔶 propios | 🔶 resumen |
| Gestionar integraciones | ✅ | ✅ | ❌ | ❌ |

---

## 🔗 Integraciones

### GitHub / GitLab

- **Autenticación:** GitHub App (recomendada para integraciones organizacionales — tokens de vida corta) o fine-grained PAT. GitLab vía OAuth2 (`Authorization` header).
- **Webhooks (event-driven):** receptor en Edge Function que valida firma HMAC, deduplica por `external_id` e inserta en `repo_events`.
- **Qué se sincroniza:** repositorios vinculados al proyecto, PRs/MRs e issues, commits por usuario, referencias cruzadas (`TASK-123` en mensajes de commit).

### Notificaciones push (FCM)

- Envío desde Edge Function usando FCM HTTP v1 (`messages:send`).
- Payload hasta 4096 bytes; sin coste por parte de Google.
- Cola asíncrona: la Edge Function se dispara desde un trigger de PostgreSQL o Supabase Queue para no bloquear la respuesta al cliente.

### Google Calendar

- Exportación de hitos y vencimientos usando `events.insert()` (API v3).
- Endpoint: `POST .../calendars/{calendarId}/events` con OAuth2 del usuario.

### Facturación PDF

- Edge Function que genera HTML con los datos de la factura y lo convierte a PDF (Puppeteer headless o servicio externo).
- El PDF resultante se guarda en **Supabase Storage** (bucket `invoices`) y se registra la ruta en `invoices.pdf_path`.

---

## 🤖 Inteligencia Artificial

La IA se implementa con la **OpenAI Responses API** y **Structured Outputs** (JSON Schema validado por esquema) para garantizar respuestas parseables y reducir ambigüedad. Las llamadas se realizan desde **Edge Functions** para no exponer la API key al cliente.

### Modos de operación

| Modo | Descripción | Salida |
|------|-------------|--------|
| **Estimar** | Estimación P50/P90 con factores de riesgo para una tarea | JSON: `p50_hours`, `p90_hours`, `risks[]`, `steps[]` |
| **Planificar** | Generación de WBS (desglose de tareas) a partir de un objetivo | JSON: `tasks[]` con prioridad, estimación y dependencias |
| **Resumen ejecutivo** | Estado del proyecto con métricas para jefatura/cliente | Texto estructurado: % completado, desviación, riesgos, próximos hitos |

### Buenas prácticas

- Guardar `prompt`, `respuesta` y `versión de modelo` en tabla `ai_logs` para auditoría y reproducibilidad.
- Validar siempre la respuesta en la Edge Function antes de persistir en la base de datos.
- Usar JSON Schema estricto para evitar claves omitidas o enums inválidos (Structured Outputs lo garantiza).
- Nota (2026): OpenAI ha indicado planes de deprecación de Assistants API en favor de Responses API; este proyecto usa Responses API desde el inicio.

<details>
<summary>Ejemplo de prompt — Estimación de tarea</summary>

```
System: "Eres un analista senior de proyectos. Devuelve SOLO JSON válido según el esquema."

User: "Tarea: 'Añadir autenticación con roles'.
Contexto: Supabase Auth + React SPA.
Requisitos: multi-tenant, RLS, RBAC, tests.
Equipo: 1 dev junior.
Pide: estimación P50 y P90, riesgos y pasos."
```

```json
{
  "p50_hours": 12,
  "p90_hours": 20,
  "risks": ["Complejidad RLS multi-tenant", "Curva de aprendizaje Supabase Auth"],
  "steps": ["Configurar Supabase Auth", "Definir roles/permisos", "Implementar políticas RLS", "Tests"],
  "assumptions": ["El equipo tiene experiencia básica con SQL"]
}
```
</details>

<details>
<summary>Ejemplo de prompt — Generación de WBS</summary>

```
System: "Eres un analista de proyectos. Devuelve SOLO JSON con el esquema indicado."

User: "Genera tareas y subtareas para implementar la integración con GitHub:
OAuth, selección de repo, webhook receiver, ingest de eventos push/pull_request/issues,
mapeo a tareas internas, tests, seguridad.
Devuelve JSON con tasks[] y dependencias."
```
</details>

---

## 🛡 Seguridad

| Control | Detalle |
|---------|---------|
| **Transporte** | HTTPS obligatorio — Supabase lo fuerza por defecto (OWASP REST Security) |
| **Autenticación** | Supabase Auth: JWT con refresh token, OAuth, Magic Link |
| **Autorización** | RLS en PostgreSQL + verificación a nivel de objeto (prevención BOLA — OWASP API1:2023) |
| **Multi-tenant** | `tenant_id` en RLS; imposible acceder a datos de otro tenant aunque se manipule el cliente |
| **Contraseñas** | Hashing gestionado por Supabase Auth (bcrypt) |
| **Tokens/JWT** | Validación de claims `iat/nbf/exp`; revocación desde Supabase Auth Admin API |
| **Webhooks** | Validación de firma HMAC/secret en Edge Function; protección contra replay attacks con timestamp |
| **API keys** | `SUPABASE_SERVICE_ROLE_KEY` solo en Edge Functions (server-side); nunca expuesta al cliente |
| **Git** | GitHub App para integraciones organizacionales (tokens de vida corta) |
| **Rate limiting** | Supabase aplica rate limiting en Auth; Edge Functions pueden añadir límites adicionales |
| **Auditoría** | Tabla `audit_logs` con trigger PostgreSQL para cambios de rol, borrados y exportaciones |

---

## 📅 Plan de sprints

Desarrollo en **6 sprints de 2 semanas** (12 semanas totales).

| Sprint | Objetivo | Entregables | Criterio de Done |
|--------|----------|-------------|-----------------|
| **A** | Bootstrap | Repo, CI, proyecto Supabase, proyecto React, convenciones, migraciones base | Build reproducible + lint |
| **B** | Multi-tenant + Auth | Tenants, usuarios, roles, Supabase Auth, RLS básico, middleware cliente | Login web/móvil + aislamiento comprobado |
| **C** | Core PM | CRUD proyectos, tareas, comentarios, adjuntos (Storage) | API + UI + tests |
| **D** | Time tracking | Timers, time_entries, dashboards básicos (estimado vs real) | Métricas correctas en UI |
| **E** | Integraciones | OAuth/tokens Git, webhooks Edge Function, push FCM, calendar events | Ingest eventos + notificaciones |
| **F** | IA + Facturación | AI Edge Functions JSON Schema, PDF invoice en Storage, auditoría, E2E | Demo final + dossier |

```
Semana:   1  2  3  4  5  6  7  8  9  10 11 12
Sprint A  ████░░░░░░░░░░░░░░░░░░░░
Sprint B  ░░░░████░░░░░░░░░░░░░░░░
Sprint C  ░░░░░░░░████░░░░░░░░░░░░
Sprint D  ░░░░░░░░░░░░████░░░░░░░░
Sprint E  ░░░░░░░░░░░░░░░░████░░░░
Sprint F  ░░░░░░░░░░░░░░░░░░░░████
```

---

## 🧪 Pruebas

### Pirámide de testing

```
         /\
        /E2E\          Cypress (flujos críticos de usuario)
       /──────\
      /  Integr \      Supabase test helpers + Edge Function tests
     /────────────\
    /     Unit     \   Jest / Deno test + React Testing Library + pgTAP
   /────────────────\
```

### Backend (Supabase)

- **SQL / RLS:** pgTAP para verificar que las políticas RLS aíslan correctamente los datos entre tenants.
- **Edge Functions:** tests con Deno test runner; mock de llamadas externas (OpenAI, FCM, Git) con stubs.
- **Integraciones:** entorno de staging en Supabase (proyecto separado) para tests de integración real.

### Frontend (React)

- **Componentes:** React Testing Library — pruebas orientadas al usuario, no a implementación.
- **Mocks Supabase:** `@supabase/supabase-js` se puede mockear con `vitest` o `jest` para tests unitarios.

### E2E

- **Cypress** — simulación de flujos completos: registro de empresa, login, creación de proyecto, registro de tiempo, generación de PDF.
- Tests ejecutados contra entorno de staging con datos semilla (`seed.sql`).

### Móvil

- Unit tests de lógica + smoke tests.
- Flutter: widget tests. React Native: component tests y flujos esenciales.

---

## 🚀 Despliegue y CI/CD

### Infraestructura

| Servicio | Plataforma |
|----------|-----------|
| Base de datos + Auth + Storage + Realtime | Supabase (plan Free o Pro) |
| Edge Functions | Supabase Edge Functions (Deno Deploy) |
| Frontend web | Vercel (plan Hobby gratuito) |
| App móvil | EAS Build (Expo) / Codemagic |
| Push notifications | Firebase Cloud Messaging (sin coste) |

### Pipeline GitHub Actions

```yaml
# .github/workflows/ci.yml
jobs:
  lint:              # eslint + typescript check
  test-frontend:     # Jest + React Testing Library
  test-functions:    # Deno test (Edge Functions)
  test-db:           # pgTAP con Supabase CLI local
  e2e:               # Cypress contra staging
  deploy-functions:  # supabase functions deploy (en main)
  deploy-frontend:   # Vercel deploy (en main)
  db-migrate:        # supabase db push (en main, con confirmación)
```

### Flujo de despliegue

```
feature branch  →  PR  →  CI (lint + tests)
develop         →  merge  →  Staging automático (functions + frontend)
main            →  tag   →  Producción (con migraciones aprobadas)
```

### Tareas asíncronas

Las notificaciones, generación de PDF, ingest de webhooks y llamadas a IA se ejecutan de forma asíncrona mediante:

- **Supabase Queues** (pgmq) — mensajes encolados en PostgreSQL, procesados por Edge Functions.
- **pg_cron** — jobs periódicos SQL para reportes semanales, digest de notificaciones y limpieza de datos.
- **Database Webhooks** — disparan Edge Functions ante eventos en tablas (ej. nueva asignación → push notification).

### Variables de entorno

```bash
# Supabase
SUPABASE_URL=https://<project-ref>.supabase.co
SUPABASE_ANON_KEY=<anon-key>          # cliente (público)
SUPABASE_SERVICE_ROLE_KEY=<secret>    # solo Edge Functions / CI

# Integraciones (solo Edge Functions)
OPENAI_API_KEY=...
FCM_SERVER_KEY=...
GITHUB_APP_PRIVATE_KEY=...
GOOGLE_CALENDAR_CLIENT_SECRET=...
```

---

## ⚠️ Riesgos

| ID | Riesgo | Mitigación |
|----|--------|-----------|
| R1 | BOLA / fugas multi-tenant | RLS en PostgreSQL como primera línea; tests pgTAP de aislamiento por tenant (OWASP API1:2023) |
| R2 | Credenciales Git inseguras | Preferir GitHub App; tokens de vida corta; secretos solo en Edge Functions |
| R3 | IA devuelve formato inválido | Structured Outputs con JSON Schema estricto; validación en Edge Function + registro de trazas |
| R4 | Sobrecarga por alcance | Congelar MVP en Sprint D; backlog controlado; demos obligatorias por sprint |
| R5 | Jobs bloquean la API | Supabase Queues + pg_cron; Edge Functions asíncronas; Database Webhooks |
| R6 | Límites del plan Supabase Free | Monitorizar uso (DB, Storage, Edge invocaciones); escalar a Pro si necesario; diseño eficiente de queries |
| R7 | Service Role Key expuesta | Nunca en cliente; solo en Edge Functions y CI/CD; rotación periódica |

---

## 📄 Licencia

Este proyecto se desarrolla como proyecto de prácticas de 2º DAM en Victoria Institute of Technology.

---

<p align="center">
  Desarrollado con ❤️ como proyecto de prácticas 2º DAM · Victoria Institute of Technology
</p>
