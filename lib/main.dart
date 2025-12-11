import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'core/utils/platform_utils.dart';
import 'data/services/database_service.dart';
import 'presentation/app_shell.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/theme/app_theme.dart';

/// Check if running on desktop platform
bool get isDesktop {
  if (kIsWeb) return false;
  return Platform.isWindows || Platform.isLinux || Platform.isMacOS;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize window manager for desktop platforms
  if (isDesktop) {
    await windowManager.ensureInitialized();

    const windowOptions = WindowOptions(
      size: Size(1280, 720),
      minimumSize: Size(800, 600),
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.hidden,
      title: 'LifeOS',
    );

    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  // Initialize database
  await DatabaseService.instance.initialize();

  // Set preferred orientations for mobile
  if (PlatformUtils.isMobile) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const ProviderScope(child: LifeOSApp()));
}

/// Main Application Widget
class LifeOSApp extends ConsumerWidget {
  const LifeOSApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final themeMode = _getThemeMode(settings.themeMode);

    return MaterialApp(
      title: 'LifeOS',
      debugShowCheckedModeBanner: false,

      // Theme configuration
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,

      // Keyboard shortcuts for desktop
      shortcuts: {
        ...WidgetsApp.defaultShortcuts,
        // Add custom shortcuts
        const SingleActivator(LogicalKeyboardKey.keyN, control: true):
            const _NewTaskIntent(),
        const SingleActivator(LogicalKeyboardKey.keyG, control: true):
            const _NewGoalIntent(),
        const SingleActivator(LogicalKeyboardKey.keyI, control: true):
            const _ImportCsvIntent(),
        const SingleActivator(LogicalKeyboardKey.comma, control: true):
            const _OpenSettingsIntent(),
        const SingleActivator(LogicalKeyboardKey.keyB, control: true):
            const _ToggleSidebarIntent(),
      },

      actions: {
        ...WidgetsApp.defaultActions,
        _NewTaskIntent: CallbackAction<_NewTaskIntent>(
          onInvoke: (intent) {
            // TODO: Open new task dialog
            debugPrint('New Task shortcut triggered');
            return null;
          },
        ),
        _NewGoalIntent: CallbackAction<_NewGoalIntent>(
          onInvoke: (intent) {
            // TODO: Open new goal dialog
            debugPrint('New Goal shortcut triggered');
            return null;
          },
        ),
        _ImportCsvIntent: CallbackAction<_ImportCsvIntent>(
          onInvoke: (intent) {
            // TODO: Open CSV import dialog
            debugPrint('Import CSV shortcut triggered');
            return null;
          },
        ),
        _OpenSettingsIntent: CallbackAction<_OpenSettingsIntent>(
          onInvoke: (intent) {
            // TODO: Navigate to settings
            debugPrint('Open Settings shortcut triggered');
            return null;
          },
        ),
        _ToggleSidebarIntent: CallbackAction<_ToggleSidebarIntent>(
          onInvoke: (intent) {
            ref.read(settingsProvider.notifier).toggleSidebar();
            return null;
          },
        ),
      },

      // Main app shell
      home: const AppShell(),
    );
  }

  ThemeMode _getThemeMode(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}

// Intent classes for keyboard shortcuts
class _NewTaskIntent extends Intent {
  const _NewTaskIntent();
}

class _NewGoalIntent extends Intent {
  const _NewGoalIntent();
}

class _ImportCsvIntent extends Intent {
  const _ImportCsvIntent();
}

class _OpenSettingsIntent extends Intent {
  const _OpenSettingsIntent();
}

class _ToggleSidebarIntent extends Intent {
  const _ToggleSidebarIntent();
}
