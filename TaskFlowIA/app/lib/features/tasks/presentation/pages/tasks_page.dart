import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/task_provider.dart';

import '../../../auth/presentation/providers/tenant_provider.dart';

import '../../../time_tracking/presentation/providers/time_tracking_provider.dart';

import '../../../../config/theme/app_tokens.dart';

import '../../data/models/task.dart';

import '../../../time_tracking/data/models/time_entry.dart';

import '../../../time_tracking/presentation/pages/time_tracking_page.dart';

import '../../../attachments/presentation/widgets/task_files_widget.dart';

// ---------------------------------------------------------------------------

// PÃ¡gina principal

// ---------------------------------------------------------------------------

/// Pantalla que lista las tareas de un proyecto y permite crear nuevas.

///

/// [projectId] y [projectName] se reciben desde el router.

class TasksPage extends ConsumerWidget {
  const TasksPage({
    required this.projectId,
    required this.projectName,
    super.key,
  });

  final String projectId;

  final String projectName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Task>> tasksAsync =
        ref.watch(tasksByProjectProvider(projectId));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Ã¢â€â‚¬Ã¢â€â‚¬ Cabecera Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'WORKSPACE / PROYECTOS / ${projectName.toUpperCase()} / TAREAS',
                  style: Theme.of(context).textTheme.labelMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _CreateTaskButton(
                projectId: projectId,
                projectName: projectName,
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // Ã¢â€â‚¬Ã¢â€â‚¬ Contenido Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

          tasksAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (Object e, _) => _ErrorCard(message: e.toString()),
            data: (List<Task> tasks) => tasks.isEmpty
                ? _EmptyState(projectId: projectId, projectName: projectName)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _TaskList(tasks: tasks, projectId: projectId),
                      const SizedBox(height: AppSpacing.lg),
                      _TimeEntriesSection(tasks: tasks),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

// BotÃ³n de creaciÃ³n

// ---------------------------------------------------------------------------

class _CreateTaskButton extends ConsumerWidget {
  const _CreateTaskButton({
    required this.projectId,
    required this.projectName,
  });

  final String projectId;

  final String projectName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColorTokens colors = context.colors;

    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: colors.accent,
        foregroundColor: colors.textOnAccent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.pill),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
      ),
      onPressed: () => _showCreateDialog(context, ref),
      icon: const Icon(Icons.add_rounded, size: 18),
      label: const Text('Nueva tarea'),
    );
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (_) =>
          CreateTaskDialog(projectId: projectId, projectName: projectName),
    );
  }
}

// ---------------------------------------------------------------------------

// Estado vacÃ­o

// ---------------------------------------------------------------------------

class _EmptyState extends ConsumerWidget {
  const _EmptyState({
    required this.projectId,
    required this.projectName,
  });

  final String projectId;

  final String projectName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColorTokens colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.xxl,
        horizontal: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: colors.panel,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.stroke),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.checklist_rounded, size: 48, color: colors.textSoft),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No hay tareas en este proyecto',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Crea la primera tarea para comenzar\na gestionarlas y registrar tiempo.',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: colors.accent,
              foregroundColor: colors.textOnAccent,
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.pill),
            ),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => CreateTaskDialog(
                projectId: projectId,
                projectName: projectName,
              ),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Crear primera tarea'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

// Lista de tareas

// ---------------------------------------------------------------------------

class _TaskList extends StatelessWidget {
  const _TaskList({required this.tasks, required this.projectId});

  final List<Task> tasks;

  final String projectId;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: tasks
          .map((Task t) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _TaskRow(task: t, projectId: projectId),
              ))
          .toList(),
    );
  }
}

// ---------------------------------------------------------------------------

// Fila de tarea

// ---------------------------------------------------------------------------

class _TaskRow extends ConsumerWidget {
  const _TaskRow({required this.task, required this.projectId});

  final Task task;

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColorTokens colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.panel,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.stroke),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: <Widget>[
          // Ã¢â€â‚¬Ã¢â€â‚¬ Check / status icon Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

          GestureDetector(
            onTap: () => _cycleStatus(ref),
            child: _StatusIcon(status: task.status, colors: colors),
          ),

          const SizedBox(width: AppSpacing.sm),

          // Ã¢â€â‚¬Ã¢â€â‚¬ TÃ­tulo + descripciÃ³n Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color:
                            task.status == 'done' || task.status == 'cancelled'
                                ? colors.textSoft
                                : colors.textPrimary,
                        decoration: task.status == 'done'
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (task.description != null &&
                    task.description!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    task.description!,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: colors.textMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: AppSpacing.sm),

          // Ã¢â€â‚¬Ã¢â€â‚¬ Priority badge Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

          _PriorityBadge(priority: task.priority, colors: colors),

          const SizedBox(width: AppSpacing.sm),

          // Ã¢â€â‚¬Ã¢â€â‚¬ Due date Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

          if (task.dueDate != null) ...<Widget>[
            _DueDateChip(dueDate: task.dueDate!, colors: colors),
            const SizedBox(width: AppSpacing.sm),
          ],

          // Ã¢â€â‚¬Ã¢â€â‚¬ Assignee avatar Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

          if (task.assigneeId != null) ...<Widget>[
            _AssigneeAvatar(assigneeId: task.assigneeId!, colors: colors),
            const SizedBox(width: AppSpacing.sm),
          ],

          // Ã¢â€â‚¬Ã¢â€â‚¬ Timer Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

          TimeTrackingWidget(
            taskId: task.id,
            tenantId: task.tenantId,
          ),

          const SizedBox(width: AppSpacing.sm),

          // Ã¢â€â‚¬Ã¢â€â‚¬ Manual time entry Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

          IconButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => ManualTimeEntryDialog(
                taskId: task.id,
                taskTitle: task.title,
              ),
            ),
            icon:
                Icon(Icons.more_time_rounded, size: 18, color: colors.textSoft),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Registrar tiempo manual',
          ),

          const SizedBox(width: AppSpacing.sm),

          // Ã¢â€â‚¬Ã¢â€â‚¬ Archivos adjuntos Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

          IconButton(
            onPressed: () => _showAttachments(context),
            icon: Icon(Icons.attach_file_rounded,
                size: 18, color: colors.textSoft),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Archivos adjuntos',
          ),
          const SizedBox(width: AppSpacing.sm),
          IconButton(
            onPressed: () => _showCreateSubtaskDialog(context),
            icon: Icon(Icons.subdirectory_arrow_right_rounded,
                size: 18, color: colors.textSoft),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Crear subtarea',
          ),
          const SizedBox(width: AppSpacing.sm),

          // Ã¢â€â‚¬Ã¢â€â‚¬ Delete Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

          IconButton(
            onPressed: () => _confirmDelete(context, ref),
            icon: Icon(Icons.delete_outline_rounded,
                size: 18, color: colors.textSoft),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Eliminar tarea',
          ),
        ],
      ),
    );
  }

  void _showCreateSubtaskDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => CreateTaskDialog(
        projectId: projectId,
        parentTaskId: task.id,
        parentTaskTitle: task.title,
      ),
    );
  }

  void _showAttachments(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: context.colors.panel,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
        title: Text('Adjuntos Ã‚Â· ${task.title}'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: TaskFilesWidget(taskId: task.id),
        ),
      ),
    );
  }

  void _cycleStatus(WidgetRef ref) {
    const List<String> cycle = <String>[
      'todo',
      'in_progress',
      'done',
    ];

    final int current = cycle.indexOf(task.status);

    final String next =
        current == -1 ? 'in_progress' : cycle[(current + 1) % cycle.length];

    ref
        .read(taskControllerProvider.notifier)
        .updateTask(task.copyWith(status: next));
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: context.colors.panel,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
        title: const Text('Eliminar tarea'),
        content: Text(
            'Ã‚Deseas eliminar "${task.title}"? Esta acciÃ³n no se puede deshacer.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.urgent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(context).pop();

              ref
                  .read(taskControllerProvider.notifier)
                  .deleteTask(task.id, projectId);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

// Sub-widgets de la fila

// ---------------------------------------------------------------------------

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.status, required this.colors});

  final String status;

  final AppColorTokens colors;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case 'done':
        return Icon(Icons.check_circle_rounded, size: 20, color: colors.done);

      case 'in_progress':
        return Icon(Icons.timelapse_rounded, size: 20, color: colors.progress);

      case 'blocked':
        return Icon(Icons.block_rounded, size: 20, color: colors.urgent);

      case 'cancelled':
        return Icon(Icons.cancel_outlined, size: 20, color: colors.textSoft);

      default: // 'todo'

        return Icon(Icons.radio_button_unchecked_rounded,
            size: 20, color: colors.todo);
    }
  }
}

class _PriorityBadge extends StatelessWidget {
  const _PriorityBadge({required this.priority, required this.colors});

  final String priority;

  final AppColorTokens colors;

  @override
  Widget build(BuildContext context) {
    final Color color = _color();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: AppRadius.pill,
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Text(
        _label(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }

  Color _color() {
    switch (priority) {
      case 'urgent':
        return colors.urgent;

      case 'high':
        return colors.progress;

      case 'low':
        return colors.textMuted;

      default: // 'medium'

        return colors.accent;
    }
  }

  String _label() {
    switch (priority) {
      case 'urgent':
        return 'Urgente';

      case 'high':
        return 'Alta';

      case 'low':
        return 'Baja';

      default:
        return 'Media';
    }
  }
}

class _DueDateChip extends StatelessWidget {
  const _DueDateChip({required this.dueDate, required this.colors});

  final DateTime dueDate;

  final AppColorTokens colors;

  @override
  Widget build(BuildContext context) {
    final bool overdue =
        dueDate.isBefore(DateTime.now()) && dueDate.day != DateTime.now().day;

    final Color color = overdue ? colors.urgent : colors.textMuted;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.calendar_today_rounded, size: 12, color: color),
        const SizedBox(width: 3),
        Text(
          '${dueDate.day.toString().padLeft(2, '0')}/'
          '${dueDate.month.toString().padLeft(2, '0')}',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
        ),
      ],
    );
  }
}

class _AssigneeAvatar extends StatelessWidget {
  const _AssigneeAvatar({required this.assigneeId, required this.colors});

  final String assigneeId;

  final AppColorTokens colors;

  @override
  Widget build(BuildContext context) {
    // Muestra las primeras 2 letras del UUID como avatar placeholder

    // hasta que se implemente el mÃ³dulo de miembros con nombres reales.

    final String initials = assigneeId.substring(0, 2).toUpperCase();

    return CircleAvatar(
      radius: 12,
      backgroundColor: colors.accentBackground,
      child: Text(
        initials,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: colors.textPrimary, fontSize: 9),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

// Tarjeta de error

// ---------------------------------------------------------------------------

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.urgent.withOpacity(0.08),
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.urgent.withOpacity(0.3)),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.error_outline_rounded, color: colors.urgent, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'No se pudieron cargar las tareas: $message',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: colors.urgent),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

// DiÃ¡logo de creaciÃ³n  (pÃºblico para uso desde _EmptyState y _CreateTaskButton)

// ---------------------------------------------------------------------------

/// DiÃ¡logo modal para crear una nueva tarea en el proyecto indicado.

///

/// Campos: tÃ­tulo (requerido), descripciÃ³n (opcional), prioridad y fecha lÃ­mite.

class CreateTaskDialog extends ConsumerStatefulWidget {
  const CreateTaskDialog({
    required this.projectId,
    this.projectName = '',
    this.parentTaskId,
    this.parentTaskTitle,
    super.key,
  });

  final String projectId;

  final String projectName;

  final String? parentTaskId;

  final String? parentTaskTitle;

  @override
  ConsumerState<CreateTaskDialog> createState() => _CreateTaskDialogState();
}

class _CreateTaskDialogState extends ConsumerState<CreateTaskDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();

  final TextEditingController _descController = TextEditingController();

  String _priority = 'medium';

  DateTime? _dueDate;

  bool _submitting = false;

  String? _error;

  static const List<_PriorityOption> _priorities = <_PriorityOption>[
    _PriorityOption(value: 'low', label: 'Baja'),
    _PriorityOption(value: 'medium', label: 'Media'),
    _PriorityOption(value: 'high', label: 'Alta'),
    _PriorityOption(value: 'urgent', label: 'Urgente'),
  ];

  @override
  void dispose() {
    _titleController.dispose();

    _descController.dispose();

    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );

    if (picked != null && mounted) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;

      _error = null;
    });

    final String? tenantId = ref.read(currentTenantProvider)?.id;

    if (tenantId == null) {
      setState(() {
        _submitting = false;

        _error = 'No hay workspace activo.';
      });

      return;
    }

    try {
      await ref.read(taskControllerProvider.notifier).createTask(
            tenantId: tenantId,
            projectId: widget.projectId,
            parentTaskId: widget.parentTaskId,
            title: _titleController.text.trim(),
            description: _descController.text.trim().isEmpty
                ? null
                : _descController.text.trim(),
            priority: _priority,
            dueDate: _dueDate,
          );

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;

          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    // Sincroniza errores del controlador

    ref.listen<AsyncValue<void>>(taskControllerProvider,
        (_, AsyncValue<void> next) {
      if (next is AsyncError && mounted) {
        setState(() {
          _submitting = false;

          _error = next.error.toString();
        });
      }
    });

    return AlertDialog(
      backgroundColor: colors.panel,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      title: Text(
        widget.parentTaskId == null ? 'Nueva tarea' : 'Nueva subtarea',
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(color: colors.textPrimary),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Ã¢â€â‚¬Ã¢â€â‚¬ TÃ­tulo Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

              TextFormField(
                controller: _titleController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Ttulo *',
                  hintText: 'Ej. Disear pantalla de login',
                ),
                validator: (String? v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'El tÃ­tulo es obligatorio.';
                  }

                  if (v.trim().length < 3) return 'MÃ­nimo 3 caracteres.';

                  return null;
                },
              ),

              const SizedBox(height: AppSpacing.md),

              // Ã¢â€â‚¬Ã¢â€â‚¬ DescripciÃ³n Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

              TextFormField(
                controller: _descController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'DescripciÃ³n (opcional)',
                  hintText: 'Contexto adicional sobre la tareaâ€¦',
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // Ã¢â€â‚¬Ã¢â€â‚¬ Prioridad Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

              DropdownButtonFormField<String>(
                value: _priority,
                decoration: const InputDecoration(labelText: 'Prioridad'),
                items: _priorities
                    .map(
                      (_PriorityOption p) => DropdownMenuItem<String>(
                        value: p.value,
                        child: Text(p.label),
                      ),
                    )
                    .toList(),
                onChanged: (String? v) {
                  if (v != null) setState(() => _priority = v);
                },
              ),

              const SizedBox(height: AppSpacing.md),

              // Ã¢â€â‚¬Ã¢â€â‚¬ Fecha lÃ­mite Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

              InkWell(
                onTap: _pickDate,
                borderRadius: AppRadius.pill,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha lÃ­mite (opcional)',
                    suffixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                  ),
                  child: Text(
                    _dueDate != null
                        ? '${_dueDate!.day.toString().padLeft(2, '0')}/'
                            '${_dueDate!.month.toString().padLeft(2, '0')}/'
                            '${_dueDate!.year}'
                        : 'Sin fecha lÃ­mite',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: _dueDate != null
                              ? colors.textPrimary
                              : colors.textSoft,
                        ),
                  ),
                ),
              ),

              // Ã¢â€â‚¬Ã¢â€â‚¬ Error inline Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

              if (_error != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: colors.urgent.withOpacity(0.08),
                    borderRadius: AppRadius.pill,
                    border: Border.all(color: colors.urgent.withOpacity(0.3)),
                  ),
                  child: Text(
                    _error!,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: colors.urgent),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: Text('Cancelar', style: TextStyle(color: colors.textMuted)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colors.accent,
            foregroundColor: colors.textOnAccent,
            shape: const RoundedRectangleBorder(borderRadius: AppRadius.pill),
          ),
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.textOnAccent,
                  ),
                )
              : Text(widget.parentTaskId == null
                  ? 'Crear tarea'
                  : 'Crear subtarea'),
        ),
      ],
    );
  }
}

class _PriorityOption {
  const _PriorityOption({required this.value, required this.label});

  final String value;

  final String label;
}

// ---------------------------------------------------------------------------

// SecciÃ³n de registros de tiempo

// ---------------------------------------------------------------------------

/// Muestra un resumen del tiempo total y la lista de registros de tiempo

/// de todas las tareas de un proyecto.

class _TimeEntriesSection extends ConsumerWidget {
  const _TimeEntriesSection({required this.tasks});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColorTokens colors = context.colors;

    // Recolectar todas las entradas de todas las tareas

    final List<_TaskTimeData> allData = <_TaskTimeData>[];

    bool anyLoading = false;

    for (final Task task in tasks) {
      final AsyncValue<List<TimeEntry>> entriesAsync =
          ref.watch(taskTimeEntriesProvider(task.id));

      entriesAsync.when(
        loading: () => anyLoading = true,
        error: (_, __) {},
        data: (List<TimeEntry> entries) {
          for (final TimeEntry entry in entries) {
            allData.add(_TaskTimeData(task: task, entry: entry));
          }
        },
      );
    }

    // Calcular total de minutos

    final int totalMinutes =
        allData.fold(0, (int sum, _TaskTimeData d) => sum + d.entry.minutes);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Ã¢â€â‚¬Ã¢â€â‚¬ Cabecera con total Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: colors.panel,
            borderRadius: AppRadius.card,
            border: Border.all(color: colors.stroke),
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.schedule_rounded, size: 18, color: colors.progress),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Tiempo registrado',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: colors.textPrimary,
                    ),
              ),
              const Spacer(),
              if (anyLoading)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Text(
                  _formatTotalMinutes(totalMinutes),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: colors.progress,
                        fontWeight: FontWeight.w600,
                      ),
                ),
            ],
          ),
        ),

        // Ã¢â€â‚¬Ã¢â€â‚¬ Lista de entradas Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬

        if (allData.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          ...allData.take(20).map(
                (_TaskTimeData d) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: _TimeEntryRow(
                    entry: d.entry,
                    taskTitle: d.task.title,
                  ),
                ),
              ),
          if (allData.length > 20)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                '+ ${allData.length - 20} registros mÃ¡s',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: colors.textMuted),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ],
    );
  }

  String _formatTotalMinutes(int minutes) {
    final int h = minutes ~/ 60;

    final int m = minutes % 60;

    if (h == 0) return '${m}m';

    if (m == 0) return '${h}h';

    return '${h}h ${m}m';
  }
}

class _TaskTimeData {
  const _TaskTimeData({required this.task, required this.entry});

  final Task task;

  final TimeEntry entry;
}

// ---------------------------------------------------------------------------

// Fila de registro de tiempo

// ---------------------------------------------------------------------------

class _TimeEntryRow extends StatelessWidget {
  const _TimeEntryRow({
    required this.entry,
    required this.taskTitle,
  });

  final TimeEntry entry;

  final String taskTitle;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.panelElevated,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.stroke),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            entry.source == 'timer' ? Icons.timer_rounded : Icons.edit_rounded,
            size: 14,
            color: colors.textMuted,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  taskTitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.textPrimary,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (entry.note != null && entry.note!.isNotEmpty)
                  Text(
                    entry.note!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.textMuted,
                          fontSize: 11,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '${entry.date.day.toString().padLeft(2, '0')}/'
            '${entry.date.month.toString().padLeft(2, '0')}',
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: colors.progress.withOpacity(0.12),
              borderRadius: AppRadius.pill,
              border: Border.all(color: colors.progress.withOpacity(0.35)),
            ),
            child: Text(
              entry.formattedDuration,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.progress,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
