# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

# TaskFlowIA 🚀

> Plataforma SaaS multiempresa de gestión de proyectos, control de tiempo e inteligencia artificial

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
│  SUPABASE API REST                                   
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
| **Backend** | Supabase, PHP, MySQL, Redis |
| **Autenticación** | supabase Sanctum (SPA + tokens móvil) |
| **Colas** | supabase Queues (Redis / DB) |
| **Frontend web** | React (SPA / SSR opcional) |
| **App móvil** | React Native _(recomendado)_ / Flutter _(alternativa)_ |
| **PDF** | Dompdf + `barryvdh/supabase-dompdf` |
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

- Generación con **Dompdf** (`barryvdh/supabase-dompdf`).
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
Contexto: supabase API + React SPA.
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
  "assumptions": ["El equipo tiene experiencia básica en supabase"]
}
```
</details>

---

## 🔐 Seguridad

| Control | Detalle |
|---------|---------|
| **Transporte** | HTTPS obligatorio en todos los endpoints (OWASP REST Security) |
| **Autenticación** | supabase Sanctum: cookies para SPA, tokens para móvil/terceros |
| **Autorización** | RBAC + verificación a nivel de objeto (prevención de BOLA — OWASP API1:2023) |
| **Multi-tenant** | `tenant_id` obligatorio en todas las queries de negocio; scopes globales en Eloquent |
| **Contraseñas** | Hashing con Bcrypt/Argon2 (`Hash` facade de supabase) |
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
| **A** | Bootstrap | Repo, CI, Docker dev, supabase + React, convenciones | Build reproducible + lint |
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
    /  Integr \    HTTP tests SUPABASE (feature tests)
   /────────────\
  /     Unit     \ PHPUnit/Pest + React Testing Library
 /────────────────\
```

- **Backend (SUPABASE):** unit tests de servicios, feature/HTTP tests de endpoints, database testing (`assertDatabaseCount`), mock de integraciones externas con HTTP client fake.
- **Frontend (React):** React Testing Library (pruebas orientadas al usuario).
- **E2E:** Cypress — simulación de interacción real en navegador.
- **Móvil:** unit tests de lógica + smoke tests (widget tests en Flutter, component tests en React Native).


### Tareas asíncronas

Las notificaciones, generación de PDF, ingest de webhooks y llamadas a IA van a **cola** (Redis o DB). El scheduler de supabase gestiona reportes periódicos y digests con una única entrada cron.



## ⚠️ Riesgos

| ID | Riesgo | Mitigación |
|----|--------|-----------|
| R1 | BOLA / fugas multi-tenant | Scopes obligatorios + tests de autorización por recurso y tenant (OWASP API1:2023) |
| R2 | Credenciales Git inseguras | Preferir GitHub App; tokens de vida corta |
| R3 | IA devuelve formato inválido | Structured Outputs con JSON Schema estricto; validación server-side + trazas |
| R4 | Sobrecarga por alcance | Congelar MVP en Sprint D; backlog controlado; demos obligatorias por sprint |
| R5 | Jobs bloquean la API | Colas asíncronas (Redis/DB); workers independientes |


No hacer nada de backend que todo sea un prototipo de diseño con datos de muestreo.

 The current codebase is a **UI prototype with all data mocked** — no real backend.

## Design 
Concepto
Urban street meets digital tool. Inspirado en fanzines, señalética urbana y ropa técnica (Carhartt, Arc'teryx, CP Company). Todo es funcional, nada es decorativo por el mero hecho de serlo. La interfaz habla en voz baja pero con autoridad.

Estilo general
Dark UI extremo. Fondo casi negro con superficies que se diferencian por 1-2 tonos solamente — sin gradientes, sin sombras dramáticas, sin brillos. La profundidad se construye con espacio, no con efectos. border-radius mínimo: 4-6px máximo — los elementos son casi rectangulares, duros. Los bordes son la estructura visible, no la decoración.

Layout
3 columnas como el original pero con más respiro entre elementos. El espacio vacío es intencional y comunica jerarquía. Menos cards, más aire. Sin relleno visual innecesario — si un elemento no tiene información, no existe.

Paleta
--bg-root:        #0c0c0c    /* Negro base */
--bg-surface:     #131313    /* Cards y paneles */
--bg-raised:      #1a1a1a    /* Hover / elevado */
--border:         #252525    /* Bordes estructurales */
--border-active:  #3a3a3a    /* Foco / seleccionado */

--accent:         #e8ff00    /* Amarillo señal — UN solo acento */
--accent-bg:      #111200    /* Fondo sobre acento */

--todo:           #3a3a3a    /* Gris oscuro — pendiente */
--progress:       #e8a020    /* Ámbar — en progreso */
--done:           #2d6a4f    /* Verde oliva — hecho */
--urgent:         #8b1a1a    /* Rojo apagado — urgente */

--text-hi:        #efefef    /* Texto principal */
--text-mid:       #707070    /* Texto secundario */
--text-lo:        #3a3a3a    /* Texto muy muted */

Sidebar
Fondo #0a0a0a — más oscuro que el contenido. Sin iconos ilustrativos — solo íconos de línea finos (stroke-width: 1). Ítem activo: línea vertical izquierda de 2px en #e8ff00 + texto en #efefef. Sin fondo resaltado en el ítem activo — la línea lo dice todo. Navegación en mayúsculas con letter-spacing: 0.08em, peso 400. El bloque de upgrade: texto plano + precio en #e8ff00, sin ilustración — sustituida por una línea de separación y tipografía grande.

Header
Fecha en monoespaciada muted. Barra de búsqueda: fondo #131313, borde #252525, sin radius apenas. Sin placeholder colorido — solo texto #3a3a3a. Usuario: solo nombre en #efefef + email en #3a3a3a, avatar con borde 1px solid #252525. Campana sin badge de color — solo el ícono en #707070.

Cards centrales
Banner de tareas:
Sin ilustración. Texto grande, directo. Número de tareas en display monoespaciada tamaño grande #e8ff00. Botón CTA: fondo #e8ff00, texto #0c0c0c, peso 700, sin radius. Todo el resto del espacio: vacío.
Sprint card:
Sin gradiente púrpura. Fondo #131313 con borde izquierdo 3px #e8ff00. Donut chart en #e8ff00 sobre #252525. Porcentaje en monoespaciada grande centrado. Stats de tareas como lista de texto puro separada por /.
Task cards:
Sin dot de color — estado indicado únicamente por un tag de texto en mayúsculas (TODO, IN PROGRESS, DONE) con fondo #1a1a1a y borde fino del color del estado. Sin avatares apilados con borde colorido — círculos grises neutros. Contadores (50 · 30) en texto muted separados por punto medio. Fecha en monoespaciada pequeña muted.
My Active Project:
Sin logos circulares coloridos — sustituidos por iniciales en caja cuadrada 4px radius, fondo #1a1a1a, borde #252525. Badge de fecha: texto monoespaciado muted, sin color verde.

Panel derecho
Team members: avatares en gris neutro, sin colores. Sin card de "Get Premium" con cohete — sustituida por un bloque de texto con borde izquierdo acento + CTA de una línea. Recent messages: lista limpia, solo nombre + preview, sin badges coloridos — leído/no leído indicado solo por peso tipográfico (700 vs 400).

Tipografía
Display / números grandes:  'IBM Plex Mono' — monoespaciada, peso 500-700
UI / navegación / labels:   'DM Sans' — peso 300/400, uppercase en labels
Badges / estados:           monoespaciada uppercase, letter-spacing 0.1em

Reglas de oro del estilo

Un solo color de acento en toda la interfaz: #e8ff00. Todo lo demás es escala de grises.
Sin ilustraciones. Si hay que comunicar algo visual, se usa tipografía grande o un número.
Sin gradientes. Ni en fondos, ni en botones, ni en charts.
Sin sombras. La jerarquía la construye el tono de fondo y el borde.
El espacio vacío no es un error — es el diseño.
Los bordes son estructura, no decoración. Siempre 1px, nunca más gruesos salvo el acento lateral.
Todo elemento que no tenga información que comunicar no existe en el layout.

Tener en cuenta modo oscuro modo claro para el diseño.


## consideraciones a la hora de subirlo a git
Absolutamente siempre hacer todos los commits o cualquier comentario en ESPAÑOL DE ESPAÑA y de manera predeterminada siempre subirlo a https://github.com/dsotovictoria/TaskFlowIA/tree/frontend a la rama de frontend.





