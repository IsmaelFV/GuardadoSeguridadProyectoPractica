import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';



import '../providers/notification_provider.dart';

import '../../../../config/router/app_routes.dart';

import '../../../../config/theme/app_tokens.dart';

import '../../data/models/notification.dart';



/// Icono de campana con badge de notificaciones no leídas y dropdown.

///

/// Se integra en la barra superior del workspace ([_TopBar]).

/// Muestra un overlay con las Ãºltimas notificaciones al pulsar.

class NotificationBell extends ConsumerStatefulWidget {

  const NotificationBell({super.key});



  @override

  ConsumerState<NotificationBell> createState() => _NotificationBellState();

}



class _NotificationBellState extends ConsumerState<NotificationBell> {

  final LayerLink _layerLink = LayerLink();

  OverlayEntry? _overlayEntry;

  bool _isOpen = false;



  void _toggle() {

    if (_isOpen) {

      _close();

    } else {

      _open();

    }

  }



  void _open() {

    _overlayEntry = _buildOverlay();

    Overlay.of(context).insert(_overlayEntry!);

    setState(() => _isOpen = true);

  }



  void _close() {

    _overlayEntry?.remove();

    _overlayEntry = null;

    setState(() => _isOpen = false);

  }



  OverlayEntry _buildOverlay() {

    return OverlayEntry(

      builder: (BuildContext context) => Stack(

        children: <Widget>[

          // Fondo transparente para cerrar al pulsar fuera

          Positioned.fill(

            child: GestureDetector(

              onTap: _close,

              behavior: HitTestBehavior.opaque,

              child: const ColoredBox(color: Colors.transparent),

            ),

          ),

          CompositedTransformFollower(

            link: _layerLink,

            targetAnchor: Alignment.bottomRight,

            followerAnchor: Alignment.topRight,

            offset: const Offset(0, 8),

            child: Material(

              elevation: 8,

              borderRadius: AppRadius.card,

              child: _NotificationDropdown(onClose: _close),

            ),

          ),

        ],

      ),

    );

  }



  @override

  void dispose() {

    _close();

    super.dispose();

  }



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;

    final AsyncValue<int> countAsync = ref.watch(

      unreadNotificationCountProvider,

    );

    final int count = countAsync.valueOrNull ?? 0;



    return CompositedTransformTarget(

      link: _layerLink,

      child: IconButton(

        onPressed: _toggle,

        tooltip: 'Notificaciones',

        icon: Badge(

          isLabelVisible: count > 0,

          label: Text(

            count > 99 ? '99+' : count.toString(),

            style: const TextStyle(fontSize: 10),

          ),

          child: Icon(

            _isOpen

                ? Icons.notifications_rounded

                : Icons.notifications_none_rounded,

            color: count > 0 ? colors.accent : colors.textMuted,

          ),

        ),

      ),

    );

  }

}



// ---------------------------------------------------------------------------

// Dropdown con lista de notificaciones

// ---------------------------------------------------------------------------



class _NotificationDropdown extends ConsumerWidget {

  const _NotificationDropdown({required this.onClose});



  final VoidCallback onClose;



  @override

  Widget build(BuildContext context, WidgetRef ref) {

    final AppColorTokens colors = context.colors;

    final AsyncValue<List<AppNotification>> notificationsAsync =

        ref.watch(notificationsProvider);



    return Container(

      width: 360,

      constraints: const BoxConstraints(maxHeight: 420),

      decoration: BoxDecoration(

        color: colors.panel,

        borderRadius: AppRadius.card,

        border: Border.all(color: colors.stroke),

      ),

      child: Column(

        mainAxisSize: MainAxisSize.min,

        children: <Widget>[

          // Header

          Padding(

            padding: const EdgeInsets.fromLTRB(

              AppSpacing.md,

              AppSpacing.md,

              AppSpacing.sm,

              AppSpacing.sm,

            ),

            child: Row(

              children: <Widget>[

                Text(

                  'Notificaciones',

                  style: Theme.of(context).textTheme.titleSmall,

                ),

                const Spacer(),

                TextButton(

                  onPressed: () {

                    ref

                        .read(notificationControllerProvider)

                        .markAllAsRead();

                  },

                  child: Text(

                    'Marcar todas leídas',

                    style: TextStyle(fontSize: 12, color: colors.accent),

                  ),

                ),

              ],

            ),

          ),

          Divider(height: 1, color: colors.stroke),

          // Lista

          Flexible(

            child: notificationsAsync.when(

              loading: () => const Padding(

                padding: EdgeInsets.all(AppSpacing.xl),

                child: Center(child: CircularProgressIndicator()),

              ),

              error: (Object error, _) => Padding(

                padding: const EdgeInsets.all(AppSpacing.lg),

                child: Text(

                  'Error al cargar notificaciones',

                  style: TextStyle(color: colors.urgent),

                ),

              ),

              data: (List<AppNotification> notifications) {

                if (notifications.isEmpty) {

                  return Padding(

                    padding: const EdgeInsets.all(AppSpacing.xl),

                    child: Column(

                      mainAxisSize: MainAxisSize.min,

                      children: <Widget>[

                        Icon(

                          Icons.notifications_off_outlined,

                          size: 40,

                          color: colors.textMuted,

                        ),

                        const SizedBox(height: AppSpacing.sm),

                        Text(

                          'Sin notificaciones',

                          style: TextStyle(color: colors.textMuted),

                        ),

                      ],

                    ),

                  );

                }

                return ListView.separated(

                  shrinkWrap: true,

                  padding: EdgeInsets.zero,

                  itemCount: notifications.length,

                  separatorBuilder: (_, __) =>

                      Divider(height: 1, color: colors.stroke),

                  itemBuilder: (BuildContext context, int index) {

                    return _NotificationTile(

                      notification: notifications[index],

                      onClose: onClose,

                    );

                  },

                );

              },

            ),

          ),

          // Footer â€” ir a página completa

          Divider(height: 1, color: colors.stroke),

          InkWell(

            onTap: () {

              onClose();

              context.go(AppRoutes.notifications);

            },

            borderRadius: const BorderRadius.only(

              bottomLeft: Radius.circular(6),

              bottomRight: Radius.circular(6),

            ),

            child: Padding(

              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),

              child: Center(

                child: Text(

                  'Ver todas las notificaciones',

                  style: TextStyle(

                    fontSize: 12,

                    color: colors.accent,

                    fontWeight: FontWeight.w600,

                  ),

                ),

              ),

            ),

          ),

        ],

      ),

    );

  }

}



// ---------------------------------------------------------------------------

// Tile individual de notificación

// ---------------------------------------------------------------------------



class _NotificationTile extends ConsumerWidget {

  const _NotificationTile({

    required this.notification,

    required this.onClose,

  });



  final AppNotification notification;

  final VoidCallback onClose;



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

          vertical: AppSpacing.sm,

        ),

        child: Row(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: <Widget>[

            Container(

              padding: const EdgeInsets.all(AppSpacing.xs),

              decoration: BoxDecoration(

                color: (unread ? colors.accent : colors.textMuted)

                    .withOpacity(0.12),

                borderRadius: AppRadius.pill,

              ),

              child: Icon(

                _iconForType(notification.type),

                size: 18,

                color: unread ? colors.accent : colors.textMuted,

              ),

            ),

            const SizedBox(width: AppSpacing.sm),

            Expanded(

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: <Widget>[

                  Text(

                    notification.title,

                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(

                          fontWeight: unread ? FontWeight.w600 : null,

                          color: colors.textPrimary,

                        ),

                    maxLines: 1,

                    overflow: TextOverflow.ellipsis,

                  ),

                  const SizedBox(height: 2),

                  Text(

                    notification.message,

                    style: Theme.of(context).textTheme.bodySmall?.copyWith(

                          color: colors.textMuted,

                        ),

                    maxLines: 2,

                    overflow: TextOverflow.ellipsis,

                  ),

                  const SizedBox(height: 4),

                  Text(

                    _timeAgo(notification.createdAt),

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

                padding: const EdgeInsets.only(top: 6),

                child: Container(

                  width: 8,

                  height: 8,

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



  /// Calcula un texto relativo simple para la fecha.

  String _timeAgo(DateTime date) {

    final Duration diff = DateTime.now().difference(date);

    if (diff.inMinutes < 1) return 'Ahora';

    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes}m';

    if (diff.inHours < 24) return 'Hace ${diff.inHours}h';

    if (diff.inDays < 7) return 'Hace ${diff.inDays}d';

    return 'Hace ${diff.inDays ~/ 7}sem';

  }

}

