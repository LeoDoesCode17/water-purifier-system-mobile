// lib/purfiers/presentation/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:water_purifier_system_v2/auth/presentation/providers/auth_provider.dart';
import 'package:water_purifier_system_v2/purifiers/data/models/purifier_model.dart';
import 'package:water_purifier_system_v2/purifiers/presentation/providers/purifier_provider.dart';
import 'package:water_purifier_system_v2/purifiers/presentation/widgets/user_greeting_header.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onSeeMorePurifiers;

  const HomeScreen({super.key, this.onSeeMorePurifiers});

  @override
  Widget build(BuildContext context) {
    return _HomeView(onSeeMorePurifiers: onSeeMorePurifiers);
  }
}

class _HomeView extends StatelessWidget {
  final VoidCallback? onSeeMorePurifiers;

  const _HomeView({this.onSeeMorePurifiers});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<AuthProvider>().user;
    final purifiers = context.watch<PurifierProvider>().purifiers;

    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Container(
        margin: const EdgeInsets.all(24),
        child: user == null
            ? const Center(child: Text('No user found'))
            : ListView(
                children: [
                  UserGreetingHeader(name: user.name),
                  const SizedBox(height: 24),

                  // 1. System Overview Section
                  Text(
                    'System Overview',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const _SystemOverviewSection(
                    onlineCount: 4,
                    offlineCount: 1,
                    totalCount: 5,
                  ),
                  const SizedBox(height: 24),

                  // 2. Running Devices Section
                  Text(
                    'Running Devices',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const _RunningDevicesSection(),
                  const SizedBox(height: 24),

                  // 3. Purifier List Section (Max 2 items + See More)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'My Purifiers',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (purifiers != null && purifiers.length > 2)
                        TextButton.icon(
                          onPressed: onSeeMorePurifiers,
                          icon: const Icon(Icons.arrow_forward, size: 18),
                          iconAlignment: IconAlignment.end,
                          label: Text('See All (${purifiers.length})'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (purifiers == null)
                    const Center(child: CircularProgressIndicator())
                  else if (purifiers.isEmpty)
                    _EmptyStateCard(
                      icon: Icons.water_drop_outlined,
                      title: 'No Purifiers Found',
                      subtitle: 'You haven\'t claimed any water purifiers yet. Add a device to start monitoring.',
                      action: FilledButton.icon(
                        onPressed: onSeeMorePurifiers,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Purifier'),
                      ),
                    )
                  else ...[
                    ...purifiers
                        .take(2)
                        .map((purifier) => _PurifierCard(purifier: purifier)),
                    if (purifiers.length > 2)
                      OutlinedButton.icon(
                        onPressed: onSeeMorePurifiers,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.grid_view_rounded, size: 18),
                        label: Text('See More (${purifiers.length - 2} more)'),
                      ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  const _EmptyStateCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
              child: Icon(icon, size: 28, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

class _SystemOverviewSection extends StatelessWidget {
  final int onlineCount;
  final int offlineCount;
  final int totalCount;

  const _SystemOverviewSection({
    required this.onlineCount,
    required this.offlineCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _OverviewStatCard(
            label: 'Online',
            count: onlineCount,
            color: Colors.green,
            icon: Icons.check_circle_outline,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _OverviewStatCard(
            label: 'Offline',
            count: offlineCount,
            color: Colors.red,
            icon: Icons.cancel_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _OverviewStatCard(
            label: 'Total',
            count: totalCount,
            color: Theme.of(context).colorScheme.primary,
            icon: Icons.devices,
          ),
        ),
      ],
    );
  }
}

class _OverviewStatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;

  const _OverviewStatCard({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RunningDevicesSection extends StatelessWidget {
  const _RunningDevicesSection();

  // Dummy data for currently running devices (change to [] to preview empty state)
  static const List<Map<String, String>> _dummyRunningDevices = [
    // {
    //   'name': 'Kitchen RO Purifier',
    //   'mode': 'Filtration Active',
    //   'runtime': '12m elapsed',
    // },
    // {
    //   'name': 'Office Floor 2 Unit',
    //   'mode': 'UV Sterilization',
    //   'runtime': '4m elapsed',
    // },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_dummyRunningDevices.isEmpty) {
      return const _EmptyStateCard(
        icon: Icons.power_settings_new_rounded,
        title: 'No Active Devices',
        subtitle: 'All purifiers are currently idle or in standby mode.',
      );
    }

    return Column(
      children: _dummyRunningDevices.map((device) {
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.green.withValues(alpha: 0.3)),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.green.withValues(alpha: 0.12),
              child: const Icon(Icons.sync, color: Colors.green),
            ),
            title: Text(
              device['name']!,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(device['mode']!),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                device['runtime']!,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: Colors.green.shade800,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _PurifierCard extends StatelessWidget {
  final Purifier purifier;

  const _PurifierCard({required this.purifier});

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;
    return '$day/$month/$year';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayName = (purifier.name != null && purifier.name!.isNotEmpty)
        ? purifier.name!
        : 'Unnamed Purifier';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // Optional: Navigate to purifier detail screen later
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.water_drop, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      displayName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Chip(
                    label: Text(purifier.firmwareVersion),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              if (purifier.description != null &&
                  purifier.description!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  purifier.description!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'MAC: ${purifier.macAddress}',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    'Claimed: ${_formatDate(purifier.claimedAt)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
