
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/study_room.dart';

class StudyRoomViewModel extends ChangeNotifier {
  // Connect to the Supabase database.
  final SupabaseClient _supabase = Supabase.instance.client;

  // Stores study rooms retrieved from Supabase.
  final List<StudyRoom> _rooms = [];

  bool _isLoading = false;
  String? _errorMessage;

  // Expose rooms without allowing outside code to modify the list.
  List<StudyRoom> get rooms => List.unmodifiable(_rooms);

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  // Get the currently authenticated user's ID.
  String? get _currentUserId {
    return _supabase.auth.currentUser?.id;
  }

  // Fetch study rooms and their visible membership records.
  Future<void> fetchRooms() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final userId = _currentUserId;

      if (userId == null) {
        throw Exception('Please log in to view study rooms.');
      }

      // Retrieve all study rooms available to authenticated users.
      final roomData = await _supabase
          .from('study_rooms')
          .select()
          .order('created_at', ascending: false);

      // Retrieve membership records visible under the current RLS policies.
      final membershipData = await _supabase
          .from('study_room_members')
          .select('room_id, user_id');

      // Group membership records by their room ID.
      final Map<String, List<String>> membersByRoom = {};

      for (final membership in membershipData) {
        final roomId = membership['room_id'].toString();
        final memberId = membership['user_id'].toString();

        membersByRoom.putIfAbsent(roomId, () => []);
        membersByRoom[roomId]!.add(memberId);
      }

      // Convert database records into StudyRoom objects.
      final loadedRooms = (roomData as List).map((room) {
        final roomId = room['id'].toString();

        return StudyRoom.fromMap(
          Map<String, dynamic>.from(room),
          members: membersByRoom[roomId] ?? [],
        );
      }).toList();

      _rooms
        ..clear()
        ..addAll(loadedRooms);
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get rooms that the specified student has joined.
  List<StudyRoom> getJoinedRooms(String studentId) {
    return _rooms
        .where((room) => room.members.contains(studentId))
        .toList();
  }

  // Create a study room in Supabase.
  Future<bool> createRoom({
    required String name,
    required String description,
    required String module,
  }) async {
    try {
      final userId = _currentUserId;

      if (userId == null) {
        throw Exception('Please log in before creating a room.');
      }

      // Insert the new room. Supabase generates its UUID.
      final roomData = await _supabase
          .from('study_rooms')
          .insert({
            'name': name,
            'description': description,
            'subject': module,
            'created_by': userId,
          })
          .select()
          .single();

      final roomId = roomData['id'].toString();

      try {
        // Automatically add the creator as the first room member.
        await _supabase.from('study_room_members').insert({
          'room_id': roomId,
          'user_id': userId,
        });
      } catch (error) {
        // Remove the room if its initial membership cannot be created.
        await _supabase
            .from('study_rooms')
            .delete()
            .eq('id', roomId);

        rethrow;
      }

      // Refresh the list after successful creation.
      await fetchRooms();

      return true;
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  // Join an existing study room.
  Future<bool> joinRoom(String roomId) async {
    try {
      final userId = _currentUserId;

      if (userId == null) {
        throw Exception('Please log in before joining a room.');
      }

      // Check whether the user is already a member.
      final existingMembership = await _supabase
          .from('study_room_members')
          .select('id')
          .eq('room_id', roomId)
          .eq('user_id', userId)
          .maybeSingle();

      if (existingMembership != null) {
        return true;
      }

      // Add the authenticated user to the room.
      await _supabase.from('study_room_members').insert({
        'room_id': roomId,
        'user_id': userId,
      });

      await fetchRooms();

      return true;
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  // Leave a study room.
  Future<bool> leaveRoom(String roomId) async {
    try {
      final userId = _currentUserId;

      if (userId == null) {
        throw Exception('Please log in before leaving a room.');
      }

      // Delete only the current user's membership.
      await _supabase
          .from('study_room_members')
          .delete()
          .eq('room_id', roomId)
          .eq('user_id', userId);

      await fetchRooms();

      return true;
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  // Search rooms by name, description or module.
  List<StudyRoom> searchRooms(String query) {
    final searchQuery = query.toLowerCase().trim();

    if (searchQuery.isEmpty) {
      return rooms;
    }

    return _rooms.where((room) {
      return room.name.toLowerCase().contains(searchQuery) ||
          room.description.toLowerCase().contains(searchQuery) ||
          room.module.toLowerCase().contains(searchQuery);
    }).toList();
  }

  // Delete a room. Only its creator can do this under our RLS policies.
  Future<bool> deleteRoom(String roomId) async {
    try {
      final userId = _currentUserId;

      if (userId == null) {
        throw Exception('Please log in before deleting a room.');
      }

      await _supabase
          .from('study_rooms')
          .delete()
          .eq('id', roomId)
          .eq('created_by', userId);

      // The database CASCADE rule removes associated memberships.
      await fetchRooms();

      return true;
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }
}
