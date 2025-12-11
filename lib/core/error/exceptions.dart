/// Custom exceptions for the application

class DatabaseException implements Exception {
  final String message;
  final dynamic originalError;

  const DatabaseException(this.message, [this.originalError]);

  @override
  String toString() => 'DatabaseException: $message';
}

class CsvParseException implements Exception {
  final String message;
  final int? lineNumber;
  final String? columnName;

  const CsvParseException(this.message, {this.lineNumber, this.columnName});

  @override
  String toString() =>
      'CsvParseException: $message${lineNumber != null ? ' at line $lineNumber' : ''}${columnName != null ? ' in column $columnName' : ''}';
}

class FileException implements Exception {
  final String message;
  final String? filePath;

  const FileException(this.message, [this.filePath]);

  @override
  String toString() =>
      'FileException: $message${filePath != null ? ' ($filePath)' : ''}';
}

class ValidationException implements Exception {
  final String message;
  final String fieldName;

  const ValidationException(this.message, this.fieldName);

  @override
  String toString() => 'ValidationException: $message (field: $fieldName)';
}

class NotificationException implements Exception {
  final String message;

  const NotificationException(this.message);

  @override
  String toString() => 'NotificationException: $message';
}
