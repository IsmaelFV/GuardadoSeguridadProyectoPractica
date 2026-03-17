import 'dart:typed_data';



import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:supabase_flutter/supabase_flutter.dart';



import '../../data/repositories/attachment_repository.dart';

import '../../data/models/task_attachment.dart';

import '../../../auth/presentation/providers/auth_provider.dart';

import '../../../auth/presentation/providers/tenant_provider.dart';



// ---------------------------------------------------------------------------

// Repositorio

// ---------------------------------------------------------------------------



/// Instancia Ãºnica del repositorio de adjuntos.

final attachmentRepositoryProvider = Provider<AttachmentRepository>(

  (Ref ref) => AttachmentRepository(),

);



// ---------------------------------------------------------------------------

// Lista de adjuntos por tarea

// ---------------------------------------------------------------------------



/// Lista de adjuntos de una tarea concreta.

///

/// Acepta [taskId] como parámetro de familia.

/// Se invalida automáticamente al cambiar de tenant.

final taskAttachmentsProvider =

    FutureProvider.autoDispose.family<List<TaskAttachment>, String>(

  (ref, String taskId) async {

    ref.watch(currentTenantProvider);

    return ref.read(attachmentRepositoryProvider).getTaskAttachments(taskId);

  },

);



// ---------------------------------------------------------------------------

// Controlador de mutaciones

// ---------------------------------------------------------------------------



/// Controlador para subir y eliminar archivos adjuntos.

///

/// Invalida [taskAttachmentsProvider] tras cada operación.

final attachmentControllerProvider =

    StateNotifierProvider<AttachmentController, AsyncValue<void>>(

  (Ref ref) => AttachmentController(ref),

);



class AttachmentController extends StateNotifier<AsyncValue<void>> {

  AttachmentController(this._ref) : super(const AsyncValue.data(null));



  final Ref _ref;



  /// Sube un archivo y registra sus metadatos.

  Future<void> uploadFile({

    required String taskId,

    required String fileName,

    required Uint8List fileBytes,

    String? mimeType,

  }) async {

    state = const AsyncValue.loading();

    try {

      final tenant = _ref.read(currentTenantProvider);

      final User? user = _ref.read(currentAuthUserProvider);

      if (tenant == null || user == null) {

        throw Exception('Sesión no válida');

      }



      await _ref.read(attachmentRepositoryProvider).uploadFile(

            tenantId: tenant.id,

            taskId: taskId,

            userId: user.id,

            fileName: fileName,

            fileBytes: fileBytes,

            mimeType: mimeType,

          );



      _ref.invalidate(taskAttachmentsProvider(taskId));

      state = const AsyncValue.data(null);

    } catch (e, s) {

      state = AsyncValue.error(e, s);

    }

  }



  /// Elimina un adjunto (Storage + tabla).

  Future<void> deleteAttachment({

    required TaskAttachment attachment,

  }) async {

    state = const AsyncValue.loading();

    try {

      await _ref

          .read(attachmentRepositoryProvider)

          .deleteAttachment(attachment);



      _ref.invalidate(taskAttachmentsProvider(attachment.taskId));

      state = const AsyncValue.data(null);

    } catch (e, s) {

      state = AsyncValue.error(e, s);

    }

  }



  /// Obtiene la URL de descarga firmada de un adjunto.

  Future<String> getDownloadUrl(String storagePath) {

    return _ref.read(attachmentRepositoryProvider).getDownloadUrl(storagePath);

  }

}

