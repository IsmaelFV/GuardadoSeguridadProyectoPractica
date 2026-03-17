import 'package:flutter/foundation.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';



import '../../features/auth/presentation/providers/auth_provider.dart';

import './app_routes.dart';

import '../../shared/providers/app_providers.dart';



// ---------------------------------------------------------------------------

// Rutas pÃºblicas (sin autenticación requerida)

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

// Lógica de redirección

// ---------------------------------------------------------------------------



/// EvalÃºa si GoRouter debe redirigir al usuario.

///

/// Reglas:

/// - Mientras se determina la sesión ([AuthLoading]) â†’ no redirigir.

/// - Usuario no autenticado en ruta protegida â†’ redirigir a [AppRoutes.login].

/// - Usuario autenticado en ruta pÃºblica â†’ redirigir a [AppRoutes.dashboard].

String? authRedirect(GoRouterState state, AuthSessionState authState, bool isDemoMode) {

  if (authState is AuthLoading) return null;



  final bool isAuthenticated = authState is AuthAuthenticated || isDemoMode;

  final bool isPublic = _isPublicRoute(state.matchedLocation);



  if (!isAuthenticated && !isPublic) return AppRoutes.login;

  if (isAuthenticated && isPublic) return AppRoutes.dashboard;

  return null;

}



// ---------------------------------------------------------------------------

// ChangeNotifier â€” puente entre Riverpod y GoRouter.refreshListenable

// ---------------------------------------------------------------------------



/// Escucha cambios en [authProvider] y notifica a GoRouter para que

/// re-evalÃºe los redirects automáticamente cuando la sesión cambia.

class AuthStateListenable extends ChangeNotifier {

  AuthStateListenable(ProviderRef<Object?> ref) {

    _subscription = ref.listen<AuthSessionState>(

      authProvider,

      (_, __) => notifyListeners(),

    );

    _demoRoleSubscription = ref.listen(

      demoRoleProvider,

      (_, __) => notifyListeners(),

    );

  }



  late final ProviderSubscription<AuthSessionState> _subscription;

  late final ProviderSubscription<dynamic> _demoRoleSubscription;



  @override

  void dispose() {

    _subscription.close();

    _demoRoleSubscription.close();

    super.dispose();

  }

}

