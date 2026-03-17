import 'dart:async';



import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:supabase_flutter/supabase_flutter.dart';



import '../../data/repositories/auth_repository.dart';



// ---------------------------------------------------------------------------

// Repositorio

// ---------------------------------------------------------------------------



/// Instancia Ãºnica del repositorio de autenticación.

final authRepositoryProvider = Provider<AuthRepository>(

  (Ref ref) => AuthRepository(),

);



// ---------------------------------------------------------------------------

// Estado de autenticación

// ---------------------------------------------------------------------------



/// Representa los posibles estados de sesión del usuario.

sealed class AuthSessionState {

  const AuthSessionState();

}



/// El usuario ha iniciado sesión correctamente.

final class AuthAuthenticated extends AuthSessionState {

  const AuthAuthenticated(this.user);

  final User user;

}



/// No hay sesión activa (usuario no autenticado o sesión cerrada).

final class AuthUnauthenticated extends AuthSessionState {

  const AuthUnauthenticated();

}



/// Una operación de autenticación está en curso.

final class AuthLoading extends AuthSessionState {

  const AuthLoading();

}



/// Una operación de autenticación ha fallado.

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



  /// Sincroniza el estado inicial con la sesión existente de Supabase

  /// y suscribe los cambios futuros de sesión.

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



  /// Inicia sesión con email y contraseña.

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

      state = const AuthError('Error inesperado al iniciar sesión.');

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

      // Si Supabase requiere confirmación de email, user puede ser no nulo

      // pero sin sesión activa todavía.

      state = user != null

          ? AuthAuthenticated(user)

          : const AuthUnauthenticated();

    } on AuthException catch (e) {

      state = AuthError(e.message);

    } catch (e) {

      state = AuthError('Error al registrar: $e');

    }

  }



  /// Cierra la sesión del usuario actual.

  Future<void> signOut() async {

    state = const AuthLoading();

    try {

      await _repo.signOut();

      state = const AuthUnauthenticated();

    } on AuthException catch (e) {

      state = AuthError(e.message);

    } catch (_) {

      state = const AuthError('Error inesperado al cerrar sesión.');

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



/// Provider principal de autenticación.

///

/// Los widgets escuchan este provider para reaccionar a cambios de sesión.

/// GoRouter re-evalÃºa los redirects automáticamente cuando este estado cambia.

final authProvider = StateNotifierProvider<AuthNotifier, AuthSessionState>(

  (Ref ref) => AuthNotifier(ref.watch(authRepositoryProvider)),

);



/// Acceso directo al usuario autenticado actual, o `null` si no hay sesión.

final currentAuthUserProvider = Provider<User?>((Ref ref) {

  final authState = ref.watch(authProvider);

  return authState is AuthAuthenticated ? authState.user : null;

});

