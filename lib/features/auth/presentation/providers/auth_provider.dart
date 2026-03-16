import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:practicas_pm_ai/features/auth/data/repositories/auth_repository.dart';

// ---------------------------------------------------------------------------
// Repositorio
// ---------------------------------------------------------------------------

/// Instancia Ãºnica del repositorio de autenticaciÃ³n.
final authRepositoryProvider = Provider<AuthRepository>(
  (Ref ref) => AuthRepository(),
);

// ---------------------------------------------------------------------------
// Estado de autenticaciÃ³n
// ---------------------------------------------------------------------------

/// Representa los posibles estados de sesiÃ³n del usuario.
sealed class AuthSessionState {
  const AuthSessionState();
}

/// El usuario ha iniciado sesiÃ³n correctamente.
final class AuthAuthenticated extends AuthSessionState {
  const AuthAuthenticated(this.user);
  final User user;
}

/// No hay sesiÃ³n activa (usuario no autenticado o sesiÃ³n cerrada).
final class AuthUnauthenticated extends AuthSessionState {
  const AuthUnauthenticated();
}

/// Una operaciÃ³n de autenticaciÃ³n estÃ¡ en curso.
final class AuthLoading extends AuthSessionState {
  const AuthLoading();
}

/// Una operaciÃ³n de autenticaciÃ³n ha fallado.
final class AuthError extends AuthSessionState {
  const AuthError(this.message);
  final String message;
}

// ---------------------------------------------------------------------------
// Notifier
// ---------------------------------------------------------------------------

class AuthNotifier extends StateNotifier<AuthSessionState> {
  AuthNotifier(this._repo) : super(const AuthLoading()) {
    _init();
  }

  final AuthRepository _repo;
  late final StreamSubscription<Object?> _authSubscription;

  /// Sincroniza el estado inicial con la sesiÃ³n existente de Supabase
  /// y suscribe los cambios futuros de sesiÃ³n.
  void _init() {
    final currentUser = _repo.getCurrentUser();
    state = currentUser != null
        ? AuthAuthenticated(currentUser)
        : const AuthUnauthenticated();

    _authSubscription = _repo.authStateChanges().listen((event) {
      final user = (event as dynamic).session?.user as User?;
      if (!mounted) return;
      state = user != null
          ? AuthAuthenticated(user)
          : const AuthUnauthenticated();
    });
  }

  /// Inicia sesiÃ³n con email y contraseÃ±a.
  Future<void> signIn({required String email, required String password}) async {
    state = const AuthLoading();
    try {
      final user = await _repo.signIn(email, password);
      state = user != null
          ? AuthAuthenticated(user)
          : const AuthUnauthenticated();
    } on AuthException catch (e) {
      state = AuthError(e.message);
    } catch (_) {
      state = const AuthError('Error inesperado al iniciar sesiÃ³n.');
    }
  }

  /// Registra un nuevo usuario creando empresa y cuenta.
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String companyName,
  }) async {
    state = const AuthLoading();
    try {
      final user = await _repo.signUp(
        email: email,
        password: password,
        name: name,
        companyName: companyName,
      );
      // Si Supabase requiere confirmaciÃ³n de email, user puede ser no nulo
      // pero sin sesiÃ³n activa todavÃ­a.
      state = user != null
          ? AuthAuthenticated(user)
          : const AuthUnauthenticated();
    } on AuthException catch (e) {
      state = AuthError(e.message);
    } catch (e) {
      state = AuthError('Error al registrar: $e');
    }
  }

  /// Cierra la sesiÃ³n del usuario actual.
  Future<void> signOut() async {
    state = const AuthLoading();
    try {
      await _repo.signOut();
      state = const AuthUnauthenticated();
    } on AuthException catch (e) {
      state = AuthError(e.message);
    } catch (_) {
      state = const AuthError('Error inesperado al cerrar sesiÃ³n.');
    }
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}

// ---------------------------------------------------------------------------
// Providers expuestos a la UI
// ---------------------------------------------------------------------------

/// Provider principal de autenticaciÃ³n.
///
/// Los widgets escuchan este provider para reaccionar a cambios de sesiÃ³n.
/// GoRouter re-evalÃºa los redirects automÃ¡ticamente cuando este estado cambia.
final authProvider = StateNotifierProvider<AuthNotifier, AuthSessionState>(
  (Ref ref) => AuthNotifier(ref.watch(authRepositoryProvider)),
);

/// Acceso directo al usuario autenticado actual, o `null` si no hay sesiÃ³n.
final currentAuthUserProvider = Provider<User?>((Ref ref) {
  final authState = ref.watch(authProvider);
  return authState is AuthAuthenticated ? authState.user : null;
});
