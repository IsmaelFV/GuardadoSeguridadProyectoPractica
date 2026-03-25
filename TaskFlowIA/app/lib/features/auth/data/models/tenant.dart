/// Modelo de dominio para un tenant (empresa/organizacin).
///
/// Representa una fila de la tabla `public.tenants` ms el rol que
/// el usuario autenticado tiene dentro de ese tenant.
class Tenant {
  const Tenant({
    required this.id,
    required this.name,
    required this.slug,
    required this.role,
    required this.createdAt,
    this.plan = 'free',
    this.status = 'active',
  });

  /// UUID del tenant en Supabase.
  final String id;

  /// Nombre visible de la empresa (ej. "Atlas Studio").
  final String name;

  /// Identificador URL-friendly (ej. "atlas-studio").
  final String slug;

  /// Rol del usuario autenticado dentro de este tenant
  /// (ej. "owner", "admin", "member").
  final String role;

  /// Fecha de creacin del tenant.
  final DateTime createdAt;

  /// Plan de suscripción: 'free', 'pro' o 'enterprise'.
  final String plan;

  /// Estado del tenant: 'active', 'suspended' o 'cancelled'.
  final String status;

  /// Construye un [Tenant] a partir del mapa devuelto por Supabase.
  ///
  /// Se espera un join entre `tenants` y `user_roles`/`roles` que
  /// incluya el campo `role_name`.
  factory Tenant.fromMap(Map<String, dynamic> map) {
    return Tenant(
      id: map['id'] as String,
      name: map['name'] as String,
      // slug se deriva del nombre si la columna no existe aún en produccin
      slug: (map['slug'] as String?) ?? _toSlug(map['name'] as String),
      role: (map['role_name'] as String?) ?? 'member',
      createdAt: DateTime.parse(map['created_at'] as String),
      plan: (map['plan'] as String?) ?? 'free',
      status: (map['status'] as String?) ?? 'active',
    );
  }

  Tenant copyWith({
    String? id,
    String? name,
    String? slug,
    String? role,
    DateTime? createdAt,
    String? plan,
    String? status,
  }) {
    return Tenant(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      plan: plan ?? this.plan,
      status: status ?? this.status,
    );
  }

  @override
  String toString() => 'Tenant(id: $id, name: $name, role: $role)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Tenant && other.id == id);

  @override
  int get hashCode => id.hashCode;
}

/// Convierte un nombre en un slug URL-safe.
String _toSlug(String name) =>
    name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(
          RegExp(r'^-|-$'),
          '',
        );
