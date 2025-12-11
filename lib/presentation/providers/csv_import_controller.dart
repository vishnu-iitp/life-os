import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/csv_import_service.dart';
import '../../data/services/database_service.dart';
import 'settings_provider.dart';

/// State for CSV import operations
class CsvImportState {
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;
  final ImportResult? result;

  const CsvImportState({
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
    this.result,
  });

  CsvImportState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? errorMessage,
    ImportResult? result,
  }) {
    return CsvImportState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage,
      result: result,
    );
  }

  factory CsvImportState.initial() => const CsvImportState();
  factory CsvImportState.loading() => const CsvImportState(isLoading: true);
  factory CsvImportState.success(ImportResult result) =>
      CsvImportState(isSuccess: true, result: result);
  factory CsvImportState.error(String message) =>
      CsvImportState(errorMessage: message);
}

/// Result of a successful import
class ImportResult {
  final int goalsCreated;
  final int tasksCreated;
  final int categoriesCreated;
  final List<String> warnings;
  final Duration processingTime;

  const ImportResult({
    required this.goalsCreated,
    required this.tasksCreated,
    required this.categoriesCreated,
    required this.warnings,
    required this.processingTime,
  });

  String get summaryMessage {
    final parts = <String>[];
    if (goalsCreated > 0) {
      parts.add('$goalsCreated goal${goalsCreated == 1 ? '' : 's'}');
    }
    if (tasksCreated > 0) {
      parts.add('$tasksCreated task${tasksCreated == 1 ? '' : 's'}');
    }
    if (categoriesCreated > 0) {
      parts.add(
        '$categoriesCreated categor${categoriesCreated == 1 ? 'y' : 'ies'}',
      );
    }
    if (parts.isEmpty) {
      return 'No new items imported';
    }
    return 'Created ${parts.join(' and ')}';
  }
}

/// Provider for CSV import controller
final csvImportControllerProvider =
    StateNotifierProvider<CsvImportController, CsvImportState>((ref) {
      final dbService = ref.watch(databaseServiceProvider);
      return CsvImportController(dbService);
    });

/// Controller for handling CSV import operations
class CsvImportController extends StateNotifier<CsvImportState> {
  final DatabaseService _databaseService;
  late final CsvImportService _importService;

  CsvImportController(this._databaseService) : super(CsvImportState.initial()) {
    _importService = CsvImportService(databaseService: _databaseService);
  }

  /// Picks a CSV file and imports it
  Future<void> pickAndImportCsv() async {
    try {
      // Reset state
      state = CsvImportState.loading();

      // Open file picker
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        allowMultiple: false,
        dialogTitle: 'Select CSV file to import',
      );

      // User cancelled
      if (result == null || result.files.isEmpty) {
        state = CsvImportState.initial();
        return;
      }

      final file = result.files.first;
      final filePath = file.path;

      if (filePath == null) {
        state = CsvImportState.error('Could not access the selected file');
        return;
      }

      // Import the file
      final stats = await _importService.importFromFile(filePath);

      state = CsvImportState.success(
        ImportResult(
          goalsCreated: stats.goalsCreated,
          tasksCreated: stats.tasksCreated,
          categoriesCreated: stats.categoriesCreated,
          warnings: stats.warnings,
          processingTime: stats.processingTime,
        ),
      );
    } catch (e) {
      state = CsvImportState.error(e.toString());
    }
  }

  /// Resets the state
  void reset() {
    state = CsvImportState.initial();
  }
}
