import 'package:supabase_flutter/supabase_flutter.dart';

import '../router/app_routes.dart';
import 'supabase_bootstrap.dart';

class AuthActionResult {
  const AuthActionResult({
    required this.success,
    this.message,
    this.requiresEmailConfirmation = false,
    this.redirectRoute,
    this.roleName,
  });

  final bool success;
  final String? message;
  final bool requiresEmailConfirmation;
  final String? redirectRoute;
  final String? roleName;
}

class AuthService {
  AuthService(this._supabase);

  final SupabaseClient _supabase;

  factory AuthService.fromBootstrap() {
    return AuthService(SupabaseBootstrap.client);
  }

  Future<String> resolveRedirectForCurrentUser() async {
    final User? user = _supabase.auth.currentUser;
    if (user == null) {
      return AppRoutes.login;
    }
    final _RoleRouting? roleRouting = await _resolveRoleRoutingForUser(
      userId: user.id,
    );
    return roleRouting?.route ?? AppRoutes.dashboard;
  }

  Future<AuthActionResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final AuthResponse response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final User? user = response.user ?? _supabase.auth.currentUser;
      if (user == null) {
        return const AuthActionResult(
          success: false,
          message: 'No se pudo recuperar la sesion del usuario.',
        );
      }

      final _RoleRouting? roleRouting = await _resolveRoleRoutingForUser(
        userId: user.id,
      );

      return AuthActionResult(
        success: true,
        redirectRoute: roleRouting?.route ?? AppRoutes.dashboard,
        roleName: roleRouting?.roleName,
      );
    } on AuthException catch (e) {
      return AuthActionResult(success: false, message: _mapAuthError(e));
    } on PostgrestException {
      return const AuthActionResult(
        success: false,
        message:
            'No se pudo cargar perfil/rol en la base de datos. Revisa RLS y el trigger de sincronizacion auth->public.',
      );
    } catch (_) {
      return const AuthActionResult(
        success: false,
        message: 'Error inesperado al iniciar sesion.',
      );
    }
  }

  Future<AuthActionResult> register({
    required String email,
    required String password,
    required String fullName,
    required String companyName,
  }) async {
    try {
      String? tenantId;
      try {
        final dynamic rpcResult = await _supabase.rpc(
          'create_tenant_with_roles',
          params: <String, dynamic>{'p_name': companyName},
        );
        tenantId = (rpcResult as String?)?.trim();
      } on PostgrestException {
        tenantId = null;
      }

      final AuthResponse response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: <String, dynamic>{
          'name': fullName,
          if (tenantId != null && tenantId.isNotEmpty) 'tenant_id': tenantId,
          'tenant_name': companyName,
          'default_role': 'admin_empresa',
        },
      );

      final User? user = response.user ?? _supabase.auth.currentUser;
      final Session? session = response.session;

      if (user == null) {
        return const AuthActionResult(
          success: true,
          requiresEmailConfirmation: true,
          message:
              'Cuenta creada. Revisa tu email para confirmar el acceso antes de iniciar sesion.',
        );
      }

      if (session == null) {
        return const AuthActionResult(
          success: true,
          requiresEmailConfirmation: true,
          message:
              'Cuenta creada. Revisa tu email para confirmar el acceso antes de iniciar sesion.',
        );
      }

      return const AuthActionResult(success: true);
    } on AuthException catch (e) {
      return AuthActionResult(success: false, message: _mapAuthError(e));
    } catch (_) {
      return const AuthActionResult(
        success: false,
        message: 'Error inesperado al registrar la cuenta.',
      );
    }
  }

  Future<_RoleRouting?> _resolveRoleRoutingForUser({required String userId}) async {
    final dynamic userRow = await _supabase
        .from('users')
        .select('tenant_id')
        .eq('id', userId)
        .maybeSingle();

    if (userRow == null) {
      return null;
    }

    final String? tenantId = userRow['tenant_id'] as String?;
    if (tenantId == null || tenantId.isEmpty) {
      return null;
    }

    final List<dynamic> roleRows = await _supabase
        .from('user_roles')
        .select('roles(name)')
        .eq('user_id', userId)
        .eq('tenant_id', tenantId);

    final List<String> roleNames = roleRows
        .map((dynamic row) => row['roles'])
        .whereType<Map<String, dynamic>>()
        .map((Map<String, dynamic> role) => (role['name'] as String?) ?? '')
        .map((String role) => role.trim().toLowerCase())
        .where((String role) => role.isNotEmpty)
        .toList();

    final String? primaryRole = _pickPrimaryRole(roleNames);
    if (primaryRole == null) {
      return null;
    }

    return _RoleRouting(roleName: primaryRole, route: _routeForRole(primaryRole));
  }

  String? _pickPrimaryRole(List<String> roles) {
    const List<String> priority = <String>[
      'superadmin_saas',
      'admin_empresa',
      'jefe_proyecto',
      'miembro',
      'cliente',
    ];

    for (final String role in priority) {
      if (roles.contains(role)) {
        return role;
      }
    }

    return null;
  }

  String _routeForRole(String role) {
    switch (role) {
      case 'superadmin_saas':
        return AppRoutes.dashboard;
      case 'admin_empresa':
        return AppRoutes.settingsUsersRoles;
      case 'jefe_proyecto':
        return AppRoutes.projects;
      case 'miembro':
        return AppRoutes.tasks;
      case 'cliente':
        return AppRoutes.reports;
      default:
        return AppRoutes.dashboard;
    }
  }

  Future<AuthActionResult> resetPassword({required String email}) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
      return const AuthActionResult(
        success: true,
        message: 'Se ha enviado un enlace de recuperacion a tu email.',
      );
    } on AuthException catch (e) {
      return AuthActionResult(success: false, message: _mapAuthError(e));
    } catch (_) {
      return const AuthActionResult(
        success: false,
        message: 'Error inesperado al enviar el enlace.',
      );
    }
  }

  String _mapAuthError(AuthException exception) {
    final String code = exception.statusCode ?? '';
    final String message = exception.message.toLowerCase();

    if (code == '400' || message.contains('invalid login credentials')) {
      return 'Email o contrasena incorrectos.';
    }

    if (message.contains('email not confirmed')) {
      return 'Debes confirmar tu email antes de iniciar sesion.';
    }

    if (message.contains('already registered')) {
      return 'Ese email ya esta registrado.';
    }

    if (message.contains('password')) {
      return 'La contrasena no cumple los requisitos de seguridad.';
    }

    return exception.message;
  }
}

class _RoleRouting {
  const _RoleRouting({required this.roleName, required this.route});

  final String roleName;
  final String route;
}
