import '../models/project.dart';

import '../../../../shared/services/base_repository.dart';



/// Repositorio que gestiona las operaciones CRUD sobre la tabla `public.projects`.

///

/// Todas las consultas incluyen filtro por `tenant_id` para garantizar

/// el aislamiento de datos multi-tenant.

class ProjectRepository extends BaseRepository {

  /// Devuelve todos los proyectos del tenant especificado,

  /// ordenados de más reciente a más antiguo.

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



  /// Crea un nuevo proyecto en el tenant indicado y devuelve el registro creado.

  ///

  /// Lanza una excepción de Supabase si la operación falla

  /// (ej. violación de RLS o restricción de unicidad).

  Future<Project> createProject({

    required String tenantId,

    required String name,

    String? description,

  }) async {

    final Map<String, dynamic> payload = <String, dynamic>{

      'tenant_id': tenantId,

      'name': name,

      if (description != null && description.isNotEmpty)

        'client_name': description,

    };



    final dynamic row =

        await client.from('projects').insert(payload).select().single();



    return Project.fromMap(row as Map<String, dynamic>);

  }



  /// Actualiza los campos editables de un proyecto existente.

  ///

  /// La consulta filtra por `id` y `tenant_id` para respetar el ámbito

  /// multi-tenant incluso si las RLS policies están desactivadas en dev.

  Future<void> updateProject(Project project) async {

    await client

        .from('projects')

        .update(<String, dynamic>{

          'name': project.name,

          'client_name': project.description,

          'status': project.status,

          if (project.startDate != null)

            'start_date':

                project.startDate!.toIso8601String().substring(0, 10),

          if (project.endDate != null)

            'end_date_est':

                project.endDate!.toIso8601String().substring(0, 10),

          'updated_at': DateTime.now().toUtc().toIso8601String(),

        })

        .eq('id', project.id)

        .eq('tenant_id', project.tenantId);

  }



  /// Elimina el proyecto con el [projectId] dado.

  ///

  /// La operación está sujeta a las cascadas definidas en el esquema

  /// (tasks, milestones, project_members se eliminan automáticamente).

  Future<void> deleteProject(String projectId) async {

    await client.from('projects').delete().eq('id', projectId);

  }

}

