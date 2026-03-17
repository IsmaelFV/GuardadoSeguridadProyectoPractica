import 'package:supabase_flutter/supabase_flutter.dart';



import '../../../../shared/services/base_repository.dart';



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



  /// Registra un nuevo usuario creando primero el tenant (empresa)

  /// y luego la cuenta en Supabase Auth con metadata para el trigger.

  ///

  /// El trigger `handle_new_auth_user` se encarga de insertar en

  /// `public.users` y asignar el rol `admin_empresa` al primer usuario.

  Future<User?> signUp({

    required String email,

    required String password,

    required String name,

    required String companyName,

  }) async {

    // 1. Crear tenant via funcin SECURITY DEFINER (bypasa RLS).

    //    Los roles base se crean automticamente por el trigger seed_default_roles.

    final response = await client.rpc(

      'create_tenant_with_roles',

      params: {'p_name': companyName},

    );

    final String tenantId = response as String;



    // 2. Registrar usuario con metadata (el trigger asigna admin_empresa)

    final authResponse = await client.auth.signUp(

      email: email,

      password: password,

      data: {'name': name, 'tenant_id': tenantId},

    );

    return authResponse.user;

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

