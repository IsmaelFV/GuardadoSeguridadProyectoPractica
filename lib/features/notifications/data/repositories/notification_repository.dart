import '../models/notification.dart';

import '../../../../shared/services/base_repository.dart';



/// Repositorio que gestiona las notificaciones del usuario.

///

/// Opera sobre la tabla `notifications` y aplica filtro por `tenant_id`

/// y `user_id` para garantizar aislamiento multi-tenant y privacidad.

class NotificationRepository extends BaseRepository {

  /// Devuelve las notificaciones del usuario en el tenant activo,

  /// ordenadas de más recientes a más antiguas.

  Future<List<AppNotification>> getNotifications({

    required String tenantId,

    required String userId,

    int limit = 50,

  }) async {

    final List<dynamic> rows = await client

        .from('notifications')

        .select()

        .eq('tenant_id', tenantId)

        .eq('user_id', userId)

        .order('created_at', ascending: false)

        .limit(limit);



    return rows

        .map((dynamic r) =>

            AppNotification.fromMap(r as Map<String, dynamic>))

        .toList();

  }



  /// Devuelve el nÃºmero de notificaciones no leídas del usuario.

  Future<int> getUnreadCount({

    required String tenantId,

    required String userId,

  }) async {

    final List<dynamic> rows = await client

        .from('notifications')

        .select('id')

        .eq('tenant_id', tenantId)

        .eq('user_id', userId)

        .isFilter('read_at', null);



    return rows.length;

  }



  /// Marca una notificación como leída estableciendo `read_at`.

  Future<void> markAsRead(String notificationId) async {

    await client

        .from('notifications')

        .update(<String, dynamic>{'read_at': DateTime.now().toIso8601String()})

        .eq('id', notificationId);

  }



  /// Marca todas las notificaciones no leídas del usuario como leídas.

  Future<void> markAllAsRead({

    required String tenantId,

    required String userId,

  }) async {

    await client

        .from('notifications')

        .update(<String, dynamic>{'read_at': DateTime.now().toIso8601String()})

        .eq('tenant_id', tenantId)

        .eq('user_id', userId)

        .isFilter('read_at', null);

  }

}

