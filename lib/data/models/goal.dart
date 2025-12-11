import 'package:isar/isar.dart';

part 'goal.g.dart';

/// Goal collection - represents a high-level objective
@collection
class Goal {
  Id id = Isar.autoIncrement;

  /// Unique identifier for sync and references
  @Index(unique: true)
  late String uuid;

  /// Goal title
  @Index()
  late String title;

  /// Detailed description
  String? description;

  /// Category UUID reference
  @Index()
  late String categoryUuid;

  /// Frequency: daily, weekly, monthly, once
  @Enumerated(EnumType.name)
  late GoalFrequency frequency;

  /// Target value for measurable goals (e.g., study 2 hours)
  double? targetValue;

  /// Unit for the target (e.g., "hours", "pages", "km")
  String? targetUnit;

  /// Current progress value
  late double currentValue;

  /// Deadline for the goal
  DateTime? deadline;

  /// Priority level: 0-low, 1-medium, 2-high, 3-critical
  late int priority;

  /// Status: active, completed, paused, archived
  @Enumerated(EnumType.name)
  late GoalStatusType status;

  /// Color override (optional, otherwise uses category color)
  int? colorValue;

  /// Tags for filtering (stored as comma-separated string)
  String? tags;

  /// Notes/journal entries (stored as JSON string)
  String? notes;

  /// Whether this goal was imported from CSV
  late bool isImported;

  /// Creation timestamp
  @Index()
  late DateTime createdAt;

  /// Last update timestamp
  late DateTime updatedAt;

  /// Completion timestamp
  DateTime? completedAt;

  Goal() {
    createdAt = DateTime.now();
    updatedAt = DateTime.now();
    priority = 1;
    status = GoalStatusType.active;
    frequency = GoalFrequency.once;
    currentValue = 0;
    isImported = false;
  }

  /// Creates a new goal with required fields
  factory Goal.create({
    required String uuid,
    required String title,
    required String categoryUuid,
    String? description,
    GoalFrequency frequency = GoalFrequency.once,
    double? targetValue,
    String? targetUnit,
    DateTime? deadline,
    int priority = 1,
    String? tags,
    bool isImported = false,
  }) {
    return Goal()
      ..uuid = uuid
      ..title = title
      ..categoryUuid = categoryUuid
      ..description = description
      ..frequency = frequency
      ..targetValue = targetValue
      ..targetUnit = targetUnit
      ..deadline = deadline
      ..priority = priority
      ..tags = tags
      ..isImported = isImported;
  }

  /// Updates the timestamp
  void touch() {
    updatedAt = DateTime.now();
  }

  /// Calculates progress percentage
  double get progressPercentage {
    if (targetValue == null || targetValue == 0) return 0;
    return (currentValue / targetValue!).clamp(0.0, 1.0);
  }

  /// Returns true if goal is completed
  bool get isCompleted => status == GoalStatusType.completed;

  /// Returns true if goal is overdue
  bool get isOverdue =>
      deadline != null && deadline!.isBefore(DateTime.now()) && !isCompleted;

  /// Returns list of tags
  List<String> get tagList =>
      tags
          ?.split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList() ??
      [];

  @override
  String toString() => 'Goal(id: $id, title: $title, status: $status)';
}

/// Goal frequency enum
enum GoalFrequency { daily, weekly, monthly, once }

/// Goal status enum
enum GoalStatusType { active, completed, paused, archived }
