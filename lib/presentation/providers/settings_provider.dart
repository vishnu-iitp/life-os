import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';
import '../../data/services/database_service.dart';

/// Provider for the database service
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService.instance;
});

/// Provider for app settings
final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((
  ref,
) {
  return SettingsNotifier(ref.watch(databaseServiceProvider));
});

/// Settings state notifier
class SettingsNotifier extends StateNotifier<AppSettings> {
  final DatabaseService _databaseService;

  SettingsNotifier(this._databaseService) : super(AppSettings.defaults()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    if (!_databaseService.isInitialized) return;
    final settings = await _databaseService.isar.getSettings();
    state = settings;
  }

  Future<void> updateThemeMode(String themeMode) async {
    state = state..themeMode = themeMode;
    state.touch();
    await _databaseService.isar.saveSettings(state);
  }

  Future<void> updateAccentColor(int colorValue) async {
    state = state..accentColor = colorValue;
    state.touch();
    await _databaseService.isar.saveSettings(state);
  }

  Future<void> toggleSidebar() async {
    state = state..sidebarExpanded = !state.sidebarExpanded;
    state.touch();
    await _databaseService.isar.saveSettings(state);
  }

  Future<void> setSidebarExpanded(bool expanded) async {
    state = state..sidebarExpanded = expanded;
    state.touch();
    await _databaseService.isar.saveSettings(state);
  }

  Future<void> updateDailyReminder({
    required bool enabled,
    String? time,
  }) async {
    state = state
      ..dailyReminderEnabled = enabled
      ..dailyReminderTime = time;
    state.touch();
    await _databaseService.isar.saveSettings(state);
  }

  Future<void> updateHapticFeedback(bool enabled) async {
    state = state..enableHapticFeedback = enabled;
    state.touch();
    await _databaseService.isar.saveSettings(state);
  }

  Future<void> updateShowCompletedTasks(bool show) async {
    state = state..showCompletedTasks = show;
    state.touch();
    await _databaseService.isar.saveSettings(state);
  }
}

/// Theme mode provider
final themeModeProvider = Provider<String>((ref) {
  return ref.watch(settingsProvider).themeMode;
});

/// Sidebar expanded provider
final sidebarExpandedProvider = Provider<bool>((ref) {
  return ref.watch(settingsProvider).sidebarExpanded;
});
