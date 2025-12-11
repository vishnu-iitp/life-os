import 'package:flutter/services.dart';

/// Haptic feedback utilities
class HapticUtils {
  HapticUtils._();

  /// Light haptic feedback (for checkboxes, toggles)
  static Future<void> lightImpact() async {
    await HapticFeedback.lightImpact();
  }

  /// Medium haptic feedback (for button presses)
  static Future<void> mediumImpact() async {
    await HapticFeedback.mediumImpact();
  }

  /// Heavy haptic feedback (for important actions)
  static Future<void> heavyImpact() async {
    await HapticFeedback.heavyImpact();
  }

  /// Selection click (for selections)
  static Future<void> selectionClick() async {
    await HapticFeedback.selectionClick();
  }

  /// Vibrate (generic vibration)
  static Future<void> vibrate() async {
    await HapticFeedback.vibrate();
  }
}
