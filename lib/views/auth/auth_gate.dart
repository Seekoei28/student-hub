
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../dashboard_screen.dart';
import 'login_screen.dart';
import 'update_password_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        // Check whether the student is resetting their password.
        if (snapshot.hasData &&
            snapshot.data!.event == AuthChangeEvent.passwordRecovery) {
          return const UpdatePasswordScreen();
        }

        // Check the current session while the stream initializes.
        if (snapshot.connectionState == ConnectionState.waiting) {
          if (Supabase.instance.client.auth.currentSession != null) {
            return const DashboardScreen();
          }

          return const _LoadingScreen();
        }

        final session = snapshot.hasData
            ? snapshot.data!.session
            : Supabase.instance.client.auth.currentSession;

        if (session != null) {
          return const DashboardScreen();
        }

        return const LoginScreen();
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
