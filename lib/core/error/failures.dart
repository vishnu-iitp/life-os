/// Base failure class for error handling
abstract class Failure {
  final String message;
  final String? code;
  final dynamic stackTrace;

  const Failure({required this.message, this.code, this.stackTrace});

  @override
  String toString() => 'Failure(message: $message, code: $code)';
}

/// Database operation failures
class DatabaseFailure extends Failure {
  const DatabaseFailure({required super.message, super.code, super.stackTrace});
}

/// CSV parsing failures
class CsvParseFailure extends Failure {
  final int? lineNumber;
  final String? columnName;

  const CsvParseFailure({
    required super.message,
    super.code,
    super.stackTrace,
    this.lineNumber,
    this.columnName,
  });

  @override
  String toString() =>
      'CsvParseFailure(message: $message, line: $lineNumber, column: $columnName)';
}

/// File operation failures
class FileFailure extends Failure {
  final String? filePath;

  const FileFailure({
    required super.message,
    super.code,
    super.stackTrace,
    this.filePath,
  });
}

/// Validation failures
class ValidationFailure extends Failure {
  final String fieldName;

  const ValidationFailure({
    required super.message,
    required this.fieldName,
    super.code,
    super.stackTrace,
  });
}

/// Network failures (for future cloud sync)
class NetworkFailure extends Failure {
  final int? statusCode;

  const NetworkFailure({
    required super.message,
    super.code,
    super.stackTrace,
    this.statusCode,
  });
}

/// Unknown/unexpected failures
class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'An unexpected error occurred',
    super.code,
    super.stackTrace,
  });
}
