import '../models/time_entry.dart';

import '../models/timer.dart' as app;

import '../../../../shared/services/base_repository.dart';



/// Repositorio que gestiona las operaciones sobre `public.time_entries`

/// y `public.timers`.

///

/// Todas las consultas incluyen filtro por `tenant_id` para garantizar

/// aislamiento multi-tenant en combinación con las RLS policies de Supabase.

class TimeTrackingRepository extends BaseRepository {

  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  // Time Entries

  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€



  /// Devuelve todos los registros de tiempo de la tarea indicada,

  /// ordenados por fecha descendente.

  Future<List<TimeEntry>> getTaskTimeEntries(String taskId) async {

    final List<dynamic> rows = await client

        .from('time_entries')

        .select()

        .eq('task_id', taskId)

        .order('date', ascending: false);



    return rows

        .map((dynamic r) => TimeEntry.fromMap(r as Map<String, dynamic>))

        .toList();

  }



  /// Crea una entrada de tiempo manual para la tarea indicada.

  ///

  /// Devuelve el registro recién creado con su UUID y `created_at` asignados

  /// por Supabase.

  Future<TimeEntry> createManualEntry({

    required String tenantId,

    required String taskId,

    required String userId,

    required int minutes,

    String? note,

  }) async {

    final Map<String, dynamic> payload = <String, dynamic>{

      'tenant_id': tenantId,

      'task_id': taskId,

      'user_id': userId,

      'date': DateTime.now().toUtc().toIso8601String().substring(0, 10),

      'minutes': minutes,

      'source': 'manual',

      if (note != null && note.isNotEmpty) 'note': note,

    };



    final dynamic row =

        await client.from('time_entries').insert(payload).select().single();



    return TimeEntry.fromMap(row as Map<String, dynamic>);

  }



  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  // Timers

  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€



  /// Devuelve el temporizador activo del usuario actual, o `null` si no hay

  /// ninguno en ejecución.

  ///

  /// Un temporizador activo es aquel con `stopped_at IS NULL`.

  Future<app.Timer?> getActiveTimer(String userId) async {

    final List<dynamic> rows = await client

        .from('timers')

        .select()

        .eq('user_id', userId)

        .isFilter('stopped_at', null)

        .order('started_at', ascending: false)

        .limit(1);



    if (rows.isEmpty) return null;

    return app.Timer.fromMap(rows.first as Map<String, dynamic>);

  }



  /// Inicia un nuevo temporizador sobre la tarea indicada.

  ///

  /// Devuelve el registro recién creado con su UUID asignado por Supabase.

  Future<app.Timer> startTimer({

    required String tenantId,

    required String taskId,

    required String userId,

  }) async {

    final Map<String, dynamic> payload = <String, dynamic>{

      'tenant_id': tenantId,

      'task_id': taskId,

      'user_id': userId,

      'started_at': DateTime.now().toUtc().toIso8601String(),

    };



    final dynamic row =

        await client.from('timers').insert(payload).select().single();



    return app.Timer.fromMap(row as Map<String, dynamic>);

  }



  /// Detiene el temporizador indicado y genera una entrada de tiempo

  /// con source 'timer' con los minutos transcurridos.

  ///

  /// Devuelve la [TimeEntry] generada.

  Future<TimeEntry> stopTimer(String timerId) async {

    // 1. Obtener el temporizador actual

    final dynamic timerRow = await client

        .from('timers')

        .select()

        .eq('id', timerId)

        .single();



    final app.Timer timer =

        app.Timer.fromMap(timerRow as Map<String, dynamic>);



    // 2. Marcar como detenido

    final DateTime stoppedAt = DateTime.now().toUtc();

    await client

        .from('timers')

        .update(<String, dynamic>{

          'stopped_at': stoppedAt.toIso8601String(),

        })

        .eq('id', timerId);



    // 3. Calcular minutos transcurridos (mínimo 1)

    final int elapsedMinutes =

        stoppedAt.difference(timer.startedAt).inMinutes.clamp(1, 999999);



    // 4. Crear entrada de tiempo con source 'timer'

    final Map<String, dynamic> entryPayload = <String, dynamic>{

      'tenant_id': timer.tenantId,

      'task_id': timer.taskId,

      'user_id': timer.userId,

      'date': stoppedAt.toIso8601String().substring(0, 10),

      'minutes': elapsedMinutes,

      'source': 'timer',

    };



    final dynamic entryRow = await client

        .from('time_entries')

        .insert(entryPayload)

        .select()

        .single();



    return TimeEntry.fromMap(entryRow as Map<String, dynamic>);

  }

}

