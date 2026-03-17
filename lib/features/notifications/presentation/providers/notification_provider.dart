import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:supabase_flutter/supabase_flutter.dart';



import '../../data/repositories/notification_repository.dart';

import '../../data/models/notification.dart';

import '../../../auth/presentation/providers/auth_provider.dart';

import '../../../auth/presentation/providers/tenant_provider.dart';



// ---------------------------------------------------------------------------

// Repositorio

// ---------------------------------------------------------------------------



/// Instancia Ãºnica del repositorio de notificaciones.

final notificationRepositoryProvider = Provider<NotificationRepository>(

  (Ref ref) => NotificationRepository(),

);



// ---------------------------------------------------------------------------

// Provider de notificaciones (reactivo al tenant y usuario activos)

// ---------------------------------------------------------------------------



/// Lista de notificaciones del usuario en el workspace activo.

///

/// Observa [currentTenantProvider] y [currentAuthUserProvider] para

/// invalidarse automáticamente cuando cambian.

final notificationsProvider =

    FutureProvider.autoDispose<List<AppNotification>>(

  (ref) async {

    final tenant = ref.watch(currentTenantProvider);

    final User? user = ref.watch(currentAuthUserProvider);

    if (tenant == null || user == null) return <AppNotification>[];



    return ref.read(notificationRepositoryProvider).getNotifications(

          tenantId: tenant.id,

          userId: user.id,

        );

  },

);



// ---------------------------------------------------------------------------

// Provider de conteo de no leídas

// ---------------------------------------------------------------------------



/// NÃºmero de notificaciones no leídas del usuario.

final unreadNotificationCountProvider = FutureProvider.autoDispose<int>(

  (ref) async {

    final tenant = ref.watch(currentTenantProvider);

    final User? user = ref.watch(currentAuthUserProvider);

    if (tenant == null || user == null) return 0;



    return ref.read(notificationRepositoryProvider).getUnreadCount(

          tenantId: tenant.id,

          userId: user.id,

        );

  },

);



// ---------------------------------------------------------------------------

// Controlador de mutaciones

// ---------------------------------------------------------------------------



/// Controlador para acciones sobre notificaciones (marcar leída, etc.).

///

/// Invalida [notificationsProvider] y [unreadNotificationCountProvider]

/// tras cada operación para refrescar la UI.

final notificationControllerProvider =

    Provider<NotificationController>((Ref ref) {

  return NotificationController(ref);

});



class NotificationController {

  NotificationController(this._ref);



  final Ref _ref;



  /// Marca una notificación individual como leída.

  Future<void> markAsRead(String notificationId) async {

    await _ref.read(notificationRepositoryProvider).markAsRead(notificationId);

    _ref.invalidate(notificationsProvider);

    _ref.invalidate(unreadNotificationCountProvider);

  }



  /// Marca todas las notificaciones no leídas como leídas.

  Future<void> markAllAsRead() async {

    final tenant = _ref.read(currentTenantProvider);

    final User? user = _ref.read(currentAuthUserProvider);

    if (tenant == null || user == null) return;



    await _ref.read(notificationRepositoryProvider).markAllAsRead(

          tenantId: tenant.id,

          userId: user.id,

        );

    _ref.invalidate(notificationsProvider);

    _ref.invalidate(unreadNotificationCountProvider);

  }

}

