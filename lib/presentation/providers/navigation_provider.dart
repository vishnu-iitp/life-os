import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/enums.dart';

/// Provider for current navigation selection
final selectedNavigationIndexProvider = StateProvider<int>((ref) => 0);

/// Provider for current category filter
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

/// Provider for current view mode
final viewModeProvider = StateProvider<ViewMode>((ref) => ViewMode.list);

/// Provider for search query
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Provider for date filter
final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

/// Provider for time filter in analytics
final timeFilterProvider = StateProvider<TimeFilter>(
  (ref) => TimeFilter.thisWeek,
);

/// Provider for task sort order
final taskSortOrderProvider = StateProvider<TaskSortOrder>(
  (ref) => TaskSortOrder.priority,
);

/// Task sort order options
enum TaskSortOrder { priority, dueDate, createdAt, alphabetical }
