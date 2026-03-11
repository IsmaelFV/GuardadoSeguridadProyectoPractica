# Authentication Flow — Implementation Report

**Fecha:** 2025  
**Scope:** `mobile/flutter_app/` — auth flow completo con Supabase, Riverpod y GoRouter

---

## 1. Resumen

Se implementó el sistema de autenticación completo con:

- Login y registro conectados a Supabase Auth
- Persistencia de sesión mediante stream en tiempo real
- Protección de rutas con redirect automático en GoRouter
- Estado de carga y mensajes de error visibles en la UI
- Botón de logout en el TopBar del workspace

---

## 2. Arquitectura

```
Supabase Auth
      │
      ▼
AuthRepository               (lib/data/repositories/auth_repository.dart)
   signIn / signUp / signOut / getCurrentUser / authStateChanges()
      │
      ▼
AuthNotifier                 (lib/app/providers/auth_provider.dart)
   StateNotifier<AuthSessionState>
   Escucha stream onAuthStateChange de Supabase
      │
      ├──► authProvider       StateNotifierProvider<AuthNotifier, AuthSessionState>
      │
      ├──► currentAuthUserProvider  Provider<User?>
      │
      ▼
AuthStateListenable          (lib/app/router/auth_guard.dart)
   ChangeNotifier que escucha authProvider via ref.listen
   Notifica a GoRouter cuando la sesión cambia
      │
      ▼
routerProvider               (lib/app/router/app_router.dart)
   Provider<GoRouter>
   refreshListenable: AuthStateListenable
   redirect: authRedirect(state, authState)
      │
      ▼
PracticasPmAiApp             (lib/app/app.dart)
   ref.watch(routerProvider)
```

---

## 3. Estados de sesión (`AuthSessionState`)

| Estado | Descripción | Comportamiento del router |
|--------|-------------|--------------------------|
| `AuthLoading` | Determinando sesión al arranque | No redirige — espera resolución |
| `AuthAuthenticated(user)` | Sesión activa | Si está en ruta pública → redirige a `/app/dashboard` |
| `AuthUnauthenticated` | Sin sesión | Si está en ruta protegida → redirige a `/login` |
| `AuthError(message)` | Falló operación auth | La UI muestra el mensaje; router trata como no autenticado |

---

## 4. Rutas públicas vs. protegidas

**Rutas públicas** (sin autenticación requerida):
- `/login`
- `/register`
- `/forgot-password`
- `/invitation/*` (token en path)

**Rutas protegidas** (requieren sesión activa):
- Toda ruta bajo `/app/*` (workspace)
- `/onboarding/*`

La función `authRedirect()` en `auth_guard.dart` evalúa la regla en cada navegación y cuando la sesión cambia.

---

## 5. Flujo de login

```
Usuario escribe email + contraseña → onPressed _handlePrimaryAction()
    │
    ▼
ElevatedButton deshabilitado + spinner (AuthLoading)
    │
    ▼
authProvider.notifier.signIn(email, password)
    │
    ├── Error → estado AuthError → banner rojo con mensaje
    │
    └── Éxito → estado AuthAuthenticated
              │
              ▼
        AuthStateListenable.notifyListeners()
              │
              ▼
        GoRouter re-evalúa redirect
              │
              ▼
        Usuario en /login + autenticado → redirect a /app/dashboard
```

---

## 6. Flujo de registro

Idéntico al login pero llama `signUp(email, password)`. Después del registro exitoso, Supabase puede requerir verificación de email — en ese caso el usuario permanece en la pantalla pública.

---

## 7. Persistencia de sesión

`AuthNotifier._init()` (llamado en el constructor):
1. Lee `client.auth.currentUser` — si existe, establece estado `AuthAuthenticated` inmediatamente.
2. Suscribe `authStateChanges()` — recibe eventos de Supabase en tiempo real (login, logout, refresh de token).
3. El `StreamSubscription` se cancela en `dispose()` para evitar memory leaks.

Al reiniciar la app, si hay un JWT válido almacenado por `supabase_flutter`, el usuario será autenticado antes del primer frame.

---

## 8. Puente Riverpod ↔ GoRouter

GoRouter no es Riverpod-aware. El bridge se implementa en `AuthStateListenable`:

```dart
class AuthStateListenable extends ChangeNotifier {
  AuthStateListenable(ProviderRef<Object?> ref) {
    _subscription = ref.listen<AuthSessionState>(
      authProvider,
      (_, __) => notifyListeners(),  // GoRouter re-evalúa redirects
    );
  }
  // ...
}
```

`routerProvider` crea un `AuthStateListenable` que vive mientras el provider esté activo. `ref.onDispose()` limpia tanto el router como el notifier.

---

## 9. Archivos modificados

| Archivo | Cambio |
|---------|--------|
| `lib/data/repositories/auth_repository.dart` | Firmas → `Future<User?>`, `authStateChanges()` método |
| `lib/app/providers/auth_provider.dart` | Sealed class `AuthSessionState`, `StreamSubscription`, `dispose()` |
| `lib/app/router/auth_guard.dart` | **Creado** — `authRedirect()` + `AuthStateListenable` |
| `lib/app/router/app_router.dart` | Convertido de clase estática a `routerProvider` con redirect |
| `lib/app/app.dart` | `ref.watch(routerProvider)` en lugar de `AppRouter.router` |
| `lib/features/public/public_pages.dart` | `_AuthForm` → `ConsumerStatefulWidget` con controladores y llamadas reales |
| `lib/app/ui/app_shell.dart` | Botón de logout en `_TopBar` |

---

## 10. Decisiones de diseño

- **`AuthSessionState` vs `AuthState`**: Supabase exporta `AuthState`; la clase sellada usa `AuthSessionState` para evitar colisión de nombres.
- **`(event as dynamic)`**: En `auth_provider.dart`, el evento del stream tiene tipo estático `AuthState` (Supabase) pero en el scope local este nombre está sombreado. El cast a `dynamic` es la forma más segura sin alias de importación.
- **No redirect durante `AuthLoading`**: Evita que el router envíe al usuario a `/login` mientras la sesión se determina al arranque.
- **`routerProvider` con `ref.onDispose`**: El GoRouter y el `AuthStateListenable` tienen ciclos de vida correctos ligados al `ProviderContainer`.
