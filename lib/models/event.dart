
class Event {
  final String id;
  final String title;
  final String category;
  final String description;
  final DateTime date;
  final String time;
  final String venue;
  final String createdBy;
  final List<String> attendees;

  Event({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.date,
    required this.time,
    required this.venue,
    required this.createdBy,
    required this.attendees,
  });

  // Convert a Supabase database row into an Event object.
  factory Event.fromMap(
    Map<String, dynamic> map, {
    List<String> attendees = const [],
  }) {
    // Supabase stores date and time together.
    final eventDate =
        DateTime.parse(map['event_date'].toString()).toLocal();

    // Convert the stored time into a readable format.
    final hour = eventDate.hour % 12 == 0
        ? 12
        : eventDate.hour % 12;

    final minute = eventDate.minute.toString().padLeft(2, '0');

    final period = eventDate.hour >= 12 ? 'PM' : 'AM';

    return Event(
      id: map['id'].toString(),
      title: map['title']?.toString() ?? '',
      category: map['category']?.toString() ?? 'General',
      description: map['description']?.toString() ?? '',
      date: eventDate,
      time: '$hour:$minute $period',
      venue: map['location']?.toString() ??
          'Location to be announced',
      createdBy: map['created_by']?.toString() ?? '',
      attendees: attendees,
    );
  }

  // Create an updated copy without changing the original event.
  Event copyWith({
    String? title,
    String? category,
    String? description,
    DateTime? date,
    String? time,
    String? venue,
    List<String>? attendees,
  }) {
    return Event(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      date: date ?? this.date,
      time: time ?? this.time,
      venue: venue ?? this.venue,
      createdBy: createdBy,
      attendees: attendees ?? this.attendees,
    );
  }
}
