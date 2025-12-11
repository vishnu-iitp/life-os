import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';

import '../../../data/models/task.dart';
import '../../providers/providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/dialogs/dialogs.dart';

/// Provider for all tasks grouped by status
final allTasksProvider = FutureProvider<TasksData>((ref) async {
  final db = ref.watch(databaseServiceProvider);
  if (!db.isInitialized) {
    return TasksData(inbox: [], upcoming: [], completed: []);
  }

  final now = DateTime.now();
  final tomorrow = DateTime(now.year, now.month, now.day + 1);

  final allTasks = await db.isar.tasks.where().findAll();

  // Inbox: pending tasks with no due date or due date is today
  final inbox = allTasks
      .where((t) =>
          t.status == TaskStatusType.pending &&
          (t.dueDate == null ||
              (t.dueDate!.year == now.year &&
                  t.dueDate!.month == now.month &&
                  t.dueDate!.day == now.day)))
      .toList()
    ..sort((a, b) => b.priority.compareTo(a.priority));

  // Upcoming: pending tasks with due date in the future
  final upcoming = allTasks
      .where((t) =>
          t.status == TaskStatusType.pending &&
          t.dueDate != null &&
          t.dueDate!.isAfter(tomorrow.subtract(const Duration(seconds: 1))))
      .toList()
    ..sort((a, b) => (a.dueDate ?? DateTime.now())
        .compareTo(b.dueDate ?? DateTime.now()));

  // Completed: completed tasks (most recent first)
  final completed = allTasks
      .where((t) => t.status == TaskStatusType.completed)
      .toList()
    ..sort((a, b) =>
        (b.completedAt ?? DateTime.now())
            .compareTo(a.completedAt ?? DateTime.now()));

  return TasksData(inbox: inbox, upcoming: upcoming, completed: completed);
});

/// Data class for tasks
class TasksData {
  final List<Task> inbox;
  final List<Task> upcoming;
  final List<Task> completed;

  TasksData({
    required this.inbox,
    required this.upcoming,
    required this.completed,
  });
}

/// Tasks page with tabs
class TasksPage extends ConsumerStatefulWidget {
  const TasksPage({super.key});

  @override
  ConsumerState<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends ConsumerState<TasksPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tasksData = ref.watch(allTasksProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tasks',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Manage your tasks and stay organized',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            // Tab Bar
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                indicatorPadding: const EdgeInsets.all(4),
                dividerColor: Colors.transparent,
                labelColor: theme.colorScheme.onSurface,
                unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                tabs: tasksData.when(
                  loading: () => const [
                    Tab(text: 'Inbox'),
                    Tab(text: 'Upcoming'),
                    Tab(text: 'Completed'),
                  ],
                  error: (_, __) => const [
                    Tab(text: 'Inbox'),
                    Tab(text: 'Upcoming'),
                    Tab(text: 'Completed'),
                  ],
                  data: (data) => [
                    Tab(text: 'Inbox (${data.inbox.length})'),
                    Tab(text: 'Upcoming (${data.upcoming.length})'),
                    Tab(text: 'Completed (${data.completed.length})'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Tab Content
            Expanded(
              child: tasksData.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Text('Error loading tasks: $error'),
                ),
                data: (data) => TabBarView(
                  controller: _tabController,
                  children: [
                    _buildTaskList(context, data.inbox, 'inbox'),
                    _buildTaskList(context, data.upcoming, 'upcoming'),
                    _buildTaskList(context, data.completed, 'completed'),
                  ],
                ),
              ),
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

  Widget _buildTaskList(
    BuildContext context,
    List<Task> tasks,
    String listType,
  ) {
    if (tasks.isEmpty) {
      return _buildEmptyState(context, listType);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return _DismissibleTaskCard(
          task: task,
          listType: listType,
          onDismissed: () => _deleteTask(task),
          onToggleCompletion: () => _toggleTaskCompletion(task),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, String listType) {
    final theme = Theme.of(context);
    
    late IconData icon;
    late String title;
    late String subtitle;

    switch (listType) {
      case 'inbox':
        icon = Icons.inbox_outlined;
        title = 'Inbox is empty';
        subtitle = 'Tasks due today or without a date will appear here';
        break;
      case 'upcoming':
        icon = Icons.upcoming_outlined;
        title = 'No upcoming tasks';
        subtitle = 'Tasks scheduled for the future will appear here';
        break;
      case 'completed':
        icon = Icons.check_circle_outline;
        title = 'No completed tasks';
        subtitle = 'Completed tasks will appear here';
        break;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (listType == 'inbox') ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => _showAddTaskDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Task'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _toggleTaskCompletion(Task task) async {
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

    ref.invalidate(allTasksProvider);
    ref.invalidate(todaysTasksProvider);
    ref.invalidate(dashboardStatsProvider);
  }

  Future<void> _deleteTask(Task task) async {
    HapticFeedback.mediumImpact();

    final db = ref.read(databaseServiceProvider);

    await db.isar.writeTxn(() async {
      await db.isar.tasks.delete(task.id);
    });

    ref.invalidate(allTasksProvider);
    ref.invalidate(todaysTasksProvider);
    ref.invalidate(dashboardStatsProvider);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Task "${task.title}" deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              await db.isar.writeTxn(() async {
                await db.isar.tasks.put(task);
              });
              ref.invalidate(allTasksProvider);
              ref.invalidate(todaysTasksProvider);
              ref.invalidate(dashboardStatsProvider);
            },
          ),
        ),
      );
    }
  }

  void _showAddTaskDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const CreateTaskDialog(),
    );
  }
}

/// Dismissible task card with swipe to delete
class _DismissibleTaskCard extends StatelessWidget {
  final Task task;
  final String listType;
  final VoidCallback onDismissed;
  final VoidCallback onToggleCompletion;

  const _DismissibleTaskCard({
    required this.task,
    required this.listType,
    required this.onDismissed,
    required this.onToggleCompletion,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompleted = task.isCompleted;

    return Dismissible(
      key: Key(task.uuid),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.delete_outline,
          color: Colors.white,
        ),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Task'),
            content: Text('Are you sure you want to delete "${task.title}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.error,
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDismissed(),
      child: Card(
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
                  onTap: onToggleCompletion,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isCompleted ? AppColors.success : Colors.transparent,
                      border: Border.all(
                        color: isCompleted
                            ? AppColors.success
                            : theme.colorScheme.outline,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: isCompleted
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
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
                      if (task.description != null &&
                          task.description!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          task.description!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (task.dueDate != null) ...[
                            _buildChip(
                              context,
                              Icons.calendar_today,
                              _formatDate(task.dueDate!),
                              isOverdue: task.isOverdue,
                            ),
                            const SizedBox(width: 8),
                          ],
                          if (task.estimatedMinutes != null) ...[
                            _buildChip(
                              context,
                              Icons.timer_outlined,
                              '${task.estimatedMinutes}m',
                            ),
                          ],
                        ],
                      ),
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
      ),
    );
  }

  Widget _buildChip(
    BuildContext context,
    IconData icon,
    String label, {
    bool isOverdue = false,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isOverdue
            ? AppColors.error.withOpacity(0.1)
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: isOverdue
                ? AppColors.error
                : theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isOverdue
                  ? AppColors.error
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(date.year, date.month, date.day);

    if (taskDate == today) {
      return 'Today';
    } else if (taskDate == today.add(const Duration(days: 1))) {
      return 'Tomorrow';
    } else if (taskDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else if (taskDate.isAfter(today) &&
        taskDate.isBefore(today.add(const Duration(days: 7)))) {
      return DateFormat('EEEE').format(date);
    } else {
      return DateFormat('MMM d').format(date);
    }
  }
}
