import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../data/models/models.dart';
import '../../data/services/database_service.dart';
import 'settings_provider.dart';

/// Provider for all categories
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final db = ref.watch(databaseServiceProvider);
  if (!db.isInitialized) return [];
  return await db.isar.categorys
      .filter()
      .sortOrderGreaterThan(-1)
      .sortBySortOrder()
      .findAll();
});

/// Provider for active goals
final activeGoalsProvider = FutureProvider<List<Goal>>((ref) async {
  final db = ref.watch(databaseServiceProvider);
  if (!db.isInitialized) return [];
  return db.isar.getActiveGoals();
});

/// Provider for goals by category
final goalsByCategoryProvider = FutureProvider.family<List<Goal>, String>((
  ref,
  categoryUuid,
) async {
  final db = ref.watch(databaseServiceProvider);
  if (!db.isInitialized) return [];
  return db.isar.getGoalsByCategory(categoryUuid);
});

/// Provider for today's tasks
final todaysTasksProvider = FutureProvider<List<Task>>((ref) async {
  final db = ref.watch(databaseServiceProvider);
  if (!db.isInitialized) return [];
  return db.isar.getTodaysTasks();
});

/// Provider for pending tasks by goal
final pendingTasksByGoalProvider = FutureProvider.family<List<Task>, String>((
  ref,
  goalUuid,
) async {
  final db = ref.watch(databaseServiceProvider);
  if (!db.isInitialized) return [];
  return db.isar.getPendingTasksForGoal(goalUuid);
});

/// Provider for progress entries in date range
final progressForDateRangeProvider =
    FutureProvider.family<List<ProgressEntry>, DateRange>((ref, range) async {
      final db = ref.watch(databaseServiceProvider);
      if (!db.isInitialized) return [];
      return db.isar.getProgressForDateRange(range.start, range.end);
    });

/// Provider for progress entries for a goal
final progressForGoalProvider =
    FutureProvider.family<List<ProgressEntry>, String>((ref, goalUuid) async {
      final db = ref.watch(databaseServiceProvider);
      if (!db.isInitialized) return [];
      return db.isar.getProgressForGoal(goalUuid);
    });

/// Helper class for date range
class DateRange {
  final DateTime start;
  final DateTime end;

  const DateRange({required this.start, required this.end});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DateRange &&
          runtimeType == other.runtimeType &&
          start == other.start &&
          end == other.end;

  @override
  int get hashCode => start.hashCode ^ end.hashCode;
}

/// Provider for dashboard statistics
final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  final db = ref.watch(databaseServiceProvider);
  if (!db.isInitialized) {
    return DashboardStats.empty();
  }

  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);
  final endOfDay = startOfDay.add(const Duration(days: 1));
  final startOfWeek = startOfDay.subtract(Duration(days: now.weekday - 1));
  final endOfWeek = startOfWeek.add(const Duration(days: 7));

  // Count queries
  final totalGoals = await db.isar.goals
      .filter()
      .statusEqualTo(GoalStatusType.active)
      .count();

  final completedGoals = await db.isar.goals
      .filter()
      .statusEqualTo(GoalStatusType.completed)
      .count();

  final todaysTasks = await db.isar.tasks
      .filter()
      .scheduledDateBetween(startOfDay, endOfDay)
      .count();

  final completedToday = await db.isar.tasks
      .filter()
      .completedAtBetween(startOfDay, endOfDay)
      .count();

  final weeklyProgress = await db.isar.progressEntrys
      .filter()
      .dateBetween(startOfWeek, endOfWeek)
      .findAll();

  final weeklyCompletionRate = weeklyProgress.isEmpty
      ? 0.0
      : weeklyProgress.where((p) => p.isCompleted).length /
            weeklyProgress.length;

  return DashboardStats(
    activeGoals: totalGoals,
    completedGoals: completedGoals,
    todaysTasks: todaysTasks,
    completedToday: completedToday,
    weeklyCompletionRate: weeklyCompletionRate,
  );
});

/// Dashboard statistics model
class DashboardStats {
  final int activeGoals;
  final int completedGoals;
  final int todaysTasks;
  final int completedToday;
  final double weeklyCompletionRate;

  const DashboardStats({
    required this.activeGoals,
    required this.completedGoals,
    required this.todaysTasks,
    required this.completedToday,
    required this.weeklyCompletionRate,
  });

  factory DashboardStats.empty() => const DashboardStats(
    activeGoals: 0,
    completedGoals: 0,
    todaysTasks: 0,
    completedToday: 0,
    weeklyCompletionRate: 0.0,
  );

  double get todaysCompletionRate =>
      todaysTasks == 0 ? 0.0 : completedToday / todaysTasks;
}

/// Provider for app settings
final appSettingsProvider = FutureProvider<AppSettings>((ref) async {
  final db = ref.watch(databaseServiceProvider);
  if (!db.isInitialized) return AppSettings.defaults();
  return db.isar.getSettings();
});
