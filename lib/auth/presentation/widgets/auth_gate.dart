// lib/auth/presentation/auth_gate.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:water_purifier_system_v2/auth/presentation/providers/auth_provider.dart';
import 'package:water_purifier_system_v2/auth/presentation/screens/sign_in_screen.dart';
import 'package:water_purifier_system_v2/shared/presentation/screens/main_shell_screen.dart';

/// Decides which screen to show from the auth state.
/// Log in or out anywhere in the app and this swaps the screen automatically.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // select: rebuild only when `status` changes, not on every notify.
    final status = context.select<AuthProvider, AuthStatus>((a) => a.status);

    switch (status) {
      case AuthStatus.unknown:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case AuthStatus.authenticated:
        return const MainShellScreen();
      case AuthStatus.unauthenticated:
        return const SignInScreen();
    }
  }
}
