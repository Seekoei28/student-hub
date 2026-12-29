
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/notification.dart';
import '../viewmodels/notification_viewmodel.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();

    // Load notifications after the screen has been created.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<NotificationViewModel>().fetchNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text(
              'Notifications',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              if (viewModel.unreadCount > 0)
                TextButton(
                  onPressed: viewModel.markAllAsRead,
                  child: const Text(
                    'Mark all as read',
                    style: TextStyle(color: AppColors.lightPurple),
                  ),
                ),
            ],
          ),
          body: Stack(
            fit: StackFit.expand,
            children: [
              // Notifications background image.
              Image.asset(
                'assets/images/notifications_background.png',
                fit: BoxFit.cover,
              ),

              // Dark overlay for readability.
              Container(
                color: Colors.black.withValues(alpha: 0.68),
              ),

              // Existing notifications content.
              _buildBody(viewModel),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(NotificationViewModel viewModel) {
    // Show a loading indicator while fetching notifications.
    if (viewModel.isLoading && viewModel.notifications.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      );
    }

    // Show an error message if loading fails.
    if (viewModel.errorMessage != null &&
        viewModel.notifications.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.redAccent,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                viewModel.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: viewModel.fetchNotifications,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    // Show an empty state when there are no notifications.
    if (viewModel.notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(
              Icons.notifications_none,
              size: 65,
              color: AppColors.lightPurple,
            ),
            SizedBox(height: 16),
            Text(
              'No notifications yet',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'You are all caught up!',
              style: TextStyle(color: Colors.white60),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: viewModel.fetchNotifications,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: viewModel.notifications.length,
        itemBuilder: (context, index) {
          final notification = viewModel.notifications[index];

          return _buildNotificationCard(
            notification,
            viewModel,
          );
        },
      ),
    );
  }

  // Build an individual notification card.
  Widget _buildNotificationCard(
    AppNotification notification,
    NotificationViewModel viewModel,
  ) {
    return Card(
      color: AppColors.card,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: notification.isRead
              ? Colors.transparent
              : AppColors.primary.withValues(alpha: 0.6),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.2),
          child: Icon(
            _getNotificationIcon(notification.notificationType),
            color: AppColors.lightPurple,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                notification.title,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: notification.isRead
                      ? FontWeight.normal
                      : FontWeight.bold,
                ),
              ),
            ),
            if (!notification.isRead)
              Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: AppColors.lightPurple,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notification.message,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 10),
              Text(
                _formatDate(notification.createdAt),
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        onTap: notification.isRead
            ? null
            : () => viewModel.markAsRead(notification.id),
        trailing: IconButton(
          tooltip: 'Delete notification',
          icon: const Icon(
            Icons.delete_outline,
            color: Colors.redAccent,
          ),
          onPressed: () => _confirmDelete(notification, viewModel),
        ),
      ),
    );
  }

  // Choose an icon based on the notification category.
  IconData _getNotificationIcon(String type) {
    switch (type.toLowerCase()) {
      case 'event':
        return Icons.event;
      case 'application':
        return Icons.work_outline;
      case 'study':
        return Icons.school_outlined;
      case 'goal':
        return Icons.flag_outlined;
      case 'announcement':
        return Icons.campaign_outlined;
      default:
        return Icons.notifications_active_outlined;
    }
  }

  // Format the notification date for display.
  String _formatDate(DateTime date) {
    final localDate = date.toLocal();

    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    final year = localDate.year;

    final hour = localDate.hour.toString().padLeft(2, '0');
    final minute = localDate.minute.toString().padLeft(2, '0');

    return '$day/$month/$year at $hour:$minute';
  }

  // Ask for confirmation before deleting a notification.
  Future<void> _confirmDelete(
    AppNotification notification,
    NotificationViewModel viewModel,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text(
            'Delete notification?',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Are you sure you want to delete this notification?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true && mounted) {
      await viewModel.deleteNotification(notification.id);
    }
  }
}
