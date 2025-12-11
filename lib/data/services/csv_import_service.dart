import 'package:isar/isar.dart';

import '../../core/constants/enums.dart';
import '../../core/error/exceptions.dart';
import '../../core/utils/id_generator.dart';
import '../../core/extensions/string_extensions.dart';
import '../dto/csv_dto.dart';
import '../models/models.dart';
import 'csv_parser_service.dart';
import 'database_service.dart';

/// Service for importing CSV data into the database
class CsvImportService {
  final CsvParserService _parserService;
  final DatabaseService _databaseService;

  CsvImportService({
    CsvParserService? parserService,
    DatabaseService? databaseService,
  }) : _parserService = parserService ?? CsvParserService(),
       _databaseService = databaseService ?? DatabaseService.instance;

  /// Imports goals and tasks from a CSV file
  Future<ImportStatistics> importFromFile(String filePath) async {
    final stopwatch = Stopwatch()..start();

    // Parse the CSV file
    final parseResult = await _parserService.parseFile(filePath);

    if (!parseResult.isSuccessful) {
      throw CsvParseException(
        'CSV parsing failed: ${parseResult.errors.join(', ')}',
      );
    }

    // Import the parsed data
    final stats = await _importParsedData(parseResult);

    stopwatch.stop();

    return ImportStatistics(
      categoriesCreated: stats.categoriesCreated,
      goalsCreated: stats.goalsCreated,
      tasksCreated: stats.tasksCreated,
      processingTime: stopwatch.elapsed,
      warnings: [...parseResult.warnings, ...stats.warnings],
    );
  }

  /// Imports goals and tasks from CSV string content
  Future<ImportStatistics> importFromString(String csvContent) async {
    final stopwatch = Stopwatch()..start();

    final parseResult = _parserService.parseString(csvContent);

    if (!parseResult.isSuccessful) {
      throw CsvParseException(
        'CSV parsing failed: ${parseResult.errors.join(', ')}',
      );
    }

    final stats = await _importParsedData(parseResult);

    stopwatch.stop();

    return ImportStatistics(
      categoriesCreated: stats.categoriesCreated,
      goalsCreated: stats.goalsCreated,
      tasksCreated: stats.tasksCreated,
      processingTime: stopwatch.elapsed,
      warnings: [...parseResult.warnings, ...stats.warnings],
    );
  }

  /// Imports parsed CSV data into the database
  Future<_ImportStats> _importParsedData(CsvParseResult parseResult) async {
    final isar = _databaseService.isar;
    final warnings = <String>[];

    int categoriesCreated = 0;
    int goalsCreated = 0;
    int tasksCreated = 0;

    // Group goals by category for efficient processing
    final goalsByCategory = <String, List<CsvGoalDto>>{};
    for (final dto in parseResult.goals) {
      goalsByCategory.putIfAbsent(dto.category, () => []).add(dto);
    }

    await isar.writeTxn(() async {
      // Process each category
      for (final entry in goalsByCategory.entries) {
        final categoryName = entry.key;
        final dtos = entry.value;

        // Find or create category
        var category = await isar.categorys
            .filter()
            .nameEqualTo(categoryName, caseSensitive: false)
            .findFirst();

        if (category == null) {
          category = Category.create(
            uuid: IdGenerator.generate(),
            name: categoryName,
            emoji: _getCategoryEmoji(categoryName),
            colorValue: _getCategoryColor(categoryName),
            sortOrder: await isar.categorys.count(),
          );
          await isar.categorys.put(category);
          categoriesCreated++;
        }

        // Process goals in this category
        for (final dto in dtos) {
          // Create goal
          final goal = Goal.create(
            uuid: IdGenerator.generate(),
            title: dto.goal,
            categoryUuid: category.uuid,
            description: dto.description,
            frequency: _parseFrequency(dto.frequency),
            targetValue: _parseDouble(dto.targetValue),
            targetUnit: dto.targetUnit,
            deadline: dto.deadline?.tryParseDate(),
            priority: _parsePriority(dto.priority),
            isImported: true,
          );
          await isar.goals.put(goal);
          goalsCreated++;

          // Create subtasks
          for (int i = 0; i < dto.subtasks.length; i++) {
            final subtask = dto.subtasks[i];
            final task = Task.create(
              uuid: IdGenerator.generate(),
              title: subtask,
              goalUuid: goal.uuid,
              categoryUuid: category.uuid,
              sortOrder: i,
              scheduledDate: _getScheduledDate(dto.frequency),
              isImported: true,
            );
            await isar.tasks.put(task);
            tasksCreated++;
          }
        }
      }
    });

    return _ImportStats(
      categoriesCreated: categoriesCreated,
      goalsCreated: goalsCreated,
      tasksCreated: tasksCreated,
      warnings: warnings,
    );
  }

  /// Gets emoji for category based on name
  String _getCategoryEmoji(String categoryName) {
    final lower = categoryName.toLowerCase();

    for (final dc in DefaultCategory.values) {
      if (dc.displayName.toLowerCase() == lower) {
        return dc.emoji;
      }
    }

    // Guess based on keywords
    if (lower.contains('study') ||
        lower.contains('learn') ||
        lower.contains('education')) {
      return '📚';
    }
    if (lower.contains('sport') ||
        lower.contains('exercise') ||
        lower.contains('fitness')) {
      return '🏃';
    }
    if (lower.contains('health') ||
        lower.contains('medical') ||
        lower.contains('wellness')) {
      return '❤️';
    }
    if (lower.contains('work') ||
        lower.contains('career') ||
        lower.contains('job')) {
      return '💼';
    }
    if (lower.contains('money') ||
        lower.contains('finance') ||
        lower.contains('budget')) {
      return '💰';
    }
    if (lower.contains('creative') ||
        lower.contains('art') ||
        lower.contains('music')) {
      return '🎨';
    }

    return '📌';
  }

  /// Gets color for category based on name
  int _getCategoryColor(String categoryName) {
    final lower = categoryName.toLowerCase();

    for (final dc in DefaultCategory.values) {
      if (dc.displayName.toLowerCase() == lower) {
        return dc.colorValue;
      }
    }

    // Default color
    return 0xFF6366F1;
  }

  /// Parses frequency string to enum
  GoalFrequency _parseFrequency(String frequency) {
    final lower = frequency.toLowerCase();
    if (lower.contains('daily')) return GoalFrequency.daily;
    if (lower.contains('weekly')) return GoalFrequency.weekly;
    if (lower.contains('monthly')) return GoalFrequency.monthly;
    return GoalFrequency.once;
  }

  /// Parses priority string to int
  int _parsePriority(String? priority) {
    if (priority == null) return 1;
    final lower = priority.toLowerCase();
    if (lower == 'critical' || lower == '3') return 3;
    if (lower == 'high' || lower == '2') return 2;
    if (lower == 'low' || lower == '0') return 0;
    return 1;
  }

  /// Parses string to double
  double? _parseDouble(String? value) {
    if (value == null || value.isEmpty) return null;
    return double.tryParse(value);
  }

  /// Gets scheduled date based on frequency
  DateTime? _getScheduledDate(String frequency) {
    final lower = frequency.toLowerCase();
    final now = DateTime.now();

    if (lower.contains('daily')) {
      return DateTime(now.year, now.month, now.day);
    }
    if (lower.contains('weekly')) {
      // Schedule for next Monday
      final daysUntilMonday = (DateTime.monday - now.weekday) % 7;
      return DateTime(
        now.year,
        now.month,
        now.day + (daysUntilMonday == 0 ? 7 : daysUntilMonday),
      );
    }

    return null;
  }
}

/// Internal class for tracking import statistics
class _ImportStats {
  final int categoriesCreated;
  final int goalsCreated;
  final int tasksCreated;
  final List<String> warnings;

  const _ImportStats({
    required this.categoriesCreated,
    required this.goalsCreated,
    required this.tasksCreated,
    required this.warnings,
  });
}
