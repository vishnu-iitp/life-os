import 'package:isar/isar.dart';

part 'app_settings.g.dart';

/// Application settings stored locally
@collection
class AppSettings {
  Id id = Isar.autoIncrement;

  /// Singleton key (always "settings")
  @Index(unique: true)
  late String key;

  /// Theme mode: system, light, dark
  late String themeMode;

  /// Accent color value
  late int accentColor;

  /// Whether sidebar is expanded (desktop)
  late bool sidebarExpanded;

  /// Default view mode: list, kanban, calendar
  late String defaultViewMode;

  /// Whether to show completed tasks
  late bool showCompletedTasks;

  /// Whether to enable haptic feedback
  late bool enableHapticFeedback;

  /// Whether to enable sound effects
  late bool enableSoundEffects;

  /// Daily reminder time (stored as "HH:mm")
  String? dailyReminderTime;

  /// Whether daily reminders are enabled
  late bool dailyReminderEnabled;

  /// Last CSV import path (for convenience)
  String? lastCsvImportPath;

  /// Selected category UUIDs (stored as comma-separated)
  String? selectedCategories;

  /// Locale preference
  late String locale;

  /// First day of week (0=Sunday, 1=Monday, etc.)
  late int firstDayOfWeek;

  /// Creation timestamp
  late DateTime createdAt;

  /// Last update timestamp
  late DateTime updatedAt;

  AppSettings() {
    key = 'settings';
    themeMode = 'system';
    accentColor = 0xFF6366F1;
    sidebarExpanded = true;
    defaultViewMode = 'list';
    showCompletedTasks = true;
    enableHapticFeedback = true;
    enableSoundEffects = true;
    dailyReminderEnabled = false;
    locale = 'en';
    firstDayOfWeek = 1;
    createdAt = DateTime.now();
    updatedAt = DateTime.now();
  }

  /// Creates default settings
  factory AppSettings.defaults() => AppSettings();

  /// Updates the timestamp
  void touch() {
    updatedAt = DateTime.now();
  }

  /// Returns list of selected category UUIDs
  List<String> get selectedCategoryList =>
      selectedCategories
          ?.split(',')
          .map((c) => c.trim())
          .where((c) => c.isNotEmpty)
          .toList() ??
      [];

  @override
  String toString() => 'AppSettings(theme: $themeMode, accent: $accentColor)';
}
