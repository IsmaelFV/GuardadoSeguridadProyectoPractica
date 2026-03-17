import '../models/member.dart';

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

    final List<dynamic> roleRows = await client

        .from('roles')

        .select('id, name')

        .eq('tenant_id', tenantId);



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

  /// Crea un registro en `users` con estado 'invited' y le asigna

  /// el rol 'member' por defecto.

  Future<void> inviteMember({

    required String tenantId,

    required String email,

    String name = '',

  }) async {

    // 1. Insertar usuario con estado invitado

    final List<dynamic> inserted = await client

        .from('users')

        .insert(<String, dynamic>{

          'id': _generateUuid(),

          'tenant_id': tenantId,

          'name': name.isEmpty ? email.split('@').first : name,

          'email': email,

          'status': 'invited',

        })

        .select('id');



    final String newUserId =

        (inserted.first as Map<String, dynamic>)['id'] as String;



    // 2. Buscar o crear rol 'member' en el tenant

    final String roleId = await _getOrCreateRole(tenantId, 'member');



    // 3. Asignar rol

    await client.from('user_roles').insert(<String, dynamic>{

      'user_id': newUserId,

      'role_id': roleId,

      'tenant_id': tenantId,

    });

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



    final List<dynamic> inserted = await client

        .from('roles')

        .insert(<String, dynamic>{

          'tenant_id': tenantId,

          'name': roleName,

        })

        .select('id');



    return (inserted.first as Map<String, dynamic>)['id'] as String;

  }



  /// Genera un UUID v4 utilizando la extensión de Supabase.

  String _generateUuid() {

    // Generación local simple â€” Supabase usará uuid_generate_v4() si

    // el campo tiene default, pero necesitamos el ID para la asignación

    // de roles inmediata.

    final List<int> bytes = List<int>.generate(

      16,

      (_) => DateTime.now().microsecondsSinceEpoch % 256,

    );

    bytes[6] = (bytes[6] & 0x0f) | 0x40;

    bytes[8] = (bytes[8] & 0x3f) | 0x80;



    String hex(int byte) => byte.toRadixString(16).padLeft(2, '0');

    return '${bytes.sublist(0, 4).map(hex).join()}-'

        '${bytes.sublist(4, 6).map(hex).join()}-'

        '${bytes.sublist(6, 8).map(hex).join()}-'

        '${bytes.sublist(8, 10).map(hex).join()}-'

        '${bytes.sublist(10, 16).map(hex).join()}';

  }

}

