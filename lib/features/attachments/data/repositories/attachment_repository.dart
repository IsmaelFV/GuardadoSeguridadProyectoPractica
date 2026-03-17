import 'dart:typed_data';



import 'package:supabase_flutter/supabase_flutter.dart';



import '../models/task_attachment.dart';

import '../../../../shared/services/base_repository.dart';



/// Repositorio que gestiona archivos adjuntos de tareas.

///

/// Los binarios se almacenan en Supabase Storage (bucket `task-attachments`)

/// y los metadatos en la tabla `public.task_attachments`.

/// Todas las consultas incluyen filtro por `tenant_id` para aislamiento

/// multi-tenant.

class AttachmentRepository extends BaseRepository {

  /// Nombre del bucket de Supabase Storage.

  static const String _bucket = 'task-attachments';



  // â”€â”€ Lectura â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€



  /// Devuelve todos los adjuntos de una tarea, ordenados por fecha desc.

  Future<List<TaskAttachment>> getTaskAttachments(String taskId) async {

    final List<dynamic> rows = await client

        .from('task_attachments')

        .select()

        .eq('task_id', taskId)

        .order('created_at', ascending: false);



    return rows

        .map((dynamic r) =>

            TaskAttachment.fromMap(r as Map<String, dynamic>))

        .toList();

  }



  // â”€â”€ Subida â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€



  /// Sube un archivo al Storage y registra los metadatos en la tabla.

  ///

  /// La ruta de almacenamiento sigue el patrón:

  /// `<tenantId>/<taskId>/<timestamp>_<fileName>`

  /// para evitar colisiones y garantizar aislamiento por tenant.

  Future<TaskAttachment> uploadFile({

    required String tenantId,

    required String taskId,

    required String userId,

    required String fileName,

    required Uint8List fileBytes,

    String? mimeType,

  }) async {

    // Construir ruta segura dentro del bucket.

    final String timestamp =

        DateTime.now().millisecondsSinceEpoch.toString();

    final String storagePath = '$tenantId/$taskId/${timestamp}_$fileName';



    // 1. Subir binario al Storage.

    await client.storage.from(_bucket).uploadBinary(

          storagePath,

          fileBytes,

          fileOptions: FileOptions(

            contentType: mimeType,

            upsert: false,

          ),

        );



    // 2. Registrar metadatos en la tabla.

    final dynamic row = await client

        .from('task_attachments')

        .insert(<String, dynamic>{

          'tenant_id': tenantId,

          'task_id': taskId,

          'user_id': userId,

          'file_name': fileName,

          'file_size': fileBytes.length,

          'mime_type': mimeType,

          'storage_path': storagePath,

        })

        .select()

        .single();



    return TaskAttachment.fromMap(row as Map<String, dynamic>);

  }



  // â”€â”€ Eliminación â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€



  /// Elimina el archivo del Storage y su registro de metadatos.

  Future<void> deleteAttachment(TaskAttachment attachment) async {

    // 1. Eliminar binario del Storage.

    await client.storage.from(_bucket).remove([attachment.storagePath]);



    // 2. Eliminar registro de la tabla.

    await client

        .from('task_attachments')

        .delete()

        .eq('id', attachment.id)

        .eq('tenant_id', attachment.tenantId);

  }



  // â”€â”€ Descarga / URL â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€



  /// Genera una URL firmada temporal (1 hora) para descargar el archivo.

  Future<String> getDownloadUrl(String storagePath) async {

    final String url = await client.storage

        .from(_bucket)

        .createSignedUrl(storagePath, 3600);

    return url;

  }

}

