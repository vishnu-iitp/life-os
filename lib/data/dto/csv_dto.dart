/// Data Transfer Object for parsed CSV rows
class CsvGoalDto {
  final String category;
  final String goal;
  final String frequency;
  final String? deadline;
  final List<String> subtasks;
  final String? priority;
  final String? description;
  final String? targetValue;
  final String? targetUnit;
  final Map<String, String> extraFields;

  const CsvGoalDto({
    required this.category,
    required this.goal,
    required this.frequency,
    this.deadline,
    this.subtasks = const [],
    this.priority,
    this.description,
    this.targetValue,
    this.targetUnit,
    this.extraFields = const {},
  });

  @override
  String toString() =>
      'CsvGoalDto(category: $category, goal: $goal, frequency: $frequency, subtasks: ${subtasks.length})';
}

/// Result of CSV parsing operation
class CsvParseResult {
  final List<CsvGoalDto> goals;
  final List<String> warnings;
  final List<String> errors;
  final int totalRows;
  final int successfulRows;
  final int skippedRows;

  const CsvParseResult({
    required this.goals,
    this.warnings = const [],
    this.errors = const [],
    required this.totalRows,
    required this.successfulRows,
    required this.skippedRows,
  });

  bool get hasErrors => errors.isNotEmpty;
  bool get hasWarnings => warnings.isNotEmpty;
  bool get isSuccessful => errors.isEmpty && goals.isNotEmpty;

  @override
  String toString() =>
      'CsvParseResult(total: $totalRows, successful: $successfulRows, skipped: $skippedRows, errors: ${errors.length})';
}

/// Import statistics for UI feedback
class ImportStatistics {
  final int categoriesCreated;
  final int goalsCreated;
  final int tasksCreated;
  final Duration processingTime;
  final List<String> warnings;

  const ImportStatistics({
    required this.categoriesCreated,
    required this.goalsCreated,
    required this.tasksCreated,
    required this.processingTime,
    this.warnings = const [],
  });

  int get totalEntities => categoriesCreated + goalsCreated + tasksCreated;

  @override
  String toString() =>
      'ImportStatistics(categories: $categoriesCreated, goals: $goalsCreated, tasks: $tasksCreated)';
}
