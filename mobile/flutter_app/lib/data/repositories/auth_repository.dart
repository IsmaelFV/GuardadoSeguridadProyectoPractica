import 'package:supabase_flutter/supabase_flutter.dart';

import 'base_repository.dart';

/// Repositorio de autenticación.
///
/// Encapsula todas las operaciones relacionadas con la identidad del usuario
/// a través de Supabase Auth. Los componentes de UI y los providers de
/// Riverpod deben depender de esta clase, nunca del cliente Supabase directamente.
class AuthRepository extends BaseRepository {
  /// Inicia sesión con email y contraseña.
  ///
  /// Devuelve el [User] autenticado o `null` si Supabase no devuelve usuario.
  /// Lanza [AuthException] si las credenciales son inválidas.
  Future<User?> signIn(String email, String password) async {
    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return response.user;
  }

  /// Registra un nuevo usuario con email y contraseña.
  ///
  /// Devuelve el [User] creado o `null`.
  /// Supabase puede requerir confirmación de email antes de activar la sesión.
  /// Lanza [AuthException] si el email ya existe o la contraseña no cumple
  /// los requisitos del proyecto.
  Future<User?> signUp(String email, String password) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
    );
    return response.user;
  }

  /// Cierra la sesión del usuario actual e invalida el JWT en Supabase.
  Future<void> signOut() {
    return client.auth.signOut();
  }

  /// Devuelve el usuario autenticado actualmente, o `null` si no hay sesión.
  User? getCurrentUser() {
    return client.auth.currentUser;
  }

  /// Stream que emite un evento [AuthState] de Supabase cada vez que cambia
  /// la sesión (login, logout, refresh de token, cambio de contraseña).
  Stream<AuthState> authStateChanges() => client.auth.onAuthStateChange;
}
