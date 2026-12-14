
class Assignment {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final String? moduleCode;
  final DateTime? dueDate;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Assignment({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    this.moduleCode,
    this.dueDate,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert a Supabase database row into an Assignment object.
  factory Assignment.fromMap(Map<String, dynamic> map) {
    return Assignment(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      moduleCode: map['module_code'] as String?,
      dueDate: map['due_date'] != null
          ? DateTime.parse(map['due_date'] as String)
          : null,
      status: map['status'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  // Convert an Assignment object into a map for Supabase.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'module_code': moduleCode,
      'due_date': dueDate?.toIso8601String().split('T').first,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
