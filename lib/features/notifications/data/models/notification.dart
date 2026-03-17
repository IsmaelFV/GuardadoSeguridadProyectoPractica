/// Modelo de dominio para una notificacin del usuario.
///
/// Refleja la tabla `public.notifications` de Supabase.
/// El ttulo y mensaje se almacenan dentro de `payload_json` (jsonb)
/// y el estado de lectura se deriva de `read_at`.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.tenantId,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    required this.isRead,
    this.readAt,
    required this.createdAt,
  });

  /// UUID de la notificacin.
  final String id;

  /// UUID del tenant — aislamiento multi-tenant.
  final String tenantId;

  /// UUID del usuario destinatario.
  final String userId;

  /// Tipo de evento: 'task_assigned', 'comment_added', 'milestone_reached', etc.
  final String type;

  /// Ttulo descriptivo de la notificacin.
  final String title;

  /// Mensaje con el detalle del evento.
  final String message;

  /// Indica si la notificacin ha sido leda.
  final bool isRead;

  /// Fecha/hora en la que fue marcada como leda (null si no leda).
  final DateTime? readAt;

  /// Fecha de creacin de la notificacin.
  final DateTime createdAt;

  // ── Helpers de presentacin ───────────────────────────────────────────────

  /// Etiqueta legible para el tipo de notificacin.
  String get typeLabel {
    switch (type) {
      case 'task_assigned':
        return 'Tarea asignada';
      case 'comment_added':
        return 'Nuevo comentario';
      case 'milestone_reached':
        return 'Hito alcanzado';
      case 'project_update':
        return 'Actualizacin de proyecto';
      case 'time_reminder':
        return 'Recordatorio de tiempo';
      default:
        return type;
    }
  }

  /// Icono semntico según el tipo de notificacin.
  String get iconName {
    switch (type) {
      case 'task_assigned':
        return 'assignment';
      case 'comment_added':
        return 'comment';
      case 'milestone_reached':
        return 'flag';
      case 'project_update':
        return 'folder';
      case 'time_reminder':
        return 'schedule';
      default:
        return 'notifications';
    }
  }

  /// Construye un [AppNotification] desde el mapa devuelto por Supabase.
  factory AppNotification.fromMap(Map<String, dynamic> map) {
    final Map<String, dynamic> payload =
        (map['payload_json'] as Map<String, dynamic>?) ??
            <String, dynamic>{};

    return AppNotification(
      id: map['id'] as String,
      tenantId: map['tenant_id'] as String,
      userId: map['user_id'] as String,
      type: map['type'] as String,
      title: (payload['title'] as String?) ?? '',
      message: (payload['message'] as String?) ?? '',
      isRead: map['read_at'] != null,
      readAt: map['read_at'] != null
          ? DateTime.parse(map['read_at'] as String)
          : null,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Convierte el modelo a un mapa para insercin en Supabase.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'tenant_id': tenantId,
      'user_id': userId,
      'type': type,
      'payload_json': <String, dynamic>{
        'title': title,
        'message': message,
      },
    };
  }
}
