// lib/core/presentation/screens/main_shell_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:water_purifier_system_v2/auth/presentation/providers/auth_provider.dart';
import 'package:water_purifier_system_v2/history/presentation/screens/history_screen.dart';
import 'package:water_purifier_system_v2/profile/presentation/screens/profile_screen.dart';
import 'package:water_purifier_system_v2/purifiers/data/api/purifier_api.dart';
import 'package:water_purifier_system_v2/purifiers/presentation/providers/purifier_provider.dart';
import 'package:water_purifier_system_v2/purifiers/presentation/screens/home_screen.dart';
import 'package:water_purifier_system_v2/purifiers/presentation/screens/purifiers_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;

  // Keep screens in a final list so IndexedStack preserves their state
  late final List<Widget> _screens = [
    HomeScreen(
      onSeeMorePurifiers: () {
        setState(() => _selectedIndex = 1);
      },
    ),
    const PurifiersScreen(),
    const HistoryScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().user;

    return ChangeNotifierProvider(
      create: (_) {
        final provider = PurifierProvider(purifierApi: PurifierApi());
        if (user != null) {
          provider.loadPurifiers(userId: user.id);
        }
        return provider;
      },
      child: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: _screens),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.water_drop_outlined),
              selectedIcon: Icon(Icons.water_drop),
              label: 'Purifiers',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history),
              label: 'History',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
