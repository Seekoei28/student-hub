
class StudyRoom {
  final String id;
  final String name;
  final String description;
  final String module;
  final String createdBy;
  final List<String> members;
  final DateTime createdAt;

  StudyRoom({
    required this.id,
    required this.name,
    required this.description,
    required this.module,
    required this.createdBy,
    required this.members,
    required this.createdAt,
  });

  // Convert a Supabase record into a StudyRoom.
  // Memberships are loaded separately from study_room_members.
  factory StudyRoom.fromMap(
    Map<String, dynamic> map, {
    List<String> members = const [],
  }) {
    return StudyRoom(
      id: map['id'].toString(),
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      module: map['subject'] ?? '',
      createdBy: map['created_by'].toString(),
      members: members,
      createdAt: DateTime.parse(map['created_at'].toString()),
    );
  }

  // Convert the room into a map for Supabase insertion.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'subject': module,
      'created_by': createdBy,
    };
  }

  // Create an updated copy of the room.
  StudyRoom copyWith({
    String? name,
    String? description,
    String? module,
    List<String>? members,
  }) {
    return StudyRoom(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      module: module ?? this.module,
      createdBy: createdBy,
      members: members ?? this.members,
      createdAt: createdAt,
    );
  }
}
