# 📋 TaskFlowIA — Informe de Auditoría del Proyecto

**Fecha:** 11 de marzo de 2026  
**Autor:** Auditoría técnica automatizada  
**Repositorio:** https://github.com/dsotovictoria/TaskFlowIA  
**Objetivo:** Evaluar el estado actual del proyecto antes de iniciar el desarrollo de una aplicación SaaS en producción.

---

## 1. Análisis de Ramas del Repositorio

### Ramas detectadas (remotas)

| Rama | Contenido | Tipo | Estado |
|---|---|---|---|
| `origin/main` | Proyecto Flutter base (scaffolding). Solo contiene `lib/main.dart` (demo Flutter por defecto), documentación (`README.md`, `DOCUMENTACION_TECNICA.md`, `EQUIPOS.md`) y archivos del proyecto Flutter generados. | Frontend scaffolding | ⚠️ Muy básico |
| `origin/frontend` | Proyecto Flutter completo con arquitectura feature-based. Contiene 16 archivos Dart en `lib/`, incluyendo router, tema, widgets, modelos mock, y 3 features (public, onboarding, workspace). Incluye `pubspec.yaml` con dependencias reales. | **Frontend principal** | ✅ Funcional |
| `origin/backend` | Scripts SQL para Supabase (PostgreSQL). Contiene 4 archivos de migración (`001_schema_tables.sql` a `004_fixes_code_review.sql`), un diagrama ERD HTML, y un README extenso (32KB) con documentación de la base de datos. | **Backend (SQL/Supabase)** | ✅ Esquemas definidos |
| `origin/develop` | Solo contiene un `README.md` vacío (14 bytes). Es la rama inicial creada durante la configuración del repositorio. | Rama vacía | ❌ Sin uso |
| `origin/master` | Idéntica a `origin/develop`. Solo contiene un `README.md`. Misma génesis que `develop`. | Rama vacía | ❌ Sin uso |

### Observaciones de ramas

- **No existe rama `origin/frontend` en las ramas remotas visibles inicialmente** — la rama `frontend` se creó pero **no está listada** en `origin/HEAD` ni es la rama por defecto. El contenido real del frontend está en `origin/frontend`, no en `origin/main`.
- `origin/main` contiene solo el scaffolding básico de Flutter (contador por defecto) y la documentación, **no el código de la aplicación real**.
- Las ramas `master` y `develop` son vestigios vacíos y deben eliminarse.

---

## 2. Estructura del Proyecto

### Rama `main` (raíz del repositorio)

```
TaskFlowIA/
├── .agents/              # Configuración de agentes IA (Claude/skills)
├── .claude/              # Configuración Claude AI
├── .gitignore            # Reglas de exclusión Git
├── .metadata             # Metadata Flutter
├── .vscode/              # Configuración VS Code (incluye mcp.json)
├── DOCUMENTACION_TECNICA.md  # Doc técnica detallada (11KB)
├── EQUIPOS.md            # Lista de miembros del equipo
├── README.md             # README principal (19KB)
├── analysis_options.yaml # Reglas de linting Dart
├── android/              # Plataforma Android
├── ios/                  # Plataforma iOS
├── lib/                  # ⚠️ SOLO main.dart (demo por defecto)
│   └── main.dart
├── linux/                # Plataforma Linux
├── macos/                # Plataforma macOS
├── pubspec.lock
├── pubspec.yaml          # ⚠️ Solo cupertino_icons como dependencia
├── skills-lock.json
├── test/                 # Tests (vacío o básico)
├── web/                  # Plataforma Web
└── windows/              # Plataforma Windows
```

### Rama `frontend` (código real de la aplicación)

```
lib/
├── app/
│   ├── app.dart                    # Widget raíz de la aplicación
│   ├── data/
│   │   ├── mock_models.dart        # Modelos de datos (mock)
│   │   └── mock_repository.dart    # Datos de ejemplo hardcoded
│   ├── providers/
│   │   └── app_providers.dart      # Providers Riverpod
│   ├── router/
│   │   ├── app_router.dart         # Configuración Go Router
│   │   └── app_routes.dart         # Definición de rutas
│   ├── theme/
│   │   ├── app_theme_mode.dart     # Gestión modo claro/oscuro
│   │   └── app_tokens.dart         # Design tokens (colores, espaciado)
│   └── ui/
│       └── app_widgets.dart        # Widgets reutilizables
├── features/
│   ├── onboarding/
│   │   └── onboarding_pages.dart   # Flujo de onboarding (4 pasos)
│   ├── public/
│   │   └── public_pages.dart       # Login, registro, recuperación
│   └── workspace/
│       └── workspace_pages.dart    # Dashboard, proyectos, tareas, etc.
└── main.dart                       # Entry point
```

### Rama `backend` (esquema de base de datos)

```
TaskFlowIA/
├── 001_schema_tables.sql       # Tablas principales (16KB)
├── 002_schema_rls.sql          # Políticas Row Level Security (18KB)
├── 003_auth_trigger.sql        # Triggers de autenticación (6KB)
├── 004_fixes_code_review.sql   # Correcciones post-revisión (11KB)
├── README.md                   # Documentación completa (32KB)
└── taskflowia-erd.html         # Diagrama Entidad-Relación visual
```

---

## 3. Análisis de Dependencias

### pubspec.yaml — Rama `main` (scaffolding)

| Dependencia | Versión | Propósito |
|---|---|---|
| `flutter` | SDK | Framework Flutter |
| `cupertino_icons` | ^1.0.8 | Iconos estilo iOS |
| `flutter_lints` | ^5.0.0 | Reglas de linting (dev) |

⚠️ **Solo tiene la dependencia mínima por defecto.** No es la configuración real de la app.

### pubspec.yaml — Rama `frontend` (aplicación real)

| Dependencia | Versión | Propósito |
|---|---|---|
| `flutter` | SDK | Framework Flutter |
| `cupertino_icons` | ^1.0.8 | Iconos iOS |
| `flutter_riverpod` | ^2.6.1 | Gestión de estado reactivo |
| `go_router` | ^14.8.1 | Navegación declarativa |
| `google_fonts` | ^6.2.1 | Tipografías de Google |
| `intl` | ^0.20.2 | Internacionalización y formateo |
| `shared_preferences` | ^2.5.3 | Almacenamiento local clave-valor |
| `flutter_lints` | ^5.0.0 | Linting (dev) |

**SDK:** `^3.9.2` (Dart 3.9+)

### Dependencias NO encontradas

- ❌ **`package.json`** — No existe. No hay proyecto Node.js/JavaScript.
- ❌ **`composer.json`** — No existe. No hay proyecto Laravel/PHP en el repositorio (mencionado en la documentación técnica como plan futuro).
- ❌ **Supabase SDK** (`supabase_flutter`) — **No está instalado** en ninguna rama, a pesar de ser la tecnología backend elegida.

---

## 4. Tooling de Desarrollo

### Docker

| Elemento | Estado |
|---|---|
| `Dockerfile` | ❌ No encontrado |
| `docker-compose.yml` | ❌ No encontrado |
| `.dockerignore` | ❌ No encontrado |

### CI/CD

| Elemento | Estado |
|---|---|
| `.github/workflows/` | ❌ No existe |
| GitHub Actions | ❌ No configurado |
| Vercel / Netlify config | ❌ No encontrado |

### Testing

| Elemento | Estado |
|---|---|
| `test/widget_test.dart` | ⚠️ Existe en `frontend` pero es un test básico |
| Tests unitarios | ❌ No hay tests de negocio |
| Tests de integración | ❌ No encontrados |
| Cobertura de tests | ❌ 0% funcional |

### Herramientas IA detectadas

| Elemento | Propósito |
|---|---|
| `.agents/` | Skills para agentes IA (code-review) |
| `.claude/` | Configuración Claude AI |
| `.vscode/mcp.json` | Conexión MCP a Supabase (solo lectura) |
| `skills-lock.json` | Lock file para skills IA |

---

## 5. Comprobaciones de Seguridad

### Archivos sensibles

| Verificación | Resultado |
|---|---|
| `.env` archivos en el repositorio | ✅ No encontrados |
| `.env` en `.gitignore` | ✅ Listado en rama `backend` |
| API keys hardcoded | ✅ No encontradas en código |
| Secrets expuestos | ✅ No detectados |
| `mcp.json` con token Supabase | ⚠️ Contiene URL de conexión MCP (solo lectura) — **debería excluirse** |

### `.gitignore` — Discrepancias entre ramas

| Rama | Cobertura |
|---|---|
| `main` | Estándar Flutter (748 bytes) |
| `frontend` | Flutter extendido (766 bytes) |
| `backend` | Orientado a entorno Node/Supabase (243 bytes), incluye `.env`, `node_modules/`, `.next/` |

⚠️ **El `.gitignore` de la rama `backend` incluye reglas para Node.js y Next.js**, lo cual es inconsistente con un proyecto que solo contiene archivos SQL.

### Preocupaciones de seguridad

1. **`.vscode/mcp.json` está commitado** en la rama `frontend` con una URL de conexión MCP a Supabase. Aunque es de solo lectura, debería estar en `.gitignore`.
2. **No hay configuración de variables de entorno** preparada para producción (ni `.env.example`, ni documentación de variables requeridas).
3. **No hay políticas de secretos** en GitHub (no hay Actions ni secrets configurados).

---

## 6. Arquitectura Detectada

### Frontend (rama `frontend`)

**Patrón:** Feature-based Architecture

```
lib/
├── app/         → Infraestructura compartida (router, tema, providers)
│   ├── data/    → Capa de datos (mock)
│   ├── providers/ → Estado global (Riverpod)
│   ├── router/  → Navegación (Go Router)
│   ├── theme/   → Sistema de diseño
│   └── ui/      → Widgets compartidos
└── features/    → Funcionalidades organizadas por dominio
    ├── onboarding/
    ├── public/
    └── workspace/
```

- ✅ Separación por features clara
- ✅ Design tokens centralizados
- ✅ Router declarativo con Go Router
- ✅ State management con Riverpod
- ⚠️ **No es Clean Architecture completa** — falta separación de capas (domain, data, presentation) dentro de cada feature
- ⚠️ **Todo el "backend" es datos mock** hardcoded en `mock_repository.dart`

### Backend (rama `backend`)

**Patrón:** Supabase-native (Database-first)

- Las tablas y RLS están definidas como migraciones SQL numeradas
- El esquema implementa multi-tenancy con `tenant_id` en todas las tablas
- Políticas RLS configuradas para aislamiento de datos por tenant
- Triggers de autenticación para asignación automática de roles

---

## 7. Problemas Potenciales Detectados

### 🔴 Críticos

| # | Problema | Impacto |
|---|---|---|
| 1 | **La rama `main` NO contiene el código de la aplicación real** — solo el scaffolding de Flutter por defecto | El código funcional está en `frontend`, lo cual es confuso y no sigue buenas prácticas de Git |
| 2 | **Frontend y backend son proyectos desconectados** sin integración real | No hay ningún SDK de Supabase instalado, ni configuración de conexión al backend |
| 3 | **No existe CI/CD** — sin pipeline de build, tests o deploy | En producción, cualquier error pasa desapercibido hasta el despliegue |
| 4 | **Tests inexistentes** — solo un widget test básico de ejemplo | Imposible garantizar estabilidad en refactorizaciones |

### 🟡 Importantes

| # | Problema | Impacto |
|---|---|---|
| 5 | Ramas `master` y `develop` están vacías y sin usar | Contaminan el repositorio y confunden al equipo |
| 6 | El `pubspec.yaml` de `main` difiere del de `frontend` (nombre diferente: `taskflowia` vs `practicas_pm_ai`) | Confusión sobre cuál es la configuración correcta |
| 7 | Datos de la app son 100% mock (`mock_repository.dart`) | No hay capa de abstracción preparada para datos reales |
| 8 | No hay definición de un entorno de desarrollo local documentado | Nuevos desarrolladores no saben cómo arrancar el proyecto |
| 9 | `.vscode/mcp.json` commitado con credenciales de conexión | Debería estar en `.gitignore` |

### 🟢 Menores

| # | Problema | Impacto |
|---|---|---|
| 10 | Archivos `skills-lock.json` y `.agents/` commitados | Artefactos de herramientas IA que no deberían estar en el repositorio |
| 11 | `EQUIPOS.md` sin estructura formal | Debería incluir roles, responsabilidades y contacto |
| 12 | No hay convención de commits documentada | Commits inconsistentes entre miembros del equipo |

---

## 8. Equipo del Proyecto

Según `EQUIPOS.md`:

| Equipo | Miembros |
|---|---|
| **Frontend** | Antonio, Jesus, Cintas, Hugo, Felix, Koldo, Jaime (7 personas) |
| **Backend** | Luis, Ruben, Rafa, Ismael, David, Alejandro, Eloy (7 personas) |

**Total:** 14 desarrolladores

---

## 9. Recomendaciones Antes de Iniciar Desarrollo

### 🏗️ Estructura y Git

1. **Unificar la rama principal:** Mover el código de `frontend` a `main` como fuente de verdad. Usar una estrategia Git Flow limpia (`main` → `develop` → `feature/*`).
2. **Eliminar ramas vacías:** Borrar `master` y `develop` (están vacías y sin propósito).
3. **Definir estrategia de ramas:** Documentar flujo Git (feature branches, pull requests obligatorios, protección de rama `main`).

### 🔌 Integración Frontend-Backend

4. **Instalar `supabase_flutter`** y configurar la conexión real con las tablas definidas en la rama `backend`.
5. **Crear capa de abstracción de datos** — Interfaces/repositorios abstractos que permitan cambiar de mock a Supabase sin tocar las features.
6. **Migrar los SQL de la rama `backend`** a un sistema de migraciones controlado (Supabase Migrations o similar).

### 🧪 Testing y Calidad

7. **Configurar CI/CD** con GitHub Actions: lint, tests, build automático.
8. **Definir plan de testing:** Tests unitarios para providers, tests de widget para UI, tests de integración para flujos críticos.
9. **Configurar cobertura mínima** (ej: 60%) antes de merge a `main`.

### 🔒 Seguridad

10. **Crear `.env.example`** con las variables de entorno requeridas (Supabase URL, Anon Key, etc.).
11. **Añadir `.vscode/mcp.json` al `.gitignore`** de todas las ramas.
12. **Configurar GitHub Secrets** para las claves de API del pipeline.

### 📖 Documentación

13. **Crear `CONTRIBUTING.md`** con convenciones de commits, estilo de código y proceso de PR.
14. **Crear `docs/setup.md`** con pasos paso a paso para arrancar el proyecto localmente.
15. **Unificar la documentación técnica** dispersa entre README y DOCUMENTACION_TECNICA.md.

### 🏛️ Arquitectura

16. **Evolucionar a Clean Architecture completa** dentro de cada feature:
    ```
    features/
    └── projects/
        ├── domain/        # Entidades, casos de uso, interfaces de repositorio
        ├── data/          # Implementaciones de repositorio (Supabase)
        └── presentation/  # Widgets, controllers, view models
    ```
17. **Implementar inyección de dependencias** apropiada para facilitar testing y desacoplamiento.

---

## 10. Resumen Ejecutivo

| Área | Estado | Nota |
|---|---|---|
| **Código frontend** | 🟡 Parcial | Funciona como demo visual, sin conexión a backend real |
| **Esquema backend** | 🟢 Completo | Tablas, RLS y triggers bien definidos en SQL |
| **Integración** | 🔴 Inexistente | Frontend y backend no están conectados |
| **Testing** | 🔴 Ausente | Sin tests funcionales |
| **CI/CD** | 🔴 Ausente | Sin pipeline de automatización |
| **Seguridad** | 🟡 Aceptable | No hay secretos expuestos, pero falta configuración de entorno |
| **Documentación** | 🟢 Buena | Documentación técnica detallada y accesible |
| **Arquitectura** | 🟡 Parcial | Feature-based pero sin separación de capas interna |

> **Veredicto:** El proyecto se encuentra en un estado de **prototipo visual y esquema de datos**, no de aplicación en producción. Las bases arquitectónicas son correctas pero necesitan consolidación, integración y un pipeline de calidad antes de poder considerarse listo para desarrollo SaaS real.

---

*Informe generado el 11 de marzo de 2026 — Para revisión del arquitecto técnico.*
