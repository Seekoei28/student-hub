
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/assignment.dart';

class AssignmentViewModel extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  List<Assignment> _assignments = [];

  bool _isLoading = false;
  String? _errorMessage;

  // Available assignments.
  List<Assignment> get assignments => _assignments;

  // Loading state.
  bool get isLoading => _isLoading;

  // Error state.
  String? get errorMessage => _errorMessage;

  // Count assignments that have not been submitted.
  int get activeAssignmentsCount {
    return _assignments
        .where((assignment) => assignment.status != 'submitted')
        .length;
  }

  // Count submitted assignments.
  int get submittedAssignmentsCount {
    return _assignments
        .where((assignment) => assignment.status == 'submitted')
        .length;
  }

  // Load assignments belonging to the signed-in student.
  Future<void> loadAssignments() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      _assignments = [];
      _errorMessage = 'Please log in to view your assignments.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _supabase
          .from('assignments')
          .select()
          .eq('user_id', user.id)
          .order('due_date', ascending: true);

      _assignments = (response as List)
          .map((item) => Assignment.fromMap(item))
          .toList();
    } catch (e) {
      _errorMessage = 'Unable to load assignments: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create a new assignment.
  Future<bool> addAssignment({
    required String title,
    String? description,
    String? moduleCode,
    DateTime? dueDate,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      _errorMessage = 'Please log in before adding an assignment.';
      notifyListeners();
      return false;
    }

    if (title.trim().isEmpty) {
      _errorMessage = 'Assignment title cannot be empty.';
      notifyListeners();
      return false;
    }

    try {
      _errorMessage = null;

      await _supabase.from('assignments').insert({
        'user_id': user.id,
        'title': title.trim(),
        'description': description?.trim(),
        'module_code': moduleCode,
        'due_date': dueDate?.toIso8601String().split('T').first,
        'status': 'pending',
      });

      await loadAssignments();
      return true;
    } catch (e) {
      _errorMessage = 'Unable to add assignment: $e';
      notifyListeners();
      return false;
    }
  }

  // Update an assignment's details and status.
  Future<bool> updateAssignment({
    required String assignmentId,
    required String title,
    String? description,
    String? moduleCode,
    DateTime? dueDate,
    required String status,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) return false;

    if (title.trim().isEmpty) {
      _errorMessage = 'Assignment title cannot be empty.';
      notifyListeners();
      return false;
    }

    if (!['pending', 'in_progress', 'submitted'].contains(status)) {
      _errorMessage = 'Invalid assignment status.';
      notifyListeners();
      return false;
    }

    try {
      _errorMessage = null;

      await _supabase
          .from('assignments')
          .update({
            'title': title.trim(),
            'description': description?.trim(),
            'module_code': moduleCode,
            'due_date': dueDate?.toIso8601String().split('T').first,
            'status': status,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', assignmentId)
          .eq('user_id', user.id);

      await loadAssignments();
      return true;
    } catch (e) {
      _errorMessage = 'Unable to update assignment: $e';
      notifyListeners();
      return false;
    }
  }

  // Delete an assignment.
  Future<bool> deleteAssignment(String assignmentId) async {
    final user = _supabase.auth.currentUser;

    if (user == null) return false;

    try {
      _errorMessage = null;

      await _supabase
          .from('assignments')
          .delete()
          .eq('id', assignmentId)
          .eq('user_id', user.id);

      await loadAssignments();
      return true;
    } catch (e) {
      _errorMessage = 'Unable to delete assignment: $e';
      notifyListeners();
      return false;
    }
  }

  // Clear assignments when the student logs out.
  void clearAssignments() {
    _assignments = [];
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }
}
