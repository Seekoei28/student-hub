
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../widgets/sidebar.dart';
import '../widgets/stat_card.dart';
import '../widgets/feature_card.dart';

import '../viewmodels/auth/auth_viewmodel.dart';
import '../viewmodels/student_viewmodel.dart';
import '../viewmodels/progress_viewmodel.dart';
import '../viewmodels/event_viewmodel.dart';
import '../viewmodels/module_viewmodel.dart';
import '../viewmodels/assignment_viewmodel.dart';

import 'study_rooms_screen.dart';
import 'notes_screen.dart';
import 'progress_screen.dart';
import 'module_registration_screen.dart';
import 'assignments_screen.dart';
import 'goals_screen.dart';
import 'events_screen.dart';
import 'applications_screen.dart';
import 'noticeboard_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey =
      GlobalKey<ScaffoldState>();

  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    // Load the student's data when the Dashboard first opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<StudentViewModel>().fetchStudentProfile();
      context.read<ProgressViewModel>().loadProgress();
      context.read<EventViewModel>().fetchEvents();
      context.read<ModuleViewModel>().loadModules();
      context.read<AssignmentViewModel>().loadAssignments();
    });
  }

  // Change the currently selected page.
  void changePage(int index) {
    setState(() {
      selectedIndex = index;
    });

    // Close the mobile drawer after selecting a page.
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState?.closeDrawer();
    }
  }

  // Handle logout using the existing AuthViewModel.
  Future<void> logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text('Logout'),
          content: const Text(
            'Are you sure you want to log out of StudentHub?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !mounted) return;

    final authViewModel = context.read<AuthViewModel>();
    final studentViewModel = context.read<StudentViewModel>();

    // Sign out through Supabase.
    await authViewModel.signOut();

    if (!mounted) return;

    if (!authViewModel.isAuthenticated) {
      // Clear locally stored data after logout.
      studentViewModel.clearStudent();
      context.read<ModuleViewModel>().clearModules();
      context.read<AssignmentViewModel>().clearAssignments();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authViewModel.errorMessage ?? 'Unable to log out.',
          ),
        ),
      );
    }
  }

  // Build the StudentHub branded sidebar.
  Widget buildSidebar() {
    return Container(
      width: 240,
      decoration: const BoxDecoration(
        color: Color(0xFF0B0B16),
        border: Border(
          right: BorderSide(
            color: Color(0xFF873BFF),
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Display the actual StudentHub logo and branding.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A2E),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF873BFF),
                      width: 1.5,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/images/school_logo.png',
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.school,
                          color: Color(0xFFC084FC),
                          size: 30,
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Student is purple and Hub is white.
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                      children: [
                        TextSpan(
                          text: 'Student',
                          style: const TextStyle(
                            color: Color(0xFF873BFF),
                          ),
                        ),
                        TextSpan(
                          text: 'Hub',
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Sidebar navigation options.
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (int i = 0; i < navigationItems.length; i++)
                    SidebarItem(
                      icon: navigationItems[i]['icon'],
                      title: navigationItems[i]['title'],
                      selected: selectedIndex == i,
                      onTap: () => changePage(i),
                    ),
                ],
              ),
            ),
          ),

          const Divider(
            color: Color(0xFF333044),
            thickness: 1,
          ),

          // Logout option.
          SidebarItem(
            icon: Icons.logout,
            title: 'Logout',
            onTap: logout,
          ),
        ],
      ),
    );
  }

  // Return the page selected in the sidebar.
  Widget buildSelectedPage() {
    switch (selectedIndex) {
      case 0:
        return Stack(
          children: [
            // Dashboard background image.
            Positioned.fill(
              child: Image.asset(
                'assets/images/overview_background.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFF0B0B16),
                  );
                },
              ),
            ),

            // Dark overlay to keep dashboard content readable.
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.65),
              ),
            ),

            // Existing dashboard content.
            SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: DashboardContent(
                onNotificationsTap: () {
                  changePage(10);
                },
              ),
            ),
          ],
        );

      case 1:
        return const StudyRoomsScreen();

      case 2:
        return const NotesScreen();

      case 3:
        return const ProgressScreen();

      case 4:
        return const ModuleRegistrationScreen();

      case 5:
        return const AssignmentsScreen();

      case 6:
        return const GoalsScreen();

      case 7:
        return const EventsScreen();

      case 8:
        return const ApplicationsScreen();

      case 9:
        return const NoticeboardScreen();

      case 10:
        return const NotificationsScreen();

      case 11:
        return const SettingsScreen();

      default:
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: SimplePage(
            title: navigationItems[selectedIndex]['title'],
            icon: navigationItems[selectedIndex]['icon'],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: Drawer(
        backgroundColor: AppColors.card,
        child: SafeArea(
          child: buildSidebar(),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool isMobile = constraints.maxWidth < 700;

            return Row(
              children: [
                if (!isMobile) buildSidebar(),

                Expanded(
                  child: Column(
                    children: [
                      if (isMobile)
                        Container(
                          color: AppColors.card,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Builder(
                                builder: (context) => IconButton(
                                  icon: const Icon(Icons.menu),
                                  onPressed: () {
                                    Scaffold.of(context).openDrawer();
                                  },
                                ),
                              ),

                              // StudentHub logo in the mobile header.
                              Image.asset(
                                'assets/images/school_logo.png',
                                width: 32,
                                height: 32,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.school,
                                    color: AppColors.lightPurple,
                                    size: 28,
                                  );
                                },
                              ),

                              const SizedBox(width: 8),

                              // Student is purple and Hub is white.
                              RichText(
                                text: const TextSpan(
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Student',
                                      style: TextStyle(
                                        color: Color(0xFF873BFF),
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'Hub',
                                      style: TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Each screen receives the available space.
                      Expanded(
                        child: buildSelectedPage(),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// DASHBOARD CONTENT
class DashboardContent extends StatelessWidget {
  final VoidCallback onNotificationsTap;

  const DashboardContent({
    super.key,
    required this.onNotificationsTap,
  });

  @override
  Widget build(BuildContext context) {
    // Listen for student profile changes.
    final studentViewModel = context.watch<StudentViewModel>();

    // Listen for academic progress changes.
    final progressViewModel = context.watch<ProgressViewModel>();

    // Listen for campus event changes.
    final eventViewModel = context.watch<EventViewModel>();

    // Listen for registered module changes.
    final moduleViewModel = context.watch<ModuleViewModel>();

    // Listen for assignment changes from Supabase.
    final assignmentViewModel = context.watch<AssignmentViewModel>();

    // Get the student's actual name.
    final String studentName =
        studentViewModel.student?.fullName.trim() ?? '';

    final String displayName =
        studentName.isNotEmpty ? studentName : 'Student';

    // Calculate overall progress using Supabase data.
    final double progress =
        progressViewModel.overallProgress.clamp(0.0, 1.0).toDouble();

    final int progressPercentage = (progress * 100).round();

    // Get the number of upcoming events from the database.
    final int upcomingEvents = eventViewModel.upcomingEventsCount;

    // Get the actual number of registered modules.
    final int registeredModules =
        moduleViewModel.registeredModulesCount;

    // Get the actual number of assignments that are not submitted.
    final int activeAssignments =
        assignmentViewModel.activeAssignmentsCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Overview',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Open Notifications when the bell is pressed.
            IconButton(
              tooltip: 'Notifications',
              onPressed: onNotificationsTap,
              icon: const Icon(
                Icons.notifications_none,
                size: 28,
              ),
            ),

            const SizedBox(width: 8),

            const CircleAvatar(
              backgroundColor: AppColors.primary,
              child: Icon(Icons.person),
            ),
          ],
        ),

        const SizedBox(height: 28),

        // Welcome section.
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [
                AppColors.gradientStart,
                AppColors.gradientEnd,
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back, $displayName! 👋',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Keep learning, growing and achieving your goals.',
                style: TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 20),
              const Text(
                'LEARN • APPLY • CONNECT • EXCEL',
                style: TextStyle(
                  color: AppColors.lightPurple,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        const Text(
          'Your Overview',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 16),

        // Display dashboard statistics.
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            StatCard(
              title: 'Registered Modules',
              value: moduleViewModel.isLoading
                  ? '...'
                  : registeredModules.toString(),
              icon: Icons.menu_book,
            ),
            StatCard(
              title: 'Upcoming Events',
              value: eventViewModel.isLoading
                  ? '...'
                  : upcomingEvents.toString(),
              icon: Icons.calendar_month,
            ),
            StatCard(
              title: 'Active Assignments',
              value: assignmentViewModel.isLoading
                  ? '...'
                  : assignmentViewModel.errorMessage != null
                      ? '—'
                      : activeAssignments.toString(),
              icon: Icons.assignment_turned_in,
            ),
          ],
        ),

        const SizedBox(height: 32),

        const Text(
          'Explore StudentHub',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 18),

        const Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            FeatureCard(
              icon: Icons.groups,
              title: 'Study Groups',
              subtitle: 'Learn together',
            ),
            FeatureCard(
              icon: Icons.calendar_month,
              title: 'Smart Calendar',
              subtitle: 'Manage deadlines',
            ),
            FeatureCard(
              icon: Icons.campaign,
              title: 'Noticeboard',
              subtitle: 'Latest updates',
            ),
            FeatureCard(
              icon: Icons.work,
              title: 'Student Assistant',
              subtitle: 'Track applications',
            ),
            FeatureCard(
              icon: Icons.bar_chart,
              title: 'Study Progress',
              subtitle: 'Track your growth',
            ),
            FeatureCard(
              icon: Icons.sticky_note_2,
              title: 'My Notes',
              subtitle: 'Save study notes',
            ),
          ],
        ),

        const SizedBox(height: 32),

        // Academic progress now comes from Supabase.
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your Academic Journey',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Display a loading indicator while Supabase loads.
              if (progressViewModel.isLoading)
                const LinearProgressIndicator(
                  minHeight: 10,
                  backgroundColor: Color(0xFF333044),
                  valueColor: AlwaysStoppedAnimation(
                    AppColors.primary,
                  ),
                )
              else
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: const Color(0xFF333044),
                  valueColor: const AlwaysStoppedAnimation(
                    AppColors.primary,
                  ),
                ),

              const SizedBox(height: 12),

              // Display errors if progress cannot be loaded.
              if (progressViewModel.errorMessage != null)
                Text(
                  progressViewModel.errorMessage!,
                  style: const TextStyle(
                    color: Colors.redAccent,
                  ),
                )
              else if (progressViewModel.isLoading)
                const Text(
                  'Loading your academic progress...',
                  style: TextStyle(
                    color: AppColors.lightPurple,
                  ),
                )
              else
                Text(
                  '$progressPercentage% progress - Keep pushing!',
                  style: const TextStyle(
                    color: AppColors.lightPurple,
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 30),

        const Center(
          child: Text(
            'StudentHub • Learn. Grow. Succeed.',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

// TEMPORARY STARTER PAGE
class SimplePage extends StatelessWidget {
  final String title;
  final IconData icon;

  const SimplePage({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 28),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(35),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  icon,
                  color: AppColors.primary,
                  size: 65,
                ),
                const SizedBox(height: 20),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Your $title page is ready for development.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'More features coming soon!',
                  style: TextStyle(
                    color: AppColors.lightPurple,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
