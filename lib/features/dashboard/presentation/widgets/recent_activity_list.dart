import 'package:flutter/material.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../data/repositories/dashboard_repository.dart';

/// Lista vertical que muestra los elementos de actividad reciente
/// del workspace (Ãºltimas entradas de tiempo registradas).
class RecentActivityList extends StatelessWidget {
  const RecentActivityList({required this.activities, super.key});

  final List<RecentActivity> activities;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.panel,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.history_rounded,
                  size: 18,
                  color: colors.textMuted,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Actividad reciente',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(color: colors.textPrimary),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (activities.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Center(
                child: Text(
                  'Sin actividad registrada',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: colors.textMuted),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activities.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (BuildContext context, int index) =>
                  _ActivityTile(activity: activities[index]),
            ),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity});

  final RecentActivity activity;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;
    final bool isTimer = activity.source == 'timer';

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: (isTimer ? colors.progress : colors.done).withOpacity(0.12),
              borderRadius: AppRadius.pill,
            ),
            child: Icon(
              isTimer ? Icons.timer_rounded : Icons.edit_note_rounded,
              size: 16,
              color: isTimer ? colors.progress : colors.done,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  activity.note ?? activity.sourceLabel,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: colors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  _formatRelativeDate(activity.createdAt),
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: colors.textSoft),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: colors.accentBackground,
              borderRadius: AppRadius.pill,
            ),
            child: Text(
              activity.formattedDuration,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: colors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  String _formatRelativeDate(DateTime date) {
    final Duration diff = DateTime.now().toUtc().difference(date);

    if (diff.inMinutes < 1) return 'Ahora';
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Hace ${diff.inHours} h';
    if (diff.inDays < 7) return 'Hace ${diff.inDays} d';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
