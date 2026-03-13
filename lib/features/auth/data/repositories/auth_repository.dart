import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:practicas_pm_ai/shared/services/base_repository.dart';

/// Repositorio de autenticaciÃ³n.
///
/// Encapsula todas las operaciones relacionadas con la identidad del usuario
/// a travÃ©s de Supabase Auth. Los componentes de UI y los providers de
/// Riverpod deben depender de esta clase, nunca del cliente Supabase directamente.
class AuthRepository extends BaseRepository {
  /// Inicia sesiÃ³n con email y contraseÃ±a.
  ///
  /// Devuelve el [User] autenticado o `null` si Supabase no devuelve usuario.
  /// Lanza [AuthException] si las credenciales son invÃ¡lidas.
  Future<User?> signIn(String email, String password) async {
    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return response.user;
  }

  /// Registra un nuevo usuario con email y contraseÃ±a.
  ///
  /// Devuelve el [User] creado o `null`.
  /// Supabase puede requerir confirmaciÃ³n de email antes de activar la sesiÃ³n.
  /// Lanza [AuthException] si el email ya existe o la contraseÃ±a no cumple
  /// los requisitos del proyecto.
  Future<User?> signUp(String email, String password) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
    );
    return response.user;
  }

  /// Cierra la sesiÃ³n del usuario actual e invalida el JWT en Supabase.
  Future<void> signOut() {
    return client.auth.signOut();
  }

  /// Devuelve el usuario autenticado actualmente, o `null` si no hay sesiÃ³n.
  User? getCurrentUser() {
    return client.auth.currentUser;
  }

  /// Stream que emite un evento [AuthState] de Supabase cada vez que cambia
  /// la sesiÃ³n (login, logout, refresh de token, cambio de contraseÃ±a).
  Stream<AuthState> authStateChanges() => client.auth.onAuthStateChange;
}
