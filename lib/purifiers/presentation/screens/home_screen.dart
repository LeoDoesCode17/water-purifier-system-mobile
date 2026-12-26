// lib/purfiers/presentation/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:water_purifier_system_v2/auth/presentation/providers/auth_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: rebuild whenever the auth state / user changes.
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            // read: just call a method, no need to listen here.
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: Container(
        margin: const EdgeInsets.all(24),
        child: user == null
            ? const Center(child: Text('No user found'))
            : ListView(
                children: [
                  ListTile(
                    title: Text(user.username),
                    subtitle: Text(user.name),
                  ),
                ],
              ),
      ),
    );
  }
}
