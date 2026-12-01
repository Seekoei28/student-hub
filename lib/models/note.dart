
class Note {
  final String id;
  final String title;
  final String content;
  final String module;
  final DateTime createdAt;
  final DateTime updatedAt;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.module,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert a Supabase database record into a Note object.
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'].toString(),
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      module: map['module'] ?? '',
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'].toString())
          : DateTime.now(),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'].toString())
          : DateTime.now(),
    );
  }

  // Convert a Note object into data that Supabase can store.
  // The user_id will be supplied by the ViewModel.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'module': module,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Create an updated copy without changing the original note.
  Note copyWith({
    String? title,
    String? content,
    String? module,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      module: module ?? this.module,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
