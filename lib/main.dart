import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:water_purifier_system_v2/auth/presentation/providers/auth_provider.dart';
import 'package:water_purifier_system_v2/auth/presentation/widgets/auth_gate.dart';
import 'package:water_purifier_system_v2/core/network/api_client.dart';
import 'package:water_purifier_system_v2/core/utils/get_it.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  // when application interact with native engine
  WidgetsFlutterBinding.ensureInitialized();

  // initialize global object using GetIt
  setupLocator();

  final apiClient = getIt<ApiClient>();
  final authProvider = AuthProvider();

  // On 401, ApiClient first tries to refresh the access token...
  apiClient.refreshSession = authProvider.refreshSession;
  // ...and only if that fails, the user is logged out.
  apiClient.onUnauthorized = authProvider.handleSessionExpired;

  // When logged out, close any page pushed on top (detail pages, dialogs...)
  // so the AuthGate's login screen is visible.
  authProvider.addListener(() {
    if (authProvider.status == AuthStatus.unauthenticated) {
      navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
  });

  // Check the saved token in the background; AuthGate shows a splash meanwhile.
  unawaited(authProvider.loadSession());

  runApp(
    ChangeNotifierProvider.value(value: authProvider, child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
    );
  }
}
