
class Goal {
  final String id;
  final String title;
  final String description;
  final String category;
  final DateTime deadline;
  final double progress;
  final DateTime createdAt;

  Goal({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.deadline,
    this.progress = 0.0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Check whether the goal is completed.
  bool get isCompleted => progress >= 1.0;

  // Convert a Supabase database record into a Goal object.
  factory Goal.fromMap(Map<String, dynamic> map) {
    return Goal(
      id: map['id'].toString(),
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      category: map['category']?.toString() ?? 'Personal',

      // Read the deadline from Supabase.
      deadline: map['deadline'] != null
          ? DateTime.parse(map['deadline'].toString())
          : DateTime.now(),

      // Convert the database progress value into a double.
      progress: (map['progress'] as num?)?.toDouble() ?? 0.0,

      // IMPORTANT: The actual database column is created_at.
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'].toString())
          : DateTime.now(),
    );
  }

  // Convert a Goal into a map for Supabase.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'deadline': deadline.toIso8601String().split('T').first,
      'progress': progress,
      'is_completed': isCompleted,
    };
  }

  // Create an updated copy of the goal.
  Goal copyWith({
    String? title,
    String? description,
    String? category,
    DateTime? deadline,
    double? progress,
  }) {
    return Goal(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      deadline: deadline ?? this.deadline,
      progress: progress ?? this.progress,
      createdAt: createdAt,
    );
  }
}
