# TaskFlowIA — Informe de Integración de Supabase

**Fecha:** 11 de marzo de 2026  
**Autor:** Implementación automatizada (GitHub Copilot)  
**Objetivo:** Crear la capa de integración inicial con Supabase en la aplicación Flutter, estableciendo la arquitectura de comunicación con el backend para autenticación, multi-tenancy y futuras integraciones.

---

## 1. Dependencias añadidas

### `pubspec.yaml` — `mobile/flutter_app/pubspec.yaml`

| Paquete | Versión | Propósito |
|---|---|---|
| `supabase_flutter` | `^2.5.6` | SDK oficial de Supabase para Flutter. Incluye cliente HTTP, WebSockets en tiempo real, Supabase Auth y Supabase Storage |

El paquete fue instalado con `flutter pub get`. El archivo `pubspec.lock` fue actualizado automáticamente con las versiones resueltas de todas las dependencias transitivas.

---

## 2. Archivos creados

### `lib/core/config/env.dart`

Clase de configuración de entorno. Carga las variables `SUPABASE_URL` y `SUPABASE_ANON_KEY` usando `String.fromEnvironment()`, que las recibe en tiempo de compilación mediante `--dart-define`.

Incluye el método `Env.validate()` que lanza un `StateError` descriptivo si alguna variable está vacía, garantizando que la aplicación no arranque sin configuración válida.

### `lib/core/supabase/supabase_client.dart`

Getter `supabaseClient` que expone el `SupabaseClient` singleton generado por `Supabase.instance.client`. Este es el punto de acceso único al cliente en toda la aplicación, evitando referencias directas a `Supabase.instance` dispersas por el código.

### `lib/data/repositories/base_repository.dart`

Clase abstracta `BaseRepository`. Expone el getter `client` que devuelve el `SupabaseClient` desde `supabase_client.dart`. Todos los repositorios de la aplicación heredan de esta clase para:

- Acceder al cliente sin importar el singleton directamente.
- Facilitar la sustitución del cliente por un mock en tests unitarios.
- Mantener una única vía de acceso al backend.

### `lib/data/repositories/auth_repository.dart`

Repositorio de autenticación. Hereda de `BaseRepository` y encapsula las operaciones de identidad a través de Supabase Auth:

| Método | Descripción |
|---|---|
| `signIn(email, password)` | Autenticación con email y contraseña. Devuelve `AuthResponse` |
| `signUp(email, password)` | Registro de nuevo usuario. Supabase envía confirmación por email |
| `signOut()` | Cierra sesión e invalida el JWT en Supabase |
| `getCurrentUser()` | Devuelve el `User` de la sesión activa, o `null` si no hay sesión |
| `authStateChanges` (getter) | `Stream<AuthState>` que emite cambios de sesión en tiempo real |

### `lib/app/providers/auth_provider.dart`

Capa de estado reactivo para autenticación con Riverpod. Contiene:

**Estados sellados (`sealed class AuthState`):**

| Estado | Descripción |
|---|---|
| `AuthAuthenticated(user)` | Sesión activa. Incluye el objeto `User` de Supabase |
| `AuthUnauthenticated` | Sin sesión activa |
| `AuthLoading` | Operación en curso (login, registro, logout) |
| `AuthError(message)` | Operación fallida. Incluye mensaje de error |

**`AuthNotifier` (`StateNotifier<AuthState>`):**
- Se inicializa con la sesión existente (por ejemplo, tras un hot restart o reinicio de app si el token no ha expirado).
- Suscribe `authStateChanges` para actualizar el estado reactivamente ante cambios externos (expiración de token, logout desde otro dispositivo).
- Captura `AuthException` de Supabase y lo transforma en `AuthError` para la UI.

**Providers expuestos:**

| Provider | Tipo | Descripción |
|---|---|---|
| `authRepositoryProvider` | `Provider<AuthRepository>` | Instancia única del repositorio |
| `authProvider` | `StateNotifierProvider<AuthNotifier, AuthState>` | Estado de autenticación principal |
| `currentAuthUserProvider` | `Provider<User?>` | Usuario actual, o `null` si no autenticado |

---

## 3. Archivos modificados

### `lib/main.dart`

Se añadió la inicialización de Supabase antes de `runApp()`:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Env.validate();
  await Supabase.initialize(
    url: Env.supabaseUrl,
    anonKey: Env.supabaseAnonKey,
  );
  runApp(const ProviderScope(child: PracticasPmAiApp()));
}
```

El método `main` pasó de síncrono a `async` para permitir el `await` de `Supabase.initialize()`.

---

## 4. Estructura de archivos resultante

```
mobile/flutter_app/lib/
│
├── main.dart                          ← Inicializa Supabase antes de runApp()
│
├── core/
│   ├── config/
│   │   └── env.dart                   ← Variables de entorno (SUPABASE_URL, SUPABASE_ANON_KEY)
│   └── supabase/
│       └── supabase_client.dart       ← Singleton del cliente Supabase
│
├── data/
│   └── repositories/
│       ├── base_repository.dart       ← Clase base con acceso al cliente
│       └── auth_repository.dart       ← Operaciones de autenticación
│
└── app/
    └── providers/
        ├── app_providers.dart         ← Providers existentes (tema, navegación)
        └── auth_provider.dart         ← Estado de autenticación (Riverpod)
```

---

## 5. Decisiones de arquitectura

### Variables de entorno con `--dart-define`

Flutter no tiene un sistema de `.env` en runtime como Node.js. La alternativa idiomática y segura es `String.fromEnvironment()`, que inyecta los valores en el binario compilado. Esto significa:

- Los valores no están en el código fuente ni en el repositorio.
- Son completamente invisibles en el binario final (no aparecen como texto plano).
- Para CI/CD, se añaden como secrets a los workflows de GitHub Actions.

Para desarrollo local, se recomienda configurar el IDE con los valores:

```json
// .vscode/launch.json
{
  "configurations": [{
    "name": "TaskFlowIA (dev)",
    "request": "launch",
    "type": "dart",
    "args": [
      "--dart-define=SUPABASE_URL=https://tu-proyecto.supabase.co",
      "--dart-define=SUPABASE_ANON_KEY=eyJ..."
    ]
  }]
}
```

### `sealed class` para el estado de autenticación

El uso de `sealed class` en lugar de enums o una única clase con campos opcionales aporta:

- **Exhaustividad garantizada por el compilador**: cualquier `switch` sobre `AuthState` debe manejar todos los casos o el compilador avisa.
- **Datos tipados por estado**: `AuthAuthenticated` lleva un `User`, `AuthError` lleva un `String`. No hay campos `nullable` innecesarios.
- **Legibilidad**: la UI puede hacer `switch (state) { case AuthAuthenticated(user: final u) => ... }`.

### Separación repositorio / provider

El `AuthRepository` no sabe nada de Riverpod; es Dart puro que habla con Supabase. El `AuthNotifier` no sabe nada de Supabase; habla con el repositorio. Esta separación permite:

- Testear `AuthRepository` con un cliente Supabase mockeado.
- Testear `AuthNotifier` con un `AuthRepository` mockeado.
- Sustituir Supabase por otro backend sin tocar los providers.

### Por qué `BaseRepository` en lugar de un mixin o extensión

Una clase abstracta es más explícita en la jerarquía de tipos, es compatible con la inyección de dependencias y permite añadir métodos utilitarios compartidos (como manejo de errores, logging, paginación) sin modificar cada repositorio individualmente.

---

## 6. Flujo de autenticación

```
Usuario pulsa "Iniciar sesión"
      │
      ▼
UI llama a ref.read(authProvider.notifier).signIn(email, password)
      │
      ▼
AuthNotifier.signIn() → estado = AuthLoading
      │
      ▼
AuthRepository.signIn() → Supabase.auth.signInWithPassword()
      │
      ├── Éxito → JWT almacenado por Supabase SDK
      │         → estado = AuthAuthenticated(user)
      │         → GoRouter redirige al /workspace
      │
      └── Error → AuthException capturada
                → estado = AuthError("Credenciales inválidas")
                → UI muestra mensaje de error
```

**Persistencia de sesión:** Supabase Flutter almacena el token de forma segura (Keychain en iOS, EncryptedSharedPreferences en Android) y lo refresca automáticamente antes de su expiración. Al relanzar la app, `AuthNotifier._init()` detecta la sesión existente y emite `AuthAuthenticated` sin necesidad de login.

---

## 7. Próximos pasos recomendados

| Tarea | Descripción |
|---|---|
| Conectar `authProvider` al router | Usar un `redirect` en `GoRouter` que evalúe `authProvider` para redirigir a `/login` o `/workspace` según el estado |
| Implementar `TenantRepository` | Repositorio para leer el `tenant_id` del usuario autenticado desde la tabla `users` de Supabase |
| Añadir `ProjectRepository` | Operaciones CRUD de proyectos usando `BaseRepository` |
| CI/CD | Añadir los dart-defines como secrets en GitHub Actions workflow |
| Tests | Escribir tests unitarios para `AuthRepository` (con cliente mock) y `AuthNotifier` |
