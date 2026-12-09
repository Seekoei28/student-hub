
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProgressViewModel extends ChangeNotifier {
  // Connect to the Supabase database.
  final SupabaseClient _supabase = Supabase.instance.client;

  // Loading and error states for the Progress screen.
  bool _isLoading = false;
  String? _errorMessage;

  // Progress statistics loaded from Supabase.
  int _totalStudyMinutes = 0;
  int _studySessions = 0;

  int _currentStreak = 0;
  int _longestStreak = 0;
  DateTime? _lastStudyDate;

  // These are the modules displayed on the Progress screen.
  final List<String> _moduleCodes = [
    'TPG316C',
    'SOD316C',
    'CMN316C',
    'ITS316C',
  ];

  // Module progress is stored as a percentage between 0.0 and 1.0.
  final Map<String, double> _moduleProgress = {
    'TPG316C': 0.0,
    'SOD316C': 0.0,
    'CMN316C': 0.0,
    'ITS316C': 0.0,
  };

  // Completed tasks are loaded from the completed_tasks table.
  final List<String> _completedTasks = [];

  // --------------------------------------------------
  // GETTERS
  // --------------------------------------------------

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  // Convert total study minutes into whole hours.
  int get studyHours => _totalStudyMinutes ~/ 60;

  int get studySessions => _studySessions;

  int get tasksCompleted => _completedTasks.length;

  int get currentStreak => _currentStreak;

  int get longestStreak => _longestStreak;

  Map<String, double> get moduleProgress =>
      Map.unmodifiable(_moduleProgress);

  List<String> get completedTasks =>
      List.unmodifiable(_completedTasks);

  // Overall progress is calculated from the average module progress.
  double get overallProgress {
    if (_moduleProgress.isEmpty) return 0.0;

    final total = _moduleProgress.values.fold<double>(
      0.0,
      (sum, progress) => sum + progress,
    );

    return total / _moduleProgress.length;
  }

  // --------------------------------------------------
  // USER AUTHENTICATION
  // --------------------------------------------------

  // Get the currently signed-in student's ID.
  String _getUserId() {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Please sign in to view your academic progress.');
    }

    return user.id;
  }

  // --------------------------------------------------
  // LOAD PROGRESS FROM SUPABASE
  // --------------------------------------------------

  // Call this method when the Progress screen opens.
  Future<void> loadProgress() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final userId = _getUserId();

      // Load the student's module progress.
      final moduleRows = await _supabase
          .from('module_progress')
          .select('module_name, progress')
          .eq('user_id', userId);

      // Reset module values before loading saved values.
      for (final code in _moduleCodes) {
        _moduleProgress[code] = 0.0;
      }

      for (final row in moduleRows) {
        final moduleName = row['module_name'] as String;
        final savedProgress =
            (row['progress'] as num).toDouble();

        if (_moduleProgress.containsKey(moduleName)) {
          // The database stores percentages from 0 to 100.
          // Flutter displays progress from 0.0 to 1.0.
          _moduleProgress[moduleName] =
              (savedProgress / 100).clamp(0.0, 1.0);
        }
      }

      // Load completed tasks.
      final taskRows = await _supabase
          .from('completed_tasks')
          .select('title')
          .eq('user_id', userId);

      _completedTasks.clear();

      for (final row in taskRows) {
        _completedTasks.add(row['title'] as String);
      }

      // Load all study sessions to calculate study time.
      final sessionRows = await _supabase
          .from('study_sessions')
          .select('duration_minutes')
          .eq('user_id', userId);

      _totalStudyMinutes = 0;
      _studySessions = sessionRows.length;

      for (final row in sessionRows) {
        _totalStudyMinutes +=
            row['duration_minutes'] as int;
      }

      // Load the student's study streak.
      final streakRow = await _supabase
          .from('study_streaks')
          .select(
            'current_streak, longest_streak, last_study_date',
          )
          .eq('user_id', userId)
          .maybeSingle();

      if (streakRow != null) {
        _currentStreak = streakRow['current_streak'] as int;
        _longestStreak = streakRow['longest_streak'] as int;

        final lastDate = streakRow['last_study_date'];

        _lastStudyDate = lastDate == null
            ? null
            : DateTime.parse(lastDate.toString());
      } else {
        _currentStreak = 0;
        _longestStreak = 0;
        _lastStudyDate = null;
      }
    } catch (error) {
      _errorMessage = 'Could not load academic progress: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --------------------------------------------------
  // UPDATE MODULE PROGRESS
  // --------------------------------------------------

  Future<void> updateModuleProgress(
    String code,
    double progress,
  ) async {
    if (!_moduleProgress.containsKey(code)) return;

    try {
      final userId = _getUserId();

      final safeProgress = progress.clamp(0.0, 1.0);

      // Save the percentage as a value between 0 and 100.
      await _supabase.from('module_progress').upsert(
        {
          'user_id': userId,
          'module_name': code,
          'progress': safeProgress * 100,
        },
        onConflict: 'user_id,module_name',
      );

      _moduleProgress[code] = safeProgress;
      _errorMessage = null;
      notifyListeners();
    } catch (error) {
      _errorMessage = 'Could not update module progress: $error';
      notifyListeners();
    }
  }

  // --------------------------------------------------
  // RECORD STUDY SESSIONS
  // --------------------------------------------------

  // Save a study session with its actual duration in minutes.
  // The default of 1 minute keeps the existing screen call
  // working temporarily. We will update the screen next.
  Future<void> recordStudySession({
    int durationMinutes = 1,
    String? subject,
  }) async {
    if (durationMinutes <= 0) return;

    try {
      final userId = _getUserId();

      await _supabase.from('study_sessions').insert({
        'user_id': userId,
        'subject': subject,
        'duration_minutes': durationMinutes,
      });

      // Update the displayed statistics after saving.
      _totalStudyMinutes += durationMinutes;
      _studySessions++;

      _errorMessage = null;
      notifyListeners();

      // Update the student's streak after a successful session.
      await _updateStreakAfterSession(userId);
    } catch (error) {
      _errorMessage = 'Could not save study session: $error';
      notifyListeners();
    }
  }

  // Add study hours by saving an actual study session.
  Future<void> addStudyHours(int hours) async {
    if (hours <= 0) return;

    await recordStudySession(
      durationMinutes: hours * 60,
    );
  }

  // --------------------------------------------------
  // COMPLETED TASKS
  // --------------------------------------------------

  // Save a completed task in Supabase.
  Future<void> addCompletedTask(String task) async {
    final trimmedTask = task.trim();

    if (trimmedTask.isEmpty ||
        _completedTasks.contains(trimmedTask)) {
      return;
    }

    try {
      final userId = _getUserId();

      await _supabase.from('completed_tasks').insert({
        'user_id': userId,
        'title': trimmedTask,
      });

      _completedTasks.add(trimmedTask);

      _errorMessage = null;
      notifyListeners();
    } catch (error) {
      _errorMessage = 'Could not save completed task: $error';
      notifyListeners();
    }
  }

  // Delete a completed task from Supabase.
  Future<void> removeCompletedTask(String task) async {
    try {
      final userId = _getUserId();

      await _supabase
          .from('completed_tasks')
          .delete()
          .eq('user_id', userId)
          .eq('title', task);

      _completedTasks.remove(task);

      _errorMessage = null;
      notifyListeners();
    } catch (error) {
      _errorMessage = 'Could not delete completed task: $error';
      notifyListeners();
    }
  }

  // --------------------------------------------------
  // STUDY STREAKS
  // --------------------------------------------------

  // Update the streak automatically after a study session.
  Future<void> _updateStreakAfterSession(String userId) async {
    final today = DateTime.now();

    final todayDate = DateTime(
      today.year,
      today.month,
      today.day,
    );

    int newStreak;

    if (_lastStudyDate == null) {
      newStreak = 1;
    } else {
      final previousDate = DateTime(
        _lastStudyDate!.year,
        _lastStudyDate!.month,
        _lastStudyDate!.day,
      );

      final difference = todayDate.difference(previousDate).inDays;

      if (difference == 0) {
        // Multiple sessions on the same day do not increase the streak.
        newStreak = _currentStreak;
      } else if (difference == 1) {
        // Studying on the following day increases the streak.
        newStreak = _currentStreak + 1;
      } else {
        // A missed day resets the current streak.
        newStreak = 1;
      }
    }

    final newLongestStreak =
        newStreak > _longestStreak
            ? newStreak
            : _longestStreak;

    final dateString = todayDate.toIso8601String().split('T').first;

    await _supabase.from('study_streaks').upsert(
      {
        'user_id': userId,
        'current_streak': newStreak,
        'longest_streak': newLongestStreak,
        'last_study_date': dateString,
      },
      onConflict: 'user_id',
    );

    _currentStreak = newStreak;
    _longestStreak = newLongestStreak;
    _lastStudyDate = todayDate;

    notifyListeners();
  }

  // Allow the streak to be updated manually if needed.
  Future<void> updateStreak(int days) async {
    if (days < 0) return;

    try {
      final userId = _getUserId();

      final newLongestStreak =
          days > _longestStreak ? days : _longestStreak;

      final today = DateTime.now();

      final dateString = today.toIso8601String().split('T').first;

      await _supabase.from('study_streaks').upsert(
        {
          'user_id': userId,
          'current_streak': days,
          'longest_streak': newLongestStreak,
          'last_study_date': dateString,
        },
        onConflict: 'user_id',
      );

      _currentStreak = days;
      _longestStreak = newLongestStreak;
      _lastStudyDate = today;

      _errorMessage = null;
      notifyListeners();
    } catch (error) {
      _errorMessage = 'Could not update study streak: $error';
      notifyListeners();
    }
  }
}
