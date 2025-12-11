import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import 'pages/analytics/analytics_page.dart';
import 'pages/dashboard/dashboard_page.dart';
import 'pages/goals/goals_page.dart';
import 'pages/settings/settings_page.dart';
import 'pages/tasks/tasks_page.dart';
import 'pages/today/today_page.dart';
import 'providers/providers.dart';
import 'widgets/navigation/app_sidebar.dart';

/// Main App Shell with responsive layout
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  static const List<Widget> _pages = [
    DashboardPage(),
    TodayPage(),
    GoalsPage(),
    TasksPage(),
    AnalyticsPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedNavigationIndexProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive breakpoints
        final isDesktop = constraints.maxWidth >= AppConstants.tabletBreakpoint;
        final isMobile = constraints.maxWidth < AppConstants.mobileBreakpoint;

        if (isDesktop) {
          return _buildDesktopLayout(context, selectedIndex);
        } else if (isMobile) {
          return _buildMobileLayout(context, ref, selectedIndex);
        } else {
          return _buildTabletLayout(context, ref, selectedIndex);
        }
      },
    );
  }

  /// Desktop layout with permanent sidebar
  Widget _buildDesktopLayout(BuildContext context, int selectedIndex) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          const AppSidebar(),
          // Vertical divider
          const VerticalDivider(width: 1, thickness: 1),
          // Main content
          Expanded(child: _pages[selectedIndex.clamp(0, _pages.length - 1)]),
        ],
      ),
    );
  }

  /// Mobile layout with drawer and bottom navigation
  Widget _buildMobileLayout(
    BuildContext context,
    WidgetRef ref,
    int selectedIndex,
  ) {
    return Scaffold(
      body: _pages[selectedIndex.clamp(0, _pages.length - 1)],
      bottomNavigationBar: const AppBottomNav(),
      drawer: const Drawer(child: AppSidebar()),
    );
  }

  /// Tablet layout with collapsible sidebar
  Widget _buildTabletLayout(
    BuildContext context,
    WidgetRef ref,
    int selectedIndex,
  ) {
    return Scaffold(
      body: Row(
        children: [
          // Collapsible sidebar (always collapsed on tablet)
          SizedBox(
            width: AppConstants.sidebarCollapsedWidth,
            child: const AppSidebar(),
          ),
          const VerticalDivider(width: 1, thickness: 1),
          // Main content
          Expanded(child: _pages[selectedIndex.clamp(0, _pages.length - 1)]),
        ],
      ),
    );
  }
}
