/// Modelo de dominio para un proyecto dentro de un tenant.
///
/// Refleja la tabla `public.projects` de Supabase.
/// La columna `client_name` se expone como [description] para mantener
/// una API semntica coherente con el resto del dominio.
class Project {
  const Project({
    required this.id,
    required this.tenantId,
    required this.name,
    this.description,
    required this.status,
    this.startDate,
    this.endDate,
    required this.createdAt,
  });

  /// UUID del proyecto.
  final String id;

  /// UUID del tenant al que pertenece el proyecto.
  final String tenantId;

  /// Nombre visible del proyecto.
  final String name;

  /// Descripcin opcional (almacenada en la columna `client_name`).
  final String? description;

  /// Estado del proyecto: 'active' | 'paused' | 'completed' | 'archived'.
  final String status;

  /// Fecha de inicio del proyecto.
  final DateTime? startDate;

  /// Fecha estimada de fin del proyecto.
  final DateTime? endDate;

  /// Fecha de creacin del registro.
  final DateTime createdAt;

  /// Construye un [Project] a partir del mapa devuelto por Supabase.
  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      id: map['id'] as String,
      tenantId: map['tenant_id'] as String,
      name: map['name'] as String,
      description: map['client_name'] as String?,
      status: (map['status'] as String?) ?? 'active',
      startDate: map['start_date'] != null
          ? DateTime.parse(map['start_date'] as String)
          : null,
      endDate: map['end_date_est'] != null
          ? DateTime.parse(map['end_date_est'] as String)
          : null,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Convierte el proyecto a un mapa para operaciones de escritura en Supabase.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'tenant_id': tenantId,
      'name': name,
      'client_name': description,
      'status': status,
      if (startDate != null)
        'start_date': startDate!.toIso8601String().substring(0, 10),
      if (endDate != null)
        'end_date_est': endDate!.toIso8601String().substring(0, 10),
    };
  }

  /// Crea una copia del proyecto con los campos especificados reemplazados.
  Project copyWith({
    String? id,
    String? tenantId,
    String? name,
    String? description,
    bool clearDescription = false,
    String? status,
    DateTime? startDate,
    bool clearStartDate = false,
    DateTime? endDate,
    bool clearEndDate = false,
    DateTime? createdAt,
  }) {
    return Project(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      name: name ?? this.name,
      description:
          clearDescription ? null : (description ?? this.description),
      status: status ?? this.status,
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'Project(id: $id, name: $name, status: $status)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Project && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
