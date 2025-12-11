import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/enums.dart';
import '../../../core/utils/id_generator.dart';
import '../../../data/models/models.dart';
import '../../providers/providers.dart';

/// Shows the create goal dialog
/// Returns true if a goal was created, false otherwise
Future<bool> showCreateGoalDialog(BuildContext context) async {
  final isDesktop = MediaQuery.of(context).size.width > 600;

  if (isDesktop) {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) =>
          const Dialog(child: SizedBox(width: 520, child: CreateGoalDialog())),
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
        builder: (context, scrollController) => const CreateGoalDialog(),
      ),
    );
    return result ?? false;
  }
}

/// Dialog for creating a new goal
class CreateGoalDialog extends ConsumerStatefulWidget {
  const CreateGoalDialog({super.key});

  @override
  ConsumerState<CreateGoalDialog> createState() => _CreateGoalDialogState();
}

class _CreateGoalDialogState extends ConsumerState<CreateGoalDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _targetValueController = TextEditingController();
  final _targetUnitController = TextEditingController();

  String? _selectedCategoryUuid;
  Frequency _selectedFrequency = Frequency.once;
  Priority _selectedPriority = Priority.medium;
  DateTime? _selectedDeadline;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _targetValueController.dispose();
    _targetUnitController.dispose();
    super.dispose();
  }

  bool get _showTargetFields => _selectedFrequency != Frequency.once;

  Future<void> _selectDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline ?? now.add(const Duration(days: 30)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      setState(() => _selectedDeadline = picked);
    }
  }

  Future<void> _saveGoal() async {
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

      double? targetValue;
      if (_showTargetFields && _targetValueController.text.isNotEmpty) {
        targetValue = double.tryParse(_targetValueController.text);
      }

      final goal = Goal.create(
        uuid: IdGenerator.generate(),
        title: _titleController.text.trim(),
        categoryUuid: _selectedCategoryUuid!,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        frequency: _frequencyToGoalFrequency(_selectedFrequency),
        targetValue: targetValue,
        targetUnit: _showTargetFields && _targetUnitController.text.isNotEmpty
            ? _targetUnitController.text.trim()
            : null,
        deadline: _selectedDeadline,
        priority: _selectedPriority.value,
      );

      await db.isar.writeTxn(() async {
        await db.isar.goals.put(goal);
      });

      if (mounted) {
        // Invalidate providers to refresh data
        ref.invalidate(activeGoalsProvider);
        ref.invalidate(dashboardStatsProvider);
        ref.invalidate(categoriesProvider);
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error creating goal: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  GoalFrequency _frequencyToGoalFrequency(Frequency freq) {
    switch (freq) {
      case Frequency.daily:
        return GoalFrequency.daily;
      case Frequency.weekly:
        return GoalFrequency.weekly;
      case Frequency.monthly:
        return GoalFrequency.monthly;
      case Frequency.once:
        return GoalFrequency.once;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesProvider);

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
          title: const Text('New Goal'),
          centerTitle: false,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                onPressed: _isLoading ? null : _saveGoal,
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
                label: 'Goal title',
                hint: 'What do you want to achieve?',
                isRequired: true,
                autofocus: true,
              ),
              const SizedBox(height: 20),

              // Description field
              _buildTextField(
                controller: _descriptionController,
                label: 'Description',
                hint: 'Why is this goal important to you?',
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Category selector
              _buildSectionLabel('Category', isRequired: true),
              const SizedBox(height: 8),
              categories.when(
                data: (cats) => _buildCategoryChips(cats),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e'),
              ),
              const SizedBox(height: 24),

              // Frequency selector
              _buildSectionLabel('Frequency'),
              const SizedBox(height: 8),
              _buildFrequencySelector(),
              const SizedBox(height: 24),

              // Target fields (only show for recurring goals)
              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionLabel('Target'),
                    const SizedBox(height: 8),
                    _buildTargetFields(),
                    const SizedBox(height: 24),
                  ],
                ),
                crossFadeState: _showTargetFields
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 200),
              ),

              // Priority selector
              _buildSectionLabel('Priority'),
              const SizedBox(height: 8),
              _buildPrioritySelector(),
              const SizedBox(height: 24),

              // Deadline selector
              _buildSectionLabel('Deadline'),
              const SizedBox(height: 8),
              _buildDeadlineSelector(),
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
    TextInputType? keyboardType,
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
          keyboardType: keyboardType,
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

  Widget _buildFrequencySelector() {
    final theme = Theme.of(context);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: Frequency.values.map((freq) {
        final isSelected = _selectedFrequency == freq;
        return ChoiceChip(
          selected: isSelected,
          label: Text(freq.displayName),
          onSelected: (selected) {
            if (selected) {
              setState(() => _selectedFrequency = freq);
            }
          },
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          selectedColor: theme.colorScheme.primaryContainer,
        );
      }).toList(),
    );
  }

  Widget _buildTargetFields() {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: _targetValueController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: 'Value',
              labelText: 'Target',
              filled: true,
              fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(
                0.5,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: TextFormField(
            controller: _targetUnitController,
            decoration: InputDecoration(
              hintText: 'e.g., hours, pages, km',
              labelText: 'Unit',
              filled: true,
              fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(
                0.5,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ),
      ],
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

  Widget _buildDeadlineSelector() {
    final theme = Theme.of(context);
    final hasDeadline = _selectedDeadline != null;

    return Row(
      children: [
        InkWell(
          onTap: _selectDeadline,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: hasDeadline
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.event,
                  size: 18,
                  color: hasDeadline
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  hasDeadline
                      ? DateFormat('MMM d, yyyy').format(_selectedDeadline!)
                      : 'Set deadline',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: hasDeadline
                        ? theme.colorScheme.onPrimaryContainer
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (hasDeadline) ...[
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            onPressed: () => setState(() => _selectedDeadline = null),
            style: IconButton.styleFrom(
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ],
    );
  }
}
