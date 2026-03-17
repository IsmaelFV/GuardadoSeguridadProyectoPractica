import 'package:file_picker/file_picker.dart';

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../providers/attachment_provider.dart';

import '../../../../config/theme/app_tokens.dart';

import '../../data/models/task_attachment.dart';



// ---------------------------------------------------------------------------

// Widget principal de archivos adjuntos de una tarea

// ---------------------------------------------------------------------------



/// Widget que muestra la lista de archivos adjuntos de una tarea

/// y permite subir / eliminar archivos usando Supabase Storage.

///

/// Se puede integrar expandible dentro de la fila de tarea o como

/// sección dentro de una vista de detalle.

class TaskFilesWidget extends ConsumerWidget {

  const TaskFilesWidget({

    required this.taskId,

    super.key,

  });



  final String taskId;



  @override

  Widget build(BuildContext context, WidgetRef ref) {

    final AppColorTokens colors = context.colors;

    final AsyncValue<List<TaskAttachment>> attachmentsAsync =

        ref.watch(taskAttachmentsProvider(taskId));



    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,

      mainAxisSize: MainAxisSize.min,

      children: <Widget>[

        // â”€â”€ Encabezado + botón subir â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

        Row(

          children: <Widget>[

            Icon(Icons.attach_file_rounded, size: 16, color: colors.textMuted),

            const SizedBox(width: AppSpacing.xs),

            Text(

              'Archivos adjuntos',

              style: Theme.of(context)

                  .textTheme

                  .titleSmall

                  ?.copyWith(color: colors.textPrimary),

            ),

            const Spacer(),

            _UploadButton(taskId: taskId),

          ],

        ),

        const SizedBox(height: AppSpacing.sm),



        // â”€â”€ Lista de adjuntos â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

        attachmentsAsync.when(

          loading: () => const Center(

            child: Padding(

              padding: EdgeInsets.all(AppSpacing.md),

              child: SizedBox(

                width: 20,

                height: 20,

                child: CircularProgressIndicator(strokeWidth: 2),

              ),

            ),

          ),

          error: (Object e, _) => Padding(

            padding: const EdgeInsets.all(AppSpacing.sm),

            child: Text(

              'Error al cargar adjuntos: $e',

              style: Theme.of(context)

                  .textTheme

                  .bodySmall

                  ?.copyWith(color: colors.urgent),

            ),

          ),

          data: (List<TaskAttachment> attachments) {

            if (attachments.isEmpty) {

              return Padding(

                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),

                child: Text(

                  'Sin archivos adjuntos',

                  style: Theme.of(context)

                      .textTheme

                      .bodySmall

                      ?.copyWith(color: colors.textSoft),

                ),

              );

            }

            return Column(

              children: attachments

                  .map((TaskAttachment a) => Padding(

                        padding:

                            const EdgeInsets.only(bottom: AppSpacing.xs),

                        child:

                            _AttachmentTile(attachment: a, taskId: taskId),

                      ))

                  .toList(),

            );

          },

        ),

      ],

    );

  }

}



// ---------------------------------------------------------------------------

// Botón de subida

// ---------------------------------------------------------------------------



class _UploadButton extends ConsumerWidget {

  const _UploadButton({required this.taskId});



  final String taskId;



  @override

  Widget build(BuildContext context, WidgetRef ref) {

    final AppColorTokens colors = context.colors;

    final bool isUploading =

        ref.watch(attachmentControllerProvider).isLoading;



    return TextButton.icon(

      onPressed: isUploading ? null : () => _pickAndUpload(context, ref),

      icon: isUploading

          ? const SizedBox(

              width: 14,

              height: 14,

              child: CircularProgressIndicator(strokeWidth: 2),

            )

          : Icon(Icons.upload_file_rounded, size: 16, color: colors.accent),

      label: Text(

        isUploading ? 'Subiendo…' : 'Subir archivo',

        style: Theme.of(context)

            .textTheme

            .labelSmall

            ?.copyWith(color: isUploading ? colors.textSoft : colors.accent),

      ),

    );

  }



  Future<void> _pickAndUpload(BuildContext context, WidgetRef ref) async {

    final FilePickerResult? result = await FilePicker.platform.pickFiles(

      withData: true,

      allowMultiple: false,

    );



    if (result == null || result.files.isEmpty) return;



    final PlatformFile file = result.files.first;

    if (file.bytes == null) return;



    await ref.read(attachmentControllerProvider.notifier).uploadFile(

          taskId: taskId,

          fileName: file.name,

          fileBytes: file.bytes!,

          mimeType: _guessMimeType(file.extension),

        );



    if (context.mounted) {

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(content: Text('Archivo "${file.name}" subido')),

      );

    }

  }



  String? _guessMimeType(String? ext) {

    if (ext == null) return null;

    const Map<String, String> mimeMap = <String, String>{

      'pdf': 'application/pdf',

      'png': 'image/png',

      'jpg': 'image/jpeg',

      'jpeg': 'image/jpeg',

      'gif': 'image/gif',

      'svg': 'image/svg+xml',

      'doc': 'application/msword',

      'docx':

          'application/vnd.openxmlformats-officedocument.wordprocessingml.document',

      'xls': 'application/vnd.ms-excel',

      'xlsx':

          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',

      'zip': 'application/zip',

      'txt': 'text/plain',

      'csv': 'text/csv',

    };

    return mimeMap[ext.toLowerCase()];

  }

}



// ---------------------------------------------------------------------------

// Fila de adjunto individual

// ---------------------------------------------------------------------------



class _AttachmentTile extends ConsumerWidget {

  const _AttachmentTile({required this.attachment, required this.taskId});



  final TaskAttachment attachment;

  final String taskId;



  @override

  Widget build(BuildContext context, WidgetRef ref) {

    final AppColorTokens colors = context.colors;



    return Container(

      decoration: BoxDecoration(

        color: colors.panelElevated,

        borderRadius: AppRadius.pill,

        border: Border.all(color: colors.stroke),

      ),

      padding: const EdgeInsets.symmetric(

        horizontal: AppSpacing.sm,

        vertical: AppSpacing.xs,

      ),

      child: Row(

        children: <Widget>[

          // â”€â”€ Icono de tipo de archivo â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          _FileTypeIcon(extension: attachment.extension, colors: colors),

          const SizedBox(width: AppSpacing.sm),



          // â”€â”€ Nombre + tamaño â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          Expanded(

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: <Widget>[

                Text(

                  attachment.fileName,

                  style: Theme.of(context)

                      .textTheme

                      .bodySmall

                      ?.copyWith(color: colors.textPrimary),

                  maxLines: 1,

                  overflow: TextOverflow.ellipsis,

                ),

                Text(

                  attachment.fileSizeLabel,

                  style: Theme.of(context)

                      .textTheme

                      .labelSmall

                      ?.copyWith(color: colors.textMuted),

                ),

              ],

            ),

          ),

          const SizedBox(width: AppSpacing.xs),



          // â”€â”€ Botón eliminar â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          IconButton(

            onPressed: () => _confirmDelete(context, ref),

            icon: Icon(Icons.close_rounded, size: 16, color: colors.textSoft),

            padding: EdgeInsets.zero,

            constraints: const BoxConstraints(),

            tooltip: 'Eliminar archivo',

          ),

        ],

      ),

    );

  }



  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {

    final bool? confirm = await showDialog<bool>(

      context: context,

      builder: (BuildContext ctx) => AlertDialog(

        title: const Text('Eliminar archivo'),

        content: Text('ÂEliminar "${attachment.fileName}"? Esta acción '

            'no se puede deshacer.'),

        actions: <Widget>[

          TextButton(

            onPressed: () => Navigator.pop(ctx, false),

            child: const Text('Cancelar'),

          ),

          TextButton(

            onPressed: () => Navigator.pop(ctx, true),

            child: const Text('Eliminar'),

          ),

        ],

      ),

    );



    if (confirm == true) {

      await ref

          .read(attachmentControllerProvider.notifier)

          .deleteAttachment(attachment: attachment);

    }

  }

}



// ---------------------------------------------------------------------------

// Icono segÃºn extensión del archivo

// ---------------------------------------------------------------------------



class _FileTypeIcon extends StatelessWidget {

  const _FileTypeIcon({required this.extension, required this.colors});



  final String extension;

  final AppColorTokens colors;



  @override

  Widget build(BuildContext context) {

    final IconData icon;

    final Color color;



    switch (extension) {

      case 'pdf':

        icon = Icons.picture_as_pdf_rounded;

        color = colors.urgent;

        break;

      case 'png':

      case 'jpg':

      case 'jpeg':

      case 'gif':

      case 'svg':

        icon = Icons.image_rounded;

        color = colors.done;

        break;

      case 'doc':

      case 'docx':

        icon = Icons.description_rounded;

        color = colors.progress;

        break;

      case 'xls':

      case 'xlsx':

      case 'csv':

        icon = Icons.table_chart_rounded;

        color = colors.done;

        break;

      case 'zip':

      case 'rar':

        icon = Icons.folder_zip_rounded;

        color = colors.textMuted;

        break;

      default:

        icon = Icons.insert_drive_file_rounded;

        color = colors.textMuted;

    }



    return Icon(icon, size: 20, color: color);

  }

}

