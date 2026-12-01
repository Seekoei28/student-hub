
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/note.dart';

class NoteViewModel extends ChangeNotifier {
  // Connect to the Supabase database.
  final SupabaseClient _supabase = Supabase.instance.client;

  // Store notes retrieved from Supabase.
  final List<Note> _notes = [];

  // Track database operations.
  bool _isLoading = false;
  String? _errorMessage;

  // Provide read-only access to the notes and loading status.
  List<Note> get notes => List.unmodifiable(_notes);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Update the loading state and notify the interface.
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Convert a database record into our Flutter Note model.
  // The database uses "category", while Flutter uses "module".
  Note _noteFromDatabase(Map<String, dynamic> data) {
    final noteData = Map<String, dynamic>.from(data);

    noteData['module'] = noteData['category'] ?? '';

    return Note.fromMap(noteData);
  }

  // Retrieve notes belonging to the currently logged-in student.
  Future<bool> fetchNotes() async {
    try {
      _setLoading(true);
      _errorMessage = null;

      final user = _supabase.auth.currentUser;

      if (user == null) {
        _errorMessage = 'Please log in to view your notes.';
        return false;
      }

      final response = await _supabase
          .from('notes')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      // Replace the local list with the database records.
      _notes
        ..clear()
        ..addAll(
          (response as List)
              .map(
                (item) => _noteFromDatabase(
                  Map<String, dynamic>.from(item),
                ),
              ),
        );

      return true;
    } on PostgrestException catch (error) {
      _errorMessage = 'Database error: ${error.message}';
      return false;
    } catch (error) {
      _errorMessage = 'Unable to load notes: $error';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Create a new note and save it permanently in Supabase.
  Future<bool> addNote({
    required String title,
    required String content,
    required String module,
  }) async {
    try {
      _setLoading(true);
      _errorMessage = null;

      final user = _supabase.auth.currentUser;

      if (user == null) {
        _errorMessage = 'Please log in before creating a note.';
        return false;
      }

      final now = DateTime.now();

      // Insert the note and associate it with the logged-in student.
      final response = await _supabase
          .from('notes')
          .insert({
            'user_id': user.id,
            'title': title.trim(),
            'content': content.trim(),
            'category': module.trim(),
            'created_at': now.toIso8601String(),
            'updated_at': now.toIso8601String(),
          })
          .select()
          .single();

      // Add the newly created database record to the local list.
      _notes.insert(0, _noteFromDatabase(response));

      return true;
    } on PostgrestException catch (error) {
      _errorMessage = 'Unable to create note: ${error.message}';
      return false;
    } catch (error) {
      _errorMessage = 'Something went wrong: $error';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update an existing note in Supabase.
  Future<bool> updateNote({
    required String id,
    required String title,
    required String content,
    required String module,
  }) async {
    try {
      _setLoading(true);
      _errorMessage = null;

      final user = _supabase.auth.currentUser;

      if (user == null) {
        _errorMessage = 'Please log in before editing a note.';
        return false;
      }

      final response = await _supabase
          .from('notes')
          .update({
            'title': title.trim(),
            'content': content.trim(),
            'category': module.trim(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id)
          .eq('user_id', user.id)
          .select()
          .maybeSingle();

      if (response == null) {
        _errorMessage = 'The note could not be found or updated.';
        return false;
      }

      // Replace the old local note with the updated database record.
      final index = _notes.indexWhere((note) => note.id == id);

      if (index != -1) {
        _notes[index] = _noteFromDatabase(response);
      }

      return true;
    } on PostgrestException catch (error) {
      _errorMessage = 'Unable to update note: ${error.message}';
      return false;
    } catch (error) {
      _errorMessage = 'Something went wrong: $error';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Delete a note from Supabase.
  Future<bool> deleteNote(String id) async {
    try {
      _setLoading(true);
      _errorMessage = null;

      final user = _supabase.auth.currentUser;

      if (user == null) {
        _errorMessage = 'Please log in before deleting a note.';
        return false;
      }

      await _supabase
          .from('notes')
          .delete()
          .eq('id', id)
          .eq('user_id', user.id);

      // Remove the deleted note from the local list.
      _notes.removeWhere((note) => note.id == id);

      return true;
    } on PostgrestException catch (error) {
      _errorMessage = 'Unable to delete note: ${error.message}';
      return false;
    } catch (error) {
      _errorMessage = 'Something went wrong: $error';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Search notes by title, content or module.
  // Searching happens locally after notes have been fetched.
  List<Note> searchNotes(String query) {
    final searchQuery = query.toLowerCase().trim();

    if (searchQuery.isEmpty) {
      return notes;
    }

    return _notes.where((note) {
      return note.title.toLowerCase().contains(searchQuery) ||
          note.content.toLowerCase().contains(searchQuery) ||
          note.module.toLowerCase().contains(searchQuery);
    }).toList();
  }

  // Clear locally stored notes when needed.
  void clearNotes() {
    _notes.clear();
    _errorMessage = null;
    notifyListeners();
  }
}
