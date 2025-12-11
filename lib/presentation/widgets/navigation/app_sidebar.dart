import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../providers/providers.dart';
import '../../theme/app_colors.dart';

/// Navigation item data
class NavItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}

/// Desktop sidebar navigation widget
class AppSidebar extends ConsumerWidget {
  const AppSidebar({super.key});

  static const _navItems = [
    NavItem(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
    ),
    NavItem(
      label: 'Today',
      icon: Icons.today_outlined,
      selectedIcon: Icons.today,
    ),
    NavItem(
      label: 'Goals',
      icon: Icons.flag_outlined,
      selectedIcon: Icons.flag,
    ),
    NavItem(
      label: 'Tasks',
      icon: Icons.task_outlined,
      selectedIcon: Icons.task,
    ),
    NavItem(
      label: 'Analytics',
      icon: Icons.analytics_outlined,
      selectedIcon: Icons.analytics,
    ),
    NavItem(
      label: 'Settings',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isExpanded = ref.watch(sidebarExpandedProvider);
    final selectedIndex = ref.watch(selectedNavigationIndexProvider);
    final categories = ref.watch(categoriesProvider);

    return AnimatedContainer(
      duration: AppConstants.mediumAnimation,
      curve: Curves.easeInOut,
      width: isExpanded
          ? AppConstants.sidebarExpandedWidth
          : AppConstants.sidebarCollapsedWidth,
      child: Material(
        color: theme.colorScheme.surface,
        child: Column(
          children: [
            // Header
            _buildHeader(context, ref, isExpanded),
            const Divider(height: 1),

            // Navigation items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  // Main navigation
                  ..._navItems.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    return _buildNavItem(
                      context,
                      ref,
                      item: item,
                      index: index,
                      isSelected: selectedIndex == index,
                      isExpanded: isExpanded,
                    );
                  }),

                  // Divider before categories
                  if (isExpanded) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Divider(),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          Text(
                            'CATEGORIES',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.add, size: 18),
                            onPressed: () {
                              // TODO: Add category dialog
                            },
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 24,
                              minHeight: 24,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Categories list
                  categories.when(
                    data: (cats) => Column(
                      children: cats
                          .where((c) => !c.isArchived)
                          .take(isExpanded ? 10 : 5)
                          .map(
                            (category) => _buildCategoryItem(
                              context,
                              ref,
                              category: category,
                              isExpanded: isExpanded,
                            ),
                          )
                          .toList(),
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),

            // Footer
            const Divider(height: 1),
            _buildFooter(context, ref, isExpanded),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, bool isExpanded) {
    final theme = Theme.of(context);

    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: isExpanded ? 16 : 12),
      child: Row(
        mainAxisAlignment: isExpanded ? MainAxisAlignment.start : MainAxisAlignment.center,
        children: [
          // Logo/Icon
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.accentPurple],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.check_circle,
              color: Colors.white,
              size: 18,
            ),
          ),
          if (isExpanded) ...[
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                'LifeOS',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            // Toggle button (only show when expanded)
            IconButton(
              icon: const Icon(Icons.chevron_left, size: 20),
              onPressed: () {
                ref.read(settingsProvider.notifier).toggleSidebar();
              },
              tooltip: 'Collapse sidebar',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    WidgetRef ref, {
    required NavItem item,
    required int index,
    required bool isSelected,
    required bool isExpanded,
  }) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isExpanded ? 8 : 4,
        vertical: 2,
      ),
      child: Material(
        color: isSelected
            ? theme.colorScheme.primary.withOpacity(0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () {
            ref.read(selectedNavigationIndexProvider.notifier).state = index;
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 44,
            padding: EdgeInsets.symmetric(horizontal: isExpanded ? 12 : 8),
            child: Row(
              mainAxisAlignment: isExpanded
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                Icon(
                  isSelected ? item.selectedIcon : item.icon,
                  size: 22,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                if (isExpanded) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryItem(
    BuildContext context,
    WidgetRef ref, {
    required dynamic category,
    required bool isExpanded,
  }) {
    final theme = Theme.of(context);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final isSelected = selectedCategory == category.uuid;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isExpanded ? 8 : 4,
        vertical: 1,
      ),
      child: Material(
        color: isSelected
            ? Color(category.colorValue).withOpacity(0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () {
            ref.read(selectedCategoryProvider.notifier).state = isSelected
                ? null
                : category.uuid;
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 40,
            padding: EdgeInsets.symmetric(horizontal: isExpanded ? 12 : 8),
            child: Row(
              mainAxisAlignment: isExpanded
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                Text(category.emoji, style: const TextStyle(fontSize: 16)),
                if (isExpanded) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      category.name,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isSelected
                            ? Color(category.colorValue)
                            : theme.colorScheme.onSurface,
                        fontWeight: isSelected
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context, WidgetRef ref, bool isExpanded) {
    return Container(
      height: 56,
      padding: EdgeInsets.symmetric(horizontal: isExpanded ? 16 : 8),
      child: Row(
        mainAxisAlignment: isExpanded
            ? MainAxisAlignment.start
            : MainAxisAlignment.center,
        children: [
          // Import CSV button
          if (isExpanded)
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _handleCsvImport(context, ref),
                icon: const Icon(Icons.upload_file, size: 18),
                label: const Text('Import CSV'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.upload_file),
              onPressed: () => _handleCsvImport(context, ref),
              tooltip: 'Import CSV',
            ),
        ],
      ),
    );
  }

  void _handleCsvImport(BuildContext context, WidgetRef ref) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _CsvImportLoadingDialog(),
    );

    // Trigger import
    await ref.read(csvImportControllerProvider.notifier).pickAndImportCsv();

    // Close loading dialog
    if (context.mounted) {
      Navigator.of(context).pop();
    }

    // Check result and show appropriate message
    final state = ref.read(csvImportControllerProvider);

    if (!context.mounted) return;

    if (state.isSuccess && state.result != null) {
      // Refresh data
      ref.invalidate(categoriesProvider);
      ref.invalidate(activeGoalsProvider);
      ref.invalidate(todaysTasksProvider);
      ref.invalidate(dashboardStatsProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ ${state.result!.summaryMessage}'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.success,
        ),
      );
    } else if (state.errorMessage != null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red),
              SizedBox(width: 8),
              Text('Import Failed'),
            ],
          ),
          content: Text(state.errorMessage!),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }

    // Reset the controller state
    ref.read(csvImportControllerProvider.notifier).reset();
  }
}

/// Loading dialog for CSV import
class _CsvImportLoadingDialog extends StatelessWidget {
  const _CsvImportLoadingDialog();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text('Importing CSV...', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Please wait while we process your file',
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

/// Mobile bottom navigation bar
class AppBottomNav extends ConsumerWidget {
  const AppBottomNav({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedNavigationIndexProvider);

    return NavigationBar(
      selectedIndex: selectedIndex.clamp(0, 4),
      onDestinationSelected: (index) {
        ref.read(selectedNavigationIndexProvider.notifier).state = index;
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.today_outlined),
          selectedIcon: Icon(Icons.today),
          label: 'Today',
        ),
        NavigationDestination(
          icon: Icon(Icons.flag_outlined),
          selectedIcon: Icon(Icons.flag),
          label: 'Goals',
        ),
        NavigationDestination(
          icon: Icon(Icons.analytics_outlined),
          selectedIcon: Icon(Icons.analytics),
          label: 'Analytics',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: 'Settings',
        ),
      ],
    );
  }
}
