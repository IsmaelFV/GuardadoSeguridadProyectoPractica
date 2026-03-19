# TaskFlowIA — Guía de Configuración del Entorno

> Esta guía cubre la instalación de todas las herramientas necesarias para trabajar con el proyecto TaskFlowIA, tanto la aplicación Flutter como el backend en Supabase.

---

## Requisitos previos

| Herramienta | Versión mínima | Notas |
|---|---|---|
| Flutter SDK | 3.x | Incluye Dart SDK |
| Git | 2.x | Control de versiones |
| VS Code o Android Studio | Última versión | Editor recomendado |
| Cuenta en Supabase | — | [supabase.com](https://supabase.com) |

---

## 1. Instalación de Flutter

### Windows

1. Descarga el SDK desde [flutter.dev/docs/get-started/install/windows](https://flutter.dev/docs/get-started/install/windows).
2. Extrae el archivo `.zip` en una carpeta sin espacios ni caracteres especiales, por ejemplo `C:\flutter`.
3. Añade `C:\flutter\bin` a la variable de entorno `PATH`.
4. Abre una terminal nueva y ejecuta:

```powershell
flutter doctor
```

Resuelve todos los elementos marcados con `[!]` (especialmente Android SDK y VS Code plugin).

### macOS

```bash
# Con Homebrew (recomendado)
brew install --cask flutter

# Verificar instalación
flutter doctor
```

### Linux

```bash
# Descarga y extrae el SDK
tar xf flutter_linux_*.tar.xz -C ~/development

# Añade al PATH en ~/.bashrc o ~/.zshrc
export PATH="$PATH:$HOME/development/flutter/bin"

# Verifica
flutter doctor
```

---

## 2. Configurar el editor

### VS Code (recomendado)

Instala las extensiones:

- **Flutter** (by Dart Code) — `ext install Dart-Code.flutter`
- **Dart** (by Dart Code) — se instala automáticamente con Flutter

### Android Studio

Instala los plugins desde `File > Settings > Plugins`:

- **Flutter**
- **Dart**

---

## 3. Clonar el repositorio

```bash
git clone https://github.com/dsotovictoria/TaskFlowIA.git
cd TaskFlowIA
```

---

## 4. Configurar la aplicación Flutter

### 4.1 Instalar dependencias

```bash
cd mobile/flutter_app
flutter pub get
```

### 4.2 Configurar variables de entorno

Copia el archivo de ejemplo y rellena los valores:

```bash
cp .env.example .env
```

Abre el archivo `.env` y añade tus credenciales de Supabase:

```env
SUPABASE_URL=https://xxxxxxxxxxx.supabase.co
SUPABASE_ANON_KEY=eyxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
```

> **Importante:** El archivo `.env` está excluido del repositorio por `.gitignore`. Nunca lo subas a Git.

### 4.3 Ejecutar la aplicación

**En un emulador Android o iOS:**

```bash
# Listar dispositivos disponibles
flutter devices

# Ejecutar en modo debug
flutter run

# Ejecutar en un dispositivo específico
flutter run -d <device_id>
```

**En navegador web:**

```bash
flutter run -d chrome
```

**Construir APK para Android:**

```bash
flutter build apk --release
```

**Construir IPA para iOS:**

```bash
flutter build ios --release
```

### 4.4 Ejecutar análisis y tests

```bash
# Análisis estático de código
flutter analyze

# Tests unitarios y de widgets
flutter test
```

---

## 5. Configurar Supabase

### 5.1 Crear un proyecto en Supabase

1. Accede a [app.supabase.com](https://app.supabase.com) e inicia sesión.
2. Pulsa **New project**.
3. Elige un nombre, contraseña para la base de datos y región.
4. Espera a que el proyecto se aprovisione (1-2 minutos).

### 5.2 Obtener las credenciales

1. En el panel de Supabase, ve a **Project Settings > API**.
2. Copia:
   - **Project URL** → `SUPABASE_URL`
   - **anon / public key** → `SUPABASE_ANON_KEY`

### 5.3 Aplicar las migraciones SQL

Las migraciones se encuentran en `backend/supabase/migrations/`. Aplícalas en orden numérico desde el **SQL Editor** de Supabase:

1. Ve a **SQL Editor** en el panel de Supabase.
2. Abre y ejecuta cada archivo en este orden:

```
001_schema_tables.sql    — Crea todas las tablas
002_schema_rls.sql       — Aplica las políticas Row Level Security
003_auth_trigger.sql     — Configura los triggers de autenticación
004_fixes_code_review.sql — Aplicar correcciones adicionales
```

> **Alternativa con la CLI de Supabase:**
>
> ```bash
> # Instalar CLI
> npm install -g supabase
>
> # Vincular al proyecto remoto
> supabase link --project-ref <project_id>
>
> # Aplicar migraciones
> supabase db push
> ```

### 5.4 Verificar la configuración

Una vez aplicadas las migraciones, comprueba en **Table Editor** de Supabase que se han creado correctamente las tablas: `tenants`, `users`, `roles`, `projects`, `tasks`, `timers`, `time_entries`, etc.

---

## 6. Estructura del proyecto (referencia rápida)

```
TaskFlowIA/
├── mobile/flutter_app/      ← Aplicación Flutter
│   ├── lib/                 ← Código fuente Dart
│   │   ├── app/             ← Infraestructura (router, tema, providers)
│   │   └── features/        ← Módulos de negocio
│   ├── pubspec.yaml         ← Dependencias Flutter
│   └── .env.example         ← Plantilla de variables de entorno
│
├── backend/supabase/
│   └── migrations/          ← Scripts SQL versionados
│
├── docs/                    ← Documentación técnica
│   ├── architecture.md      ← Arquitectura del sistema
│   ├── setup.md             ← Esta guía
│   └── backend/             ← ERD y esquema SQL documentado
│
└── .github/workflows/       ← Pipelines CI/CD (GitHub Actions)
```

---

## 7. Problemas comunes

| Problema | Solución |
|---|---|
| `flutter doctor` reporta Android SDK no encontrado | Instala Android Studio y acepta las licencias con `flutter doctor --android-licenses` |
| `flutter pub get` falla con error de red | Comprueba conectividad; si estás detrás de un proxy, configura las variables `http_proxy` y `https_proxy` |
| Error `SUPABASE_URL is empty` al ejecutar la app | Verifica que el archivo `.env` existe y tiene los valores correctos |
| Migración SQL falla con error de permisos | Asegúrate de ejecutar las migraciones con el rol `postgres` en el SQL Editor de Supabase |
| `flutter run` no detecta dispositivos | Activa el **modo desarrollador** en el dispositivo Android o inicia el simulador iOS desde Xcode |
