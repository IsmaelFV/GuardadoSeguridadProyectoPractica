# TaskFlowIA — Arquitectura del Sistema

> Documento de referencia técnica para el equipo de desarrollo. Describe las decisiones de diseño, capas tecnológicas y estructura interna del proyecto.

---

## 1. Visión General

TaskFlowIA es una plataforma **SaaS multi-tenant** de gestión de proyectos, control de tiempo e inteligencia artificial. La arquitectura está diseñada para que una única instalación de backend pueda dar servicio a cientos de empresas (tenants) de forma simultánea, con **aislamiento total de datos** entre ellas.

```
┌─────────────────────────────────────────────────────┐
│                  Flutter App (Mobile)               │
│         Android  ·  iOS  ·  Web  ·  Desktop         │
└──────────────────────┬──────────────────────────────┘
                       │  HTTPS / REST / WebSockets
┌──────────────────────▼──────────────────────────────┐
│                   Supabase BaaS                      │
│   PostgREST API · Auth · Realtime · Storage · RLS    │
└──────────────────────┬──────────────────────────────┘
                       │  SQL (PostgreSQL)
┌──────────────────────▼──────────────────────────────┐
│              Base de datos PostgreSQL                │
│    Migraciones versionadas · Row Level Security      │
└─────────────────────────────────────────────────────┘
```

---

## 2. Multi-Tenant SaaS

### Concepto

El modelo **multi-tenant** permite que múltiples empresas (tenants) compartan la misma infraestructura de servidor y base de datos, con datos completamente aislados entre sí.

### Implementación en TaskFlowIA

- Todas las tablas de negocio incluyen una columna `tenant_id UUID NOT NULL`.
- Las políticas **Row Level Security (RLS)** de PostgreSQL garantizan que las consultas solo devuelvan filas cuyo `tenant_id` coincida con el del usuario autenticado.
- El `tenant_id` se obtiene del JWT emitido por Supabase Auth en el momento del login.
- Aunque un atacante comprometiera la capa de aplicación, la base de datos rechaza físicamente cualquier acceso a datos de otro tenant.

### Flujo de aislamiento

```
Usuario autenticado
      │
      ▼
JWT → claim: tenant_id = "empresa-abc"
      │
      ▼
PostgREST → SELECT * FROM tasks
      │
      ▼
RLS Policy: WHERE tenant_id = auth.jwt()->>'tenant_id'
      │
      ▼
Solo se devuelven filas de "empresa-abc"
```

---

## 3. Backend — Supabase

### Rol en el sistema

Supabase actúa como **Backend-as-a-Service (BaaS)** y centraliza:

| Servicio | Descripción |
|---|---|
| **PostgreSQL** | Base de datos relacional principal con migraciones versionadas |
| **PostgREST** | API REST auto-generada a partir del esquema SQL |
| **Auth** | Gestión de sesiones, JWT, OAuth (Google, GitHub), magic links |
| **Realtime** | WebSockets para notificaciones y actualizaciones en vivo |
| **Storage** | Almacenamiento de archivos (avatares, adjuntos) |
| **RLS** | Capa de seguridad a nivel de fila en PostgreSQL |

### Estructura de migraciones

Las migraciones se encuentran en `backend/supabase/migrations/` y siguen numeración secuencial:

```
001_schema_tables.sql    — Creación de todas las tablas principales
002_schema_rls.sql       — Políticas Row Level Security
003_auth_trigger.sql     — Triggers de autenticación y auto-inserción de tenant
004_fixes_code_review.sql — Correcciones post code review
```

### Tablas principales

```
tenants          → Empresas cliente (raíz de todos los datos)
users            → Usuarios, siempre asociados a un tenant
roles            → Roles por tenant (Admin, PM, Developer, etc.)
permissions      → Permisos granulares
projects         → Proyectos con presupuesto estimado
project_members  → Relación usuarios ↔ proyectos
milestones       → Hitos con fecha límite
tasks            → Tareas con estimación en minutos
task_comments    → Comentarios por tarea
timers           → Cronómetros activos (en tiempo real)
time_entries     → Registros de tiempo cerrados (inamovibles)
notifications    → Notificaciones in-app
invoices         → Facturas mensuales por proyecto
invoice_lines    → Líneas de factura por time_entry
audit_logs       → Registro inmutable de acciones críticas
```

---

## 4. Frontend Móvil — Flutter

### Por qué Flutter

Flutter permite escribir una única base de código en **Dart** y compilar nativamente para Android, iOS, Web, macOS, Windows y Linux. Esto elimina la necesidad de equipos separados para cada plataforma.

### Versión y dependencias principales

| Paquete | Versión | Propósito |
|---|---|---|
| `flutter_riverpod` | ^2.6.1 | Gestión de estado reactivo |
| `go_router` | ^14.8.1 | Navegación declarativa con rutas nombradas |
| `google_fonts` | ^6.2.1 | Tipografías Material Design 3 |
| `intl` | ^0.20.2 | Internacionalización y formateo de fechas |
| `shared_preferences` | ^2.5.3 | Persistencia local de preferencias del usuario |

### Estructura de directorios

```
mobile/flutter_app/lib/
│
├── main.dart                  ← Entry point, inicializa ProviderScope
│
├── app/                       ← Capa de aplicación (infraestructura)
│   ├── app.dart               ← Widget raíz (MaterialApp.router)
│   ├── router/
│   │   ├── app_router.dart    ← Configuración GoRouter
│   │   └── app_routes.dart    ← Constantes de rutas
│   ├── theme/
│   │   ├── app_theme.dart     ← Temas claro y oscuro (Material 3)
│   │   ├── app_theme_mode.dart ← Provider del modo de tema
│   │   ├── app_tokens.dart    ← Tokens de diseño (colores, tipografías)
│   │   └── theme_preferences_store.dart ← Persistencia del tema
│   ├── providers/
│   │   └── app_providers.dart ← Providers globales de Riverpod
│   ├── data/
│   │   ├── mock_models.dart   ← Modelos de datos (fase mock)
│   │   └── mock_repository.dart ← Repositorio mock para desarrollo
│   └── ui/
│       ├── app_shell.dart     ← Shell con navegación inferior (ShellRoute)
│       └── app_widgets.dart   ← Widgets reutilizables globales
│
└── features/                  ← Funcionalidades de negocio por módulo
    ├── public/
    │   └── public_pages.dart  ← Login, registro, recuperación, invitación
    ├── onboarding/
    │   └── onboarding_pages.dart ← Flujo de alta de empresa y plan
    └── workspace/
        └── workspace_pages.dart ← Dashboard, proyectos, tareas, timer
```

### Patrón de arquitectura

La aplicación sigue una arquitectura **feature-based** combinada con **Riverpod** para estado reactivo:

```
UI Layer (Widgets)
      │
      ▼
Provider Layer (Riverpod — estado, lógica de presentación)
      │
      ▼
Repository Layer (Abstracción de datos — actualmente mock)
      │
      ▼
Data Source (Supabase SDK — integración futura)
```

### Navegación

`GoRouter` gestiona la navegación de forma declarativa con rutas nombradas:

| Ruta | Pantalla |
|---|---|
| `/login` | Autenticación |
| `/register` | Registro de usuario |
| `/forgot-password` | Recuperación de contraseña |
| `/invitation/:token` | Aceptar invitación a empresa |
| `/onboarding/company` | Configuración inicial de empresa |
| `/onboarding/plan` | Selección de plan de suscripción |
| `/onboarding/team` | Invitación de miembros del equipo |
| `/workspace/*` | Dashboard principal (ShellRoute con nav inferior) |

---

## 5. Seguridad

- **Autenticación:** Supabase Auth emite JWTs firmados con las credenciales del usuario y su `tenant_id`.
- **Autorización:** RLS a nivel de base de datos garantiza el aislamiento de datos entre tenants. No se puede bypassear desde la capa de aplicación.
- **Secretos:** Las claves de Supabase (`SUPABASE_URL`, `SUPABASE_ANON_KEY`) se cargan desde variables de entorno. Nunca se deben commitear al repositorio.
- **`.env`:** Los archivos `.env` están excluidos por `.gitignore`. Usar `.env.example` como plantilla.

---

## 6. CI/CD

El directorio `.github/workflows/` está reservado para pipelines de GitHub Actions. Los flujos planificados son:

- `flutter_ci.yml` — Análisis estático (`flutter analyze`), tests (`flutter test`) y build
- `supabase_deploy.yml` — Aplicación de migraciones SQL a entorno staging/producción

---

## 7. Documentación relacionada

| Archivo | Contenido |
|---|---|
| [docs/setup.md](setup.md) | Guía de instalación y configuración del entorno |
| [docs/backend/supabase_schema_docs.md](backend/supabase_schema_docs.md) | Documentación detallada del esquema SQL |
| [docs/backend/taskflowia-erd.html](backend/taskflowia-erd.html) | Diagrama entidad-relación interactivo |
| [docs/DOCUMENTACION_TECNICA.md](DOCUMENTACION_TECNICA.md) | Documentación técnica narrativa del proyecto |
| [README.md](../README.md) | Descripción general del proyecto |
