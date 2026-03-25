import '../models/project.dart';
import '../../../../shared/services/base_repository.dart';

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

class ProjectMemberInput {
  const ProjectMemberInput({required this.userId, required this.projectRole});

  final String userId;
  final String projectRole;
}

class ProjectRepository extends BaseRepository {
  Future<List<Project>> getProjects(String tenantId) async {
    final List<dynamic> rows = await client
        .from('projects')
        .select()
        .eq('tenant_id', tenantId)
        .order('created_at', ascending: false);

    return rows
        .map((dynamic r) => Project.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  Future<List<ProjectUserOption>> getTenantUsers(String tenantId) async {
    final List<dynamic> rows = await client
        .from('users')
        .select('id,name,email,status')
        .eq('tenant_id', tenantId)
        .eq('status', 'active')
        .order('name');

    return rows
        .map(
          (dynamic row) => ProjectUserOption(
            id: row['id'] as String,
            name: ((row['name'] as String?) ?? '').trim(),
            email: ((row['email'] as String?) ?? '').trim(),
          ),
        )
        .where((ProjectUserOption user) => user.name.isNotEmpty)
        .toList(growable: false);
  }

  Future<List<ProjectMemberInput>> getProjectMembers(String projectId) async {
    final List<dynamic> rows = await client
        .from('project_members')
        .select('user_id,project_role')
        .eq('project_id', projectId);

    return rows
        .map(
          (dynamic row) => ProjectMemberInput(
            userId: row['user_id'] as String,
            projectRole: (row['project_role'] as String?) ?? 'member',
          ),
        )
        .toList(growable: false);
  }

  Future<Project> createProject({
    required String tenantId,
    required String name,
    String? description,
    String status = 'active',
    double? budgetHours,
  }) async {
    final Map<String, dynamic> payload = <String, dynamic>{
      'tenant_id': tenantId,
      'name': name,
      'status': status,
      if (description != null && description.isNotEmpty)
        'client_name': description,
      if (budgetHours != null) 'budget_hours': budgetHours,
    };

    final dynamic row =
        await client.from('projects').insert(payload).select().single();

    return Project.fromMap(row as Map<String, dynamic>);
  }

  Future<void> updateProject(Project project) async {
    await client
        .from('projects')
        .update(<String, dynamic>{
          'name': project.name,
          'client_name': project.description,
          'status': project.status,
          'budget_hours': project.budgetHours,
          if (project.startDate != null)
            'start_date': project.startDate!.toIso8601String().substring(0, 10),
          if (project.endDate != null)
            'end_date_est': project.endDate!.toIso8601String().substring(0, 10),
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', project.id)
        .eq('tenant_id', project.tenantId);
  }

  Future<void> updateProjectStatus({
    required String projectId,
    required String tenantId,
    required String status,
  }) async {
    await client
        .from('projects')
        .update(<String, dynamic>{
          'status': status,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', projectId)
        .eq('tenant_id', tenantId);
  }

  Future<void> replaceProjectMembers({
    required String projectId,
    required String tenantId,
    required List<ProjectMemberInput> members,
    required String currentUserId,
  }) async {
    await client.from('project_members').delete().eq('project_id', projectId);

    final List<ProjectMemberInput> source = members.isEmpty
        ? <ProjectMemberInput>[
            ProjectMemberInput(userId: currentUserId, projectRole: 'owner'),
          ]
        : members;

    await client.from('project_members').insert(
          source
              .map(
                (ProjectMemberInput item) => <String, dynamic>{
                  'project_id': projectId,
                  'user_id': item.userId,
                  'tenant_id': tenantId,
                  'project_role': _safeRole(item.projectRole),
                },
              )
              .toList(growable: false),
        );
  }

  Future<void> deleteProject(String projectId) async {
    await client.from('projects').delete().eq('id', projectId);
  }

  String _safeRole(String role) {
    switch (role) {
      case 'owner':
      case 'manager':
      case 'member':
      case 'viewer':
        return role;
      default:
        return 'member';
    }
  }
}
