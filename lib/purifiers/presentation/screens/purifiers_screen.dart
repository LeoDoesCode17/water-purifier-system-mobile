// lib/purifiers/presentation/screens/purifiers_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:water_purifier_system_v2/auth/presentation/providers/auth_provider.dart';
import 'package:water_purifier_system_v2/purifiers/data/models/purifier_model.dart';
import 'package:water_purifier_system_v2/purifiers/presentation/providers/purifier_provider.dart';

class PurifiersScreen extends StatefulWidget {
  const PurifiersScreen({super.key});

  @override
  State<PurifiersScreen> createState() => _PurifiersScreenState();
}

class _PurifiersScreenState extends State<PurifiersScreen> {
  final TextEditingController _searchController = TextEditingController();
  final PageController _pageController = PageController();

  String _searchQuery = '';
  int _currentPage = 0;

  @override
  void dispose() {
    _searchController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  List<Purifier> _filterPurifiers(List<Purifier> purifiers) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return purifiers;

    return purifiers.where((purifier) {
      final name = (purifier.name ?? '').toLowerCase();
      final mac = purifier.macAddress.toLowerCase();
      final desc = (purifier.description ?? '').toLowerCase();
      return name.contains(query) ||
          mac.contains(query) ||
          desc.contains(query);
    }).toList();
  }

  void _showClaimPurifierModal(BuildContext context) {
    final purifierProvider = context.read<PurifierProvider>();
    purifierProvider.clearClaimError();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ChangeNotifierProvider.value(
        value: purifierProvider,
        child: const _ClaimPurifierModal(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final purifiers = context.watch<PurifierProvider>().purifiers;

    return Scaffold(
      appBar: AppBar(title: const Text('Purifiers')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: purifiers == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Show "+ Add Purifier" button above search bar only when list is NOT empty
                  if (purifiers.isNotEmpty) ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: () => _showClaimPurifierModal(context),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Purifier'),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // 1. Search Bar
                  TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                        _currentPage = 0;
                        if (_pageController.hasClients) {
                          _pageController.jumpToPage(0);
                        }
                      });
                    },
                    decoration: InputDecoration(
                      hintText:
                          'Search by name, MAC address, or description...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _currentPage = 0;
                                  if (_pageController.hasClients) {
                                    _pageController.jumpToPage(0);
                                  }
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 2. Horizontal Grid + Dot Indicator
                  Expanded(
                    child: _buildPurifiersContent(context, theme, purifiers),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildPurifiersContent(
    BuildContext context,
    ThemeData theme,
    List<Purifier> allPurifiers,
  ) {
    if (allPurifiers.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.water_drop_outlined,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'No Purifiers Yet',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Claim your first purifier to start managing it here.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _showClaimPurifierModal(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Purifier'),
            ),
          ],
        ),
      );
    }

    final filtered = _filterPurifiers(allPurifiers);

    if (filtered.isEmpty) {
      return Center(
        child: Text(
          'No purifiers match "$_searchQuery".',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    // Group items into pages of 4 (2 columns x 2 rows per page)
    const int itemsPerPage = 4;
    final int pageCount = (filtered.length / itemsPerPage).ceil();
    final int safePage = _currentPage.clamp(0, pageCount - 1);

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: pageCount,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, pageIndex) {
              final startIndex = pageIndex * itemsPerPage;
              final endIndex = (startIndex + itemsPerPage).clamp(
                0,
                filtered.length,
              );
              final pageItems = filtered.sublist(startIndex, endIndex);

              return GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: pageItems.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemBuilder: (context, index) {
                  return _PurifierGridCard(purifier: pageItems[index]);
                },
              );
            },
          ),
        ),
        if (pageCount > 1) ...[
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(pageCount, (index) {
              final isSelected = index == safePage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isSelected ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _PurifierGridCard extends StatelessWidget {
  final Purifier purifier;

  const _PurifierGridCard({required this.purifier});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayName = (purifier.name != null && purifier.name!.isNotEmpty)
        ? purifier.name!
        : 'Unnamed Purifier';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // Optional: Navigate to purifier detail screen
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: theme.colorScheme.primary.withValues(
                      alpha: 0.12,
                    ),
                    child: Icon(
                      Icons.water_drop,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      purifier.firmwareVersion,
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              if (purifier.description != null &&
                  purifier.description!.isNotEmpty)
                Expanded(
                  child: Text(
                    purifier.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                const Spacer(),
              const Divider(height: 16),
              Text(
                purifier.macAddress,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontFamily: 'monospace',
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClaimPurifierModal extends StatefulWidget {
  const _ClaimPurifierModal();

  @override
  State<_ClaimPurifierModal> createState() => _ClaimPurifierModalState();
}

// Replace _ClaimPurifierModalState in purifiers_screen.dart:
class _ClaimPurifierModalState extends State<_ClaimPurifierModal> {
  final _formKey = GlobalKey<FormState>();
  final _macController = TextEditingController();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  static final RegExp _macRegex = RegExp(r'^([0-9A-F]{2}:){5}[0-9A-F]{2}$');

  @override
  void dispose() {
    _macController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleClaimSubmit() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    if (!_formKey.currentState!.validate()) return;

    final macAddress = _macController.text.trim();
    final Map<String, dynamic> data = {'mac_address': macAddress};

    final name = _nameController.text.trim();
    if (name.isNotEmpty) data['name'] = name;

    final description = _descriptionController.text.trim();
    if (description.isNotEmpty) data['description'] = description;

    final success = await context.read<PurifierProvider>().claimPurifier(
      userId: user.id,
      data: data,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Purifier claimed successfully!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final provider = context.watch<PurifierProvider>();
    final isClaiming = provider.isClaiming;
    final claimError = provider.claimError;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Claim New Purifier',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: isClaiming
                        ? null
                        : () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              if (claimError != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: theme.colorScheme.onErrorContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          claimError,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Mandatory MAC Address Field
              TextFormField(
                controller: _macController,
                enabled: !isClaiming,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [_MacAddressInputFormatter()],
                decoration: InputDecoration(
                  labelText: 'MAC Address *',
                  hintText: 'AA:BB:CC:DD:EE:FF',
                  prefixIcon: const Icon(Icons.router_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return 'MAC address is required';
                  }
                  if (!_macRegex.hasMatch(text)) {
                    return 'Enter a valid MAC address (AA:BB:CC:DD:EE:FF)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Optional Name Field
              TextFormField(
                controller: _nameController,
                enabled: !isClaiming,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Purifier Name (Optional)',
                  hintText: 'e.g., Kitchen RO Purifier',
                  prefixIcon: const Icon(Icons.label_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Optional Description Field
              TextFormField(
                controller: _descriptionController,
                enabled: !isClaiming,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Description (Optional)',
                  hintText: 'e.g., Installed under the main sink',
                  prefixIcon: const Icon(Icons.notes_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              FilledButton(
                onPressed: isClaiming ? null : _handleClaimSubmit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isClaiming
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : const Text(
                        'Claim Purifier',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Automatically converts hex input to uppercase and inserts colons every 2 chars.
class _MacAddressInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final hexOnly = newValue.text.toUpperCase().replaceAll(
      RegExp(r'[^0-9A-F]'),
      '',
    );

    final limited = hexOnly.length > 12 ? hexOnly.substring(0, 12) : hexOnly;
    final buffer = StringBuffer();

    for (int i = 0; i < limited.length; i++) {
      if (i > 0 && i % 2 == 0) {
        buffer.write(':');
      }
      buffer.write(limited[i]);
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
