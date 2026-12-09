
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/notification.dart';

class NotificationViewModel extends ChangeNotifier {
  // Supabase client used to communicate with the database.
  final SupabaseClient _supabase = Supabase.instance.client;

  // Stores notifications belonging to the signed-in user.
  List<AppNotification> _notifications = [];

  // Tracks loading and error states.
  bool _isLoading = false;
  String? _errorMessage;

  // Public getters used by the Notifications screen.
  List<AppNotification> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Counts notifications that have not been read.
  int get unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  // Fetch notifications belonging to the current user.
  Future<void> fetchNotifications() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      _notifications = [];
      _errorMessage = 'Please sign in to view notifications.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _supabase
          .from('notifications')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      _notifications = (response as List)
          .map(
            (item) => AppNotification.fromMap(
              item as Map<String, dynamic>,
            ),
          )
          .toList();
    } catch (error) {
      _errorMessage = 'Could not load notifications: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mark one notification as read.
  Future<void> markAsRead(String notificationId) async {
    final user = _supabase.auth.currentUser;

    if (user == null) return;

    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId)
          .eq('user_id', user.id);

      final index = _notifications.indexWhere(
        (notification) => notification.id == notificationId,
      );

      if (index != -1) {
        _notifications[index] =
            _notifications[index].copyWith(isRead: true);
        notifyListeners();
      }
    } catch (error) {
      _errorMessage = 'Could not update notification: $error';
      notifyListeners();
    }
  }

  // Mark all unread notifications as read.
  Future<void> markAllAsRead() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      _errorMessage = 'Please sign in to update notifications.';
      notifyListeners();
      return;
    }

    try {
      // Update unread notifications and return affected rows.
      final response = await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', user.id)
          .eq('is_read', false)
          .select('id, is_read');

      // Check whether Supabase updated any rows.
      if (response.isEmpty) {
        _errorMessage = 'Supabase did not update any notifications.';
        notifyListeners();
        return;
      }

      // Fetch the latest notification records from Supabase.
      await fetchNotifications();
    } catch (error) {
      _errorMessage = 'Could not mark all notifications as read: $error';
      notifyListeners();
    }
  }

  // Delete one notification belonging to the current user.
  Future<void> deleteNotification(String notificationId) async {
    final user = _supabase.auth.currentUser;

    if (user == null) return;

    try {
      await _supabase
          .from('notifications')
          .delete()
          .eq('id', notificationId)
          .eq('user_id', user.id);

      _notifications.removeWhere(
        (notification) => notification.id == notificationId,
      );

      notifyListeners();
    } catch (error) {
      _errorMessage = 'Could not delete notification: $error';
      notifyListeners();
    }
  }
}
