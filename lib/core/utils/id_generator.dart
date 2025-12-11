import 'package:uuid/uuid.dart';

/// Utility class for generating unique identifiers
class IdGenerator {
  IdGenerator._();

  static const _uuid = Uuid();

  /// Generates a UUID v4
  static String generate() => _uuid.v4();

  /// Generates a short ID (first 8 characters of UUID)
  static String generateShort() => _uuid.v4().substring(0, 8);

  /// Generates a timestamp-based ID
  static String generateTimeBased() =>
      '${DateTime.now().millisecondsSinceEpoch}_${_uuid.v4().substring(0, 8)}';
}
