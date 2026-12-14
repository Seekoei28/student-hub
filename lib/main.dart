
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'constants/app_colors.dart';
import 'config/supabase_config.dart';
import 'views/auth/auth_gate.dart';

import 'viewmodels/student_viewmodel.dart';
import 'viewmodels/note_viewmodel.dart';
import 'viewmodels/study_room_viewmodel.dart';
import 'viewmodels/event_viewmodel.dart';
import 'viewmodels/notice_viewmodel.dart';
import 'viewmodels/application_viewmodel.dart';
import 'viewmodels/progress_viewmodel.dart';
import 'viewmodels/goal_viewmodel.dart';
import 'viewmodels/notification_viewmodel.dart';
import 'viewmodels/module_viewmodel.dart';
import 'viewmodels/assignment_viewmodel.dart';
import 'viewmodels/auth/auth_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialise Supabase before starting the application.
  await Supabase.initialize(
    url: SupabaseConfig.projectUrl,
    publishableKey: SupabaseConfig.publishableKey,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StudentViewModel()),
        ChangeNotifierProvider(create: (_) => NoteViewModel()),
        ChangeNotifierProvider(create: (_) => StudyRoomViewModel()),
        ChangeNotifierProvider(create: (_) => EventViewModel()),
        ChangeNotifierProvider(create: (_) => NoticeViewModel()),
        ChangeNotifierProvider(create: (_) => ApplicationViewModel()),
        ChangeNotifierProvider(create: (_) => ProgressViewModel()),
        ChangeNotifierProvider(create: (_) => GoalViewModel()),

        // Notifications Provider.
        ChangeNotifierProvider(
          create: (_) => NotificationViewModel(),
        ),

        // Module Registration Provider.
        ChangeNotifierProvider(
          create: (_) => ModuleViewModel(),
        ),

        // Assignments Provider.
        ChangeNotifierProvider(
          create: (_) => AssignmentViewModel(),
        ),

        // Authentication Provider.
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
      ],
      child: const StudentHubApp(),
    ),
  );
}

class StudentHubApp extends StatelessWidget {
  const StudentHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StudentHub',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.lightPurple,
        ),
      ),
      home: const AuthGate(),
    );
  }
}
