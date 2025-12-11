/// Extension methods for String
extension StringExtensions on String {
  /// Capitalizes the first letter
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalizes each word
  String get titleCase {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize).join(' ');
  }

  /// Converts to snake_case
  String get toSnakeCase {
    return replaceAllMapped(
      RegExp(r'[A-Z]'),
      (match) => '_${match.group(0)!.toLowerCase()}',
    ).replaceFirst(RegExp(r'^_'), '');
  }

  /// Converts to camelCase
  String get toCamelCase {
    final words = split(RegExp(r'[_\s-]'));
    if (words.isEmpty) return this;
    return words.first.toLowerCase() +
        words.skip(1).map((w) => w.capitalize).join();
  }

  /// Returns true if the string is a valid email
  bool get isValidEmail {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
  }

  /// Returns true if the string is blank (empty or whitespace only)
  bool get isBlank => trim().isEmpty;

  /// Returns true if the string is not blank
  bool get isNotBlank => !isBlank;

  /// Truncates the string to maxLength with ellipsis
  String truncate(int maxLength, {String ellipsis = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength - ellipsis.length)}$ellipsis';
  }

  /// Parses a date string in various formats
  DateTime? tryParseDate() {
    // Try common date formats
    final formats = [
      RegExp(r'^\d{4}-\d{2}-\d{2}$'), // yyyy-MM-dd
      RegExp(r'^\d{2}/\d{2}/\d{4}$'), // MM/dd/yyyy
      RegExp(r'^\d{2}-\d{2}-\d{4}$'), // dd-MM-yyyy
    ];

    try {
      // ISO format
      if (formats[0].hasMatch(this)) {
        return DateTime.parse(this);
      }
      // MM/dd/yyyy
      if (formats[1].hasMatch(this)) {
        final parts = split('/');
        return DateTime(
          int.parse(parts[2]),
          int.parse(parts[0]),
          int.parse(parts[1]),
        );
      }
      // dd-MM-yyyy
      if (formats[2].hasMatch(this)) {
        final parts = split('-');
        return DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      }
      // Fallback to DateTime.parse
      return DateTime.tryParse(this);
    } catch (_) {
      return null;
    }
  }

  /// Removes all HTML tags
  String get stripHtml => replaceAll(RegExp(r'<[^>]*>'), '');
}
