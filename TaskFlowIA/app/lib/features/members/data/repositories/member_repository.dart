import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/member.dart';
import '../../../../config/constants/env.dart';
import '../../../../shared/services/base_repository.dart';

/// Repositorio para la gestión de miembros del workspace.

///

/// Opera sobre las tablas `users`, `roles` y `user_roles`, filtrando

/// siempre por `tenant_id` para aislamiento multi-tenant.

class MemberRepository extends BaseRepository {
  /// Devuelve todos los miembros del tenant con su rol asignado.

  Future<List<Member>> getMembers(String tenantId) async {
    // 1. Obtener usuarios del tenant

    final List<dynamic> userRows = await client
        .from('users')
        .select('id, tenant_id, name, email, status, created_at')
        .eq('tenant_id', tenantId)
        .order('name');

    // 2. Obtener roles del tenant

    final List<dynamic> roleRows =
        await client.from('roles').select('id, name').eq('tenant_id', tenantId);

    final Map<String, String> roleNames = <String, String>{};

    for (final dynamic row in roleRows) {
      final Map<String, dynamic> map = row as Map<String, dynamic>;

      roleNames[map['id'] as String] = map['name'] as String;
    }

    // 3. Obtener asignaciones user_roles del tenant

    final List<dynamic> userRoleRows = await client
        .from('user_roles')
        .select('user_id, role_id')
        .eq('tenant_id', tenantId);

    final Map<String, String> userRoleMap = <String, String>{};

    for (final dynamic row in userRoleRows) {
      final Map<String, dynamic> map = row as Map<String, dynamic>;

      final String userId = map['user_id'] as String;

      final String roleId = map['role_id'] as String;

      userRoleMap[userId] = roleNames[roleId] ?? 'member';
    }

    // 4. Combinar en miembros

    return userRows.map((dynamic r) {
      final Map<String, dynamic> map = r as Map<String, dynamic>;

      final String userId = map['id'] as String;

      map['role'] = userRoleMap[userId] ?? 'member';

      return Member.fromMap(map);
    }).toList();
  }

  /// Invita a un nuevo miembro al workspace por email.
  ///
  /// Llama a la Edge Function `invite-member` que usa `service_role`
  /// para crear el usuario en auth y enviar el email de invitación.
  Future<void> inviteMember({
    required String tenantId,
    required String email,
    String role = 'miembro',
  }) async {
    final String baseUrl = Env.supabaseUrl;
    final String? accessToken = client.auth.currentSession?.accessToken;

    if (accessToken == null) {
      throw Exception('No hay sesión activa');
    }

    final Uri uri = Uri.parse('$baseUrl/functions/v1/invite-member');

    final http.Response response = await http.post(
      uri,
      headers: <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode(<String, String>{
        'email': email,
        'role': role,
        'tenantId': tenantId,
      }),
    );

    if (response.statusCode != 200) {
      final Map<String, dynamic> body =
          jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(body['error'] ?? 'Error al invitar miembro');
    }
  }

  /// Elimina un miembro del workspace.

  ///

  /// Borra sus asignaciones de rol y luego su registro de usuario.

  Future<void> removeMember({
    required String tenantId,
    required String userId,
  }) async {
    // 1. Eliminar asignaciones de roles

    await client
        .from('user_roles')
        .delete()
        .eq('tenant_id', tenantId)
        .eq('user_id', userId);

    // 2. Eliminar usuario del tenant

    await client
        .from('users')
        .delete()
        .eq('id', userId)
        .eq('tenant_id', tenantId);
  }

  /// Cambia el rol de un miembro dentro del workspace.

  Future<void> changeRole({
    required String tenantId,
    required String userId,
    required String newRole,
  }) async {
    // 1. Obtener (o crear) el rol destino

    final String roleId = await _getOrCreateRole(tenantId, newRole);

    // 2. Eliminar asignaciones previas del usuario en el tenant

    await client
        .from('user_roles')
        .delete()
        .eq('tenant_id', tenantId)
        .eq('user_id', userId);

    // 3. Asignar nuevo rol

    await client.from('user_roles').insert(<String, dynamic>{
      'user_id': userId,
      'role_id': roleId,
      'tenant_id': tenantId,
    });
  }

  // â”€â”€ Helpers internos â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  /// Busca un rol por nombre en el tenant, o lo crea si no existe.

  Future<String> _getOrCreateRole(String tenantId, String roleName) async {
    final List<dynamic> rows = await client
        .from('roles')
        .select('id')
        .eq('tenant_id', tenantId)
        .eq('name', roleName)
        .limit(1);

    if (rows.isNotEmpty) {
      return (rows.first as Map<String, dynamic>)['id'] as String;
    }

    final List<dynamic> inserted =
        await client.from('roles').insert(<String, dynamic>{
      'tenant_id': tenantId,
      'name': roleName,
    }).select('id');

    return (inserted.first as Map<String, dynamic>)['id'] as String;
  }
}
