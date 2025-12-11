import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../data/models/task.dart';
import '../../providers/providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/dialogs/dialogs.dart';

/// Today's Plan page - focused view of today's tasks
class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});

  static const List<String> _quotes = [
    '"The secret of getting ahead is getting started." – Mark Twain',
    '"Focus on being productive instead of busy." – Tim Ferriss',
    '"Small progress is still progress." – Unknown',
    '"The way to get started is to quit talking and begin doing." – Walt Disney',
    '"You don\'t have to be great to start, but you have to start to be great." – Zig Ziglar',
    '"Action is the foundational key to all success." – Pablo Picasso',
    '"Done is better than perfect." – Sheryl Sandberg',
    '"A year from now, you may wish you had started today." – Karen Lamb',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final todaysTasks = ref.watch(todaysTasksProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: _buildHeader(context, todaysTasks),
            ),
            // Content
            todaysTasks.when(
              loading: () => const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stack) => SliverFillRemaining(
                child: Center(
                  child: Text(
                    'Error loading tasks: $error',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ),
              data: (tasks) {
                if (tasks.isEmpty) {
                  return SliverFillRemaining(
                    child: _buildEmptyState(context),
                  );
                }
                return _buildTaskSections(context, ref, tasks);
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AsyncValue<List<Task>> todaysTasks,
  ) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final dateFormat = DateFormat('EEEE, MMMM d');

    // Calculate completion rate
    final tasks = todaysTasks.valueOrNull ?? [];
    final completedCount = tasks.where((t) => t.isCompleted).length;
    final totalCount = tasks.length;
    final completionRate = totalCount > 0 ? completedCount / totalCount : 0.0;

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today\'s Plan',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateFormat.format(now),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              // Progress Ring
              _buildProgressRing(context, completionRate, completedCount, totalCount),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressRing(
    BuildContext context,
    double progress,
    int completed,
    int total,
  ) {
    final theme = Theme.of(context);

    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background ring
          SizedBox(
            width: 80,
            height: 80,
            child: CircularProgressIndicator(
              value: 1,
              strokeWidth: 8,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation(
                theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
          // Progress ring
          SizedBox(
            width: 80,
            height: 80,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 8,
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation(
                progress == 1.0 ? AppColors.success : AppColors.primary,
              ),
            ),
          ),
          // Center text
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${(progress * 100).toInt()}%',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: progress == 1.0 ? AppColors.success : AppColors.primary,
                ),
              ),
              Text(
                '$completed/$total',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final randomQuote = _quotes[Random().nextInt(_quotes.length)];

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.wb_sunny_outlined,
              size: 80,
              color: AppColors.warning.withOpacity(0.7),
            ),
            const SizedBox(height: 24),
            Text(
              'Your day is wide open!',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Add some tasks to start planning your day.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                randomQuote,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  SliverList _buildTaskSections(
    BuildContext context,
    WidgetRef ref,
    List<Task> tasks,
  ) {
    // Group tasks by time of day
    final morningTasks = <Task>[];
    final afternoonTasks = <Task>[];
    final eveningTasks = <Task>[];
    final unscheduledTasks = <Task>[];

    for (final task in tasks) {
      if (task.scheduledDate == null && task.dueDate == null) {
        unscheduledTasks.add(task);
      } else {
        final time = task.scheduledDate ?? task.dueDate!;
        final hour = time.hour;
        if (hour < 12) {
          morningTasks.add(task);
        } else if (hour < 17) {
          afternoonTasks.add(task);
        } else {
          eveningTasks.add(task);
        }
      }
    }

    final sections = <Widget>[];

    if (morningTasks.isNotEmpty) {
      sections.add(_buildSection(context, ref, 'Morning', Icons.wb_sunny_outlined, morningTasks));
    }
    if (afternoonTasks.isNotEmpty) {
      sections.add(_buildSection(context, ref, 'Afternoon', Icons.wb_cloudy_outlined, afternoonTasks));
    }
    if (eveningTasks.isNotEmpty) {
      sections.add(_buildSection(context, ref, 'Evening', Icons.nightlight_outlined, eveningTasks));
    }
    if (unscheduledTasks.isNotEmpty) {
      sections.add(_buildSection(context, ref, 'Anytime', Icons.schedule, unscheduledTasks));
    }

    return SliverList(
      delegate: SliverChildListDelegate(sections),
    );
  }

  Widget _buildSection(
    BuildContext context,
    WidgetRef ref,
    String title,
    IconData icon,
    List<Task> tasks,
  ) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${tasks.length}',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...tasks.map((task) => _buildTaskCard(context, ref, task)),
        ],
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, WidgetRef ref, Task task) {
    final theme = Theme.of(context);
    final isCompleted = task.isCompleted;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          // TODO: Open task detail
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Checkbox
              GestureDetector(
                onTap: () => _toggleTaskCompletion(ref, task),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isCompleted ? AppColors.success : Colors.transparent,
                    border: Border.all(
                      color: isCompleted
                          ? AppColors.success
                          : theme.colorScheme.outline,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check, size: 18, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 16),
              // Task content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: isCompleted
                            ? theme.colorScheme.onSurfaceVariant
                            : null,
                      ),
                    ),
                    if (task.description != null && task.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.description!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (task.dueDate != null || task.estimatedMinutes != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (task.dueDate != null) ...[
                            Icon(
                              Icons.access_time,
                              size: 14,
                              color: task.isOverdue
                                  ? AppColors.error
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              DateFormat('h:mm a').format(task.dueDate!),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: task.isOverdue
                                    ? AppColors.error
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                          if (task.estimatedMinutes != null) ...[
                            if (task.dueDate != null) const SizedBox(width: 12),
                            Icon(
                              Icons.timer_outlined,
                              size: 14,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${task.estimatedMinutes}m',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              // Priority indicator
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.getPriorityColor(task.priority),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _toggleTaskCompletion(WidgetRef ref, Task task) async {
    HapticFeedback.lightImpact();
    
    final db = ref.read(databaseServiceProvider);
    
    if (task.isCompleted) {
      task.status = TaskStatusType.pending;
      task.completedAt = null;
    } else {
      task.complete();
    }
    
    await db.isar.writeTxn(() async {
      await db.isar.tasks.put(task);
    });
    
    ref.invalidate(todaysTasksProvider);
    ref.invalidate(dashboardStatsProvider);
  }

  void _showAddTaskDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const CreateTaskDialog(),
    );
  }
}
