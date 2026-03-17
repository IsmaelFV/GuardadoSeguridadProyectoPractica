import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../providers/notification_provider.dart';

import '../../../../config/theme/app_tokens.dart';

import '../../data/models/notification.dart';



/// Página completa de notificaciones del workspace.

///

/// Muestra la lista de todas las notificaciones con opción de

/// marcar individualmente o todas como leídas.

class NotificationsPage extends ConsumerWidget {

  const NotificationsPage({super.key});



  @override

  Widget build(BuildContext context, WidgetRef ref) {

    final AppColorTokens colors = context.colors;

    final AsyncValue<List<AppNotification>> notificationsAsync =

        ref.watch(notificationsProvider);



    return Padding(

      padding: const EdgeInsets.all(AppSpacing.lg),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: <Widget>[

          // Header

          Row(

            children: <Widget>[

              Icon(Icons.notifications_rounded, color: colors.accent),

              const SizedBox(width: AppSpacing.sm),

              Text(

                'Notificaciones',

                style: Theme.of(context)

                    .textTheme

                    .headlineSmall

                    ?.copyWith(color: colors.textPrimary),

              ),

              const Spacer(),

              TextButton.icon(

                onPressed: () {

                  ref.read(notificationControllerProvider).markAllAsRead();

                },

                icon: Icon(Icons.done_all_rounded, size: 18, color: colors.accent),

                label: Text(

                  'Marcar todas leídas',

                  style: TextStyle(color: colors.accent),

                ),

              ),

            ],

          ),

          const SizedBox(height: AppSpacing.md),

          // Lista

          Expanded(

            child: notificationsAsync.when(

              loading: () =>

                  const Center(child: CircularProgressIndicator()),

              error: (Object error, _) => Center(

                child: Text(

                  'Error al cargar notificaciones',

                  style: TextStyle(color: colors.urgent),

                ),

              ),

              data: (List<AppNotification> notifications) {

                if (notifications.isEmpty) {

                  return Center(

                    child: Column(

                      mainAxisSize: MainAxisSize.min,

                      children: <Widget>[

                        Icon(

                          Icons.notifications_off_outlined,

                          size: 56,

                          color: colors.textMuted,

                        ),

                        const SizedBox(height: AppSpacing.md),

                        Text(

                          'No hay notificaciones',

                          style: Theme.of(context)

                              .textTheme

                              .titleMedium

                              ?.copyWith(color: colors.textMuted),

                        ),

                      ],

                    ),

                  );

                }

                return ListView.separated(

                  itemCount: notifications.length,

                  separatorBuilder: (_, __) =>

                      Divider(height: 1, color: colors.stroke),

                  itemBuilder: (BuildContext context, int index) {

                    return _NotificationListItem(

                      notification: notifications[index],

                    );

                  },

                );

              },

            ),

          ),

        ],

      ),

    );

  }

}



// ---------------------------------------------------------------------------

// Item de la lista completa

// ---------------------------------------------------------------------------



class _NotificationListItem extends ConsumerWidget {

  const _NotificationListItem({required this.notification});



  final AppNotification notification;



  IconData _iconForType(String type) {

    switch (type) {

      case 'task_assigned':

        return Icons.assignment_rounded;

      case 'comment_added':

        return Icons.comment_rounded;

      case 'milestone_reached':

        return Icons.flag_rounded;

      case 'project_update':

        return Icons.folder_rounded;

      case 'time_reminder':

        return Icons.schedule_rounded;

      default:

        return Icons.notifications_rounded;

    }

  }



  @override

  Widget build(BuildContext context, WidgetRef ref) {

    final AppColorTokens colors = context.colors;

    final bool unread = !notification.isRead;



    return InkWell(

      onTap: () {

        if (unread) {

          ref

              .read(notificationControllerProvider)

              .markAsRead(notification.id);

        }

      },

      child: Container(

        color: unread ? colors.accent.withOpacity(0.05) : Colors.transparent,

        padding: const EdgeInsets.symmetric(

          horizontal: AppSpacing.md,

          vertical: AppSpacing.md,

        ),

        child: Row(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: <Widget>[

            Container(

              padding: const EdgeInsets.all(AppSpacing.sm),

              decoration: BoxDecoration(

                color: (unread ? colors.accent : colors.textMuted)

                    .withOpacity(0.12),

                borderRadius: AppRadius.pill,

              ),

              child: Icon(

                _iconForType(notification.type),

                size: 22,

                color: unread ? colors.accent : colors.textMuted,

              ),

            ),

            const SizedBox(width: AppSpacing.md),

            Expanded(

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: <Widget>[

                  Row(

                    children: <Widget>[

                      Expanded(

                        child: Text(

                          notification.title,

                          style: Theme.of(context)

                              .textTheme

                              .bodyLarge

                              ?.copyWith(

                                fontWeight:

                                    unread ? FontWeight.w600 : null,

                                color: colors.textPrimary,

                              ),

                          maxLines: 1,

                          overflow: TextOverflow.ellipsis,

                        ),

                      ),

                      const SizedBox(width: AppSpacing.sm),

                      Text(

                        notification.typeLabel,

                        style: Theme.of(context)

                            .textTheme

                            .labelSmall

                            ?.copyWith(color: colors.textSoft),

                      ),

                    ],

                  ),

                  const SizedBox(height: 4),

                  Text(

                    notification.message,

                    style: Theme.of(context)

                        .textTheme

                        .bodyMedium

                        ?.copyWith(color: colors.textMuted),

                    maxLines: 2,

                    overflow: TextOverflow.ellipsis,

                  ),

                  const SizedBox(height: 6),

                  Text(

                    _formatDate(notification.createdAt),

                    style: TextStyle(

                      fontSize: 11,

                      color: colors.textSoft,

                    ),

                  ),

                ],

              ),

            ),

            if (unread)

              Padding(

                padding: const EdgeInsets.only(top: 8, left: 8),

                child: Container(

                  width: 10,

                  height: 10,

                  decoration: BoxDecoration(

                    color: colors.accent,

                    shape: BoxShape.circle,

                  ),

                ),

              ),

          ],

        ),

      ),

    );

  }



  String _formatDate(DateTime date) {

    final Duration diff = DateTime.now().difference(date);

    if (diff.inMinutes < 1) return 'Ahora';

    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';

    if (diff.inHours < 24) return 'Hace ${diff.inHours}h';

    if (diff.inDays < 7) return 'Hace ${diff.inDays} día${diff.inDays > 1 ? 's' : ''}';

    return '${date.day}/${date.month}/${date.year}';

  }

}

