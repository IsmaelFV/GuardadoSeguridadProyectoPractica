import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/mock_models.dart';
import '../../config/theme/app_tokens.dart';

bool isDesktopWidth(double width) => width >= AppBreakpoints.desktop;
bool isTabletWidth(double width) =>
    width >= AppBreakpoints.mobile && width < AppBreakpoints.desktop;

void showFeatureSnackBar(BuildContext context, String message) {
  final AppColorTokens colors = context.colors;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.panel,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: colors.stroke),
        ),
      ),
    );
}

void handleAction(BuildContext context, ActionModel action) {
  if (action.route != null) {
    context.go(action.route!);
    return;
  }

  showFeatureSnackBar(context, action.message);
}

void handleRouteOrMessage(BuildContext context, String? route, String message) {
  if (route != null) {
    context.go(route);
    return;
  }

  showFeatureSnackBar(context, message);
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.tone,
    this.backgroundColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final AppTone? tone;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;
    final Color accentColor = tone == null
        ? colors.stroke
        : toneColor(colors, tone!);
    final double accentWidth = tone == null ? 1 : 2;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.panel,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.stroke),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.card,
        child: Stack(
          children: <Widget>[
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: accentWidth,
              child: ColoredBox(color: accentColor),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

class ToneChip extends StatelessWidget {
  const ToneChip({required this.label, this.tone = AppTone.mint, super.key});

  final String label;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;
    final Color borderColor = toneColor(colors, tone);
    final Color labelColor = tone == AppTone.slate
        ? colors.textMuted
        : borderColor;
    final Color fillColor = tone == AppTone.slate
        ? colors.panelElevated
        : toneSurface(colors, tone);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: AppRadius.pill,
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: labelColor),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    required this.subtitle,
    this.trailing,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                subtitle.toUpperCase(),
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(title, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class WorkspaceHero extends StatelessWidget {
  const WorkspaceHero({required this.data, super.key});

  final WorkspacePageData data;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ToneChip(label: data.eyebrow, tone: AppTone.slate),
          const SizedBox(height: AppSpacing.lg),
          Text(data.title, style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(data.description, style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          Text(data.heroLabel.toUpperCase(), style: textTheme.labelMedium),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: <Widget>[
              _ActionButton(action: data.primaryAction),
              _ActionButton(action: data.secondaryAction),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.action});

  final ActionModel action;

  @override
  Widget build(BuildContext context) {
    if (action.isPrimary) {
      return ElevatedButton.icon(
        onPressed: () => handleAction(context, action),
        icon: Icon(action.icon, size: 18),
        label: Text(action.label.toUpperCase()),
      );
    }

    return OutlinedButton.icon(
      onPressed: () => handleAction(context, action),
      icon: Icon(action.icon, size: 18),
      label: Text(action.label.toUpperCase()),
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({required this.metric, super.key});

  final StatMetric metric;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;
    final Color color = toneColor(colors, metric.tone);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            metric.title.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            metric.value,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: color),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(metric.delta, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(metric.footnote, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class CollectionPanel extends StatelessWidget {
  const CollectionPanel({
    required this.title,
    required this.subtitle,
    required this.items,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<CollectionItem> items;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(title: title, subtitle: subtitle),
          const SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool stacked = constraints.maxWidth < 700;
              return Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: items
                    .map(
                      (CollectionItem item) => SizedBox(
                        width: stacked
                            ? constraints.maxWidth
                            : (constraints.maxWidth - AppSpacing.md) / 2,
                        child: _CollectionTile(item: item),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CollectionTile extends StatelessWidget {
  const _CollectionTile({required this.item});

  final CollectionItem item;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.panelElevated,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.backgroundSoft,
                  borderRadius: AppRadius.card,
                  border: Border.all(color: colors.stroke),
                ),
                alignment: Alignment.center,
                child: Icon(item.icon, color: colors.textMuted, size: 18),
              ),
              const Spacer(),
              ToneChip(label: item.chipLabel, tone: item.tone),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(item.title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(item.subtitle, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          Text(item.meta, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: AppSpacing.sm),
          TextButton.icon(
            onPressed: () => handleRouteOrMessage(
              context,
              item.route,
              'Bloque listo. La logica real se conectara en el siguiente sprint.',
            ),
            icon: const Icon(Icons.arrow_forward_rounded, size: 16),
            label: Text(item.actionLabel.toUpperCase()),
          ),
        ],
      ),
    );
  }
}

class TimelinePanel extends StatelessWidget {
  const TimelinePanel({
    required this.title,
    required this.subtitle,
    required this.items,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<TimelineItem> items;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(title: title, subtitle: subtitle),
          const SizedBox(height: AppSpacing.lg),
          ...items.map(
            (TimelineItem item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _TimelineTile(item: item),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({required this.item});

  final TimelineItem item;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;
    final Color color = toneColor(colors, item.tone);

    return Container(
      padding: const EdgeInsets.only(left: AppSpacing.md),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: colors.stroke)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            item.when,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: color),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(item.title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(item.summary, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class FormPreviewPanel extends StatelessWidget {
  const FormPreviewPanel({required this.sections, super.key});

  final List<FormSectionData> sections;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionHeader(
            title: 'Formulario y flujo',
            subtitle: 'INPUT MAP',
          ),
          const SizedBox(height: AppSpacing.lg),
          ...sections.map(
            (FormSectionData section) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _FormSectionCard(section: section),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({required this.section});

  final FormSectionData section;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.panelElevated,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            section.title.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            section.description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: section.fields
                .map(
                  (String field) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colors.panel,
                      borderRadius: AppRadius.card,
                      border: Border.all(color: colors.stroke),
                    ),
                    child: Text(
                      field,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                )
                .toList(),
          ),
          if (section.note.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(section.note, style: Theme.of(context).textTheme.labelMedium),
          ],
        ],
      ),
    );
  }
}

class BoardPanel extends StatelessWidget {
  const BoardPanel({required this.lanes, super.key});

  final List<BoardLaneData> lanes;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(title: 'Board mock', subtitle: 'DELIVERY LANES'),
          const SizedBox(height: AppSpacing.lg),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: lanes
                  .map(
                    (BoardLaneData lane) => Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.md),
                      child: _BoardLane(lane: lane),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _BoardLane extends StatelessWidget {
  const _BoardLane({required this.lane});

  final BoardLaneData lane;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SizedBox(
      width: 260,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  lane.title.toUpperCase(),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
              Text(lane.count, style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ...lane.cards.map(
            (BoardCardData card) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.panelElevated,
                  borderRadius: AppRadius.card,
                  border: Border.all(color: colors.stroke),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ToneChip(label: card.tag, tone: card.tone),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      card.title,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${card.owner} / ${card.due}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DataTablePanel extends StatelessWidget {
  const DataTablePanel({
    required this.title,
    required this.subtitle,
    required this.columns,
    required this.rows,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<String> columns;
  final List<TableRowData> rows;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SurfaceCard(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool compact = constraints.maxWidth < 880;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SectionHeader(title: title, subtitle: subtitle),
              const SizedBox(height: AppSpacing.lg),
              if (compact)
                ...rows.map(
                  (TableRowData row) =>
                      _CompactRowCard(columns: columns, row: row),
                )
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingTextStyle: Theme.of(context).textTheme.labelMedium,
                    dataTextStyle: Theme.of(context).textTheme.bodySmall,
                    headingRowColor: WidgetStatePropertyAll<Color>(
                      colors.panelElevated,
                    ),
                    border: TableBorder.all(color: colors.stroke),
                    columns: columns
                        .map(
                          (String column) =>
                              DataColumn(label: Text(column.toUpperCase())),
                        )
                        .toList(),
                    rows: rows
                        .map(
                          (TableRowData row) => DataRow(
                            cells: <DataCell>[
                              for (final String cell in row.cells)
                                DataCell(Text(cell)),
                              DataCell(
                                TextButton(
                                  onPressed: () => handleRouteOrMessage(
                                    context,
                                    row.route,
                                    'Accion preparada. La logica real se conectara despues.',
                                  ),
                                  child: Text(row.actionLabel.toUpperCase()),
                                ),
                              ),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _CompactRowCard extends StatelessWidget {
  const _CompactRowCard({required this.columns, required this.row});

  final List<String> columns;
  final TableRowData row;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.panelElevated,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int index = 0; index < row.cells.length; index++) ...<Widget>[
            Text(
              columns[index].toUpperCase(),
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 4),
            Text(
              row.cells[index],
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          TextButton.icon(
            onPressed: () => handleRouteOrMessage(
              context,
              row.route,
              'Accion preparada. La logica real se conectara despues.',
            ),
            icon: const Icon(Icons.arrow_forward_rounded, size: 16),
            label: Text(row.actionLabel.toUpperCase()),
          ),
        ],
      ),
    );
  }
}

class InsightPanel extends StatelessWidget {
  const InsightPanel({
    required this.title,
    required this.value,
    required this.body,
    super.key,
  });

  final String title;
  final String value;
  final String body;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SurfaceCard(
      tone: AppTone.mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: colors.accent),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(body, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class AvatarBadge extends StatelessWidget {
  const AvatarBadge({required this.label, super.key, this.onDark = false});

  final String label;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return Container(
      height: 40,
      width: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: onDark ? Colors.transparent : colors.panelElevated,
        borderRadius: AppRadius.card,
        border: Border.all(color: onDark ? colors.strokeStrong : colors.stroke),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
