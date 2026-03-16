import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:practicas_pm_ai/features/auth/presentation/providers/auth_provider.dart';
import 'package:practicas_pm_ai/config/router/app_routes.dart';

// ---------------------------------------------------------------------------
// Rutas pÃºblicas (sin autenticaciÃ³n requerida)
// ---------------------------------------------------------------------------

const _publicPrefixes = <String>[
  AppRoutes.landing,
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
  AppRoutes.invitation, // /invitation/:token
];

bool _isPublicRoute(String location) {
  for (final prefix in _publicPrefixes) {
    if (location == prefix || location.startsWith('$prefix/')) return true;
  }
  return false;
}

// ---------------------------------------------------------------------------
// LÃ³gica de redirecciÃ³n
// ---------------------------------------------------------------------------

/// EvalÃºa si GoRouter debe redirigir al usuario.
///
/// Reglas:
/// - Mientras se determina la sesiÃ³n ([AuthLoading]) â†’ no redirigir.
/// - Usuario no autenticado en ruta protegida â†’ redirigir a [AppRoutes.login].
/// - Usuario autenticado en ruta pÃºblica â†’ redirigir a [AppRoutes.dashboard].
String? authRedirect(GoRouterState state, AuthSessionState authState) {
  if (authState is AuthLoading) return null;

  final bool isAuthenticated = authState is AuthAuthenticated;
  final bool isPublic = _isPublicRoute(state.matchedLocation);

  if (!isAuthenticated && !isPublic) return AppRoutes.login;
  if (isAuthenticated && isPublic) return AppRoutes.dashboard;
  return null;
}

// ---------------------------------------------------------------------------
// ChangeNotifier â€” puente entre Riverpod y GoRouter.refreshListenable
// ---------------------------------------------------------------------------

/// Escucha cambios en [authProvider] y notifica a GoRouter para que
/// re-evalÃºe los redirects automÃ¡ticamente cuando la sesiÃ³n cambia.
class AuthStateListenable extends ChangeNotifier {
  AuthStateListenable(ProviderRef<Object?> ref) {
    _subscription = ref.listen<AuthSessionState>(
      authProvider,
      (_, __) => notifyListeners(),
    );
  }

  late final ProviderSubscription<AuthSessionState> _subscription;

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}
