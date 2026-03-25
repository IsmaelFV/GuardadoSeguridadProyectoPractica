import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/project_provider.dart';
import '../../../../config/router/app_routes.dart';
import '../../../../config/theme/app_tokens.dart';
import '../../data/models/project.dart';
import '../../data/repositories/project_repository.dart';

class ProjectsPage extends ConsumerWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Project>> projectsAsync = ref.watch(projectsProvider);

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
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'WORKSPACE / PROYECTOS',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
              FilledButton.icon(
                onPressed: () => _openCreateDialog(context, ref),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Nuevo proyecto'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          projectsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (Object e, _) => _ErrorCard(message: e.toString()),
            data: (List<Project> projects) {
              if (projects.isEmpty) {
                return const _EmptyState();
              }
              return _ProjectGrid(projects: projects);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _openCreateDialog(BuildContext context, WidgetRef ref) async {
    final List<ProjectUserOption> users =
        await ref.read(projectUsersProvider.future);
    if (!context.mounted) {
      return;
    }

    final _ProjectDraft? draft = await showDialog<_ProjectDraft>(
      context: context,
      builder: (BuildContext context) => _CreateProjectDialog(users: users),
    );
    if (draft == null || !context.mounted) {
      return;
    }

    await ref.read(projectControllerProvider.notifier).createProject(
          name: draft.name,
          description: draft.description,
          status: draft.status,
          budgetHours: draft.budgetHours,
          members: draft.members,
        );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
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
          Icon(Icons.folder_open_rounded, size: 48, color: colors.textSoft),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No hay proyectos todavia',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

class _ProjectGrid extends StatelessWidget {
  const _ProjectGrid({required this.projects});

  final List<Project> projects;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int columns = constraints.maxWidth >= 960
            ? 3
            : constraints.maxWidth >= 600
                ? 2
                : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
            childAspectRatio: 1.55,
          ),
          itemCount: projects.length,
          itemBuilder: (BuildContext context, int index) =>
              _ProjectCard(project: projects[index]),
        );
      },
    );
  }
}

class _ProjectCard extends ConsumerWidget {
  const _ProjectCard({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColorTokens colors = context.colors;
    final Color statusColor = _statusColor(colors, project.status);

    return Container(
      decoration: BoxDecoration(
        color: colors.panel,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.stroke),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Text(
                    project.name,
                    style: Theme.of(context).textTheme.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                _StatusBadge(
                    label: _statusLabel(project.status), color: statusColor),
              ],
            ),
            if ((project.description ?? '').isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                project.description!,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            if (project.budgetHours != null)
              Text(
                'Horas estimadas: ${project.budgetHours!.toStringAsFixed(0)}h',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            const Spacer(),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                OutlinedButton(
                  onPressed: () async {
                    final List<ProjectUserOption> users =
                        await ref.read(projectUsersProvider.future);
                    final List<ProjectMemberInput> currentMembers = await ref
                        .read(projectRepositoryProvider)
                        .getProjectMembers(project.id);
                    if (!context.mounted) {
                      return;
                    }
                    final _ProjectDraft? draft =
                        await showDialog<_ProjectDraft>(
                      context: context,
                      builder: (BuildContext context) => _CreateProjectDialog(
                        users: users,
                        initialDraft: _ProjectDraft(
                          name: project.name,
                          description: project.description,
                          status: project.status,
                          budgetHours: project.budgetHours,
                          members: currentMembers,
                        ),
                        dialogTitle: 'Editar proyecto',
                        submitLabel: 'Guardar cambios',
                      ),
                    );
                    if (draft == null) {
                      return;
                    }
                    await ref
                        .read(projectControllerProvider.notifier)
                        .updateProject(
                          project.copyWith(
                            name: draft.name,
                            description: draft.description,
                            status: draft.status,
                            budgetHours: draft.budgetHours,
                            clearBudgetHours: draft.budgetHours == null,
                          ),
                        );
                    await ref
                        .read(projectControllerProvider.notifier)
                        .replaceMembers(
                          projectId: project.id,
                          members: draft.members,
                        );
                  },
                  child: const Text('Editar'),
                ),
                OutlinedButton(
                  onPressed: () => context.push(
                    AppRoutes.projectTasks(project.id),
                    extra: project.name,
                  ),
                  child: const Text('Tareas'),
                ),
                OutlinedButton(
                  onPressed: () async {
                    final List<ProjectUserOption> users =
                        await ref.read(projectUsersProvider.future);
                    final List<ProjectMemberInput> currentMembers = await ref
                        .read(projectRepositoryProvider)
                        .getProjectMembers(project.id);
                    if (!context.mounted) {
                      return;
                    }
                    final List<ProjectMemberInput>? updated =
                        await _openMembersDialog(
                      context,
                      users: users,
                      initialMembers: currentMembers,
                    );
                    if (updated == null) {
                      return;
                    }
                    await ref
                        .read(projectControllerProvider.notifier)
                        .replaceMembers(
                            projectId: project.id, members: updated);
                  },
                  child: const Text('Miembros'),
                ),
                if (project.status != 'completed' &&
                    project.status != 'archived')
                  FilledButton(
                    onPressed: () => ref
                        .read(projectControllerProvider.notifier)
                        .closeProject(project.id),
                    child: const Text('Cerrar'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateProjectDialog extends StatefulWidget {
  const _CreateProjectDialog({
    required this.users,
    this.initialDraft,
    this.dialogTitle = 'Nuevo proyecto',
    this.submitLabel = 'Crear proyecto',
  });

  final List<ProjectUserOption> users;
  final _ProjectDraft? initialDraft;
  final String dialogTitle;
  final String submitLabel;

  @override
  State<_CreateProjectDialog> createState() => _CreateProjectDialogState();
}

class _CreateProjectDialogState extends State<_CreateProjectDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _hoursController = TextEditingController();
  String _status = 'active';
  Map<String, String> _members = <String, String>{};

  @override
  void initState() {
    super.initState();
    final _ProjectDraft? initial = widget.initialDraft;
    if (initial == null) {
      return;
    }
    _nameController.text = initial.name;
    _descriptionController.text = initial.description ?? '';
    _hoursController.text = initial.budgetHours?.toStringAsFixed(0) ?? '';
    _status = initial.status;
    _members = <String, String>{
      for (final ProjectMemberInput item in initial.members)
        item.userId: item.projectRole,
    };
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.dialogTitle),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Nombre *'),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'El nombre es obligatorio.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descripcion / cliente',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  value: _status,
                  decoration: const InputDecoration(labelText: 'Estado'),
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem(value: 'active', child: Text('Activo')),
                    DropdownMenuItem(value: 'paused', child: Text('Pausado')),
                    DropdownMenuItem(
                        value: 'completed', child: Text('Completado')),
                    DropdownMenuItem(
                        value: 'archived', child: Text('Archivado')),
                  ],
                  onChanged: (String? value) {
                    if (value == null) {
                      return;
                    }
                    setState(() {
                      _status = value;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _hoursController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration:
                      const InputDecoration(labelText: 'Horas estimadas'),
                ),
                const SizedBox(height: AppSpacing.lg),
                _MemberSelector(
                  users: widget.users,
                  selectedMembers: _members,
                  onChanged: (Map<String, String> value) {
                    setState(() {
                      _members = value;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) {
              return;
            }
            Navigator.of(context).pop(
              _ProjectDraft(
                name: _nameController.text.trim(),
                description: _descriptionController.text.trim().isEmpty
                    ? null
                    : _descriptionController.text.trim(),
                status: _status,
                budgetHours: _hoursController.text.trim().isEmpty
                    ? null
                    : double.tryParse(_hoursController.text.trim()),
                members: _members.entries
                    .map(
                      (MapEntry<String, String> entry) => ProjectMemberInput(
                        userId: entry.key,
                        projectRole: entry.value,
                      ),
                    )
                    .toList(growable: false),
              ),
            );
          },
          child: Text(widget.submitLabel),
        ),
      ],
    );
  }
}

class _MemberSelector extends StatelessWidget {
  const _MemberSelector({
    required this.users,
    required this.selectedMembers,
    required this.onChanged,
  });

  final List<ProjectUserOption> users;
  final Map<String, String> selectedMembers;
  final ValueChanged<Map<String, String>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Miembros', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: AppSpacing.sm),
        ...users.map((ProjectUserOption user) {
          final String? role = selectedMembers[user.id];
          return Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: AppRadius.card,
              border: Border.all(color: context.colors.stroke),
            ),
            child: Row(
              children: <Widget>[
                Checkbox(
                  value: role != null,
                  onChanged: (bool? selected) {
                    final Map<String, String> next =
                        Map<String, String>.from(selectedMembers);
                    if (selected == true) {
                      next[user.id] = role ?? 'member';
                    } else {
                      next.remove(user.id);
                    }
                    onChanged(next);
                  },
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(user.name),
                      Text(user.email,
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                SizedBox(
                  width: 130,
                  child: DropdownButtonFormField<String>(
                    value: role ?? 'member',
                    decoration: const InputDecoration(labelText: 'Rol'),
                    items: const <DropdownMenuItem<String>>[
                      DropdownMenuItem(value: 'owner', child: Text('Owner')),
                      DropdownMenuItem(
                          value: 'manager', child: Text('Manager')),
                      DropdownMenuItem(value: 'member', child: Text('Member')),
                      DropdownMenuItem(value: 'viewer', child: Text('Viewer')),
                    ],
                    onChanged: role == null
                        ? null
                        : (String? value) {
                            if (value == null) {
                              return;
                            }
                            final Map<String, String> next =
                                Map<String, String>.from(selectedMembers);
                            next[user.id] = value;
                            onChanged(next);
                          },
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

Future<List<ProjectMemberInput>?> _openMembersDialog(
  BuildContext context, {
  required List<ProjectUserOption> users,
  required List<ProjectMemberInput> initialMembers,
}) {
  Map<String, String> selected = <String, String>{
    for (final ProjectMemberInput item in initialMembers)
      item.userId: item.projectRole,
  };

  return showDialog<List<ProjectMemberInput>>(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) {
        return AlertDialog(
          title: const Text('Miembros del proyecto'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: _MemberSelector(
                users: users,
                selectedMembers: selected,
                onChanged: (Map<String, String> value) {
                  setState(() {
                    selected = value;
                  });
                },
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(
                selected.entries
                    .map(
                      (MapEntry<String, String> entry) => ProjectMemberInput(
                        userId: entry.key,
                        projectRole: entry.value,
                      ),
                    )
                    .toList(growable: false),
              ),
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    ),
  );
}

class _ProjectDraft {
  const _ProjectDraft({
    required this.name,
    required this.description,
    required this.status,
    required this.budgetHours,
    required this.members,
  });

  final String name;
  final String? description;
  final String status;
  final double? budgetHours;
  final List<ProjectMemberInput> members;
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: AppRadius.pill,
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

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
      child: Text(
        'No se pudieron cargar los proyectos: $message',
        style: Theme.of(context)
            .textTheme
            .bodySmall
            ?.copyWith(color: colors.urgent),
      ),
    );
  }
}

Color _statusColor(AppColorTokens colors, String status) {
  switch (status) {
    case 'active':
      return colors.accent;
    case 'completed':
      return colors.done;
    case 'paused':
      return colors.progress;
    case 'archived':
    default:
      return colors.textMuted;
  }
}

String _statusLabel(String status) {
  switch (status) {
    case 'active':
      return 'Activo';
    case 'completed':
      return 'Completado';
    case 'paused':
      return 'Pausado';
    case 'archived':
      return 'Archivado';
    default:
      return status;
  }
}
