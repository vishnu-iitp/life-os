import 'package:intl/intl.dart';

/// Extension methods for DateTime
extension DateTimeExtensions on DateTime {
  /// Returns true if the date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Returns true if the date is tomorrow
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year &&
        month == tomorrow.month &&
        day == tomorrow.day;
  }

  /// Returns true if the date is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Returns true if the date is in the current week
  bool get isThisWeek {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    return isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
        isBefore(endOfWeek.add(const Duration(days: 1)));
  }

  /// Returns true if the date is in the current month
  bool get isThisMonth {
    final now = DateTime.now();
    return year == now.year && month == now.month;
  }

  /// Returns the start of the day (midnight)
  DateTime get startOfDay => DateTime(year, month, day);

  /// Returns the end of the day (23:59:59.999)
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  /// Returns the start of the week (Monday)
  DateTime get startOfWeek => subtract(Duration(days: weekday - 1)).startOfDay;

  /// Returns the end of the week (Sunday)
  DateTime get endOfWeek => add(Duration(days: 7 - weekday)).endOfDay;

  /// Returns the start of the month
  DateTime get startOfMonth => DateTime(year, month, 1);

  /// Returns the end of the month
  DateTime get endOfMonth => DateTime(year, month + 1, 0, 23, 59, 59, 999);

  /// Formats date as "Today", "Tomorrow", "Yesterday", or the date
  String get friendlyDate {
    if (isToday) return 'Today';
    if (isTomorrow) return 'Tomorrow';
    if (isYesterday) return 'Yesterday';
    return DateFormat('MMM d, yyyy').format(this);
  }

  /// Formats date as short format (e.g., "Jan 5")
  String get shortDate => DateFormat('MMM d').format(this);

  /// Formats date as full format (e.g., "January 5, 2024")
  String get fullDate => DateFormat('MMMM d, yyyy').format(this);

  /// Formats time (e.g., "2:30 PM")
  String get formattedTime => DateFormat('h:mm a').format(this);

  /// Formats date and time
  String get dateTime => DateFormat('MMM d, yyyy h:mm a').format(this);

  /// Returns the number of days until this date
  int get daysFromNow => difference(DateTime.now().startOfDay).inDays;

  /// Returns true if this date is overdue (in the past)
  bool get isOverdue => isBefore(DateTime.now().startOfDay);

  /// Returns true if this date is upcoming (within next 7 days)
  bool get isUpcoming => !isOverdue && daysFromNow <= 7;
}
