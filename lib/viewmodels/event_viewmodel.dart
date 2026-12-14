
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/event.dart';

class EventViewModel extends ChangeNotifier {
  // Connect to the existing Supabase project.
  final SupabaseClient _supabase = Supabase.instance.client;

  // Store events loaded from the database.
  List<Event> _events = [];

  // Track loading and database errors.
  bool _isLoading = false;
  String? _errorMessage;

  // Keep the existing search and category filters.
  String _selectedCategory = 'All';
  String _searchQuery = '';

  // Get the currently authenticated student's ID.
  String? get _studentId => _supabase.auth.currentUser?.id;

  // Public getters for the screen.
  List<Event> get events => List.unmodifiable(_events);

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  String get selectedCategory => _selectedCategory;

  // Return only events that have not started yet.
  List<Event> get upcomingEvents {
    final now = DateTime.now();

    return _events
        .where((event) => event.date.isAfter(now))
        .toList();
  }

  // Return events the current student has registered for.
  // This includes past and future registered events.
  List<Event> get registeredEvents {
    return _events
        .where((event) => event.attendees.contains(_studentId))
        .toList();
  }

  // Count all events stored in the database.
  int get totalEvents => _events.length;

  // Count only the current student's registrations.
  int get registeredCount => registeredEvents.length;

  // Count only future events for the Dashboard.
  int get upcomingEventsCount => upcomingEvents.length;

  // Load events automatically when the ViewModel is created.
  EventViewModel() {
    fetchEvents();
  }

  // Fetch events and their registrations from Supabase.
  Future<void> fetchEvents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final userId = _studentId;

      // Get all campus events.
      final eventResponse = await _supabase
          .from('events')
          .select()
          .order('event_date', ascending: true);

      // Get registrations visible to the current student.
      final registrationResponse = userId == null
          ? <Map<String, dynamic>>[]
          : await _supabase
              .from('event_registrations')
              .select('event_id, user_id')
              .eq('user_id', userId);

      // Group registered student IDs by event ID.
      final Map<String, List<String>> attendeesByEvent = {};

      for (final registration in registrationResponse) {
        final eventId = registration['event_id'].toString();
        final studentId = registration['user_id'].toString();

        attendeesByEvent.putIfAbsent(eventId, () => []);
        attendeesByEvent[eventId]!.add(studentId);
      }

      // Convert database records into Flutter Event objects.
      _events = (eventResponse as List)
          .map((event) {
            final eventMap = event as Map<String, dynamic>;

            return Event.fromMap(
              eventMap,
              attendees: attendeesByEvent[
                      eventMap['id'].toString()] ??
                  [],
            );
          })
          .toList();
    } catch (error) {
      _errorMessage = 'Failed to load campus events: $error';
      debugPrint(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Register the currently logged-in student for an event.
  Future<void> registerForEvent(String eventId) async {
    final userId = _studentId;

    if (userId == null) {
      _errorMessage = 'Please log in to register for events.';
      notifyListeners();
      return;
    }

    final index = _events.indexWhere(
      (event) => event.id == eventId,
    );

    if (index == -1) return;

    final event = _events[index];

    // Prevent duplicate registrations.
    if (event.attendees.contains(userId)) return;

    try {
      // Save the registration in Supabase.
      await _supabase.from('event_registrations').insert({
        'event_id': eventId,
        'user_id': userId,
      });

      // Update the local event after the database succeeds.
      _events[index] = event.copyWith(
        attendees: [...event.attendees, userId],
      );

      _errorMessage = null;
      notifyListeners();
    } catch (error) {
      _errorMessage = 'Failed to register for event: $error';
      debugPrint(_errorMessage);
      notifyListeners();
    }
  }

  // Cancel the current student's event registration.
  Future<void> cancelRegistration(String eventId) async {
    final userId = _studentId;

    if (userId == null) return;

    final index = _events.indexWhere(
      (event) => event.id == eventId,
    );

    if (index == -1) return;

    final event = _events[index];

    if (!event.attendees.contains(userId)) return;

    try {
      // Remove only this student's registration.
      await _supabase
          .from('event_registrations')
          .delete()
          .eq('event_id', eventId)
          .eq('user_id', userId);

      // Update the local event after deletion succeeds.
      _events[index] = event.copyWith(
        attendees: event.attendees
            .where((studentId) => studentId != userId)
            .toList(),
      );

      _errorMessage = null;
      notifyListeners();
    } catch (error) {
      _errorMessage = 'Failed to cancel registration: $error';
      debugPrint(_errorMessage);
      notifyListeners();
    }
  }

  // Check whether the current student is registered.
  bool isRegistered(String eventId) {
    final userId = _studentId;

    if (userId == null) return false;

    return _events.any(
      (event) =>
          event.id == eventId &&
          event.attendees.contains(userId),
    );
  }

  // Change the selected event category.
  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // Update the event search query.
  void searchEvents(String query) {
    _searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  // Apply search and category filters to future events only.
  List<Event> get filteredEvents {
    return upcomingEvents.where((event) {
      final matchesCategory = _selectedCategory == 'All' ||
          event.category.toLowerCase() ==
              _selectedCategory.toLowerCase();

      final matchesSearch =
          event.title.toLowerCase().contains(_searchQuery) ||
          event.category.toLowerCase().contains(_searchQuery) ||
          event.description.toLowerCase().contains(_searchQuery) ||
          event.venue.toLowerCase().contains(_searchQuery);

      return matchesCategory && matchesSearch;
    }).toList();
  }
}
