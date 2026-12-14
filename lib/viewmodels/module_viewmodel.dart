
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/student_module.dart';

class ModuleViewModel extends ChangeNotifier {
  // Connect to the Supabase database.
  final SupabaseClient _supabase = Supabase.instance.client;

  // Store the modules registered by the current student.
  List<StudentModule> _modules = [];

  bool _isLoading = false;
  String? _errorMessage;

  // Getters allow the UI to access the data safely.
  List<StudentModule> get modules => _modules;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  // Dashboard can use this to display the real registration count.
  int get registeredModulesCount => _modules.length;

  // Load the current student's registered modules.
  Future<void> loadModules() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      _modules = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _supabase
          .from('student_modules')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: true);

      _modules = (response as List)
          .map((item) => StudentModule.fromMap(item))
          .toList();
    } catch (error) {
      _errorMessage = 'Failed to load registered modules: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Register a new module for the signed-in student.
  Future<bool> registerModule({
    required String moduleCode,
    required String moduleName,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      _errorMessage = 'Please sign in to register a module.';
      notifyListeners();
      return false;
    }

    // Prevent duplicate registrations in the current list.
    final alreadyRegistered = _modules.any(
      (module) => module.moduleCode == moduleCode,
    );

    if (alreadyRegistered) {
      _errorMessage = 'You have already registered this module.';
      notifyListeners();
      return false;
    }

    _errorMessage = null;

    try {
      await _supabase.from('student_modules').insert({
        'user_id': user.id,
        'module_code': moduleCode,
        'module_name': moduleName,
      });

      await loadModules();
      return true;
    } catch (error) {
      _errorMessage = 'Failed to register module: $error';
      notifyListeners();
      return false;
    }
  }

  // Remove a module registered by the current student.
  Future<bool> removeModule(String moduleId) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      _errorMessage = 'Please sign in first.';
      notifyListeners();
      return false;
    }

    _errorMessage = null;

    try {
      await _supabase
          .from('student_modules')
          .delete()
          .eq('id', moduleId)
          .eq('user_id', user.id);

      await loadModules();
      return true;
    } catch (error) {
      _errorMessage = 'Failed to remove module: $error';
      notifyListeners();
      return false;
    }
  }

  // Clear module data when needed, such as after signing out.
  void clearModules() {
    _modules = [];
    _errorMessage = null;
    notifyListeners();
  }
}
