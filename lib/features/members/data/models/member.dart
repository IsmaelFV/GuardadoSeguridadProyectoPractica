/// Modelo de dominio para un miembro del workspace.
///
/// Combina datos de las tablas `public.users` y `public.user_roles`
/// para representar a un usuario dentro de un tenant con su rol asignado.
class Member {
  const Member({
    required this.id,
    required this.tenantId,
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
    required this.createdAt,
  });

  /// UUID del registro de usuario.
  final String id;

  /// UUID del tenant — aislamiento multi-tenant.
  final String tenantId;

  /// UUID del usuario en `auth.users` / `public.users`.
  final String userId;

  /// Nombre visible del miembro.
  final String name;

  /// Correo electrnico del miembro.
  final String email;

  /// Rol dentro del tenant: 'owner', 'admin', 'member'.
  final String role;

  /// Estado del miembro: 'active', 'inactive', 'suspended', 'invited'.
  final String status;

  /// Fecha en la que se uni al workspace.
  final DateTime createdAt;

  // ── Helpers de presentacin ───────────────────────────────────────────────

  /// Etiqueta legible del rol.
  String get roleLabel {
    switch (role) {
      case 'owner':
        return 'Propietario';
      case 'admin':
        return 'Administrador';
      case 'member':
        return 'Miembro';
      default:
        return role;
    }
  }

  /// Etiqueta legible del estado.
  String get statusLabel {
    switch (status) {
      case 'active':
        return 'Activo';
      case 'inactive':
        return 'Inactivo';
      case 'suspended':
        return 'Suspendido';
      case 'invited':
        return 'Invitado';
      default:
        return status;
    }
  }

  /// Iniciales del nombre para el avatar.
  String get initials {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  /// Construye un [Member] desde el mapa devuelto por Supabase.
  ///
  /// Espera una fila de `users` con un campo `role` aadido
  /// (ya sea por join o por asignacin manual en el repositorio).
  factory Member.fromMap(Map<String, dynamic> map) {
    return Member(
      id: map['id'] as String,
      tenantId: map['tenant_id'] as String,
      userId: map['id'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      role: (map['role'] as String?) ?? 'member',
      status: (map['status'] as String?) ?? 'active',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Serializa para operaciones de escritura.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'tenant_id': tenantId,
      'name': name,
      'email': email,
      'status': status,
    };
  }
}
