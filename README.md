# TaskFlowIA rama frontend

> Plataforma SaaS multiempresa de gestión de proyectos, control de tiempo e inteligencia artificial

[![Laravel](https://img.shields.io/badge/Backend-Laravel%2012-FF2D20?logo=laravel)](https://laravel.com)
[![React](https://img.shields.io/badge/Frontend-React-61DAFB?logo=react)](https://react.dev)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)
[![CI/CD](https://img.shields.io/badge/CI%2FCD-GitHub%20Actions-2088FF?logo=github-actions)](https://github.com/features/actions)

---

## 📋 Índice

- [Descripción general](#-descripción-general)
- [Funcionalidades](#-funcionalidades)
- [Arquitectura y stack](#-arquitectura-y-stack)
- [Base de datos](#-base-de-datos)
- [API REST](#-api-rest)
- [Integraciones](#-integraciones)
- [Inteligencia Artificial](#-inteligencia-artificial)
- [Seguridad](#-seguridad)
- [Plan de sprints](#-plan-de-sprints)
- [Pruebas](#-pruebas)
- [Despliegue y CI/CD](#-despliegue-y-cicd)
- [Equipo y recursos](#-equipo-y-recursos)
- [Riesgos](#-riesgos)

---

## 📌 Descripción general

**TaskFlowIA** es una plataforma SaaS **multi-tenant** (multiempresa) para la gestión de proyectos y control de tiempo, orientada a equipos de desarrollo. Incorpora automatización inteligente mediante IA (estimaciones asistidas, generación de desglose de tareas, resúmenes ejecutivos) e integraciones con herramientas clave del ecosistema de desarrollo (GitHub/GitLab, FCM, Google Calendar, facturación en PDF).

> Proyecto de prácticas de 2º DAM — Victoria Institute of Technology

### Objetivos

- Diseñar una arquitectura cliente-servidor con API REST, autenticación y autorización granular.
- Implementar multi-tenancy con aislamiento real por empresa (tenant).
- Integrar APIs externas: repositorios Git, calendario, push notifications y LLM.
- Desarrollar un sistema de notificaciones multicanal con colas asíncronas.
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
| **Notificaciones** | In-app + push (FCM) |
| **Integraciones** | GitHub/GitLab básico, Google Calendar, PDF factura |
| **IA** | Estimación de tareas, resumen de proyecto |

### Funcionalidades avanzadas

| Área | Descripción |
|------|-------------|
| **Identidad** | SSO (opcional), auditoría avanzada |
| **Proyectos** | Portfolios, plantillas de proyecto, OKR/KPI |
| **Tareas** | Dependencias, Kanban + Gantt, workload automático |
| **Tiempo** | Aprobación de horas, reglas de empresa, detección de anomalías |
| **Reporting** | BI: cohortes, eficiencia, predicción, alertas por desviación |
| **Integraciones** | Webhooks completos, sincronización bidireccional, branding |
| **IA** | Generación de WBS, análisis de riesgos, asistente PM conversacional |

---

## 🏗 Arquitectura y stack

```
┌─────────────────────────────────────────────────────────┐
│                        CLIENTES                         │
│  Web React (SPA)  │  React Native  │  Flutter (opc.)    │
└────────────────────────────┬────────────────────────────┘
                             │ HTTPS / API REST
┌────────────────────────────▼────────────────────────────┐
│                        BACKEND                          │
│  Laravel 12 API REST                                   
│  ├── Sanctum (SPA cookies / API tokens)                 │
│  ├── Colas Redis/DB (jobs asíncronos)                   │
│  ├── Scheduler (reportes periódicos)                    │
│  └── Broadcasting/WebSocket (opcional)                  │
└──────────┬──────────────────────────────────────────────┘
           │
┌──────────▼──────────┐    ┌────────────────────────────┐
│        DATOS        │    │       INTEGRACIONES        │
│  MySQL (multi-tenant│    │  GitHub / GitLab (REST+WH) │
│  Redis (cache/colas)│    │  FCM Push Notifications    │
│  Storage (local/S3) │    │  Google Calendar API       │
└─────────────────────┘    │  OpenAI Responses API      │
                           │  Dompdf (PDF engine)       │
                           └────────────────────────────┘
```

### Stack tecnológico

| Capa | Tecnología |
|------|-----------|
| **Backend** | Laravel 12, PHP, MySQL, Redis |
| **Autenticación** | Laravel Sanctum (SPA + tokens móvil) |
| **Colas** | Laravel Queues (Redis / DB) |
| **Frontend web** | React (SPA / SSR opcional) |
| **App móvil** | React Native _(recomendado)_ / Flutter _(alternativa)_ |
| **PDF** | Dompdf + `barryvdh/laravel-dompdf` |
| **Push** | Firebase Cloud Messaging (FCM HTTP v1) |
| **IA** | OpenAI Responses API + Structured Outputs |
| **CI/CD** | GitHub Actions |
| **Testing web** | React Testing Library + Cypress (E2E) |
| **Testing backend** | PHPUnit / Pest |

### Justificación React Native vs Flutter

**React Native** — recomendado si el equipo ya construye el frontend en React. Permite reutilizar modelo mental (componentes, hooks, estado) y facilitar la movilidad entre web y móvil.

**Flutter** — recomendado si se prioriza una única base de código para múltiples plataformas y UI consistente. Se ofrece como _rama avanzada_ opcional.

---

## 🗄 Base de datos

Todas las tablas de negocio incluyen `tenant_id` para garantizar el aislamiento multi-tenant. El filtrado se impone siempre en el backend (nunca en el frontend) para prevenir BOLA (OWASP API1:2023).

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
| `tenants` | id, name, plan, status |
| `users` | id, tenant_id, name, email, password_hash, status |
| `projects` | id, tenant_id, name, status, start_date, end_date_est, budget_hours |
| `tasks` | id, tenant_id, project_id, parent_task_id, title, status, priority, estimate_minutes |
| `time_entries` | id, tenant_id, task_id, user_id, date, minutes, source(timer/manual) |
| `timers` | id, tenant_id, task_id, user_id, started_at, stopped_at |
| `notifications` | id, tenant_id, user_id, type, payload_json, read_at |
| `integrations` | id, tenant_id, provider, config_json, status |
| `invoices` | id, tenant_id, project_id, period_start, period_end, total_amount, pdf_path |
| `audit_logs` | id, tenant_id, user_id, action, entity_type, entity_id, meta_json |

---

## 🔌 API REST

- **Versionado:** `/api/v1/...`
- **Paginación:** obligatoria en todos los listados
- **Respuestas consistentes:** `{ data, meta, errors }`

### Endpoints principales

| Método | Ruta | Descripción |
|--------|------|-------------|
| `POST` | `/api/v1/auth/login` | Login → token/sesión |
| `POST` | `/api/v1/auth/logout` | Cierre de sesión |
| `GET` | `/api/v1/me` | Perfil + roles del usuario |
| `POST` | `/api/v1/projects` | Crear proyecto |
| `GET` | `/api/v1/projects` | Listar proyectos (paginado) |
| `GET` | `/api/v1/projects/{id}` | Detalle de proyecto |
| `POST` | `/api/v1/tasks` | Crear tarea |
| `PATCH` | `/api/v1/tasks/{id}` | Actualizar tarea |
| `POST` | `/api/v1/tasks/{id}/comments` | Añadir comentario |
| `POST` | `/api/v1/time-entries` | Registrar tiempo manual |
| `POST` | `/api/v1/timers/start` | Iniciar temporizador |
| `POST` | `/api/v1/timers/stop` | Detener temporizador → time_entry |
| `GET` | `/api/v1/reports/estimate-vs-real` | Reporte estimado vs real |
| `POST` | `/api/v1/integrations/git/connect` | Conectar repo Git (OAuth) |
| `POST` | `/api/v1/integrations/git/webhook/{provider}` | Receptor de webhooks |
| `POST` | `/api/v1/ai/estimate` | Estimación IA de tarea |
| `POST` | `/api/v1/ai/plan` | Generación de WBS |
| `GET` | `/api/v1/ai/summary` | Resumen ejecutivo de proyecto |
| `POST` | `/api/v1/invoices` | Generar factura PDF |
| `GET` | `/api/v1/invoices/{id}/pdf` | Descargar PDF |

<details>
<summary>Ejemplo de respuesta: <code>GET /api/v1/projects/{id}</code></summary>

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
        {
          "task_id": 701,
          "title": "RBAC multi-tenant",
          "estimate_min": 600,
          "real_min": 980
        }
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

## 🔗 Integraciones

### GitHub / GitLab

- **Autenticación:** OAuth2 / fine-grained PAT / GitHub App (recomendado para integraciones organizacionales de larga duración).
- **Webhooks:** recepción de eventos `push`, `pull_request`, `issues`, `merge_requests`. Validación obligatoria de firma/secret.
- **Sincronización:** repositorios vinculados a proyectos, PR/MR e issues, commits por usuario, referencias cruzadas (ej. `TASK-123` en mensaje de commit).

### Firebase Cloud Messaging (FCM)

- Envío de notificaciones push multiplataforma mediante HTTP v1 API.
- Endpoint: `messages:send` → devuelve `messageId` en caso de éxito.
- **Sin coste** según documentación oficial de Google.

### Google Calendar

- Exportación de hitos y vencimientos usando `events.insert()` (API v3).
- Endpoint: `POST .../calendars/{calendarId}/events`

### Facturación PDF

- Generación con **Dompdf** (`barryvdh/laravel-dompdf`).
- Desglose de horas facturables por tarea, periodo y cliente.

---

## 🤖 Inteligencia Artificial

La IA se implementa con la **OpenAI Responses API** y **Structured Outputs** (JSON Schema validado por esquema) para garantizar respuestas parseables y reducir ambigüedad.

### Modos de operación

| Modo | Descripción | Salida |
|------|-------------|--------|
| **Estimar** | Estimación P50/P90 con factores de riesgo para una tarea | JSON: `p50_hours`, `p90_hours`, `risks[]`, `steps[]` |
| **Planificar** | Generación de WBS (desglose de tareas) a partir de un objetivo | JSON: `tasks[]` con prioridad, estimación y dependencias |
| **Resumen ejecutivo** | Estado del proyecto con métricas para jefatura/cliente | Texto estructurado: % completado, desviación, riesgos, próximos hitos |

### Buenas prácticas

- Guardar `prompt`, `respuesta` y `versión de modelo` para auditoría y reproducibilidad.
- Validar siempre la respuesta en el servidor antes de persistir.
- Usar JSON Schema estricto para evitar claves omitidas o enums inválidos.

<details>
<summary>Ejemplo de prompt — Estimación de tarea</summary>

```
System: "Eres un analista senior de proyectos. Devuelve SOLO JSON válido según el esquema."

User: "Tarea: 'Añadir autenticación con roles'.
Contexto: Laravel API + React SPA.
Requisitos: multi-tenant, Sanctum, RBAC, tests.
Equipo: 1 dev junior.
Pide: estimación P50 y P90, riesgos y pasos."
```

```json
{
  "p50_hours": 12,
  "p90_hours": 20,
  "risks": ["Complejidad RBAC multi-tenant", "Curva de aprendizaje Sanctum"],
  "steps": ["Configurar Sanctum", "Definir roles/permisos", "Implementar middleware", "Tests"],
  "assumptions": ["El equipo tiene experiencia básica en Laravel"]
}
```
</details>

---

## 🔐 Seguridad

| Control | Detalle |
|---------|---------|
| **Transporte** | HTTPS obligatorio en todos los endpoints (OWASP REST Security) |
| **Autenticación** | Laravel Sanctum: cookies para SPA, tokens para móvil/terceros |
| **Autorización** | RBAC + verificación a nivel de objeto (prevención de BOLA — OWASP API1:2023) |
| **Multi-tenant** | `tenant_id` obligatorio en todas las queries de negocio; scopes globales en Eloquent |
| **Contraseñas** | Hashing con Bcrypt/Argon2 (`Hash` facade de Laravel) |
| **Tokens/JWT** | Envío solo por HTTPS; validación de claims `iat/nbf/exp` |
| **Webhooks** | Validación de firma/secret; protección contra replay attacks |
| **Git** | GitHub App para integraciones organizacionales (tokens de vida corta) |
| **Rate limiting** | Endpoints sensibles: auth, IA |

### Roles y permisos

| Acción | Admin empresa | Jefe proyecto | Miembro | Cliente (lectura) |
|--------|:---:|:---:|:---:|:---:|
| Gestionar empresa | ✅ | ❌ | ❌ | ❌ |
| Crear/editar proyectos | ✅ | ✅ | ❌ | ❌ |
| Crear/editar tareas | ✅ | ✅ | ✅ (asignados) | ❌ |
| Registrar tiempo | ✅ | ✅ | ✅ | ❌ |
| Ver reportes avanzados | ✅ | ✅ | 🔶 propios | 🔶 resumen |
| Gestionar integraciones | ✅ | ✅ | ❌ | ❌ |

---

## 📅 Plan de sprints

Desarrollo en **6 sprints de 2 semanas** (12 semanas totales).

```
Sprint A  ████████░░░░░░░░░░░░░░░░  Bootstrap + CI/CD
Sprint B  ░░░░░░░░████████░░░░░░░░  Multi-tenant + Auth
Sprint C  ░░░░░░░░░░░░░░░░████████  Core PM (proyectos/tareas)
Sprint D  ░░░░░░░░░░░░░░░░░░░░████  Time tracking + Reporting
Sprint E  ░░░░░░░░░░░░░░░░░░░░░░██  Integraciones (Git+FCM+Calendar)
Sprint F  ░░░░░░░░░░░░░░░░░░░░░░░░  IA + Facturación + Hardening
```

| Sprint | Objetivo | Entregables | Criterio de Done |
|--------|----------|-------------|-----------------|
| **A** | Bootstrap | Repo, CI, Docker dev, Laravel + React, convenciones | Build reproducible + lint |
| **B** | Multi-tenant + Auth | Tenants, usuarios, roles, Sanctum, middleware | Login web/móvil + aislamiento |
| **C** | Core PM | CRUD proyectos, tareas, comentarios, adjuntos | API + UI + tests |
| **D** | Time tracking | Timers, time_entries, dashboards básicos | Métricas estimado vs real |
| **E** | Integraciones | OAuth/tokens, webhooks, push, calendar events | Ingest eventos + notificaciones |
| **F** | IA + Facturación | AI endpoints JSON Schema, PDF invoice, auditoría | Demo final + dossier |

---

## 🧪 Pruebas

### Pirámide de testing

```
       /\
      /E2E\        Cypress (flujos críticos de usuario)
     /──────\
    /  Integr \    HTTP tests Laravel (feature tests)
   /────────────\
  /     Unit     \ PHPUnit/Pest + React Testing Library
 /────────────────\
```

- **Backend (Laravel):** unit tests de servicios, feature/HTTP tests de endpoints, database testing (`assertDatabaseCount`), mock de integraciones externas con HTTP client fake.
- **Frontend (React):** React Testing Library (pruebas orientadas al usuario).
- **E2E:** Cypress — simulación de interacción real en navegador.
- **Móvil:** unit tests de lógica + smoke tests (widget tests en Flutter, component tests en React Native).

---

## 🚀 Despliegue y CI/CD

### Pipeline GitHub Actions

```yaml
# .github/workflows/ci.yml
jobs:
  lint:     # phpcs + eslint
  test:     # PHPUnit/Pest + React tests
  build:    # Frontend build
  security: # SAST básico
  docker:   # Docker build
```

### Flujo de despliegue

```
develop branch  →  merge  →  Staging automático  (API + Web)
main branch     →  tag    →  Producción          (con migraciones)
```

### Tareas asíncronas

Las notificaciones, generación de PDF, ingest de webhooks y llamadas a IA van a **cola** (Redis o DB). El scheduler de Laravel gestiona reportes periódicos y digests con una única entrada cron.

---

## 👥 Equipo y recursos

| Perfil | Personas | Horas estimadas | Responsabilidades |
|--------|----------|-----------------|------------------|
| Tech Lead / Arquitectura | 1 | 40–60 h | Decisiones técnicas, revisiones, calidad |
| Backend (Laravel) | 1–2 | 140–200 h | API, multi-tenant, colas, PDF |
| Frontend (React) | 1–2 | 120–180 h | UI, estado, reporting, E2E |
| Móvil (RN o Flutter) | 1 | 80–140 h | Auth, tareas, timer, push |
| QA / Documentación | 1 (rotativo) | 40–60 h | Plan pruebas, dossier, manuales |

### Costes aproximados (entorno de prácticas)

| Servicio | Coste estimado |
|----------|---------------|
| VPS (DigitalOcean Droplet 1–2GB) | $6–12/mes |
| Frontend (Vercel) | Gratuito (plan hobby) |
| Push (FCM) | Sin coste |
| IA (OpenAI) | Variable por tokens/modelo |

---

## ⚠️ Riesgos

| ID | Riesgo | Mitigación |
|----|--------|-----------|
| R1 | BOLA / fugas multi-tenant | Scopes obligatorios + tests de autorización por recurso y tenant (OWASP API1:2023) |
| R2 | Credenciales Git inseguras | Preferir GitHub App; tokens de vida corta |
| R3 | IA devuelve formato inválido | Structured Outputs con JSON Schema estricto; validación server-side + trazas |
| R4 | Sobrecarga por alcance | Congelar MVP en Sprint D; backlog controlado; demos obligatorias por sprint |
| R5 | Jobs bloquean la API | Colas asíncronas (Redis/DB); workers independientes |

---

## 📄 Licencia

Este proyecto se desarrolla como proyecto de prácticas de 2º DAM en Victoria Institute of Technology.

---

<p align="center">
  Desarrollado con ❤️ como proyecto de prácticas 2º DAM · Victoria Institute of Technology
</p>
