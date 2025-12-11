import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';

import '../../../data/models/models.dart';
import '../../providers/providers.dart';
import '../../theme/app_colors.dart';

/// Provider for analytics data
final analyticsDataProvider = FutureProvider<AnalyticsData>((ref) async {
  final db = ref.watch(databaseServiceProvider);
  if (!db.isInitialized) {
    return AnalyticsData(
      weeklyTaskCompletion: [],
      categoryDistribution: [],
      totalTasks: 0,
      completedTasks: 0,
      activeGoals: 0,
      completedGoals: 0,
    );
  }

  final now = DateTime.now();

  // Get all tasks from the last 7 days
  final allTasks = await db.isar.tasks.where().findAll();

  // Calculate weekly completion data
  final weeklyData = <DailyTaskData>[];
  for (int i = 6; i >= 0; i--) {
    final date = now.subtract(Duration(days: i));
    final dayStart = DateTime(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));

    final completedOnDay = allTasks.where((t) =>
      t.completedAt != null &&
      t.completedAt!.isAfter(dayStart) &&
      t.completedAt!.isBefore(dayEnd)
    ).length;

    weeklyData.add(DailyTaskData(
      date: dayStart,
      completedCount: completedOnDay,
    ));
  }

  // Calculate category distribution
  final categories = await db.isar.categorys.where().findAll();
  final categoryData = <CategoryData>[];

  for (final category in categories) {
    final taskCount = allTasks.where((t) => 
      t.categoryUuid == category.uuid
    ).length;
    
    if (taskCount > 0) {
      categoryData.add(CategoryData(
        category: category,
        taskCount: taskCount,
      ));
    }
  }

  // Sort by task count
  categoryData.sort((a, b) => b.taskCount.compareTo(a.taskCount));

  // Get overall stats
  final totalTasks = allTasks.length;
  final completedTasks = allTasks.where((t) => t.isCompleted).length;

  final allGoals = await db.isar.goals.where().findAll();
  final activeGoals = allGoals.where((g) => g.status == GoalStatusType.active).length;
  final completedGoals = allGoals.where((g) => g.status == GoalStatusType.completed).length;

  return AnalyticsData(
    weeklyTaskCompletion: weeklyData,
    categoryDistribution: categoryData,
    totalTasks: totalTasks,
    completedTasks: completedTasks,
    activeGoals: activeGoals,
    completedGoals: completedGoals,
  );
});

/// Data class for analytics
class AnalyticsData {
  final List<DailyTaskData> weeklyTaskCompletion;
  final List<CategoryData> categoryDistribution;
  final int totalTasks;
  final int completedTasks;
  final int activeGoals;
  final int completedGoals;

  AnalyticsData({
    required this.weeklyTaskCompletion,
    required this.categoryDistribution,
    required this.totalTasks,
    required this.completedTasks,
    required this.activeGoals,
    required this.completedGoals,
  });

  double get taskCompletionRate {
    if (totalTasks == 0) return 0;
    return completedTasks / totalTasks;
  }
}

class DailyTaskData {
  final DateTime date;
  final int completedCount;

  DailyTaskData({required this.date, required this.completedCount});
}

class CategoryData {
  final Category category;
  final int taskCount;

  CategoryData({required this.category, required this.taskCount});
}

/// Analytics page - shows statistics and charts
class AnalyticsPage extends ConsumerWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final analytics = ref.watch(analyticsDataProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: analytics.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Text('Error loading analytics: $error'),
          ),
          data: (data) => CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Analytics',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Track your productivity and progress',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Overview Stats
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _buildOverviewStats(context, data),
                ),
              ),
              // Weekly Chart
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: _buildWeeklyChart(context, data),
                ),
              ),
              // Category Distribution
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _buildCategoryChart(context, data),
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: 100),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewStats(BuildContext context, AnalyticsData data) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            title: 'Tasks Completed',
            value: '${data.completedTasks}',
            subtitle: 'of ${data.totalTasks} total',
            icon: Icons.task_alt,
            color: AppColors.success,
            progress: data.taskCompletionRate,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _StatCard(
            title: 'Active Goals',
            value: '${data.activeGoals}',
            subtitle: '${data.completedGoals} completed',
            icon: Icons.flag,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyChart(BuildContext context, AnalyticsData data) {
    final theme = Theme.of(context);
    final weeklyData = data.weeklyTaskCompletion;
    final maxY = weeklyData
        .map((d) => d.completedCount.toDouble())
        .fold<double>(5, (max, count) => count > max ? count : max);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tasks Completed',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Last 7 days',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: weeklyData.isEmpty ||
                      weeklyData.every((d) => d.completedCount == 0)
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.bar_chart,
                            size: 48,
                            color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No tasks completed yet',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  : BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: maxY + 1,
                        barTouchData: BarTouchData(
                          enabled: true,
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              final dayData = weeklyData[groupIndex];
                              return BarTooltipItem(
                                '${DateFormat('EEE').format(dayData.date)}\n${rod.toY.toInt()} tasks',
                                TextStyle(
                                  color: theme.colorScheme.onSurface,
                                  fontWeight: FontWeight.bold,
                                ),
                              );
                            },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                if (value.toInt() >= 0 &&
                                    value.toInt() < weeklyData.length) {
                                  final date = weeklyData[value.toInt()].date;
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      DateFormat('E').format(date),
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  );
                                }
                                return const SizedBox();
                              },
                              reservedSize: 30,
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              interval: maxY > 5 ? (maxY / 5).ceilToDouble() : 1,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  value.toInt().toString(),
                                  style: theme.textTheme.bodySmall,
                                );
                              },
                            ),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: maxY > 5 ? (maxY / 5).ceilToDouble() : 1,
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: theme.colorScheme.surfaceContainerHighest,
                              strokeWidth: 1,
                            );
                          },
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: weeklyData
                            .asMap()
                            .entries
                            .map(
                              (entry) => BarChartGroupData(
                                x: entry.key,
                                barRods: [
                                  BarChartRodData(
                                    toY: entry.value.completedCount.toDouble(),
                                    color: AppColors.primary,
                                    width: 20,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(6),
                                    ),
                                  ),
                                ],
                              ),
                            )
                            .toList(),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChart(BuildContext context, AnalyticsData data) {
    final theme = Theme.of(context);
    final totalTasks = data.categoryDistribution
        .fold<int>(0, (sum, cat) => sum + cat.taskCount);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Focus Distribution',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tasks by category',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            if (data.categoryDistribution.isEmpty)
              SizedBox(
                height: 200,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.pie_chart_outline,
                        size: 48,
                        color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No data available',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Row(
                children: [
                  // Pie Chart
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: data.categoryDistribution
                            .take(5) // Limit to top 5 categories
                            .map((cat) {
                          final percentage = totalTasks > 0
                              ? (cat.taskCount / totalTasks * 100)
                              : 0.0;
                          return PieChartSectionData(
                            color: Color(cat.category.colorValue),
                            value: cat.taskCount.toDouble(),
                            title: percentage >= 10
                                ? '${percentage.toInt()}%'
                                : '',
                            radius: 45,
                            titleStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  // Legend
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: data.categoryDistribution
                          .take(5)
                          .map((cat) => _buildLegendItem(
                                context,
                                cat.category.emoji,
                                cat.category.name,
                                cat.taskCount,
                                Color(cat.category.colorValue),
                                totalTasks,
                              ))
                          .toList(),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(
    BuildContext context,
    String emoji,
    String name,
    int count,
    Color color,
    int total,
  ) {
    final theme = Theme.of(context);
    final percentage = total > 0 ? (count / total * 100).toInt() : 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              name,
              style: theme.textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '$count ($percentage%)',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Stat card widget
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final double? progress;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const Spacer(),
                if (progress != null)
                  Text(
                    '${(progress! * 100).toInt()}%',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (progress != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation(color),
                  minHeight: 6,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
