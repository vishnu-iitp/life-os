import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/dashboard/dashboard_widgets.dart';

/// Main Dashboard Page
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardStatsProvider);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page header
            _buildHeader(context),
            const SizedBox(height: 24),

            // Quick actions
            const QuickActionsRow(),
            const SizedBox(height: 24),

            // Stats cards
            stats.when(
              data: (data) => _buildStatsGrid(context, data),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
            const SizedBox(height: 32),

            // Today's focus section
            const TodaysFocusSection(),
            const SizedBox(height: 32),

            // Weekly overview (placeholder for chart)
            _buildWeeklyOverview(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final greeting = _getGreeting(now.hour);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _formatDate(now),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  String _getGreeting(int hour) {
    if (hour < 12) return 'Good morning 👋';
    if (hour < 17) return 'Good afternoon ☀️';
    return 'Good evening 🌙';
  }

  String _formatDate(DateTime date) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${days[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }

  Widget _buildStatsGrid(BuildContext context, DashboardStats stats) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive grid: 4 columns on large screens, 2 on smaller
        final crossAxisCount = constraints.maxWidth > 800 ? 4 : 2;
        final childAspectRatio = constraints.maxWidth > 800 ? 1.8 : 1.5;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          childAspectRatio: childAspectRatio,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            StatsCard(
              title: 'Active Goals',
              value: stats.activeGoals.toString(),
              icon: Icons.flag,
              color: AppColors.primary,
              subtitle: '${stats.completedGoals} completed',
            ),
            StatsCard(
              title: "Today's Tasks",
              value: '${stats.completedToday}/${stats.todaysTasks}',
              icon: Icons.task_alt,
              color: AppColors.accentGreen,
              progress: stats.todaysCompletionRate,
              subtitle: '${(stats.todaysCompletionRate * 100).toInt()}% done',
            ),
            StatsCard(
              title: 'Weekly Progress',
              value: '${(stats.weeklyCompletionRate * 100).toInt()}%',
              icon: Icons.trending_up,
              color: AppColors.accentPurple,
              progress: stats.weeklyCompletionRate,
            ),
            StatsCard(
              title: 'Streak',
              value: '7 days', // TODO: Calculate actual streak
              icon: Icons.local_fire_department,
              color: AppColors.accentOrange,
              subtitle: 'Keep it up! 🔥',
            ),
          ],
        );
      },
    );
  }

  Widget _buildWeeklyOverview(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Weekly Overview', style: theme.textTheme.titleLarge),
            const Spacer(),
            TextButton.icon(
              onPressed: () {
                // Navigate to Analytics
                ref.read(selectedNavigationIndexProvider.notifier).state = 4;
              },
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('View Analytics'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Placeholder for chart
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withOpacity(0.2),
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.bar_chart,
                  size: 48,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  'Progress chart will appear here',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Complete tasks to see your progress',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
