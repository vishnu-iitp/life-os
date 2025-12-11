import 'dart:io';
import 'package:csv/csv.dart';

import '../../core/constants/app_constants.dart';
import '../../core/error/exceptions.dart';
import '../../core/extensions/string_extensions.dart';
import '../dto/csv_dto.dart';

/// Service for parsing CSV files and extracting goal/task data
class CsvParserService {
  /// Column name aliases for flexible CSV parsing
  static const Map<String, List<String>> _columnAliases = {
    'category': ['category', 'cat', 'type', 'group', 'area', 'domain'],
    'goal': ['goal', 'title', 'name', 'objective', 'target'],
    'frequency': ['frequency', 'freq', 'repeat', 'recurrence', 'schedule'],
    'deadline': [
      'deadline',
      'due',
      'due_date',
      'duedate',
      'end_date',
      'enddate',
      'by',
    ],
    'subtasks': ['subtasks', 'tasks', 'sub_tasks', 'items', 'steps', 'actions'],
    'priority': ['priority', 'prio', 'importance', 'urgent'],
    'description': ['description', 'desc', 'details', 'notes', 'info'],
    'target_value': ['target_value', 'target', 'value', 'amount', 'quantity'],
    'target_unit': ['target_unit', 'unit', 'measure', 'measurement'],
  };

  /// Parses a CSV file and returns structured goal data
  Future<CsvParseResult> parseFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw FileException('File not found', filePath);
      }

      final contents = await file.readAsString();
      return parseString(contents);
    } catch (e) {
      if (e is CsvParseException || e is FileException) rethrow;
      throw CsvParseException('Failed to read file: $e');
    }
  }

  /// Parses CSV content from a string
  CsvParseResult parseString(String csvContent) {
    if (csvContent.trim().isEmpty) {
      return const CsvParseResult(
        goals: [],
        errors: ['CSV content is empty'],
        totalRows: 0,
        successfulRows: 0,
        skippedRows: 0,
      );
    }

    try {
      // Parse CSV with flexible settings
      const converter = CsvToListConverter(
        eol: '\n',
        shouldParseNumbers: false,
        allowInvalid: true,
      );

      final rows = converter.convert(csvContent);

      if (rows.isEmpty) {
        return const CsvParseResult(
          goals: [],
          errors: ['No data found in CSV'],
          totalRows: 0,
          successfulRows: 0,
          skippedRows: 0,
        );
      }

      // Extract and normalize headers
      final headers = _normalizeHeaders(
        rows.first.map((e) => e.toString()).toList(),
      );
      final columnMap = _mapColumns(headers);

      // Validate required columns
      final missingColumns = _validateRequiredColumns(columnMap);
      if (missingColumns.isNotEmpty) {
        return CsvParseResult(
          goals: [],
          errors: ['Missing required columns: ${missingColumns.join(', ')}'],
          totalRows: rows.length - 1,
          successfulRows: 0,
          skippedRows: rows.length - 1,
        );
      }

      // Parse data rows
      final goals = <CsvGoalDto>[];
      final warnings = <String>[];
      final errors = <String>[];
      int skippedRows = 0;

      for (int i = 1; i < rows.length; i++) {
        final row = rows[i].map((e) => e.toString()).toList();

        // Skip empty rows
        if (row.every((cell) => cell.trim().isEmpty)) {
          skippedRows++;
          continue;
        }

        try {
          final dto = _parseRow(row, columnMap, headers, i + 1);
          if (dto != null) {
            goals.add(dto);
          } else {
            skippedRows++;
            warnings.add('Row ${i + 1}: Skipped due to empty required fields');
          }
        } catch (e) {
          skippedRows++;
          errors.add('Row ${i + 1}: $e');
        }
      }

      return CsvParseResult(
        goals: goals,
        warnings: warnings,
        errors: errors,
        totalRows: rows.length - 1,
        successfulRows: goals.length,
        skippedRows: skippedRows,
      );
    } catch (e) {
      throw CsvParseException('Failed to parse CSV: $e');
    }
  }

  /// Normalizes header names to lowercase with underscores
  List<String> _normalizeHeaders(List<String> headers) {
    return headers.map((h) {
      return h
          .trim()
          .toLowerCase()
          .replaceAll(RegExp(r'\s+'), '_')
          .replaceAll(RegExp(r'[^a-z0-9_]'), '');
    }).toList();
  }

  /// Maps normalized headers to their semantic meaning
  Map<String, int> _mapColumns(List<String> headers) {
    final columnMap = <String, int>{};

    for (final entry in _columnAliases.entries) {
      final semanticName = entry.key;
      final aliases = entry.value;

      for (int i = 0; i < headers.length; i++) {
        final header = headers[i];
        if (aliases.contains(header)) {
          columnMap[semanticName] = i;
          break;
        }
      }
    }

    return columnMap;
  }

  /// Validates that required columns are present
  List<String> _validateRequiredColumns(Map<String, int> columnMap) {
    const requiredColumns = ['category', 'goal', 'frequency'];
    return requiredColumns.where((col) => !columnMap.containsKey(col)).toList();
  }

  /// Parses a single row into a CsvGoalDto
  CsvGoalDto? _parseRow(
    List<String> row,
    Map<String, int> columnMap,
    List<String> headers,
    int rowNumber,
  ) {
    // Helper to safely get cell value
    String? getCell(String column) {
      final index = columnMap[column];
      if (index == null || index >= row.length) return null;
      final value = row[index].trim();
      return value.isEmpty ? null : value;
    }

    // Get required fields
    final category = getCell('category');
    final goal = getCell('goal');
    final frequency = getCell('frequency');

    // Skip if required fields are missing
    if (category == null || goal == null || frequency == null) {
      return null;
    }

    // Parse subtasks (comma or semicolon separated)
    final subtasksRaw = getCell('subtasks') ?? '';
    final subtasks = subtasksRaw
        .split(RegExp(r'[,;]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    // Collect extra fields not in standard columns
    final extraFields = <String, String>{};
    for (int i = 0; i < row.length && i < headers.length; i++) {
      final header = headers[i];
      if (!_columnAliases.values.any((aliases) => aliases.contains(header))) {
        final value = row[i].trim();
        if (value.isNotEmpty) {
          extraFields[header] = value;
        }
      }
    }

    return CsvGoalDto(
      category: category.titleCase,
      goal: goal,
      frequency: _normalizeFrequency(frequency),
      deadline: getCell('deadline'),
      subtasks: subtasks,
      priority: getCell('priority'),
      description: getCell('description'),
      targetValue: getCell('target_value'),
      targetUnit: getCell('target_unit'),
      extraFields: extraFields,
    );
  }

  /// Normalizes frequency string to standard format
  String _normalizeFrequency(String frequency) {
    final lower = frequency.toLowerCase().trim();

    if (lower.contains('daily') || lower == 'd' || lower == 'day') {
      return AppConstants.frequencyDaily;
    }
    if (lower.contains('weekly') || lower == 'w' || lower == 'week') {
      return AppConstants.frequencyWeekly;
    }
    if (lower.contains('monthly') || lower == 'm' || lower == 'month') {
      return AppConstants.frequencyMonthly;
    }
    if (lower.contains('once') || lower == 'o' || lower == 'one-time') {
      return AppConstants.frequencyOnce;
    }

    return AppConstants.frequencyOnce;
  }

  /// Generates a sample CSV template
  static String generateTemplate() {
    const headers = [
      'Category',
      'Goal',
      'Frequency',
      'Deadline',
      'Subtasks',
      'Priority',
      'Description',
      'Target_Value',
      'Target_Unit',
    ];

    const sampleRows = [
      [
        'Studies',
        'Complete Flutter Course',
        'Daily',
        '2024-03-01',
        'Watch lectures; Complete exercises; Build project',
        'High',
        'Master Flutter development',
        '100',
        'hours',
      ],
      [
        'Health',
        'Morning Run',
        'Daily',
        '',
        'Warm up; Run 5km; Cool down',
        'Medium',
        'Build cardio endurance',
        '5',
        'km',
      ],
      [
        'Work',
        'Launch MVP',
        'Once',
        '2024-02-15',
        'Finalize features; Test; Deploy',
        'Critical',
        'Ship the first version',
        '',
        '',
      ],
    ];

    final buffer = StringBuffer();
    buffer.writeln(headers.join(','));
    for (final row in sampleRows) {
      buffer.writeln(
        row
            .map((cell) {
              // Quote cells containing commas or semicolons
              if (cell.contains(',') || cell.contains(';')) {
                return '"$cell"';
              }
              return cell;
            })
            .join(','),
      );
    }

    return buffer.toString();
  }
}
