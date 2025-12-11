import 'package:isar/isar.dart';

part 'task.g.dart';

/// Task collection - represents an actionable item within a goal
@collection
class Task {
  Id id = Isar.autoIncrement;

  /// Unique identifier for sync and references
  @Index(unique: true)
  late String uuid;

  /// Task title
  @Index()
  late String title;

  /// Detailed description
  String? description;

  /// Parent goal UUID reference
  @Index()
  late String goalUuid;

  /// Category UUID reference (denormalized for faster queries)
  @Index()
  late String categoryUuid;

  /// Status: pending, inProgress, completed, cancelled, deferred
  @Enumerated(EnumType.name)
  late TaskStatusType status;

  /// Priority level: 0-low, 1-medium, 2-high, 3-critical
  late int priority;

  /// Due date for this specific task
  DateTime? dueDate;

  /// Scheduled date (when to work on it)
  @Index()
  DateTime? scheduledDate;

  /// Estimated duration in minutes
  int? estimatedMinutes;

  /// Actual time spent in minutes
  late int actualMinutes;

  /// Sort order within the goal
  late int sortOrder;

  /// Whether this is a recurring task
  late bool isRecurring;

  /// Recurrence pattern (stored as JSON string)
  String? recurrencePattern;

  /// Parent task UUID for subtasks
  String? parentTaskUuid;

  /// Whether this task was imported from CSV
  late bool isImported;

  /// Creation timestamp
  @Index()
  late DateTime createdAt;

  /// Last update timestamp
  late DateTime updatedAt;

  /// Completion timestamp
  DateTime? completedAt;

  Task() {
    createdAt = DateTime.now();
    updatedAt = DateTime.now();
    status = TaskStatusType.pending;
    priority = 1;
    sortOrder = 0;
    actualMinutes = 0;
    isRecurring = false;
    isImported = false;
  }

  /// Creates a new task with required fields
  factory Task.create({
    required String uuid,
    required String title,
    required String goalUuid,
    required String categoryUuid,
    String? description,
    int priority = 1,
    DateTime? dueDate,
    DateTime? scheduledDate,
    int? estimatedMinutes,
    int sortOrder = 0,
    String? parentTaskUuid,
    bool isImported = false,
  }) {
    return Task()
      ..uuid = uuid
      ..title = title
      ..goalUuid = goalUuid
      ..categoryUuid = categoryUuid
      ..description = description
      ..priority = priority
      ..dueDate = dueDate
      ..scheduledDate = scheduledDate
      ..estimatedMinutes = estimatedMinutes
      ..sortOrder = sortOrder
      ..parentTaskUuid = parentTaskUuid
      ..isImported = isImported;
  }

  /// Updates the timestamp
  void touch() {
    updatedAt = DateTime.now();
  }

  /// Marks the task as complete
  void complete() {
    status = TaskStatusType.completed;
    completedAt = DateTime.now();
    touch();
  }

  /// Returns true if task is completed
  bool get isCompleted => status == TaskStatusType.completed;

  /// Returns true if task is a subtask
  bool get isSubtask => parentTaskUuid != null;

  /// Returns true if task is overdue
  bool get isOverdue =>
      dueDate != null && dueDate!.isBefore(DateTime.now()) && !isCompleted;

  /// Returns true if task is scheduled for today
  bool get isToday {
    if (scheduledDate == null) return false;
    final now = DateTime.now();
    return scheduledDate!.year == now.year &&
        scheduledDate!.month == now.month &&
        scheduledDate!.day == now.day;
  }

  @override
  String toString() => 'Task(id: $id, title: $title, status: $status)';
}

/// Task status enum
enum TaskStatusType { pending, inProgress, completed, cancelled, deferred }
