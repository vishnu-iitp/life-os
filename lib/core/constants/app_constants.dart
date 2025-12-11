/// Application-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'LifeOS';
  static const String appVersion = '1.0.0';

  // Database
  static const String databaseName = 'lifeos_db';
  static const int databaseVersion = 1;

  // CSV Column Headers
  static const String csvCategory = 'category';
  static const String csvGoal = 'goal';
  static const String csvFrequency = 'frequency';
  static const String csvDeadline = 'deadline';
  static const String csvSubtasks = 'subtasks';
  static const String csvPriority = 'priority';
  static const String csvDescription = 'description';

  // Frequency Types
  static const String frequencyDaily = 'daily';
  static const String frequencyWeekly = 'weekly';
  static const String frequencyMonthly = 'monthly';
  static const String frequencyOnce = 'once';

  // Priority Levels
  static const int priorityLow = 0;
  static const int priorityMedium = 1;
  static const int priorityHigh = 2;
  static const int priorityCritical = 3;

  // UI Constants
  static const double sidebarExpandedWidth = 280.0;
  static const double sidebarCollapsedWidth = 72.0;
  static const double mobileBreakpoint = 600.0;
  static const double tabletBreakpoint = 900.0;
  static const double desktopBreakpoint = 1200.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 150);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Notification Channels
  static const String dailyReminderChannel = 'daily_reminder';
  static const String goalDeadlineChannel = 'goal_deadline';
}
