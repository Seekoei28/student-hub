
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/student.dart';

class StudentViewModel extends ChangeNotifier {
  // Connect to our Supabase project.
  final SupabaseClient _supabase = Supabase.instance.client;

  // Holds the currently logged-in student's information.
  Student? _student;

  // Tracks whether information is currently loading or saving.
  bool _isLoading = false;

  // Stores any error messages.
  String? _errorMessage;

  // Getters allow our screens to access these values.
  Student? get student => _student;
  bool get hasStudent => _student != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Updates the loading state and refreshes listening screens.
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Retrieves the currently logged-in user's profile from Supabase.
  Future<bool> fetchStudentProfile() async {
    try {
      _setLoading(true);
      _errorMessage = null;

      // Get the ID of the currently authenticated student.
      final user = _supabase.auth.currentUser;

      if (user == null) {
        _errorMessage = 'No student is currently logged in.';
        return false;
      }

      // Find the student's profile using their authentication ID.
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      // Check whether a profile was found.
      if (response == null) {
        _errorMessage = 'Student profile could not be found.';
        return false;
      }

      // Convert the database record into our Student model.
      _student = Student.fromMap(response);

      return true;
    } on PostgrestException catch (error) {
      _errorMessage = 'Database error: ${error.message}';
      return false;
    } catch (error) {
      _errorMessage = 'Unable to load student profile: $error';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Saves updated student information to the Supabase database.
  Future<bool> saveStudentProfile({
    required String fullName,
    required String studentNumber,
    required String course,
    required int academicYear,
  }) async {
    try {
      _setLoading(true);
      _errorMessage = null;

      // Make sure a student is logged in.
      final user = _supabase.auth.currentUser;

      if (user == null) {
        _errorMessage = 'Please log in before updating your profile.';
        return false;
      }

      // Update the student's own profile using their unique user ID.
      final response = await _supabase
          .from('profiles')
          .update({
            'full_name': fullName.trim(),
            'student_number': studentNumber.trim(),
            'course': course.trim(),
            'year_of_study': academicYear,
          })
          .eq('id', user.id)
          .select()
          .single();

      // Refresh our local Student object with the saved database data.
      _student = Student.fromMap(response);

      return true;
    } on PostgrestException catch (error) {
      _errorMessage = 'Unable to save profile: ${error.message}';
      return false;
    } catch (error) {
      _errorMessage = 'Something went wrong while saving: $error';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Add or set student information locally.
  // This method is retained for existing parts of the application.
  void setStudent(Student student) {
    _student = student;
    notifyListeners();
  }

  // Update existing student information locally.
  // Database updates should use saveStudentProfile().
  void updateStudent({
    String? fullName,
    String? email,
    String? studentNumber,
    String? course,
    int? academicYear,
  }) {
    if (_student == null) return;

    _student = _student!.copyWith(
      fullName: fullName,
      email: email,
      studentNumber: studentNumber,
      course: course,
      academicYear: academicYear,
    );

    notifyListeners();
  }

  // Clear student information when logging out.
  void clearStudent() {
    _student = null;
    _errorMessage = null;
    notifyListeners();
  }
}
