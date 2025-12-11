import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/enums.dart';
import '../../core/error/exceptions.dart';
import '../../core/utils/id_generator.dart';
import '../models/models.dart';

/// Service for managing the Isar database
class DatabaseService {
  static DatabaseService? _instance;
  Isar? _isar;

  DatabaseService._();

  /// Singleton instance
  static DatabaseService get instance {
    _instance ??= DatabaseService._();
    return _instance!;
  }

  /// Returns the Isar database instance
  Isar get isar {
    if (_isar == null) {
      throw const DatabaseException('Database not initialized');
    }
    return _isar!;
  }

  /// Checks if database is initialized
  bool get isInitialized => _isar != null;

  /// Initializes the Isar database
  Future<void> initialize() async {
    if (_isar != null) return;

    try {
      final dir = await getApplicationDocumentsDirectory();

      _isar = await Isar.open(
        [
          CategorySchema,
          GoalSchema,
          TaskSchema,
          ProgressEntrySchema,
          AppSettingsSchema,
        ],
        directory: dir.path,
        name: AppConstants.databaseName,
      );

      // Initialize default data
      await _initializeDefaults();
    } catch (e) {
      throw DatabaseException('Failed to initialize database', e);
    }
  }

  /// Closes the database
  Future<void> close() async {
    await _isar?.close();
    _isar = null;
  }

  /// Clears all data (for testing/reset)
  Future<void> clearAll() async {
    await isar.writeTxn(() async {
      await isar.clear();
    });
    await _initializeDefaults();
  }

  /// Initializes default categories and settings
  Future<void> _initializeDefaults() async {
    await isar.writeTxn(() async {
      // Check if categories already exist
      final categoryCount = await isar.categorys.count();
      if (categoryCount == 0) {
        await _createDefaultCategories();
      }

      // Check if settings exist
      final settings = await isar.appSettings
          .where()
          .keyEqualTo('settings')
          .findFirst();
      if (settings == null) {
        await isar.appSettings.put(AppSettings.defaults());
      }
    });
  }

  /// Creates default categories
  Future<void> _createDefaultCategories() async {
    final categories = DefaultCategory.values.map((dc) {
      return Category.create(
        uuid: IdGenerator.generate(),
        name: dc.displayName,
        emoji: dc.emoji,
        colorValue: dc.colorValue,
        sortOrder: dc.index,
        isDefault: true,
      );
    }).toList();

    await isar.categorys.putAll(categories);
  }
}

/// Extension methods for database queries
extension IsarExtensions on Isar {
  /// Gets all active goals
  Future<List<Goal>> getActiveGoals() async {
    return goals
        .filter()
        .statusEqualTo(GoalStatusType.active)
        .sortByCreatedAtDesc()
        .findAll();
  }

  /// Gets goals by category
  Future<List<Goal>> getGoalsByCategory(String categoryUuid) async {
    return goals
        .filter()
        .categoryUuidEqualTo(categoryUuid)
        .statusEqualTo(GoalStatusType.active)
        .sortByPriorityDesc()
        .thenByCreatedAtDesc()
        .findAll();
  }

  /// Gets tasks for today
  Future<List<Task>> getTodaysTasks() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return tasks
        .filter()
        .scheduledDateBetween(startOfDay, endOfDay)
        .or()
        .statusEqualTo(TaskStatusType.pending)
        .dueDateLessThan(endOfDay)
        .sortByPriorityDesc()
        .thenBySortOrder()
        .findAll();
  }

  /// Gets pending tasks for a goal
  Future<List<Task>> getPendingTasksForGoal(String goalUuid) async {
    return tasks
        .filter()
        .goalUuidEqualTo(goalUuid)
        .statusEqualTo(TaskStatusType.pending)
        .sortBySortOrder()
        .findAll();
  }

  /// Gets progress entries for date range
  Future<List<ProgressEntry>> getProgressForDateRange(
    DateTime start,
    DateTime end,
  ) async {
    return progressEntrys
        .filter()
        .dateBetween(start, end)
        .sortByDateDesc()
        .findAll();
  }

  /// Gets progress entries for a goal
  Future<List<ProgressEntry>> getProgressForGoal(
    String goalUuid, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    var query = progressEntrys.filter().goalUuidEqualTo(goalUuid);

    if (startDate != null && endDate != null) {
      query = query.dateBetween(startDate, endDate);
    }

    return query.sortByDateDesc().findAll();
  }

  /// Gets app settings
  Future<AppSettings> getSettings() async {
    final settings = await appSettings
        .where()
        .keyEqualTo('settings')
        .findFirst();
    return settings ?? AppSettings.defaults();
  }

  /// Saves app settings
  Future<void> saveSettings(AppSettings settings) async {
    settings.touch();
    await writeTxn(() => appSettings.put(settings));
  }
}
