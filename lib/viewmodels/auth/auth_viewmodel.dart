
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthViewModel extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  User? get currentUser => _supabase.auth.currentUser;

  bool get isAuthenticated => currentUser != null;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // STUDENT REGISTRATION
  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
    required String studentNumber,
    required String course,
    required int yearOfStudy,
  }) async {
    try {
      _setLoading(true);
      _errorMessage = null;

      final response = await _supabase.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': fullName.trim(),
          'student_number': studentNumber.trim(),
          'course': course.trim(),
          'year_of_study': yearOfStudy.toString(),
        },
      );

      if (response.user == null) {
        _errorMessage = 'Registration could not be completed.';
        return false;
      }

      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (error) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // STUDENT LOGIN
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _errorMessage = null;

      await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (error) {
      _errorMessage = 'Unable to sign in. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // PASSWORD RECOVERY
  Future<bool> resetPassword(String email) async {
    try {
      _setLoading(true);
      _errorMessage = null;

      await _supabase.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: Uri.base.origin,
      );

      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (error) {
      _errorMessage = 'Unable to send password reset email.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // RESEND EMAIL CONFIRMATION
  Future<bool> resendConfirmationEmail(String email) async {
    try {
      _setLoading(true);
      _errorMessage = null;

      await _supabase.auth.resend(
        type: OtpType.signup,
        email: email.trim(),
        emailRedirectTo: Uri.base.origin,
      );

      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (error) {
      _errorMessage = 'Unable to resend confirmation email.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // LOGOUT
  Future<void> signOut() async {
    try {
      _setLoading(true);
      _errorMessage = null;

      await _supabase.auth.signOut();
    } on AuthException catch (error) {
      _errorMessage = error.message;
    } catch (error) {
      _errorMessage = 'Unable to sign out. Please try again.';
    } finally {
      _setLoading(false);
    }
  }
}
