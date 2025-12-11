import 'package:flutter/material.dart';

/// Notion-inspired color palette
class AppColors {
  AppColors._();

  // Primary brand colors
  static const Color primary = Color(0xFF2383E2);
  static const Color primaryLight = Color(0xFF5BA3F5);
  static const Color primaryDark = Color(0xFF1A6BC0);

  // Accent colors (for categories and highlights)
  static const Color accentRed = Color(0xFFEB5757);
  static const Color accentOrange = Color(0xFFF2994A);
  static const Color accentYellow = Color(0xFFF2C94C);
  static const Color accentGreen = Color(0xFF27AE60);
  static const Color accentTeal = Color(0xFF00B5AD);
  static const Color accentBlue = Color(0xFF2F80ED);
  static const Color accentPurple = Color(0xFF9B51E0);
  static const Color accentPink = Color(0xFFEB5757);

  // Light theme colors
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFF7F6F3);
  static const Color lightSurfaceVariant = Color(0xFFEDECE9);
  static const Color lightText = Color(0xFF37352F);
  static const Color lightTextSecondary = Color(0xFF6B6B6B);
  static const Color lightTextTertiary = Color(0xFF9B9A97);
  static const Color lightBorder = Color(0xFFE9E9E7);
  static const Color lightDivider = Color(0xFFE9E9E7);
  static const Color lightHover = Color(0xFFF1F1EF);

  // Dark theme colors
  static const Color darkBackground = Color(0xFF191919);
  static const Color darkSurface = Color(0xFF202020);
  static const Color darkSurfaceVariant = Color(0xFF2F2F2F);
  static const Color darkText = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFABABAB);
  static const Color darkTextTertiary = Color(0xFF6B6B6B);
  static const Color darkBorder = Color(0xFF373737);
  static const Color darkDivider = Color(0xFF373737);
  static const Color darkHover = Color(0xFF2C2C2C);

  // Semantic colors
  static const Color success = Color(0xFF27AE60);
  static const Color warning = Color(0xFFF2994A);
  static const Color error = Color(0xFFEB5757);
  static const Color info = Color(0xFF2F80ED);

  // Priority colors
  static const Color priorityLow = Color(0xFF9B9A97);
  static const Color priorityMedium = Color(0xFF2F80ED);
  static const Color priorityHigh = Color(0xFFF2994A);
  static const Color priorityCritical = Color(0xFFEB5757);

  /// Returns color for priority level
  static Color getPriorityColor(int priority) {
    switch (priority) {
      case 0:
        return priorityLow;
      case 1:
        return priorityMedium;
      case 2:
        return priorityHigh;
      case 3:
        return priorityCritical;
      default:
        return priorityMedium;
    }
  }

  /// Returns Color from hex int value
  static Color fromValue(int value) => Color(value);

  /// Category color palette
  static const List<Color> categoryColors = [
    Color(0xFF6366F1), // Indigo
    Color(0xFF10B981), // Emerald
    Color(0xFFEF4444), // Red
    Color(0xFF3B82F6), // Blue
    Color(0xFFF59E0B), // Amber
    Color(0xFF8B5CF6), // Violet
    Color(0xFFEC4899), // Pink
    Color(0xFF14B8A6), // Teal
    Color(0xFF6B7280), // Gray
    Color(0xFF78716C), // Stone
  ];
}
