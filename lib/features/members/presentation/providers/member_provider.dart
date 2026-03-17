import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../../data/repositories/member_repository.dart';

import '../../data/models/member.dart';

import '../../../auth/presentation/providers/tenant_provider.dart';



// ---------------------------------------------------------------------------

// Repositorio

// ---------------------------------------------------------------------------



/// Instancia Ãºnica del repositorio de miembros.

final memberRepositoryProvider = Provider<MemberRepository>(

  (Ref ref) => MemberRepository(),

);



// ---------------------------------------------------------------------------

// Provider de lista de miembros (reactivo al tenant activo)

// ---------------------------------------------------------------------------



/// Lista de miembros del workspace activo.

///

/// Observa [currentTenantProvider] y se invalida automáticamente cuando

/// el usuario cambia de workspace.

final membersProvider = FutureProvider.autoDispose<List<Member>>(

  (ref) async {

    final tenant = ref.watch(currentTenantProvider);

    if (tenant == null) return <Member>[];



    return ref.read(memberRepositoryProvider).getMembers(tenant.id);

  },

);



// ---------------------------------------------------------------------------

// Controlador de mutaciones

// ---------------------------------------------------------------------------



/// Controlador para acciones sobre miembros del workspace.

///

/// Invalida [membersProvider] tras cada operación para refrescar la UI.

final memberControllerProvider = Provider<MemberController>((Ref ref) {

  return MemberController(ref);

});



class MemberController {

  MemberController(this._ref);



  final Ref _ref;



  /// Invita a un nuevo miembro por email.

  Future<void> inviteMember({

    required String email,

    String name = '',

  }) async {

    final tenant = _ref.read(currentTenantProvider);

    if (tenant == null) return;



    await _ref.read(memberRepositoryProvider).inviteMember(

          tenantId: tenant.id,

          email: email,

          name: name,

        );

    _ref.invalidate(membersProvider);

  }



  /// Elimina un miembro del workspace.

  Future<void> removeMember(String userId) async {

    final tenant = _ref.read(currentTenantProvider);

    if (tenant == null) return;



    await _ref.read(memberRepositoryProvider).removeMember(

          tenantId: tenant.id,

          userId: userId,

        );

    _ref.invalidate(membersProvider);

  }



  /// Cambia el rol de un miembro.

  Future<void> changeRole({

    required String userId,

    required String newRole,

  }) async {

    final tenant = _ref.read(currentTenantProvider);

    if (tenant == null) return;



    await _ref.read(memberRepositoryProvider).changeRole(

          tenantId: tenant.id,

          userId: userId,

          newRole: newRole,

        );

    _ref.invalidate(membersProvider);

  }

}

