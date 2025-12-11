import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';

import '../../../core/constants/enums.dart';
import '../../../core/utils/id_generator.dart';
import '../../../data/models/models.dart';
import '../../../data/services/database_service.dart';
import '../../providers/providers.dart';

/// Shows the create task dialog
/// Returns true if a task was created, false otherwise
Future<bool> showCreateTaskDialog(BuildContext context) async {
  final isDesktop = MediaQuery.of(context).size.width > 600;

  if (isDesktop) {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) =>
          const Dialog(child: SizedBox(width: 500, child: CreateTaskDialog())),
    );
    return result ?? false;
  } else {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => const CreateTaskDialog(),
      ),
    );
    return result ?? false;
  }
}

/// Dialog for creating a new task
class CreateTaskDialog extends ConsumerStatefulWidget {
  final String? preselectedGoalUuid;
  final String? preselectedCategoryUuid;
  
  const CreateTaskDialog({
    super.key,
    this.preselectedGoalUuid,
    this.preselectedCategoryUuid,
  });

  @override
  ConsumerState<CreateTaskDialog> createState() => _CreateTaskDialogState();
}

class _CreateTaskDialogState extends ConsumerState<CreateTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedCategoryUuid;
  String? _selectedGoalUuid;
  Priority _selectedPriority = Priority.medium;
  DateTime? _selectedDueDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedCategoryUuid = widget.preselectedCategoryUuid;
    _selectedGoalUuid = widget.preselectedGoalUuid;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      setState(() => _selectedDueDate = picked);
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryUuid == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a category')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final db = ref.read(databaseServiceProvider);

      // If no goal selected, we need a default goal for standalone tasks
      String goalUuid = _selectedGoalUuid ?? '';

      if (goalUuid.isEmpty) {
        // Create or get the "Standalone Tasks" goal for this category
        final standaloneGoal = await _getOrCreateStandaloneGoal(
          db,
          _selectedCategoryUuid!,
        );
        goalUuid = standaloneGoal.uuid;
      }

      final task = Task.create(
        uuid: IdGenerator.generate(),
        title: _titleController.text.trim(),
        goalUuid: goalUuid,
        categoryUuid: _selectedCategoryUuid!,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        priority: _selectedPriority.value,
        dueDate: _selectedDueDate,
        scheduledDate: _selectedDueDate,
      );

      await db.isar.writeTxn(() async {
        await db.isar.tasks.put(task);
      });

      if (mounted) {
        // Invalidate providers to refresh data
        ref.invalidate(todaysTasksProvider);
        ref.invalidate(dashboardStatsProvider);
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error creating task: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<Goal> _getOrCreateStandaloneGoal(
    DatabaseService db,
    String categoryUuid,
  ) async {
    // Check if standalone goal exists for this category
    final existing = await db.isar.goals
        .filter()
        .categoryUuidEqualTo(categoryUuid)
        .titleEqualTo('Standalone Tasks')
        .findFirst();

    if (existing != null) return existing;

    // Create a new standalone goal
    final goal = Goal.create(
      uuid: IdGenerator.generate(),
      title: 'Standalone Tasks',
      categoryUuid: categoryUuid,
      description: 'Tasks not associated with a specific goal',
      frequency: GoalFrequency.once,
    );

    await db.isar.writeTxn(() async {
      await db.isar.goals.put(goal);
    });

    return goal;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesProvider);
    final activeGoals = ref.watch(activeGoalsProvider);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          title: const Text('New Task'),
          centerTitle: false,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                onPressed: _isLoading ? null : _saveTask,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
            ),
            children: [
              // Title field
              _buildTextField(
                controller: _titleController,
                label: 'Task title',
                hint: 'What needs to be done?',
                isRequired: true,
                autofocus: true,
              ),
              const SizedBox(height: 20),

              // Description field
              _buildTextField(
                controller: _descriptionController,
                label: 'Description',
                hint: 'Add more details...',
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Category selector
              _buildSectionLabel('Category'),
              const SizedBox(height: 8),
              categories.when(
                data: (cats) => _buildCategoryChips(cats),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e'),
              ),
              const SizedBox(height: 24),

              // Priority selector
              _buildSectionLabel('Priority'),
              const SizedBox(height: 8),
              _buildPrioritySelector(),
              const SizedBox(height: 24),

              // Due date selector
              _buildSectionLabel('Due Date'),
              const SizedBox(height: 8),
              _buildDateSelector(),
              const SizedBox(height: 24),

              // Associated goal selector (optional)
              _buildSectionLabel('Link to Goal (optional)'),
              const SizedBox(height: 8),
              activeGoals.when(
                data: (goals) => _buildGoalDropdown(goals),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    bool isRequired = false,
    int maxLines = 1,
    bool autofocus = false,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          _buildSectionLabel(label, isRequired: isRequired),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          autofocus: autofocus,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(
              0.5,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: theme.colorScheme.primary,
                width: 1,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          validator: isRequired
              ? (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'This field is required';
                  }
                  return null;
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label, {bool isRequired = false}) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        if (isRequired) ...[
          const SizedBox(width: 4),
          Text('*', style: TextStyle(color: theme.colorScheme.error)),
        ],
      ],
    );
  }

  Widget _buildCategoryChips(List<Category> categories) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.map((category) {
        final isSelected = _selectedCategoryUuid == category.uuid;
        return FilterChip(
          selected: isSelected,
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(category.emoji),
              const SizedBox(width: 6),
              Text(category.name),
            ],
          ),
          onSelected: (selected) {
            setState(() {
              _selectedCategoryUuid = selected ? category.uuid : null;
              // Reset goal selection when category changes
              _selectedGoalUuid = null;
            });
          },
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          selectedColor: Color(category.colorValue).withOpacity(0.2),
          checkmarkColor: Color(category.colorValue),
          side: BorderSide(
            color: isSelected ? Color(category.colorValue) : Colors.transparent,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPrioritySelector() {
    return SegmentedButton<Priority>(
      segments: Priority.values.map((priority) {
        return ButtonSegment<Priority>(
          value: priority,
          label: Text(priority.displayName),
          icon: Text(priority.emoji),
        );
      }).toList(),
      selected: {_selectedPriority},
      onSelectionChanged: (selected) {
        setState(() => _selectedPriority = selected.first);
      },
      showSelectedIcon: false,
    );
  }

  Widget _buildDateSelector() {
    final theme = Theme.of(context);
    final hasDate = _selectedDueDate != null;

    return Row(
      children: [
        InkWell(
          onTap: _selectDate,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: hasDate
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 18,
                  color: hasDate
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  hasDate
                      ? DateFormat('MMM d, yyyy').format(_selectedDueDate!)
                      : 'Select date',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: hasDate
                        ? theme.colorScheme.onPrimaryContainer
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (hasDate) ...[
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            onPressed: () => setState(() => _selectedDueDate = null),
            style: IconButton.styleFrom(
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildGoalDropdown(List<Goal> goals) {
    final theme = Theme.of(context);

    // Filter goals by selected category if one is selected
    final filteredGoals = _selectedCategoryUuid != null
        ? goals.where((g) => g.categoryUuid == _selectedCategoryUuid).toList()
        : goals;

    if (filteredGoals.isEmpty && _selectedCategoryUuid != null) {
      return Text(
        'No goals in this category',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    return DropdownButtonFormField<String?>(
      value: _selectedGoalUuid,
      decoration: InputDecoration(
        filled: true,
        fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      hint: const Text('Select a goal (optional)'),
      items: [
        const DropdownMenuItem<String?>(
          value: null,
          child: Text('No goal - standalone task'),
        ),
        ...filteredGoals.map((goal) {
          return DropdownMenuItem<String?>(
            value: goal.uuid,
            child: Text(goal.title, overflow: TextOverflow.ellipsis),
          );
        }),
      ],
      onChanged: (value) {
        setState(() => _selectedGoalUuid = value);
      },
    );
  }
}
