
class AppNotification {
  // Unique notification ID from Supabase.
  final String id;

  // ID of the user who receives this notification.
  final String userId;

  // Notification heading.
  final String title;

  // Notification details.
  final String message;

  // Category, for example: general, event, application.
  final String notificationType;

  // Whether the user has opened/read the notification.
  final bool isRead;

  // Date and time the notification was created.
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.notificationType,
    required this.isRead,
    required this.createdAt,
  });

  // Convert a Supabase database row into a Dart object.
  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      message: map['message'] as String,
      notificationType: map['notification_type'] as String,
      isRead: map['is_read'] as bool,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  // Convert notification details into a map for Supabase.
  // The database generates the ID and creation date automatically.
  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'title': title,
      'message': message,
      'notification_type': notificationType,
      'is_read': isRead,
    };
  }

  // Create an updated copy without changing the other fields.
  AppNotification copyWith({
    String? title,
    String? message,
    String? notificationType,
    bool? isRead,
  }) {
    return AppNotification(
      id: id,
      userId: userId,
      title: title ?? this.title,
      message: message ?? this.message,
      notificationType: notificationType ?? this.notificationType,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }
}
