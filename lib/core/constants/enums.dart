/// Application-wide enums

/// Task/Goal frequency types
enum Frequency {
  daily('Daily'),
  weekly('Weekly'),
  monthly('Monthly'),
  once('One-time');

  final String displayName;
  const Frequency(this.displayName);

  static Frequency fromString(String value) {
    return Frequency.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => Frequency.once,
    );
  }
}

/// Priority levels for tasks and goals
enum Priority {
  low(0, 'Low', '📘'),
  medium(1, 'Medium', '📙'),
  high(2, 'High', '📕'),
  critical(3, 'Critical', '🔥');

  final int value;
  final String displayName;
  final String emoji;
  const Priority(this.value, this.displayName, this.emoji);

  static Priority fromValue(int value) {
    return Priority.values.firstWhere(
      (e) => e.value == value,
      orElse: () => Priority.medium,
    );
  }

  static Priority fromString(String value) {
    return Priority.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => Priority.medium,
    );
  }
}

/// Task completion status
enum TaskStatus {
  pending('Pending'),
  inProgress('In Progress'),
  completed('Completed'),
  cancelled('Cancelled'),
  deferred('Deferred');

  final String displayName;
  const TaskStatus(this.displayName);
}

/// Goal status
enum GoalStatus {
  active('Active'),
  completed('Completed'),
  paused('Paused'),
  archived('Archived');

  final String displayName;
  const GoalStatus(this.displayName);
}

/// View modes for the dashboard
enum ViewMode {
  list('List'),
  kanban('Kanban'),
  calendar('Calendar');

  final String displayName;
  const ViewMode(this.displayName);
}

/// Time filter for analytics
enum TimeFilter {
  today('Today'),
  thisWeek('This Week'),
  thisMonth('This Month'),
  thisYear('This Year'),
  allTime('All Time');

  final String displayName;
  const TimeFilter(this.displayName);
}

/// Default categories for organization
enum DefaultCategory {
  studies('Studies', '📚', 0xFF6366F1),
  sports('Sports', '🏃', 0xFF10B981),
  health('Health', '❤️', 0xFFEF4444),
  work('Work', '💼', 0xFF3B82F6),
  personal('Personal', '🌟', 0xFFF59E0B),
  finance('Finance', '💰', 0xFF8B5CF6),
  relationships('Relationships', '👥', 0xFFEC4899),
  creativity('Creativity', '🎨', 0xFF14B8A6),
  mindfulness('Mindfulness', '🧘', 0xFF6B7280),
  other('Other', '📌', 0xFF78716C);

  final String displayName;
  final String emoji;
  final int colorValue;
  const DefaultCategory(this.displayName, this.emoji, this.colorValue);
}
