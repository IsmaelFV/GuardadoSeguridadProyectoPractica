class Project {
  const Project({
    required this.id,
    required this.tenantId,
    required this.name,
    this.description,
    required this.status,
    this.budgetHours,
    this.startDate,
    this.endDate,
    required this.createdAt,
  });

  final String id;
  final String tenantId;
  final String name;
  final String? description;
  final String status;
  final double? budgetHours;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime createdAt;

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      id: map['id'] as String,
      tenantId: map['tenant_id'] as String,
      name: map['name'] as String,
      description: map['client_name'] as String?,
      status: (map['status'] as String?) ?? 'active',
      budgetHours: (map['budget_hours'] as num?)?.toDouble(),
      startDate: map['start_date'] != null
          ? DateTime.parse(map['start_date'] as String)
          : null,
      endDate: map['end_date_est'] != null
          ? DateTime.parse(map['end_date_est'] as String)
          : null,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'tenant_id': tenantId,
      'name': name,
      'client_name': description,
      'status': status,
      if (budgetHours != null) 'budget_hours': budgetHours,
      if (startDate != null)
        'start_date': startDate!.toIso8601String().substring(0, 10),
      if (endDate != null)
        'end_date_est': endDate!.toIso8601String().substring(0, 10),
    };
  }

  Project copyWith({
    String? id,
    String? tenantId,
    String? name,
    String? description,
    bool clearDescription = false,
    String? status,
    double? budgetHours,
    bool clearBudgetHours = false,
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
      description: clearDescription ? null : (description ?? this.description),
      status: status ?? this.status,
      budgetHours: clearBudgetHours ? null : (budgetHours ?? this.budgetHours),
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
