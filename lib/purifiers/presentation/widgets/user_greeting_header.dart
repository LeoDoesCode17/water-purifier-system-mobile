// lib/purifiers/presentation/widgets/user_greeting_header.dart
import 'package:flutter/material.dart';


class UserGreetingHeader extends StatelessWidget {
  final String name;
  final String? avatarUrl;
  final String subtitle;
  final VoidCallback? onNotificationTap;

  const UserGreetingHeader({
    super.key,
    required this.name,
    this.avatarUrl,
    this.subtitle = 'Welcome back to your dashboard',
    this.onNotificationTap,
  });

  ({String message, IconData icon, Color iconColor}) _getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return (
        message: 'Good Morning,',
        icon: Icons.wb_sunny_rounded,
        iconColor: Colors.orange,
      );
    } else if (hour >= 12 && hour < 17) {
      return (
        message: 'Good Afternoon,',
        icon: Icons.wb_sunny_outlined,
        iconColor: Colors.amber,
      );
    } else if (hour >= 17 && hour < 21) {
      return (
        message: 'Good Evening,',
        icon: Icons.nights_stay_outlined,
        iconColor: Colors.deepPurpleAccent,
      );
    } else {
      return (
        message: 'Good Night,',
        icon: Icons.bedtime_rounded,
        iconColor: Colors.indigo,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final greeting = _getTimeGreeting();
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: theme.colorScheme.primaryContainer,
            backgroundImage: avatarUrl != null
                ? NetworkImage(avatarUrl!)
                : null,
            child: avatarUrl == null
                ? Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      greeting.message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(greeting.icon, size: 16, color: greeting.iconColor),
                  ],
                ),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ],
            ),
          ),
          if (onNotificationTap != null)
            IconButton(
              onPressed: onNotificationTap,
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'Notifications',
            ),
        ],
      ),
    );
  }
}
