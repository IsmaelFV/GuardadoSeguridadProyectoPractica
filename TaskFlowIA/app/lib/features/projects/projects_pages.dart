import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/data/mock_models.dart';
import '../../app/router/app_routes.dart';
import '../../app/services/supabase_bootstrap.dart';
import '../../app/theme/app_tokens.dart';
import '../../app/ui/app_widgets.dart';
import '../tasks/tasks_pages.dart';

enum ProjectStatus { active, paused, completed, archived }

class ProjectRecord {
  const ProjectRecord({
    required this.id,
    required this.name,
    required this.clientName,
    required this.status,
    required this.budgetHours,
  });

  final String id;
  final String name;
  final String? clientName;
  final ProjectStatus status;
  final double? budgetHours;
}

class ProjectMemberRecord {
  const ProjectMemberRecord({required this.userId, required this.projectRole});

  final String userId;
  final String projectRole;
}

class ProjectUserOption {
  const ProjectUserOption({
    required this.id,
    required this.name,
    required this.email,
  });

  final String id;
  final String name;
  final String email;
}

class ProjectInput {
  const ProjectInput({
    required this.name,
    required this.clientName,
    required this.status,
    required this.budgetHours,
    required this.members,
  });

  final String name;
  final String? clientName;
  final ProjectStatus status;
  final double? budgetHours;
  final List<ProjectMemberRecord> members;
}

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key, this.openCreateOnStart = false});

  final bool openCreateOnStart;

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  final _ProjectsRepository _repository = _ProjectsRepository(
    SupabaseBootstrap.client,
  );
  bool _loading = true;
  String? _error;
  List<ProjectRecord> _projects = <ProjectRecord>[];
  List<ProjectUserOption> _users = <ProjectUserOption>[];
  bool _openedCreate = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final List<ProjectRecord> projects = await _repository.loadProjects();
      final List<ProjectUserOption> users = await _repository.loadUsers();
      if (!mounted) {
        return;
      }
      setState(() {
        _projects = projects;
        _users = users;
        _loading = false;
      });
      if (widget.openCreateOnStart && !_openedCreate) {
        _openedCreate = true;
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _openProjectDialog());
      }
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = 'No se pudieron cargar los proyectos: $e';
      });
    }
  }

  Future<void> _openProjectDialog({ProjectRecord? initial}) async {
    final List<ProjectMemberRecord> members = initial == null
        ? <ProjectMemberRecord>[]
        : await _repository.loadProjectMembers(initial.id);
    if (!mounted) {
      return;
    }
    final ProjectInput? input = await showDialog<ProjectInput>(
      context: context,
      builder: (BuildContext context) => _ProjectFormDialog(
        users: _users,
        initialProject: initial,
        initialMembers: members,
      ),
    );
    if (input == null) {
      return;
    }
    if (initial == null) {
      await _repository.createProject(input);
      if (mounted) {
        showFeatureSnackBar(context, 'Proyecto creado.');
      }
    } else {
      await _repository.updateProject(projectId: initial.id, input: input);
      if (mounted) {
        showFeatureSnackBar(context, 'Proyecto actualizado.');
      }
    }
    await _load();
  }

  Future<void> _closeProject(ProjectRecord project) async {
    await _repository.updateProjectStatus(project.id, ProjectStatus.completed);
    if (mounted) {
      showFeatureSnackBar(context, 'Proyecto cerrado.');
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: SurfaceCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(_error!, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(onPressed: _load, child: const Text('REINTENTAR')),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('WORKSPACE / PROYECTOS',
              style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: AppSpacing.md),
          SurfaceCard(
            child: SectionHeader(
              title: 'Gestion de proyectos',
              subtitle: 'MVP / SUPABASE',
              trailing: ElevatedButton.icon(
                onPressed: _openProjectDialog,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('NUEVO PROYECTO'),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_projects.isEmpty)
            const SurfaceCard(child: Text('No hay proyectos en este tenant.'))
          else
            ..._projects.map(
              (ProjectRecord project) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(project.name,
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.xs),
                      if ((project.clientName ?? '').isNotEmpty)
                        Text(project.clientName!),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: <Widget>[
                          ToneChip(
                              label: _statusLabel(project.status),
                              tone: _statusTone(project.status)),
                          if (project.budgetHours != null)
                            ToneChip(
                                label:
                                    '${project.budgetHours!.toStringAsFixed(0)}h',
                                tone: AppTone.sky),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: <Widget>[
                          OutlinedButton(
                            onPressed: () =>
                                _openProjectDialog(initial: project),
                            child: const Text('EDITAR'),
                          ),
                          OutlinedButton(
                            onPressed: () => context
                                .go(AppRoutes.projectMembers(project.id)),
                            child: const Text('MIEMBROS'),
                          ),
                          OutlinedButton(
                            onPressed: () =>
                                context.go(AppRoutes.projectDetail(project.id)),
                            child: const Text('DETALLE'),
                          ),
                          if (project.status != ProjectStatus.completed)
                            ElevatedButton(
                              onPressed: () => _closeProject(project),
                              child: const Text('CERRAR'),
                            ),
                        ],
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

class ProjectDetailMvpPage extends StatelessWidget {
  const ProjectDetailMvpPage({required this.projectId, super.key});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    final _ProjectsRepository repository =
        _ProjectsRepository(SupabaseBootstrap.client);
    return FutureBuilder<({ProjectRecord project, List<TaskRecord> tasks})>(
      future: repository.loadProjectTasks(projectId),
      builder: (
        BuildContext context,
        AsyncSnapshot<({ProjectRecord project, List<TaskRecord> tasks})>
            snapshot,
      ) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snapshot.data!;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('WORKSPACE / PROYECTOS / DETALLE',
                  style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: AppSpacing.md),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(data.project.name,
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.sm),
                    ToneChip(
                        label: _statusLabel(data.project.status),
                        tone: _statusTone(data.project.status)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SectionHeader(
                        title: 'Tareas del proyecto', subtitle: 'BD REAL'),
                    const SizedBox(height: AppSpacing.md),
                    if (data.tasks.isEmpty)
                      const Text('No hay tareas para este proyecto.')
                    else
                      ...data.tasks.map(
                        (TaskRecord task) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: InkWell(
                            onTap: () =>
                                context.go(AppRoutes.taskDetail(task.id)),
                            child: Row(
                              children: <Widget>[
                                Expanded(child: Text(task.title)),
                                ToneChip(
                                    label: taskStatusLabel(task.status),
                                    tone: taskStatusTone(task.status)),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ProjectMembersMvpPage extends StatefulWidget {
  const ProjectMembersMvpPage({required this.projectId, super.key});

  final String projectId;

  @override
  State<ProjectMembersMvpPage> createState() => _ProjectMembersMvpPageState();
}

class _ProjectMembersMvpPageState extends State<ProjectMembersMvpPage> {
  Future<({List<ProjectMemberRecord> members, List<ProjectUserOption> users})>
      _loadData(_ProjectsRepository repository) async {
    final List<ProjectMemberRecord> members =
        await repository.loadProjectMembers(
      widget.projectId,
    );
    final List<ProjectUserOption> users = await repository.loadUsers();
    return (members: members, users: users);
  }

  @override
  Widget build(BuildContext context) {
    final _ProjectsRepository repository =
        _ProjectsRepository(SupabaseBootstrap.client);
    return FutureBuilder<
        ({List<ProjectMemberRecord> members, List<ProjectUserOption> users})>(
      future: _loadData(repository),
      builder: (
        BuildContext context,
        AsyncSnapshot<
                ({
                  List<ProjectMemberRecord> members,
                  List<ProjectUserOption> users
                })>
            snapshot,
      ) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final List<ProjectMemberRecord> members = snapshot.data!.members;
        final Map<String, String> names = <String, String>{
          for (final ProjectUserOption user in snapshot.data!.users)
            user.id: user.name,
        };
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SectionHeader(
                  title: 'Miembros del proyecto',
                  subtitle: 'PROJECT MEMBERS',
                  trailing: ElevatedButton(
                    onPressed: () async {
                      final List<ProjectMemberRecord>? updated =
                          await _openMembersEditor(
                        context,
                        users: snapshot.data!.users,
                        currentMembers: members,
                      );
                      if (updated == null) {
                        return;
                      }
                      await repository.replaceProjectMembers(
                        projectId: widget.projectId,
                        members: updated,
                      );
                      if (context.mounted) {
                        showFeatureSnackBar(context, 'Miembros actualizados.');
                        setState(() {});
                      }
                    },
                    child: const Text('EDITAR'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (members.isEmpty)
                  const Text('No hay miembros asignados.')
                else
                  ...members.map((ProjectMemberRecord member) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Text(
                            '${names[member.userId] ?? member.userId} (${member.projectRole})'),
                      )),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProjectFormDialog extends StatefulWidget {
  const _ProjectFormDialog({
    required this.users,
    required this.initialMembers,
    this.initialProject,
  });

  final List<ProjectUserOption> users;
  final List<ProjectMemberRecord> initialMembers;
  final ProjectRecord? initialProject;

  @override
  State<_ProjectFormDialog> createState() => _ProjectFormDialogState();
}

class _ProjectFormDialogState extends State<_ProjectFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _clientController;
  late final TextEditingController _hoursController;
  late ProjectStatus _status;
  late final Map<String, String> _members;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.initialProject?.name ?? '');
    _clientController =
        TextEditingController(text: widget.initialProject?.clientName ?? '');
    _hoursController = TextEditingController(
        text: widget.initialProject?.budgetHours?.toStringAsFixed(0) ?? '');
    _status = widget.initialProject?.status ?? ProjectStatus.active;
    _members = <String, String>{
      for (final item in widget.initialMembers) item.userId: item.projectRole
    };
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
          widget.initialProject == null ? 'Nuevo proyecto' : 'Editar proyecto'),
      content: SizedBox(
        width: 540,
        child: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Nombre *')),
              const SizedBox(height: AppSpacing.md),
              TextField(
                  controller: _clientController,
                  decoration: const InputDecoration(
                      labelText: 'Cliente / descripcion')),
              const SizedBox(height: AppSpacing.md),
              TextField(
                  controller: _hoursController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration:
                      const InputDecoration(labelText: 'Horas estimadas')),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<ProjectStatus>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Estado'),
                items: ProjectStatus.values
                    .map((item) => DropdownMenuItem(
                        value: item, child: Text(_statusLabel(item))))
                    .toList(growable: false),
                onChanged: (ProjectStatus? value) =>
                    setState(() => _status = value ?? _status),
              ),
              const SizedBox(height: AppSpacing.lg),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Miembros del proyecto',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ...widget.users.map((ProjectUserOption user) {
                final String? role = _members[user.id];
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
                          setState(() {
                            if (selected == true) {
                              _members[user.id] = role ?? 'member';
                            } else {
                              _members.remove(user.id);
                            }
                          });
                        },
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(user.name),
                            Text(
                              user.email,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 130,
                        child: DropdownButtonFormField<String>(
                          value: role ?? 'member',
                          decoration: const InputDecoration(labelText: 'Rol'),
                          items: const <DropdownMenuItem<String>>[
                            DropdownMenuItem(
                                value: 'owner', child: Text('Owner')),
                            DropdownMenuItem(
                                value: 'manager', child: Text('Manager')),
                            DropdownMenuItem(
                                value: 'member', child: Text('Member')),
                            DropdownMenuItem(
                                value: 'viewer', child: Text('Viewer')),
                          ],
                          onChanged: role == null
                              ? null
                              : (String? value) {
                                  if (value == null) {
                                    return;
                                  }
                                  setState(() {
                                    _members[user.id] = value;
                                  });
                                },
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('CANCELAR')),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop(
              ProjectInput(
                name: _nameController.text.trim(),
                clientName: _clientController.text.trim(),
                status: _status,
                budgetHours: _hoursController.text.trim().isEmpty
                    ? null
                    : double.tryParse(_hoursController.text.trim()),
                members: _members.entries
                    .map((e) => ProjectMemberRecord(
                        userId: e.key, projectRole: e.value))
                    .toList(growable: false),
              ),
            );
          },
          child: const Text('GUARDAR'),
        ),
      ],
    );
  }
}

Future<List<ProjectMemberRecord>?> _openMembersEditor(
  BuildContext context, {
  required List<ProjectUserOption> users,
  required List<ProjectMemberRecord> currentMembers,
}) async {
  final Map<String, String> selected = <String, String>{
    for (final ProjectMemberRecord item in currentMembers)
      item.userId: item.projectRole,
  };

  return showDialog<List<ProjectMemberRecord>>(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) => AlertDialog(
        title: const Text('Editar miembros'),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              children: users.map((ProjectUserOption user) {
                final String? role = selected[user.id];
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
                        onChanged: (bool? checked) {
                          setState(() {
                            if (checked == true) {
                              selected[user.id] = role ?? 'member';
                            } else {
                              selected.remove(user.id);
                            }
                          });
                        },
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(user.name),
                            Text(
                              user.email,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 130,
                        child: DropdownButtonFormField<String>(
                          value: role ?? 'member',
                          decoration: const InputDecoration(labelText: 'Rol'),
                          items: const <DropdownMenuItem<String>>[
                            DropdownMenuItem(
                                value: 'owner', child: Text('Owner')),
                            DropdownMenuItem(
                                value: 'manager', child: Text('Manager')),
                            DropdownMenuItem(
                                value: 'member', child: Text('Member')),
                            DropdownMenuItem(
                                value: 'viewer', child: Text('Viewer')),
                          ],
                          onChanged: role == null
                              ? null
                              : (String? value) {
                                  if (value == null) {
                                    return;
                                  }
                                  setState(() {
                                    selected[user.id] = value;
                                  });
                                },
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(growable: false),
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(
              selected.entries
                  .map(
                    (MapEntry<String, String> entry) => ProjectMemberRecord(
                      userId: entry.key,
                      projectRole: entry.value,
                    ),
                  )
                  .toList(growable: false),
            ),
            child: const Text('GUARDAR'),
          ),
        ],
      ),
    ),
  );
}

class _ProjectsRepository {
  _ProjectsRepository(this._client);

  final SupabaseClient _client;

  Future<({String tenantId, String userId})> _context() async {
    final String? userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('No hay sesion activa.');
    }
    final dynamic row = await _client
        .from('users')
        .select('tenant_id')
        .eq('id', userId)
        .single();
    final String tenantId = row['tenant_id'] as String;
    return (tenantId: tenantId, userId: userId);
  }

  Future<List<ProjectRecord>> loadProjects() async {
    final ctx = await _context();
    final List<dynamic> rows = await _client
        .from('projects')
        .select()
        .eq('tenant_id', ctx.tenantId)
        .order('created_at', ascending: false);
    return rows
        .map((row) => ProjectRecord(
              id: row['id'] as String,
              name: (row['name'] as String?) ?? '',
              clientName: row['client_name'] as String?,
              status:
                  _statusFromStorage((row['status'] as String?) ?? 'active'),
              budgetHours: (row['budget_hours'] as num?)?.toDouble(),
            ))
        .toList(growable: false);
  }

  Future<List<ProjectUserOption>> loadUsers() async {
    final ctx = await _context();
    final List<dynamic> rows = await _client
        .from('users')
        .select('id,name,email')
        .eq('tenant_id', ctx.tenantId)
        .eq('status', 'active')
        .order('name');
    return rows
        .map((row) => ProjectUserOption(
            id: row['id'] as String,
            name: (row['name'] as String?) ?? '',
            email: (row['email'] as String?) ?? ''))
        .toList(growable: false);
  }

  Future<List<ProjectMemberRecord>> loadProjectMembers(String projectId) async {
    final List<dynamic> rows = await _client
        .from('project_members')
        .select('user_id,project_role')
        .eq('project_id', projectId);
    return rows
        .map((row) => ProjectMemberRecord(
            userId: row['user_id'] as String,
            projectRole: (row['project_role'] as String?) ?? 'member'))
        .toList(growable: false);
  }

  Future<void> createProject(ProjectInput input) async {
    final ctx = await _context();
    final dynamic row = await _client
        .from('projects')
        .insert({
          'tenant_id': ctx.tenantId,
          'name': input.name,
          'client_name': input.clientName?.trim().isEmpty == true
              ? null
              : input.clientName,
          'status': _statusToStorage(input.status),
          'budget_hours': input.budgetHours,
        })
        .select('id')
        .single();
    await _replaceMembers(
        projectId: row['id'] as String,
        members: input.members,
        tenantId: ctx.tenantId,
        currentUserId: ctx.userId);
  }

  Future<void> updateProject(
      {required String projectId, required ProjectInput input}) async {
    final ctx = await _context();
    await _client.from('projects').update({
      'name': input.name,
      'client_name':
          input.clientName?.trim().isEmpty == true ? null : input.clientName,
      'status': _statusToStorage(input.status),
      'budget_hours': input.budgetHours,
    }).eq('id', projectId);
    await _replaceMembers(
        projectId: projectId,
        members: input.members,
        tenantId: ctx.tenantId,
        currentUserId: ctx.userId);
  }

  Future<void> updateProjectStatus(
      String projectId, ProjectStatus status) async {
    await _client
        .from('projects')
        .update({'status': _statusToStorage(status)}).eq('id', projectId);
  }

  Future<void> replaceProjectMembers({
    required String projectId,
    required List<ProjectMemberRecord> members,
  }) async {
    final ctx = await _context();
    await _replaceMembers(
      projectId: projectId,
      members: members,
      tenantId: ctx.tenantId,
      currentUserId: ctx.userId,
    );
  }

  Future<void> _replaceMembers({
    required String projectId,
    required List<ProjectMemberRecord> members,
    required String tenantId,
    required String currentUserId,
  }) async {
    await _client.from('project_members').delete().eq('project_id', projectId);
    final List<ProjectMemberRecord> source = members.isEmpty
        ? <ProjectMemberRecord>[
            ProjectMemberRecord(userId: currentUserId, projectRole: 'owner')
          ]
        : members;
    await _client.from('project_members').insert(
          source
              .map((m) => {
                    'project_id': projectId,
                    'user_id': m.userId,
                    'tenant_id': tenantId,
                    'project_role': m.projectRole
                  })
              .toList(growable: false),
        );
  }

  Future<({ProjectRecord project, List<TaskRecord> tasks})> loadProjectTasks(
      String projectId) async {
    final dynamic projectRow =
        await _client.from('projects').select().eq('id', projectId).single();
    final ProjectRecord project = ProjectRecord(
      id: projectRow['id'] as String,
      name: (projectRow['name'] as String?) ?? '',
      clientName: projectRow['client_name'] as String?,
      status: _statusFromStorage((projectRow['status'] as String?) ?? 'active'),
      budgetHours: (projectRow['budget_hours'] as num?)?.toDouble(),
    );
    final List<dynamic> taskRows = await _client
        .from('tasks')
        .select(
            'id,title,status,priority,project_id,due_date,assignee_id,created_at')
        .eq('project_id', projectId)
        .isFilter('parent_task_id', null)
        .order('created_at', ascending: false);
    final List<TaskRecord> tasks = taskRows
        .map((row) => TaskRecord(
              id: row['id'] as String,
              title: (row['title'] as String?) ?? '',
              description: '',
              projectId: row['project_id'] as String? ?? projectId,
              projectName: project.name,
              status:
                  _taskStatusFromStorage((row['status'] as String?) ?? 'todo'),
              priority: _taskPriorityFromStorage(
                  (row['priority'] as String?) ?? 'medium'),
              assigneeId: row['assignee_id'] as String?,
              assigneeName: null,
              tags: const <String>[],
              dueDate: row['due_date'] == null
                  ? null
                  : DateTime.tryParse(row['due_date'] as String),
              subtasks: const <SubtaskRecord>[],
              comments: const <TaskCommentRecord>[],
              attachments: const <TaskAttachmentRecord>[],
              createdAt:
                  DateTime.tryParse(row['created_at'] as String? ?? '') ??
                      DateTime.now(),
            ))
        .toList(growable: false);
    return (project: project, tasks: tasks);
  }
}

ProjectStatus _statusFromStorage(String value) {
  switch (value) {
    case 'paused':
      return ProjectStatus.paused;
    case 'completed':
      return ProjectStatus.completed;
    case 'archived':
      return ProjectStatus.archived;
    default:
      return ProjectStatus.active;
  }
}

String _statusToStorage(ProjectStatus status) {
  switch (status) {
    case ProjectStatus.active:
      return 'active';
    case ProjectStatus.paused:
      return 'paused';
    case ProjectStatus.completed:
      return 'completed';
    case ProjectStatus.archived:
      return 'archived';
  }
}

String _statusLabel(ProjectStatus status) {
  switch (status) {
    case ProjectStatus.active:
      return 'ACTIVO';
    case ProjectStatus.paused:
      return 'PAUSADO';
    case ProjectStatus.completed:
      return 'COMPLETADO';
    case ProjectStatus.archived:
      return 'ARCHIVADO';
  }
}

AppTone _statusTone(ProjectStatus status) {
  switch (status) {
    case ProjectStatus.active:
      return AppTone.mint;
    case ProjectStatus.paused:
      return AppTone.amber;
    case ProjectStatus.completed:
      return AppTone.sky;
    case ProjectStatus.archived:
      return AppTone.slate;
  }
}

TaskStatus _taskStatusFromStorage(String value) {
  switch (value) {
    case 'in_progress':
      return TaskStatus.inProgress;
    case 'done':
      return TaskStatus.done;
    case 'blocked':
      return TaskStatus.blocked;
    default:
      return TaskStatus.todo;
  }
}

TaskPriority _taskPriorityFromStorage(String value) {
  switch (value) {
    case 'low':
      return TaskPriority.low;
    case 'high':
      return TaskPriority.high;
    case 'urgent':
      return TaskPriority.urgent;
    default:
      return TaskPriority.medium;
  }
}
