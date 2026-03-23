import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/data/mock_models.dart';
import '../../app/data/mock_repository.dart';
import '../../app/router/app_routes.dart';
import '../../app/services/supabase_bootstrap.dart';
import '../../app/theme/app_tokens.dart';
import '../../app/ui/app_widgets.dart';

enum TaskStatus { todo, inProgress, done, blocked }

enum TaskPriority { low, medium, high, urgent }

class TaskRecord {
  const TaskRecord({
    required this.id,
    required this.title,
    required this.description,
    required this.projectId,
    required this.projectName,
    required this.status,
    required this.priority,
    required this.assigneeId,
    required this.assigneeName,
    required this.tags,
    required this.dueDate,
    required this.subtasks,
    required this.comments,
    required this.attachments,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final String projectId;
  final String projectName;
  final TaskStatus status;
  final TaskPriority priority;
  final String? assigneeId;
  final String? assigneeName;
  final List<String> tags;
  final DateTime? dueDate;
  final List<SubtaskRecord> subtasks;
  final List<TaskCommentRecord> comments;
  final List<TaskAttachmentRecord> attachments;
  final DateTime createdAt;

  TaskRecord copyWith({
    String? id,
    String? title,
    String? description,
    String? projectId,
    String? projectName,
    TaskStatus? status,
    TaskPriority? priority,
    String? assigneeId,
    String? assigneeName,
    bool clearAssignee = false,
    List<String>? tags,
    DateTime? dueDate,
    bool clearDueDate = false,
    List<SubtaskRecord>? subtasks,
    List<TaskCommentRecord>? comments,
    List<TaskAttachmentRecord>? attachments,
    DateTime? createdAt,
  }) {
    return TaskRecord(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      projectId: projectId ?? this.projectId,
      projectName: projectName ?? this.projectName,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      assigneeId: clearAssignee ? null : assigneeId ?? this.assigneeId,
      assigneeName: clearAssignee ? null : assigneeName ?? this.assigneeName,
      tags: tags ?? this.tags,
      dueDate: clearDueDate ? null : dueDate ?? this.dueDate,
      subtasks: subtasks ?? this.subtasks,
      comments: comments ?? this.comments,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class SubtaskRecord {
  const SubtaskRecord({
    required this.id,
    required this.title,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String title;
  final TaskStatus status;
  final DateTime createdAt;

  SubtaskRecord copyWith({
    String? id,
    String? title,
    TaskStatus? status,
    DateTime? createdAt,
  }) {
    return SubtaskRecord(
      id: id ?? this.id,
      title: title ?? this.title,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class TaskCommentRecord {
  const TaskCommentRecord({
    required this.id,
    required this.author,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String author;
  final String body;
  final DateTime createdAt;
}

class TaskAttachmentRecord {
  const TaskAttachmentRecord({
    required this.id,
    required this.fileName,
    required this.url,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final String fileName;
  final String url;
  final String note;
  final DateTime createdAt;
}

class TaskProjectOption {
  const TaskProjectOption({required this.id, required this.name});

  final String id;
  final String name;
}

class TaskAssigneeOption {
  const TaskAssigneeOption({
    required this.id,
    required this.name,
    required this.initials,
  });

  final String id;
  final String name;
  final String initials;
}

class TasksState {
  const TasksState({
    required this.loading,
    required this.tasks,
    required this.projects,
    required this.assignees,
    this.error,
  });

  final bool loading;
  final List<TaskRecord> tasks;
  final List<TaskProjectOption> projects;
  final List<TaskAssigneeOption> assignees;
  final String? error;

  TasksState copyWith({
    bool? loading,
    List<TaskRecord>? tasks,
    List<TaskProjectOption>? projects,
    List<TaskAssigneeOption>? assignees,
    String? error,
    bool clearError = false,
  }) {
    return TasksState(
      loading: loading ?? this.loading,
      tasks: tasks ?? this.tasks,
      projects: projects ?? this.projects,
      assignees: assignees ?? this.assignees,
      error: clearError ? null : error ?? this.error,
    );
  }
}

abstract class TasksRepository {
  Future<List<TaskProjectOption>> loadProjects();
  Future<List<TaskAssigneeOption>> loadAssignees();
  Future<List<TaskRecord>> loadTasks({
    required List<TaskProjectOption> projects,
    required List<TaskAssigneeOption> assignees,
  });

  Future<void> createTask(TaskRecord task);
  Future<void> updateTask(TaskRecord task);
  Future<void> deleteTask(String taskId);
  Future<void> createSubtask({
    required String taskId,
    required String title,
    required TaskStatus status,
  });
  Future<void> updateSubtask({
    required String taskId,
    required String subtaskId,
    required String title,
    required TaskStatus status,
  });
  Future<void> deleteSubtask({
    required String taskId,
    required String subtaskId,
  });
  Future<void> addComment({
    required String taskId,
    required String author,
    required String body,
  });
  Future<void> addAttachment({
    required String taskId,
    required String fileName,
    required String url,
    required String note,
  });
}

class InMemoryTasksRepository implements TasksRepository {
  InMemoryTasksRepository({
    required this.projects,
    required this.assignees,
  }) : _items = _seedTasks(projects, assignees);

  final List<TaskProjectOption> projects;
  final List<TaskAssigneeOption> assignees;
  final List<TaskRecord> _items;

  @override
  Future<List<TaskProjectOption>> loadProjects() async {
    return projects;
  }

  @override
  Future<List<TaskAssigneeOption>> loadAssignees() async {
    return assignees;
  }

  @override
  Future<List<TaskRecord>> loadTasks({
    required List<TaskProjectOption> projects,
    required List<TaskAssigneeOption> assignees,
  }) async {
    return _items.toList(growable: false);
  }

  @override
  Future<void> createTask(TaskRecord task) async {
    _items.insert(0, task);
  }

  @override
  Future<void> updateTask(TaskRecord task) async {
    final int index =
        _items.indexWhere((TaskRecord item) => item.id == task.id);
    if (index < 0) {
      return;
    }
    _items[index] = task;
  }

  @override
  Future<void> deleteTask(String taskId) async {
    _items.removeWhere((TaskRecord item) => item.id == taskId);
  }

  @override
  Future<void> createSubtask({
    required String taskId,
    required String title,
    required TaskStatus status,
  }) async {
    final TaskRecord? task =
        _items.where((TaskRecord item) => item.id == taskId).firstOrNull;
    if (task == null) {
      return;
    }
    await updateTask(
      task.copyWith(
        subtasks: <SubtaskRecord>[
          ...task.subtasks,
          SubtaskRecord(
            id: _id('subtask'),
            title: title,
            status: status,
            createdAt: DateTime.now(),
          ),
        ],
      ),
    );
  }

  @override
  Future<void> updateSubtask({
    required String taskId,
    required String subtaskId,
    required String title,
    required TaskStatus status,
  }) async {
    final TaskRecord? task =
        _items.where((TaskRecord item) => item.id == taskId).firstOrNull;
    if (task == null) {
      return;
    }
    await updateTask(
      task.copyWith(
        subtasks: task.subtasks
            .map(
              (SubtaskRecord item) => item.id == subtaskId
                  ? item.copyWith(title: title, status: status)
                  : item,
            )
            .toList(growable: false),
      ),
    );
  }

  @override
  Future<void> deleteSubtask({
    required String taskId,
    required String subtaskId,
  }) async {
    final TaskRecord? task =
        _items.where((TaskRecord item) => item.id == taskId).firstOrNull;
    if (task == null) {
      return;
    }
    await updateTask(
      task.copyWith(
        subtasks: task.subtasks
            .where((SubtaskRecord item) => item.id != subtaskId)
            .toList(growable: false),
      ),
    );
  }

  @override
  Future<void> addComment({
    required String taskId,
    required String author,
    required String body,
  }) async {
    final TaskRecord? task =
        _items.where((TaskRecord item) => item.id == taskId).firstOrNull;
    if (task == null) {
      return;
    }
    await updateTask(
      task.copyWith(
        comments: <TaskCommentRecord>[
          ...task.comments,
          TaskCommentRecord(
            id: _id('comment'),
            author: author,
            body: body,
            createdAt: DateTime.now(),
          ),
        ],
      ),
    );
  }

  @override
  Future<void> addAttachment({
    required String taskId,
    required String fileName,
    required String url,
    required String note,
  }) async {
    final TaskRecord? task =
        _items.where((TaskRecord item) => item.id == taskId).firstOrNull;
    if (task == null) {
      return;
    }
    await updateTask(
      task.copyWith(
        attachments: <TaskAttachmentRecord>[
          ...task.attachments,
          TaskAttachmentRecord(
            id: _id('attachment'),
            fileName: fileName,
            url: url,
            note: note,
            createdAt: DateTime.now(),
          ),
        ],
      ),
    );
  }
}

class SupabaseTasksRepository implements TasksRepository {
  SupabaseTasksRepository(this._client);

  final SupabaseClient _client;
  InMemoryTasksRepository? _fallback;
  bool? _schemaReadyCache;
  static const String _tasksTable = 'tasks';
  static const String _commentsTable = 'task_comments';
  static const String _attachmentsTable = 'task_attachments';

  Future<bool> _isSchemaReady() async {
    if (_schemaReadyCache != null) {
      return _schemaReadyCache!;
    }
    try {
      await _client.from(_tasksTable).select('id').limit(1);
      _schemaReadyCache = true;
      return true;
    } on PostgrestException {
      _schemaReadyCache = false;
      return false;
    }
  }

  Future<({String userId, String tenantId})?> _context() async {
    final String? userId = _client.auth.currentUser?.id;
    if (userId == null) {
      return null;
    }
    final dynamic row = await _client
        .from('users')
        .select('tenant_id')
        .eq('id', userId)
        .maybeSingle();
    final String? tenantId = row == null ? null : row['tenant_id'] as String?;
    if (tenantId == null || tenantId.isEmpty) {
      return null;
    }
    return (userId: userId, tenantId: tenantId);
  }

  @override
  Future<List<TaskProjectOption>> loadProjects() async {
    final ({String userId, String tenantId})? context = await _context();
    if (context == null) {
      return <TaskProjectOption>[];
    }
    final List<dynamic> rows = await _client
        .from('projects')
        .select('id,name')
        .eq('tenant_id', context.tenantId)
        .order('name');
    return rows
        .map(
          (dynamic row) => TaskProjectOption(
            id: row['id'] as String,
            name: (row['name'] as String?) ?? '',
          ),
        )
        .where((TaskProjectOption item) => item.name.trim().isNotEmpty)
        .toList(growable: false);
  }

  @override
  Future<List<TaskAssigneeOption>> loadAssignees() async {
    final ({String userId, String tenantId})? context = await _context();
    if (context == null) {
      return <TaskAssigneeOption>[];
    }
    final List<dynamic> rows = await _client
        .from('users')
        .select('id,name,status')
        .eq('tenant_id', context.tenantId)
        .eq('status', 'active')
        .order('name');
    return rows
        .map(
          (dynamic row) => TaskAssigneeOption(
            id: row['id'] as String,
            name: ((row['name'] as String?) ?? '').trim(),
            initials: _initials((row['name'] as String?) ?? ''),
          ),
        )
        .where((TaskAssigneeOption item) => item.name.isNotEmpty)
        .toList(growable: false);
  }

  @override
  Future<List<TaskRecord>> loadTasks({
    required List<TaskProjectOption> projects,
    required List<TaskAssigneeOption> assignees,
  }) async {
    if (!await _isSchemaReady()) {
      _fallback ??= InMemoryTasksRepository(
        projects: projects,
        assignees: assignees,
      );
      return _fallback!.loadTasks(projects: projects, assignees: assignees);
    }

    final ({String userId, String tenantId})? context = await _context();
    final dynamic taskQuery = _client.from(_tasksTable).select();
    final List<dynamic> taskRows = context == null
        ? await taskQuery
            .isFilter('parent_task_id', null)
            .order('created_at', ascending: false)
        : await taskQuery
            .eq('tenant_id', context.tenantId)
            .isFilter('parent_task_id', null)
            .order('created_at', ascending: false);

    final List<String> taskIds = taskRows
        .map((dynamic row) => row['id'] as String)
        .toList(growable: false);
    final List<dynamic> subtasksRows = taskIds.isEmpty
        ? <dynamic>[]
        : await _client
            .from(_tasksTable)
            .select('id,parent_task_id,title,status,created_at')
            .inFilter('parent_task_id', taskIds)
            .order('created_at');
    final List<dynamic> commentsRows = taskIds.isEmpty
        ? <dynamic>[]
        : await _client
            .from(_commentsTable)
            .select('id,task_id,body,created_at,users(name)')
            .inFilter('task_id', taskIds)
            .order('created_at');
    final List<dynamic> attachmentsRows = taskIds.isEmpty
        ? <dynamic>[]
        : await _client
            .from(_attachmentsTable)
            .select('id,task_id,file_name,file_path,created_at')
            .inFilter('task_id', taskIds)
            .order('created_at');

    final Map<String, String> projectNames = <String, String>{
      for (final TaskProjectOption project in projects)
        project.id: project.name,
    };
    final Map<String, String> assigneeNames = <String, String>{
      for (final TaskAssigneeOption assignee in assignees)
        assignee.id: assignee.name,
    };

    return taskRows.map((dynamic row) {
      final String taskId = row['id'] as String;
      final String? assigneeId = row['assignee_id'] as String?;
      final String projectId = (row['project_id'] as String?) ?? '';
      return TaskRecord(
        id: taskId,
        title: (row['title'] as String?) ?? '',
        description: '',
        projectId: projectId,
        projectName: projectNames[projectId] ?? 'Proyecto',
        status: _statusFromStorage((row['status'] as String?) ?? 'todo'),
        priority:
            _priorityFromStorage((row['priority'] as String?) ?? 'medium'),
        assigneeId: assigneeId,
        assigneeName: assigneeId == null ? null : assigneeNames[assigneeId],
        tags: const <String>[],
        dueDate: row['due_date'] == null
            ? null
            : DateTime.tryParse(row['due_date'] as String),
        subtasks: subtasksRows
            .where((dynamic item) => item['parent_task_id'] == taskId)
            .map(
              (dynamic item) => SubtaskRecord(
                id: item['id'] as String,
                title: (item['title'] as String?) ?? '',
                status:
                    _statusFromStorage((item['status'] as String?) ?? 'todo'),
                createdAt:
                    DateTime.tryParse(item['created_at'] as String? ?? '') ??
                        DateTime.now(),
              ),
            )
            .toList(growable: false),
        comments: commentsRows
            .where((dynamic item) => item['task_id'] == taskId)
            .map(
              (dynamic item) => TaskCommentRecord(
                id: item['id'] as String,
                author: (item['users'] as Map<String, dynamic>?)?['name']
                        as String? ??
                    'Usuario',
                body: (item['body'] as String?) ?? '',
                createdAt:
                    DateTime.tryParse(item['created_at'] as String? ?? '') ??
                        DateTime.now(),
              ),
            )
            .toList(growable: false),
        attachments: attachmentsRows
            .where((dynamic item) => item['task_id'] == taskId)
            .map(
              (dynamic item) => TaskAttachmentRecord(
                id: item['id'] as String,
                fileName: (item['file_name'] as String?) ?? '',
                url: (item['file_path'] as String?) ?? '',
                note: '',
                createdAt:
                    DateTime.tryParse(item['created_at'] as String? ?? '') ??
                        DateTime.now(),
              ),
            )
            .toList(growable: false),
        createdAt: DateTime.tryParse(row['created_at'] as String? ?? '') ??
            DateTime.now(),
      );
    }).toList(growable: false);
  }

  @override
  Future<void> createTask(TaskRecord task) async {
    if (!await _isSchemaReady()) {
      if (_fallback != null) {
        await _fallback!.createTask(task);
      }
      return;
    }
    final ({String userId, String tenantId})? context = await _context();
    await _client.from(_tasksTable).insert(<String, dynamic>{
      'tenant_id': context?.tenantId,
      'project_id': task.projectId,
      'title': task.title,
      'status': _statusToStorage(task.status),
      'priority': _priorityToStorage(task.priority),
      'assignee_id': task.assigneeId,
      'due_date': task.dueDate?.toIso8601String().split('T').first,
    });
  }

  @override
  Future<void> updateTask(TaskRecord task) async {
    if (!await _isSchemaReady()) {
      if (_fallback != null) {
        await _fallback!.updateTask(task);
      }
      return;
    }
    await _client.from(_tasksTable).update(<String, dynamic>{
      'title': task.title,
      'project_id': task.projectId,
      'status': _statusToStorage(task.status),
      'priority': _priorityToStorage(task.priority),
      'assignee_id': task.assigneeId,
      'due_date': task.dueDate?.toIso8601String().split('T').first,
    }).eq('id', task.id);
  }

  @override
  Future<void> deleteTask(String taskId) async {
    if (!await _isSchemaReady()) {
      if (_fallback != null) {
        await _fallback!.deleteTask(taskId);
      }
      return;
    }
    await _client.from(_tasksTable).delete().eq('id', taskId);
  }

  @override
  Future<void> createSubtask({
    required String taskId,
    required String title,
    required TaskStatus status,
  }) async {
    if (!await _isSchemaReady()) {
      if (_fallback != null) {
        await _fallback!.createSubtask(
          taskId: taskId,
          title: title,
          status: status,
        );
      }
      return;
    }
    final dynamic parent = await _client
        .from(_tasksTable)
        .select('tenant_id,project_id')
        .eq('id', taskId)
        .single();
    await _client.from(_tasksTable).insert(<String, dynamic>{
      'tenant_id': parent['tenant_id'],
      'project_id': parent['project_id'],
      'parent_task_id': taskId,
      'title': title,
      'status': _statusToStorage(status),
    });
  }

  @override
  Future<void> updateSubtask({
    required String taskId,
    required String subtaskId,
    required String title,
    required TaskStatus status,
  }) async {
    if (!await _isSchemaReady()) {
      if (_fallback != null) {
        await _fallback!.updateSubtask(
          taskId: taskId,
          subtaskId: subtaskId,
          title: title,
          status: status,
        );
      }
      return;
    }
    await _client.from(_tasksTable).update(<String, dynamic>{
      'title': title,
      'status': _statusToStorage(status),
    }).eq('id', subtaskId);
  }

  @override
  Future<void> deleteSubtask({
    required String taskId,
    required String subtaskId,
  }) async {
    if (!await _isSchemaReady()) {
      if (_fallback != null) {
        await _fallback!.deleteSubtask(taskId: taskId, subtaskId: subtaskId);
      }
      return;
    }
    await _client.from(_tasksTable).delete().eq('id', subtaskId);
  }

  @override
  Future<void> addComment({
    required String taskId,
    required String author,
    required String body,
  }) async {
    if (!await _isSchemaReady()) {
      if (_fallback != null) {
        await _fallback!.addComment(taskId: taskId, author: author, body: body);
      }
      return;
    }
    final ({String userId, String tenantId})? context = await _context();
    await _client.from(_commentsTable).insert(<String, dynamic>{
      'tenant_id': context?.tenantId,
      'task_id': taskId,
      'user_id': context?.userId,
      'body': body,
    });
  }

  @override
  Future<void> addAttachment({
    required String taskId,
    required String fileName,
    required String url,
    required String note,
  }) async {
    if (!await _isSchemaReady()) {
      if (_fallback != null) {
        await _fallback!.addAttachment(
          taskId: taskId,
          fileName: fileName,
          url: url,
          note: note,
        );
      }
      return;
    }
    final ({String userId, String tenantId})? context = await _context();
    await _client.from(_attachmentsTable).insert(<String, dynamic>{
      'tenant_id': context?.tenantId,
      'task_id': taskId,
      'user_id': context?.userId,
      'file_name': fileName,
      'file_path': url.isEmpty ? 'manual://$fileName' : url,
      'file_size': 1,
      'mime_type': 'text/plain',
    });
  }
}

class TasksController extends StateNotifier<TasksState> {
  TasksController(this._repository)
      : super(
          const TasksState(
            loading: true,
            tasks: <TaskRecord>[],
            projects: <TaskProjectOption>[],
            assignees: <TaskAssigneeOption>[],
          ),
        ) {
    load();
  }

  final TasksRepository _repository;

  Future<void> load() async {
    try {
      final List<TaskProjectOption> projects = await _repository.loadProjects();
      final List<TaskAssigneeOption> assignees =
          await _repository.loadAssignees();

      state = state.copyWith(
        loading: false,
        projects: projects,
        assignees: assignees,
        tasks: await _repository.loadTasks(
          projects: projects,
          assignees: assignees,
        ),
        clearError: true,
      );
    } catch (_) {
      state = state.copyWith(
        loading: false,
        error: 'No se pudieron cargar las tareas.',
      );
    }
  }

  Future<void> createTask(TaskRecord input) async {
    await _runMutation(() => _repository.createTask(input));
  }

  Future<void> updateTask(String _, TaskRecord updated) async {
    await _runMutation(() => _repository.updateTask(updated));
  }

  Future<void> deleteTask(String taskId) async {
    await _runMutation(() => _repository.deleteTask(taskId));
  }

  Future<void> createSubtask({
    required String taskId,
    required String title,
    required TaskStatus status,
  }) async {
    await _runMutation(
      () => _repository.createSubtask(
        taskId: taskId,
        title: title,
        status: status,
      ),
    );
  }

  Future<void> updateSubtask({
    required String taskId,
    required String subtaskId,
    required String title,
    required TaskStatus status,
  }) async {
    await _runMutation(
      () => _repository.updateSubtask(
        taskId: taskId,
        subtaskId: subtaskId,
        title: title,
        status: status,
      ),
    );
  }

  Future<void> deleteSubtask({
    required String taskId,
    required String subtaskId,
  }) async {
    await _runMutation(
      () => _repository.deleteSubtask(taskId: taskId, subtaskId: subtaskId),
    );
  }

  Future<void> addComment({
    required String taskId,
    required String author,
    required String body,
  }) async {
    await _runMutation(
      () => _repository.addComment(taskId: taskId, author: author, body: body),
    );
  }

  Future<void> addAttachment({
    required String taskId,
    required String fileName,
    required String url,
    required String note,
  }) async {
    await _runMutation(
      () => _repository.addAttachment(
        taskId: taskId,
        fileName: fileName,
        url: url,
        note: note,
      ),
    );
  }

  Future<void> _refreshTasks() async {
    state = state.copyWith(
      tasks: await _repository.loadTasks(
        projects: state.projects,
        assignees: state.assignees,
      ),
      clearError: true,
    );
  }

  Future<void> _runMutation(Future<void> Function() action) async {
    try {
      await action();
      await _refreshTasks();
    } catch (_) {
      state =
          state.copyWith(error: 'No se pudo guardar el cambio en Supabase.');
    }
  }
}

final Provider<TasksRepository> tasksRepositoryProvider =
    Provider<TasksRepository>((Ref ref) {
  final List<TaskProjectOption> projects = dashboardSnapshot.projects
      .map(
        (ProjectMonogramData item) =>
            TaskProjectOption(id: _slug(item.name), name: item.name),
      )
      .toList(growable: false);
  final List<TaskAssigneeOption> assignees = dashboardSnapshot.team
      .map(
        (TeamMemberData item) => TaskAssigneeOption(
          id: _slug(item.name),
          name: item.name,
          initials: item.initials,
        ),
      )
      .toList(growable: false);
  if (!SupabaseBootstrap.isConfigured) {
    return InMemoryTasksRepository(projects: projects, assignees: assignees);
  }
  return SupabaseTasksRepository(SupabaseBootstrap.client);
});

final StateNotifierProvider<TasksController, TasksState>
    tasksControllerProvider =
    StateNotifierProvider<TasksController, TasksState>(
  (Ref ref) => TasksController(ref.watch(tasksRepositoryProvider)),
);

class TasksPage extends ConsumerStatefulWidget {
  const TasksPage({super.key, this.openCreateOnStart = false});

  final bool openCreateOnStart;

  @override
  ConsumerState<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends ConsumerState<TasksPage> {
  String _projectFilter = _allFilterValue;
  bool _openedCreate = false;

  @override
  Widget build(BuildContext context) {
    final TasksState state = ref.watch(tasksControllerProvider);
    final List<TaskRecord> filteredTasks =
        _filteredTasks(state.tasks, _projectFilter);

    if (widget.openCreateOnStart && !_openedCreate && !state.loading) {
      _openedCreate = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openCreateTaskDialog(context, ref);
      });
    }

    if (state.loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (state.error != null) {
      return Center(
        child: SurfaceCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(state.error!,
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton.icon(
                onPressed: () =>
                    ref.read(tasksControllerProvider.notifier).load(),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('REINTENTAR'),
              ),
            ],
          ),
        ),
      );
    }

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
          Text(
            'WORKSPACE / TAREAS',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SectionHeader(
                  title: 'Gestion de tareas',
                  subtitle: 'GESTIÓN',
                  trailing: ElevatedButton.icon(
                    onPressed: () => _openCreateTaskDialog(context, ref),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('NUEVA TAREA'),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                DropdownButtonFormField<String>(
                  value: _projectFilter,
                  decoration: const InputDecoration(labelText: 'Proyecto'),
                  items: <DropdownMenuItem<String>>[
                    const DropdownMenuItem<String>(
                      value: _allFilterValue,
                      child: Text('Todos los proyectos'),
                    ),
                    ...state.projects.map(
                      (TaskProjectOption item) => DropdownMenuItem<String>(
                        value: item.id,
                        child: Text(item.name),
                      ),
                    ),
                  ],
                  onChanged: (String? value) {
                    if (value == null) {
                      return;
                    }
                    setState(() {
                      _projectFilter = value;
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (filteredTasks.isEmpty)
            const SurfaceCard(
              child: Text('No hay tareas para el filtro seleccionado.'),
            )
          else
            ...filteredTasks.map(
              (TaskRecord task) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: _TaskListCard(task: task),
              ),
            ),
        ],
      ),
    );
  }
}

class _TaskListCard extends ConsumerWidget {
  const _TaskListCard({required this.task});

  final TaskRecord task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DateFormat dateFormat = DateFormat('dd/MM/yyyy');

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(task.title,
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              const SizedBox(width: AppSpacing.md),
              ToneChip(
                label: taskStatusLabel(task.status),
                tone: taskStatusTone(task.status),
              ),
              const SizedBox(width: AppSpacing.sm),
              ToneChip(
                label: taskPriorityLabel(task.priority),
                tone: taskPriorityTone(task.priority),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(task.projectName,
              style: Theme.of(context).textTheme.labelMedium),
          if (task.description.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(task.description,
                style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              Text(
                'Asignado: ${task.assigneeName ?? 'Sin asignar'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                'Fecha: ${task.dueDate == null ? 'Sin fecha' : dateFormat.format(task.dueDate!)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                'Subtareas: ${task.subtasks.length}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                'Comentarios: ${task.comments.length}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          if (task.tags.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: task.tags
                  .map(
                      (String tag) => ToneChip(label: tag, tone: AppTone.slate))
                  .toList(growable: false),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: () => context.go(AppRoutes.taskDetail(task.id)),
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: const Text('VER'),
              ),
              OutlinedButton.icon(
                onPressed: () => _openEditTaskDialog(context, ref, task),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('EDITAR'),
              ),
              TextButton.icon(
                onPressed: () => _confirmDeleteTask(context, ref, task),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('ELIMINAR'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TaskDetailMvpPage extends ConsumerWidget {
  const TaskDetailMvpPage({required this.taskId, super.key});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TasksState state = ref.watch(tasksControllerProvider);
    if (state.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final TaskRecord? task =
        state.tasks.where((TaskRecord item) => item.id == taskId).firstOrNull;
    if (task == null) {
      return const Center(
        child: SurfaceCard(
          child: Text('La tarea no existe o fue eliminada.'),
        ),
      );
    }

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
          Text(
            'WORKSPACE / TAREAS / DETALLE',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SectionHeader(
                  title: task.title,
                  subtitle: 'TAREA',
                  trailing: Wrap(
                    spacing: AppSpacing.sm,
                    children: <Widget>[
                      ToneChip(
                        label: taskStatusLabel(task.status),
                        tone: taskStatusTone(task.status),
                      ),
                      ToneChip(
                        label: taskPriorityLabel(task.priority),
                        tone: taskPriorityTone(task.priority),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(task.description,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    Text(
                      'Proyecto: ${task.projectName}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      'Asignado: ${task.assigneeName ?? 'Sin asignar'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    OutlinedButton.icon(
                      onPressed: () => _openEditTaskDialog(context, ref, task),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('EDITAR'),
                    ),
                    TextButton.icon(
                      onPressed: () => _confirmDeleteTask(context, ref, task),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('ELIMINAR'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _SubtasksPanel(task: task),
          const SizedBox(height: AppSpacing.lg),
          _CommentsPanel(task: task),
          const SizedBox(height: AppSpacing.lg),
          _AttachmentsPanel(task: task),
        ],
      ),
    );
  }
}

class _SubtasksPanel extends ConsumerWidget {
  const _SubtasksPanel({required this.task});

  final TaskRecord task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(
            title: 'Subtareas',
            subtitle: 'CRUD',
            trailing: OutlinedButton.icon(
              onPressed: () => _openSubtaskDialog(
                context,
                ref,
                taskId: task.id,
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('NUEVA'),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (task.subtasks.isEmpty)
            const Text('No hay subtareas registradas.')
          else
            ...task.subtasks.map(
              (SubtaskRecord subtask) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: context.colors.panelElevated,
                    borderRadius: AppRadius.card,
                    border: Border.all(color: context.colors.stroke),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              subtask.title,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            ToneChip(
                              label: taskStatusLabel(subtask.status),
                              tone: taskStatusTone(subtask.status),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _openSubtaskDialog(
                          context,
                          ref,
                          taskId: task.id,
                          subtask: subtask,
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                      ),
                      IconButton(
                        onPressed: () => _confirmDeleteSubtask(
                          context,
                          ref,
                          taskId: task.id,
                          subtaskId: subtask.id,
                        ),
                        icon: const Icon(Icons.delete_outline, size: 18),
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

class _CommentsPanel extends ConsumerStatefulWidget {
  const _CommentsPanel({required this.task});

  final TaskRecord task;

  @override
  ConsumerState<_CommentsPanel> createState() => _CommentsPanelState();
}

class _CommentsPanelState extends ConsumerState<_CommentsPanel> {
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(title: 'Comentarios', subtitle: 'TASK FEED'),
          const SizedBox(height: AppSpacing.lg),
          if (widget.task.comments.isEmpty)
            const Text('No hay comentarios todavia.')
          else
            ...widget.task.comments.map(
              (TaskCommentRecord item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: context.colors.panelElevated,
                    borderRadius: AppRadius.card,
                    border: Border.all(color: context.colors.stroke),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(item.author,
                          style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.xs),
                      Text(item.body,
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _commentController,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Nuevo comentario',
              hintText: 'Escribe un comentario para la tarea',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton.icon(
            onPressed: () async {
              final String value = _commentController.text.trim();
              if (value.isEmpty) {
                showFeatureSnackBar(
                    context, 'El comentario no puede estar vacio.');
                return;
              }
              await ref.read(tasksControllerProvider.notifier).addComment(
                    taskId: widget.task.id,
                    author: currentUser.name,
                    body: value,
                  );
              _commentController.clear();
            },
            icon: const Icon(Icons.send_rounded, size: 18),
            label: const Text('ANADIR COMENTARIO'),
          ),
        ],
      ),
    );
  }
}

class _AttachmentsPanel extends ConsumerWidget {
  const _AttachmentsPanel({required this.task});

  final TaskRecord task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(
            title: 'Adjuntos',
            subtitle: 'SOPORTE MVP',
            trailing: OutlinedButton.icon(
              onPressed: () => _openAttachmentDialog(context, ref, task.id),
              icon: const Icon(Icons.attach_file_rounded, size: 18),
              label: const Text('ANADIR'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Este MVP guarda metadatos del adjunto (nombre, enlace y nota).',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (task.attachments.isEmpty)
            const Text('No hay adjuntos registrados.')
          else
            ...task.attachments.map(
              (TaskAttachmentRecord item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: context.colors.panelElevated,
                    borderRadius: AppRadius.card,
                    border: Border.all(color: context.colors.stroke),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(item.fileName,
                          style: Theme.of(context).textTheme.titleSmall),
                      if (item.url.trim().isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.xs),
                        Text(item.url,
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                      if (item.note.trim().isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.xs),
                        Text(item.note,
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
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

class _TaskFormDialog extends StatefulWidget {
  const _TaskFormDialog({
    required this.projects,
    required this.assignees,
    this.initialTask,
  });

  final List<TaskProjectOption> projects;
  final List<TaskAssigneeOption> assignees;
  final TaskRecord? initialTask;

  @override
  State<_TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<_TaskFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _tagsController;
  late String _projectId;
  late TaskStatus _status;
  late TaskPriority _priority;
  String? _assigneeId;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    final TaskRecord? initialTask = widget.initialTask;
    _titleController = TextEditingController(text: initialTask?.title ?? '');
    _descriptionController = TextEditingController(
      text: initialTask?.description ?? '',
    );
    _tagsController = TextEditingController(
      text: initialTask?.tags.join(', ') ?? '',
    );
    _projectId =
        initialTask?.projectId ?? widget.projects.firstOrNull?.id ?? '';
    _status = initialTask?.status ?? TaskStatus.todo;
    _priority = initialTask?.priority ?? TaskPriority.medium;
    _assigneeId = initialTask?.assigneeId;
    _dueDate = initialTask?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool editMode = widget.initialTask != null;
    final DateFormat dateFormat = DateFormat('dd/MM/yyyy');

    return AlertDialog(
      title: Text(editMode ? 'Editar tarea' : 'Nueva tarea'),
      content: SizedBox(
        width: 620,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Titulo'),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'El titulo es obligatorio.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(labelText: 'Descripcion'),
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  value: _projectId.isEmpty ? null : _projectId,
                  decoration: const InputDecoration(labelText: 'Proyecto'),
                  items: widget.projects
                      .map(
                        (TaskProjectOption item) => DropdownMenuItem<String>(
                          value: item.id,
                          child: Text(item.name),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (String? value) {
                    if (value == null) {
                      return;
                    }
                    setState(() {
                      _projectId = value;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<TaskStatus>(
                  value: _status,
                  decoration: const InputDecoration(labelText: 'Estado'),
                  items: TaskStatus.values
                      .map(
                        (TaskStatus value) => DropdownMenuItem<TaskStatus>(
                          value: value,
                          child: Text(taskStatusLabel(value)),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (TaskStatus? value) {
                    if (value == null) {
                      return;
                    }
                    setState(() {
                      _status = value;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<TaskPriority>(
                  value: _priority,
                  decoration: const InputDecoration(labelText: 'Prioridad'),
                  items: TaskPriority.values
                      .map(
                        (TaskPriority value) => DropdownMenuItem<TaskPriority>(
                          value: value,
                          child: Text(taskPriorityLabel(value)),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (TaskPriority? value) {
                    if (value == null) {
                      return;
                    }
                    setState(() {
                      _priority = value;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  value: _assigneeId,
                  decoration: const InputDecoration(labelText: 'Asignado a'),
                  items: <DropdownMenuItem<String>>[
                    const DropdownMenuItem<String>(
                      value: '',
                      child: Text('Sin asignar'),
                    ),
                    ...widget.assignees.map(
                      (TaskAssigneeOption item) => DropdownMenuItem<String>(
                        value: item.id,
                        child: Text(item.name),
                      ),
                    ),
                  ],
                  onChanged: (String? value) {
                    setState(() {
                      _assigneeId =
                          value == null || value.isEmpty ? null : value;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _tagsController,
                  decoration: const InputDecoration(
                    labelText: 'Etiquetas',
                    hintText: 'backend, bug, sprint-4',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: () async {
                    final DateTime now = DateTime.now();
                    final DateTime? value = await showDatePicker(
                      context: context,
                      firstDate: DateTime(now.year - 2),
                      lastDate: DateTime(now.year + 2),
                      initialDate: _dueDate ?? now,
                    );
                    if (value == null) {
                      return;
                    }
                    setState(() {
                      _dueDate = value;
                    });
                  },
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text(
                    _dueDate == null
                        ? 'Sin fecha'
                        : 'Vence: ${dateFormat.format(_dueDate!)}',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('CANCELAR'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) {
              return;
            }
            final TaskProjectOption project = widget.projects
                    .where((TaskProjectOption item) => item.id == _projectId)
                    .firstOrNull ??
                widget.projects.first;
            final TaskAssigneeOption? assignee = widget.assignees
                .where((TaskAssigneeOption item) => item.id == _assigneeId)
                .firstOrNull;
            final List<String> tags = _tagsController.text
                .split(',')
                .map((String item) => item.trim())
                .where((String item) => item.isNotEmpty)
                .toList(growable: false);

            Navigator.of(context).pop(
              TaskRecord(
                id: widget.initialTask?.id ?? _id('task'),
                title: _titleController.text.trim(),
                description: _descriptionController.text.trim(),
                projectId: project.id,
                projectName: project.name,
                status: _status,
                priority: _priority,
                assigneeId: assignee?.id,
                assigneeName: assignee?.name,
                tags: tags,
                dueDate: _dueDate,
                subtasks: widget.initialTask?.subtasks ?? <SubtaskRecord>[],
                comments: widget.initialTask?.comments ?? <TaskCommentRecord>[],
                attachments:
                    widget.initialTask?.attachments ?? <TaskAttachmentRecord>[],
                createdAt: widget.initialTask?.createdAt ?? DateTime.now(),
              ),
            );
          },
          child: Text(editMode ? 'GUARDAR' : 'CREAR'),
        ),
      ],
    );
  }
}

Future<void> _openCreateTaskDialog(BuildContext context, WidgetRef ref) async {
  final TasksState state = ref.read(tasksControllerProvider);
  if (state.projects.isEmpty) {
    showFeatureSnackBar(
        context, 'No hay proyectos disponibles para crear tareas.');
    return;
  }
  final TaskRecord? created = await showDialog<TaskRecord>(
    context: context,
    builder: (BuildContext context) => _TaskFormDialog(
      projects: state.projects,
      assignees: state.assignees,
    ),
  );
  if (created == null || !context.mounted) {
    return;
  }
  await ref.read(tasksControllerProvider.notifier).createTask(created);
  if (!context.mounted) {
    return;
  }
  showFeatureSnackBar(context, 'Tarea creada correctamente.');
}

Future<void> _openEditTaskDialog(
  BuildContext context,
  WidgetRef ref,
  TaskRecord task,
) async {
  final TasksState state = ref.read(tasksControllerProvider);
  final TaskRecord? edited = await showDialog<TaskRecord>(
    context: context,
    builder: (BuildContext context) => _TaskFormDialog(
      projects: state.projects,
      assignees: state.assignees,
      initialTask: task,
    ),
  );
  if (edited == null || !context.mounted) {
    return;
  }
  await ref.read(tasksControllerProvider.notifier).updateTask(task.id, edited);
  if (!context.mounted) {
    return;
  }
  showFeatureSnackBar(context, 'Tarea actualizada correctamente.');
}

Future<void> _confirmDeleteTask(
  BuildContext context,
  WidgetRef ref,
  TaskRecord task,
) async {
  final bool? confirm = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: const Text('Eliminar tarea'),
      content: Text(
          'Se eliminara "${task.title}". Esta accion no se puede deshacer.'),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('CANCELAR'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('ELIMINAR'),
        ),
      ],
    ),
  );
  if (confirm != true || !context.mounted) {
    return;
  }
  await ref.read(tasksControllerProvider.notifier).deleteTask(task.id);
  if (!context.mounted) {
    return;
  }
  if (GoRouterState.of(context).matchedLocation ==
      AppRoutes.taskDetail(task.id)) {
    context.go(AppRoutes.tasks);
  }
  showFeatureSnackBar(context, 'Tarea eliminada.');
}

Future<void> _openSubtaskDialog(
  BuildContext context,
  WidgetRef ref, {
  required String taskId,
  SubtaskRecord? subtask,
}) async {
  final TextEditingController titleController = TextEditingController(
    text: subtask?.title ?? '',
  );
  TaskStatus status = subtask?.status ?? TaskStatus.todo;
  final SubtaskDraft? draft = await showDialog<SubtaskDraft>(
    context: context,
    builder: (BuildContext context) => StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) => AlertDialog(
        title: Text(subtask == null ? 'Nueva subtarea' : 'Editar subtarea'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Titulo'),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<TaskStatus>(
              value: status,
              decoration: const InputDecoration(labelText: 'Estado'),
              items: TaskStatus.values
                  .map(
                    (TaskStatus value) => DropdownMenuItem<TaskStatus>(
                      value: value,
                      child: Text(taskStatusLabel(value)),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (TaskStatus? value) {
                if (value == null) {
                  return;
                }
                setState(() {
                  status = value;
                });
              },
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            onPressed: () {
              final String title = titleController.text.trim();
              if (title.isEmpty) {
                showFeatureSnackBar(
                  context,
                  'El titulo de la subtarea es obligatorio.',
                );
                return;
              }
              Navigator.of(
                context,
              ).pop(SubtaskDraft(title: title, status: status));
            },
            child: const Text('GUARDAR'),
          ),
        ],
      ),
    ),
  );
  titleController.dispose();
  if (draft == null) {
    return;
  }
  if (subtask == null) {
    await ref.read(tasksControllerProvider.notifier).createSubtask(
          taskId: taskId,
          title: draft.title,
          status: draft.status,
        );
  } else {
    await ref.read(tasksControllerProvider.notifier).updateSubtask(
          taskId: taskId,
          subtaskId: subtask.id,
          title: draft.title,
          status: draft.status,
        );
  }
}

Future<void> _confirmDeleteSubtask(
  BuildContext context,
  WidgetRef ref, {
  required String taskId,
  required String subtaskId,
}) async {
  final bool? confirm = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: const Text('Eliminar subtarea'),
      content: const Text('Esta subtarea se eliminara definitivamente.'),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('CANCELAR'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('ELIMINAR'),
        ),
      ],
    ),
  );
  if (confirm != true) {
    return;
  }
  await ref.read(tasksControllerProvider.notifier).deleteSubtask(
        taskId: taskId,
        subtaskId: subtaskId,
      );
}

Future<void> _openAttachmentDialog(
  BuildContext context,
  WidgetRef ref,
  String taskId,
) async {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController urlController = TextEditingController();
  final TextEditingController noteController = TextEditingController();
  final AttachmentDraft? draft = await showDialog<AttachmentDraft>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: const Text('Nuevo adjunto'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: nameController,
            decoration: const InputDecoration(labelText: 'Nombre del archivo'),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: urlController,
            decoration: const InputDecoration(
              labelText: 'URL (opcional)',
              hintText: 'https://...',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: noteController,
            decoration: const InputDecoration(labelText: 'Nota'),
            minLines: 2,
            maxLines: 4,
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('CANCELAR'),
        ),
        ElevatedButton(
          onPressed: () {
            final String fileName = nameController.text.trim();
            if (fileName.isEmpty) {
              showFeatureSnackBar(
                context,
                'El nombre del adjunto es obligatorio.',
              );
              return;
            }
            Navigator.of(context).pop(
              AttachmentDraft(
                fileName: fileName,
                url: urlController.text.trim(),
                note: noteController.text.trim(),
              ),
            );
          },
          child: const Text('ANADIR'),
        ),
      ],
    ),
  );
  nameController.dispose();
  urlController.dispose();
  noteController.dispose();
  if (draft == null) {
    return;
  }
  await ref.read(tasksControllerProvider.notifier).addAttachment(
        taskId: taskId,
        fileName: draft.fileName,
        url: draft.url,
        note: draft.note,
      );
}

class SubtaskDraft {
  const SubtaskDraft({required this.title, required this.status});

  final String title;
  final TaskStatus status;
}

class AttachmentDraft {
  const AttachmentDraft({
    required this.fileName,
    required this.url,
    required this.note,
  });

  final String fileName;
  final String url;
  final String note;
}

List<TaskRecord> _filteredTasks(List<TaskRecord> tasks, String projectFilter) {
  if (projectFilter == _allFilterValue) {
    return tasks;
  }
  return tasks
      .where((TaskRecord item) => item.projectId == projectFilter)
      .toList(growable: false);
}

String taskStatusLabel(TaskStatus status) {
  switch (status) {
    case TaskStatus.todo:
      return 'Pendiente';
    case TaskStatus.inProgress:
      return 'En progreso';
    case TaskStatus.done:
      return 'Completada';
    case TaskStatus.blocked:
      return 'Bloqueada';
  }
}

AppTone taskStatusTone(TaskStatus status) {
  switch (status) {
    case TaskStatus.todo:
      return AppTone.slate;
    case TaskStatus.inProgress:
      return AppTone.amber;
    case TaskStatus.done:
      return AppTone.sky;
    case TaskStatus.blocked:
      return AppTone.coral;
  }
}

String taskPriorityLabel(TaskPriority priority) {
  switch (priority) {
    case TaskPriority.low:
      return 'LOW';
    case TaskPriority.medium:
      return 'MEDIUM';
    case TaskPriority.high:
      return 'HIGH';
    case TaskPriority.urgent:
      return 'URGENT';
  }
}

AppTone taskPriorityTone(TaskPriority priority) {
  switch (priority) {
    case TaskPriority.low:
      return AppTone.sky;
    case TaskPriority.medium:
      return AppTone.mint;
    case TaskPriority.high:
      return AppTone.amber;
    case TaskPriority.urgent:
      return AppTone.coral;
  }
}

String _statusToStorage(TaskStatus status) {
  switch (status) {
    case TaskStatus.todo:
      return 'todo';
    case TaskStatus.inProgress:
      return 'in_progress';
    case TaskStatus.done:
      return 'done';
    case TaskStatus.blocked:
      return 'blocked';
  }
}

TaskStatus _statusFromStorage(String value) {
  switch (value.toLowerCase().trim()) {
    case 'todo':
      return TaskStatus.todo;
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

String _priorityToStorage(TaskPriority priority) {
  switch (priority) {
    case TaskPriority.low:
      return 'low';
    case TaskPriority.medium:
      return 'medium';
    case TaskPriority.high:
      return 'high';
    case TaskPriority.urgent:
      return 'urgent';
  }
}

TaskPriority _priorityFromStorage(String value) {
  switch (value.toLowerCase().trim()) {
    case 'low':
      return TaskPriority.low;
    case 'medium':
      return TaskPriority.medium;
    case 'high':
      return TaskPriority.high;
    case 'urgent':
      return TaskPriority.urgent;
    default:
      return TaskPriority.medium;
  }
}

String _slug(String value) {
  return value
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'(^-|-$)'), '');
}

String _initials(String value) {
  final List<String> parts = value
      .trim()
      .split(RegExp(r'\s+'))
      .where((String item) => item.isNotEmpty)
      .toList(growable: false);
  if (parts.isEmpty) {
    return 'NA';
  }
  String head(String source) => source.isEmpty ? '' : source[0];
  if (parts.length == 1) {
    final String single = parts.first;
    final String two = single.length >= 2 ? single.substring(0, 2) : single;
    return two.toUpperCase();
  }
  return (head(parts.first) + head(parts.last)).toUpperCase();
}

String _id(String prefix) {
  return '$prefix-${DateTime.now().microsecondsSinceEpoch}';
}

const String _allFilterValue = '__all__';

List<TaskRecord> _seedTasks(
  List<TaskProjectOption> projects,
  List<TaskAssigneeOption> assignees,
) {
  final TaskProjectOption defaultProject = projects.first;
  final TaskProjectOption secondProject =
      projects.length > 1 ? projects[1] : defaultProject;
  final TaskAssigneeOption? firstAssignee = assignees.firstOrNull;
  final TaskAssigneeOption? secondAssignee =
      assignees.length > 1 ? assignees[1] : firstAssignee;

  return <TaskRecord>[
    TaskRecord(
      id: 'rbac-multiempresa',
      title: 'RBAC multiempresa',
      description:
          'Cubrir edge cases de permisos por recurso y rol en el modulo principal.',
      projectId: defaultProject.id,
      projectName: defaultProject.name,
      status: TaskStatus.inProgress,
      priority: TaskPriority.high,
      assigneeId: firstAssignee?.id,
      assigneeName: firstAssignee?.name,
      tags: const <String>['backend', 'seguridad'],
      dueDate: DateTime.now().add(const Duration(days: 2)),
      subtasks: <SubtaskRecord>[
        SubtaskRecord(
          id: 'sub-rbac-1',
          title: 'Validar permisos tenant',
          status: TaskStatus.done,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
        SubtaskRecord(
          id: 'sub-rbac-2',
          title: 'Tests de policy por recurso',
          status: TaskStatus.inProgress,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ],
      comments: <TaskCommentRecord>[
        TaskCommentRecord(
          id: 'com-rbac-1',
          author: currentUser.name,
          body: 'Priorizar este bloque para cierre del sprint.',
          createdAt: DateTime.now().subtract(const Duration(hours: 10)),
        ),
      ],
      attachments: const <TaskAttachmentRecord>[],
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    TaskRecord(
      id: 'board-responsive',
      title: 'Resumen del tablero',
      description: 'Ajustar vista tablet y mobile en el shell principal.',
      projectId: secondProject.id,
      projectName: secondProject.name,
      status: TaskStatus.todo,
      priority: TaskPriority.medium,
      assigneeId: secondAssignee?.id,
      assigneeName: secondAssignee?.name,
      tags: const <String>['frontend', 'responsive'],
      dueDate: DateTime.now().add(const Duration(days: 5)),
      subtasks: const <SubtaskRecord>[],
      comments: const <TaskCommentRecord>[],
      attachments: const <TaskAttachmentRecord>[],
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    TaskRecord(
      id: 'ai-summary',
      title: 'AI summary',
      description: 'Pulir copia del resumen ejecutivo y estados vacios.',
      projectId: defaultProject.id,
      projectName: defaultProject.name,
      status: TaskStatus.blocked,
      priority: TaskPriority.urgent,
      assigneeId: null,
      assigneeName: null,
      tags: const <String>['copy', 'ux'],
      dueDate: null,
      subtasks: const <SubtaskRecord>[],
      comments: const <TaskCommentRecord>[],
      attachments: const <TaskAttachmentRecord>[],
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
  ];
}
