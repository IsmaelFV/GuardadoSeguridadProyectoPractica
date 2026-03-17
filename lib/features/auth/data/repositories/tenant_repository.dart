import 'package:shared_preferences/shared_preferences.dart';



import '../models/tenant.dart';

import '../../../../shared/services/base_repository.dart';



/// Clave bajo la que se persiste el tenantId seleccionado.

const _kSelectedTenantKey = 'selected_tenant_id';



/// Repositorio que gestiona la lista de tenants del usuario y

/// la persistencia local del tenant activo.

///

/// Las consultas a Supabase asumen que las RLS policies limitan

/// automáticamente los resultados al usuario autenticado.

class TenantRepository extends BaseRepository {

  /// Devuelve todos los tenants a los que pertenece el usuario autenticado.

  ///

  /// La consulta hace un join entre `user_roles`, `roles` y `tenants`

  /// para obtener el rol del usuario dentro de cada tenant.

  Future<List<Tenant>> getUserTenants() async {

    final String userId = client.auth.currentUser!.id;



    // Obtiene los tenant_id del usuario y luego los datos completos

    final List<dynamic> rows = await client

        .from('users')

        .select('tenant_id, tenants(id, name, created_at)')

        .eq('id', userId);



    if (rows.isEmpty) return <Tenant>[];



    final List<Tenant> tenants = <Tenant>[];

    for (final dynamic row in rows) {

      final Map<String, dynamic> tenantData =

          row['tenants'] as Map<String, dynamic>;



      // Busca el rol del usuario en este tenant

      final List<dynamic> roleRows = await client

          .from('user_roles')

          .select('roles(name)')

          .eq('user_id', userId)

          .eq('tenant_id', tenantData['id'] as String)

          .limit(1);



      final String roleName = roleRows.isNotEmpty

          ? ((roleRows.first['roles'] as Map<String, dynamic>)['name']

                  as String? ??

              'member')

          : 'member';



      tenants.add(

        Tenant.fromMap(<String, dynamic>{

          'id': tenantData['id'],

          'name': tenantData['name'],

          'created_at': tenantData['created_at'],

          'role_name': roleName,

        }),

      );

    }



    return tenants;

  }



  /// Devuelve el tenant actualmente seleccionado leyendo el ID

  /// persistido en SharedPreferences y buscándolo en Supabase.

  ///

  /// Retorna `null` si no hay preferencia guardada o si el tenant

  /// ya no existe / el usuario perdió acceso.

  Future<Tenant?> getCurrentTenant() async {

    final String? savedId = await _loadSelectedTenantId();

    if (savedId == null) return null;



    final String userId = client.auth.currentUser!.id;



    final List<dynamic> rows = await client

        .from('users')

        .select('tenant_id, tenants(id, name, created_at)')

        .eq('id', userId)

        .eq('tenant_id', savedId)

        .limit(1);



    if (rows.isEmpty) {

      // El tenant guardado ya no es válido â€” limpiar preferencia

      await _clearSelectedTenantId();

      return null;

    }



    final Map<String, dynamic> tenantData =

        rows.first['tenants'] as Map<String, dynamic>;



    final List<dynamic> roleRows = await client

        .from('user_roles')

        .select('roles(name)')

        .eq('user_id', userId)

        .eq('tenant_id', savedId)

        .limit(1);



    final String roleName = roleRows.isNotEmpty

        ? ((roleRows.first['roles'] as Map<String, dynamic>)['name']

                as String? ??

            'member')

        : 'member';



    return Tenant.fromMap(<String, dynamic>{

      'id': tenantData['id'],

      'name': tenantData['name'],

      'created_at': tenantData['created_at'],

      'role_name': roleName,

    });

  }



  /// Persiste el [tenantId] seleccionado en SharedPreferences.

  Future<void> setCurrentTenant(String tenantId) async {

    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setString(_kSelectedTenantKey, tenantId);

  }



  // ---------------------------------------------------------------------------

  // Helpers privados

  // ---------------------------------------------------------------------------



  Future<String?> _loadSelectedTenantId() async {

    final SharedPreferences prefs = await SharedPreferences.getInstance();

    return prefs.getString(_kSelectedTenantKey);

  }



  Future<void> _clearSelectedTenantId() async {

    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.remove(_kSelectedTenantKey);

  }

}

