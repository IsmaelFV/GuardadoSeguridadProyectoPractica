import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../../data/repositories/time_tracking_repository.dart';

import '../../data/models/time_entry.dart';

import '../../data/models/timer.dart' as app;

import '../../../auth/presentation/providers/auth_provider.dart';

import '../../../auth/presentation/providers/tenant_provider.dart';



// ---------------------------------------------------------------------------

// Repositorio

// ---------------------------------------------------------------------------



/// Instancia Ãºnica del repositorio de time tracking.

final timeTrackingRepositoryProvider = Provider<TimeTrackingRepository>(

  (Ref ref) => TimeTrackingRepository(),

);



// ---------------------------------------------------------------------------

// Lista de entradas de tiempo  (reactiva a taskId y tenant activo)

// ---------------------------------------------------------------------------



/// Lista de registros de tiempo de una tarea concreta.

///

/// Acepta [taskId] como parámetro de familia y observa

/// [currentTenantProvider] para invalidarse automáticamente cuando

/// el usuario cambia de workspace.

final taskTimeEntriesProvider =

    FutureProvider.autoDispose.family<List<TimeEntry>, String>(

  (ref, String taskId) async {

    final tenant = ref.watch(currentTenantProvider);

    if (tenant == null) return <TimeEntry>[];



    return ref

        .read(timeTrackingRepositoryProvider)

        .getTaskTimeEntries(taskId);

  },

);



// ---------------------------------------------------------------------------

// Temporizador activo  (reactivo al usuario autenticado)

// ---------------------------------------------------------------------------



/// Temporizador activo del usuario actual, o `null` si no hay ninguno.

///

/// Observa [currentAuthUserProvider] para invalidarse al cambiar de sesión.

final activeTimerProvider = FutureProvider.autoDispose<app.Timer?>(

  (ref) async {

    final user = ref.watch(currentAuthUserProvider);

    if (user == null) return null;



    return ref

        .read(timeTrackingRepositoryProvider)

        .getActiveTimer(user.id);

  },

);



// ---------------------------------------------------------------------------

// Controlador de mutaciones

// ---------------------------------------------------------------------------



/// Controla las operaciones de escritura sobre time entries y timers

/// (crear entrada manual, iniciar/detener temporizador).

///

/// El estado es [AsyncValue<void>]: `loading` durante la operación,

/// `data(null)` al completar, `error(...)` si falla.

/// Tras cada mutación exitosa invalida los providers relacionados para

/// forzar recarga.

class TimerController extends StateNotifier<AsyncValue<void>> {

  TimerController(this._ref) : super(const AsyncValue.data(null));



  final Ref _ref;



  /// Crea una entrada de tiempo manual para la tarea indicada.

  Future<void> createManualEntry({

    required String tenantId,

    required String taskId,

    required int minutes,

    String? note,

  }) async {

    state = const AsyncValue.loading();

    try {

      final user = _ref.read(currentAuthUserProvider);

      if (user == null) throw Exception('No hay usuario autenticado.');



      await _ref.read(timeTrackingRepositoryProvider).createManualEntry(

            tenantId: tenantId,

            taskId: taskId,

            userId: user.id,

            minutes: minutes,

            note: note,

          );

      _ref.invalidate(taskTimeEntriesProvider(taskId));

      state = const AsyncValue.data(null);

    } catch (e, s) {

      state = AsyncValue.error(e, s);

    }

  }



  /// Inicia un nuevo temporizador sobre la tarea indicada.

  ///

  /// Si ya hay un temporizador activo, lo detiene antes de iniciar uno nuevo.

  Future<void> startTimer({

    required String tenantId,

    required String taskId,

  }) async {

    state = const AsyncValue.loading();

    try {

      final user = _ref.read(currentAuthUserProvider);

      if (user == null) throw Exception('No hay usuario autenticado.');



      // Detener temporizador previo si existe

      final existingTimer = await _ref

          .read(timeTrackingRepositoryProvider)

          .getActiveTimer(user.id);

      if (existingTimer != null) {

        await _ref

            .read(timeTrackingRepositoryProvider)

            .stopTimer(existingTimer.id);

        _ref.invalidate(taskTimeEntriesProvider(existingTimer.taskId));

      }



      await _ref.read(timeTrackingRepositoryProvider).startTimer(

            tenantId: tenantId,

            taskId: taskId,

            userId: user.id,

          );

      _ref.invalidate(activeTimerProvider);

      state = const AsyncValue.data(null);

    } catch (e, s) {

      state = AsyncValue.error(e, s);

    }

  }



  /// Detiene el temporizador indicado y genera la entrada de tiempo.

  Future<void> stopTimer(String timerId, String taskId) async {

    state = const AsyncValue.loading();

    try {

      await _ref.read(timeTrackingRepositoryProvider).stopTimer(timerId);

      _ref.invalidate(activeTimerProvider);

      _ref.invalidate(taskTimeEntriesProvider(taskId));

      state = const AsyncValue.data(null);

    } catch (e, s) {

      state = AsyncValue.error(e, s);

    }

  }

}



/// Provider del controlador de time tracking.

///

/// `autoDispose` limpia el estado de mutación al salir de la pantalla.

final timerControllerProvider =

    StateNotifierProvider.autoDispose<TimerController, AsyncValue<void>>(

  (ref) => TimerController(ref),

);

