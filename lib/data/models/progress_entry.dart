import 'package:isar/isar.dart';

part 'progress_entry.g.dart';

/// Progress entry collection - tracks daily/periodic progress
@collection
class ProgressEntry {
  Id id = Isar.autoIncrement;

  /// Unique identifier for sync and references
  @Index(unique: true)
  late String uuid;

  /// Goal UUID reference
  @Index()
  late String goalUuid;

  /// Task UUID reference (optional, for task-level tracking)
  String? taskUuid;

  /// Category UUID reference (denormalized for faster queries)
  @Index()
  late String categoryUuid;

  /// Date of the entry (normalized to start of day)
  @Index()
  late DateTime date;

  /// Value logged (e.g., hours studied, km run)
  late double value;

  /// Target value for this period
  double? targetValue;

  /// Unit of measurement
  String? unit;

  /// Notes for this entry
  String? notes;

  /// Mood rating (1-5)
  int? moodRating;

  /// Energy rating (1-5)
  int? energyRating;

  /// Whether goal/task was completed for this period
  late bool isCompleted;

  /// Time spent in minutes
  int? minutesSpent;

  /// Creation timestamp
  late DateTime createdAt;

  /// Last update timestamp
  late DateTime updatedAt;

  ProgressEntry() {
    createdAt = DateTime.now();
    updatedAt = DateTime.now();
    value = 0;
    isCompleted = false;
  }

  /// Creates a new progress entry
  factory ProgressEntry.create({
    required String uuid,
    required String goalUuid,
    required String categoryUuid,
    required DateTime date,
    String? taskUuid,
    double value = 0,
    double? targetValue,
    String? unit,
    String? notes,
    int? moodRating,
    int? energyRating,
    bool isCompleted = false,
    int? minutesSpent,
  }) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    return ProgressEntry()
      ..uuid = uuid
      ..goalUuid = goalUuid
      ..taskUuid = taskUuid
      ..categoryUuid = categoryUuid
      ..date = normalizedDate
      ..value = value
      ..targetValue = targetValue
      ..unit = unit
      ..notes = notes
      ..moodRating = moodRating
      ..energyRating = energyRating
      ..isCompleted = isCompleted
      ..minutesSpent = minutesSpent;
  }

  /// Updates the timestamp
  void touch() {
    updatedAt = DateTime.now();
  }

  /// Calculates progress percentage for this entry
  double get progressPercentage {
    if (targetValue == null || targetValue == 0) {
      return isCompleted ? 1.0 : 0.0;
    }
    return (value / targetValue!).clamp(0.0, 1.0);
  }

  @override
  String toString() =>
      'ProgressEntry(id: $id, date: $date, value: $value, completed: $isCompleted)';
}
