
class StudentModule {
  final String id;
  final String userId;
  final String moduleCode;
  final String moduleName;
  final DateTime createdAt;

  const StudentModule({
    required this.id,
    required this.userId,
    required this.moduleCode,
    required this.moduleName,
    required this.createdAt,
  });

  // Convert a Supabase database row into a StudentModule object.
  factory StudentModule.fromMap(Map<String, dynamic> map) {
    return StudentModule(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      moduleCode: map['module_code'] as String,
      moduleName: map['module_name'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  // Convert a StudentModule object into a database-compatible map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'module_code': moduleCode,
      'module_name': moduleName,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
