import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../data/models/goal.dart';
import '../../../data/models/category.dart';
import '../../../data/models/task.dart';
import '../../providers/providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/dialogs/dialogs.dart';

/// Goal detail page - shows goal details and related tasks
class GoalDetailPage extends ConsumerStatefulWidget {
  final Goal goal;
  final Category category;

  const GoalDetailPage({
    super.key,
    required this.goal,
    required this.category,
  });

  @override
  ConsumerState<GoalDetailPage> createState() => _GoalDetailPageState();
}

class _GoalDetailPageState extends ConsumerState<GoalDetailPage> {
  late TextEditingController _progressController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _progressController = TextEditingController(
      text: widget.goal.currentValue.toString(),
    );
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = Color(widget.goal.colorValue ?? widget.category.colorValue);
    final tasks = ref.watch(pendingTasksByGoalProvider(widget.goal.uuid));

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: color,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                icon: Icon(_isEditing ? Icons.check : Icons.edit),
                onPressed: () {
                  if (_isEditing) {
                    _saveChanges();
                  }
                  setState(() => _isEditing = !_isEditing);
                },
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: _handleMenuAction,
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'complete',
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_outline),
                        SizedBox(width: 12),
                        Text('Mark Complete'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'pause',
                    child: Row(
                      children: [
                        Icon(Icons.pause_circle_outline),
                        SizedBox(width: 12),
                        Text('Pause Goal'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'archive',
                    child: Row(
                      children: [
                        Icon(Icons.archive_outlined),
                        SizedBox(width: 12),
                        Text('Archive'),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: AppColors.error),
                        SizedBox(width: 12),
                        Text('Delete', style: TextStyle(color: AppColors.error)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color,
                      color.withOpacity(0.7),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 60, 16, 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.category.emoji,
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                widget.category.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Title
                        Text(
                          widget.goal.title,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Progress Section
                  _buildProgressSection(context, color),
                  const SizedBox(height: 24),
                  // Details Section
                  _buildDetailsSection(context),
                  const SizedBox(height: 24),
                  // Tasks Section
                  _buildTasksSection(context, tasks),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTaskDialog(context),
        backgroundColor: color,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Task',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildProgressSection(BuildContext context, Color color) {
    final theme = Theme.of(context);
    final progress = widget.goal.progressPercentage;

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
                  'Progress',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation(color),
                minHeight: 12,
              ),
            ),
            const SizedBox(height: 16),
            // Progress input
            if (widget.goal.targetValue != null)
              Row(
                children: [
                  Expanded(
                    child: _isEditing
                        ? TextField(
                            controller: _progressController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Current Progress',
                              suffix: Text(widget.goal.targetUnit ?? ''),
                              border: const OutlineInputBorder(),
                            ),
                          )
                        : Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color:
                                  theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Current',
                                  style: theme.textTheme.bodyMedium,
                                ),
                                Text(
                                  '${widget.goal.currentValue.toInt()} ${widget.goal.targetUnit ?? ''}',
                                  style:
                                      theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Target',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: color,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${widget.goal.targetValue!.toInt()} ${widget.goal.targetUnit ?? ''}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            if (!_isEditing && widget.goal.targetValue != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _quickUpdateProgress(-1),
                        icon: const Icon(Icons.remove),
                        label: const Text('-1'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _quickUpdateProgress(1),
                        icon: const Icon(Icons.add),
                        label: const Text('+1'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsSection(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Details',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            // Description
            if (widget.goal.description != null &&
                widget.goal.description!.isNotEmpty) ...[
              _buildDetailRow(
                context,
                Icons.description_outlined,
                'Description',
                widget.goal.description!,
              ),
              const Divider(height: 24),
            ],
            // Frequency
            _buildDetailRow(
              context,
              Icons.repeat,
              'Frequency',
              widget.goal.frequency.name.toUpperCase(),
            ),
            const Divider(height: 24),
            // Deadline
            if (widget.goal.deadline != null) ...[
              _buildDetailRow(
                context,
                Icons.calendar_today,
                'Deadline',
                DateFormat('MMMM d, yyyy').format(widget.goal.deadline!),
                isOverdue: widget.goal.isOverdue,
              ),
              const Divider(height: 24),
            ],
            // Created
            _buildDetailRow(
              context,
              Icons.access_time,
              'Created',
              DateFormat('MMMM d, yyyy').format(widget.goal.createdAt),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    IconData icon,
    String label,
    String value, {
    bool isOverdue = false,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: isOverdue
              ? AppColors.error
              : theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isOverdue ? AppColors.error : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTasksSection(
    BuildContext context,
    AsyncValue<List<Task>> tasks,
  ) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tasks',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            tasks.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (t) => Text(
                '${t.where((task) => task.isCompleted).length}/${t.length} completed',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        tasks.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Text('Error: $error'),
          data: (taskList) {
            if (taskList.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.task_alt,
                          size: 48,
                          color: theme.colorScheme.onSurfaceVariant
                              .withOpacity(0.5),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No tasks yet',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => _showAddTaskDialog(context),
                          child: const Text('Add a task'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return Column(
              children: taskList.map((task) => _buildTaskItem(task)).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTaskItem(Task task) {
    final theme = Theme.of(context);
    final isCompleted = task.isCompleted;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: GestureDetector(
          onTap: () => _toggleTaskCompletion(task),
          child: Container(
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
        title: Text(
          task.title,
          style: theme.textTheme.bodyMedium?.copyWith(
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            color: isCompleted
                ? theme.colorScheme.onSurfaceVariant
                : null,
          ),
        ),
        subtitle: task.dueDate != null
            ? Text(
                DateFormat('MMM d').format(task.dueDate!),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: task.isOverdue
                      ? AppColors.error
                      : theme.colorScheme.onSurfaceVariant,
                ),
              )
            : null,
        trailing: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.getPriorityColor(task.priority),
            shape: BoxShape.circle,
          ),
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

    ref.invalidate(pendingTasksByGoalProvider(widget.goal.uuid));
    ref.invalidate(todaysTasksProvider);
    ref.invalidate(dashboardStatsProvider);
  }

  Future<void> _quickUpdateProgress(int delta) async {
    HapticFeedback.mediumImpact();

    final db = ref.read(databaseServiceProvider);
    final newValue = (widget.goal.currentValue + delta).clamp(
      0.0,
      widget.goal.targetValue ?? double.infinity,
    );

    widget.goal.currentValue = newValue;
    widget.goal.touch();

    if (newValue >= (widget.goal.targetValue ?? double.infinity)) {
      widget.goal.status = GoalStatusType.completed;
      widget.goal.completedAt = DateTime.now();
    }

    await db.isar.writeTxn(() async {
      await db.isar.goals.put(widget.goal);
    });

    ref.invalidate(activeGoalsProvider);
    setState(() {});
  }

  Future<void> _saveChanges() async {
    final db = ref.read(databaseServiceProvider);
    final newValue = double.tryParse(_progressController.text) ??
        widget.goal.currentValue;

    widget.goal.currentValue = newValue.clamp(
      0.0,
      widget.goal.targetValue ?? double.infinity,
    );
    widget.goal.touch();

    await db.isar.writeTxn(() async {
      await db.isar.goals.put(widget.goal);
    });

    ref.invalidate(activeGoalsProvider);
    setState(() {});
  }

  void _handleMenuAction(String action) async {
    final db = ref.read(databaseServiceProvider);

    switch (action) {
      case 'complete':
        widget.goal.status = GoalStatusType.completed;
        widget.goal.completedAt = DateTime.now();
        break;
      case 'pause':
        widget.goal.status = GoalStatusType.paused;
        break;
      case 'archive':
        widget.goal.status = GoalStatusType.archived;
        break;
      case 'delete':
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Goal'),
            content: const Text(
              'Are you sure you want to delete this goal? This action cannot be undone.',
            ),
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

        if (confirm == true) {
          await db.isar.writeTxn(() async {
            await db.isar.goals.delete(widget.goal.id);
          });
          ref.invalidate(activeGoalsProvider);
          if (mounted) Navigator.of(context).pop();
        }
        return;
    }

    widget.goal.touch();
    await db.isar.writeTxn(() async {
      await db.isar.goals.put(widget.goal);
    });

    ref.invalidate(activeGoalsProvider);
    if (mounted) Navigator.of(context).pop();
  }

  void _showAddTaskDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => CreateTaskDialog(
        preselectedGoalUuid: widget.goal.uuid,
        preselectedCategoryUuid: widget.category.uuid,
      ),
    );
  }
}
