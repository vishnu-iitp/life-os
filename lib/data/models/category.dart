import 'package:isar/isar.dart';

part 'category.g.dart';

/// Category collection for organizing goals and tasks
@collection
class Category {
  Id id = Isar.autoIncrement;

  /// Unique identifier for sync and references
  @Index(unique: true)
  late String uuid;

  /// Category name (e.g., "Studies", "Sports", "Health")
  @Index()
  late String name;

  /// Emoji icon for the category
  late String emoji;

  /// Color value as integer (0xFFRRGGBB format)
  late int colorValue;

  /// Optional description
  String? description;

  /// Display order for sorting
  late int sortOrder;

  /// Whether this is a system default category
  late bool isDefault;

  /// Whether the category is archived
  late bool isArchived;

  /// Creation timestamp
  late DateTime createdAt;

  /// Last update timestamp
  late DateTime updatedAt;

  Category() {
    createdAt = DateTime.now();
    updatedAt = DateTime.now();
    sortOrder = 0;
    isDefault = false;
    isArchived = false;
    emoji = '📌';
    colorValue = 0xFF6366F1;
  }

  /// Creates a new category with required fields
  factory Category.create({
    required String uuid,
    required String name,
    String emoji = '📌',
    int colorValue = 0xFF6366F1,
    String? description,
    int sortOrder = 0,
    bool isDefault = false,
  }) {
    return Category()
      ..uuid = uuid
      ..name = name
      ..emoji = emoji
      ..colorValue = colorValue
      ..description = description
      ..sortOrder = sortOrder
      ..isDefault = isDefault;
  }

  /// Updates the timestamp
  void touch() {
    updatedAt = DateTime.now();
  }

  @override
  String toString() => 'Category(id: $id, name: $name, emoji: $emoji)';
}
