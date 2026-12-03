
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/goal.dart';

class GoalViewModel extends ChangeNotifier {
  // Connect to the Supabase project.
  final SupabaseClient _supabase = Supabase.instance.client;

  // Holds goals fetched from the database.
  final List<Goal> _goals = [];

  bool _isLoading = false;
  String? _errorMessage;

  // Get the currently logged-in student's ID.
  String? get _userId => _supabase.auth.currentUser?.id;

  // Expose goals and state to the UI.
  List<Goal> get goals => List.unmodifiable(_goals);

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  // Get goals that are not yet completed.
  List<Goal> get activeGoals =>
      _goals.where((goal) => !goal.isCompleted).toList();

  // Get completed goals.
  List<Goal> get completedGoals =>
      _goals.where((goal) => goal.isCompleted).toList();

  // Goal statistics.
  int get totalGoals => _goals.length;

  int get completedCount => completedGoals.length;

  int get activeCount => activeGoals.length;

  // Automatically fetch goals when the ViewModel is created.
  GoalViewModel() {
    fetchGoals();
  }

  // FETCH GOALS FROM SUPABASE
  Future<void> fetchGoals() async {
    final userId = _userId;

    if (userId == null) {
      _errorMessage = 'Please sign in to view your goals.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _supabase
          .from('goals')
          .select()
          .eq('user_id', userId)

          // IMPORTANT: The actual database column is created_at.
          .order('created_at', ascending: false);

      _goals
        ..clear()
        ..addAll(
          (response as List)
              .map((item) => Goal.fromMap(item))
              .toList(),
        );
    } catch (error) {
      _errorMessage = 'Unable to load goals: $error';
      debugPrint(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ADD A NEW GOAL
  Future<void> addGoal({
    required String title,
    required String description,
    required String category,
    required DateTime deadline,
  }) async {
    final userId = _userId;

    if (userId == null) {
      _errorMessage = 'Please sign in before creating a goal.';
      notifyListeners();
      return;
    }

    try {
      _errorMessage = null;

      final response = await _supabase
          .from('goals')
          .insert({
            ...Goal(
              id: '',
              title: title,
              description: description,
              category: category,
              deadline: deadline,
            ).toMap(),
            'user_id': userId,
          })
          .select()
          .single();

      // Add the saved database record to the local list.
      _goals.insert(0, Goal.fromMap(response));

      notifyListeners();
    } catch (error) {
      _errorMessage = 'Unable to create goal: $error';
      debugPrint(_errorMessage);
      notifyListeners();
    }
  }

  // UPDATE AN EXISTING GOAL
  Future<void> updateGoal(Goal updatedGoal) async {
    final userId = _userId;

    if (userId == null) return;

    try {
      _errorMessage = null;

      await _supabase
          .from('goals')
          .update({
            ...updatedGoal.toMap(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', updatedGoal.id)
          .eq('user_id', userId);

      // Update the goal in the local list.
      final index = _goals.indexWhere(
        (goal) => goal.id == updatedGoal.id,
      );

      if (index != -1) {
        _goals[index] = updatedGoal;
      }

      notifyListeners();
    } catch (error) {
      _errorMessage = 'Unable to update goal: $error';
      debugPrint(_errorMessage);
      notifyListeners();
    }
  }

  // UPDATE GOAL PROGRESS
  Future<void> updateProgress(String id, double progress) async {
    final index = _goals.indexWhere((goal) => goal.id == id);

    if (index == -1) return;

    // Keep progress between 0% and 100%.
    final updatedProgress = progress.clamp(0.0, 1.0).toDouble();

    final updatedGoal = _goals[index].copyWith(
      progress: updatedProgress,
    );

    await updateGoal(updatedGoal);
  }

  // DELETE A GOAL
  Future<void> deleteGoal(String id) async {
    final userId = _userId;

    if (userId == null) return;

    try {
      _errorMessage = null;

      await _supabase
          .from('goals')
          .delete()
          .eq('id', id)
          .eq('user_id', userId);

      _goals.removeWhere((goal) => goal.id == id);

      notifyListeners();
    } catch (error) {
      _errorMessage = 'Unable to delete goal: $error';
      debugPrint(_errorMessage);
      notifyListeners();
    }
  }

  // MARK A GOAL AS COMPLETED
  Future<void> markAsCompleted(String id) async {
    await updateProgress(id, 1.0);
  }
}
