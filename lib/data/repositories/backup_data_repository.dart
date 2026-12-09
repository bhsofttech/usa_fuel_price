import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../../core/utils/id_generator.dart';
import '../models/backup_model.dart';
import '../models/expense_model.dart';
import '../services/report_export_service.dart';

class BackupDataRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<Directory> _getBackupDir() async {
    final docDir = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docDir.path, 'backups'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<List<BackupHistoryModel>> getBackupHistory() async {
    final db = await _dbHelper.database;
    final maps = await db.query(DatabaseTables.backupHistory, orderBy: 'created_at DESC');
    return maps.map((e) => BackupHistoryModel.fromMap(e)).toList();
  }

  Future<List<ImportHistoryModel>> getImportHistory() async {
    final db = await _dbHelper.database;
    final maps = await db.query(DatabaseTables.importHistory, orderBy: 'created_at DESC');
    return maps.map((e) => ImportHistoryModel.fromMap(e)).toList();
  }

  Future<BackupHistoryModel> createBackup({String backupType = 'Manual'}) async {
    final db = await _dbHelper.database;
    final dbPath = await _dbHelper.getDatabaseFilePath();
    final backupDir = await _getBackupDir();

    final ts = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'car_exp_backup_${backupType.toLowerCase()}_$ts.db';
    final targetPath = p.join(backupDir.path, fileName);

    // Flush WAL if any & copy database file
    final sourceFile = File(dbPath);
    if (!await sourceFile.exists()) {
      throw Exception('Database file not found.');
    }
    await sourceFile.copy(targetPath);
    final size = await File(targetPath).length();

    final vCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseTables.vehicles}')) ?? 0;
    final eCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseTables.expenses}')) ?? 0;
    final fCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseTables.fuelRecords}')) ?? 0;

    final record = BackupHistoryModel(
      id: IdGenerator.generate('bkp'),
      fileName: fileName,
      filePath: targetPath,
      fileSizeBytes: size,
      recordCount: vCount + eCount + fCount,
      backupType: backupType,
      createdAt: DateTime.now().toIso8601String(),
    );

    await db.insert(DatabaseTables.backupHistory, record.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    return record;
  }

  Future<void> restoreBackup(String backupFilePath) async {
    final backupFile = File(backupFilePath);
    if (!await backupFile.exists()) {
      throw Exception('Backup file does not exist on device.');
    }

    // Validate SQLite magic header ("SQLite format 3\0")
    final bytes = await backupFile.openRead(0, 16).first;
    final header = String.fromCharCodes(bytes.take(15));
    if (header != 'SQLite format 3') {
      throw Exception('Invalid backup file: not a valid SQLite database.');
    }

    // Create a safety backup before replacing current DB
    final safetyBackup = await createBackup(backupType: 'Safety');

    final dbPath = await _dbHelper.getDatabaseFilePath();
    await _dbHelper.close();
    await _deleteSqliteSidecars(dbPath);
    await backupFile.copy(dbPath);

    // Reopen & verify integrity; roll back to safety backup if verification fails
    try {
      final reopened = await _dbHelper.database;
      final integrity = await reopened.rawQuery('PRAGMA integrity_check');
      if (integrity.isEmpty || integrity.first.values.first != 'ok') {
        throw Exception('Restored database failed integrity check.');
      }
    } catch (e) {
      await _dbHelper.close();
      await _deleteSqliteSidecars(dbPath);
      final safetyFile = File(safetyBackup.filePath);
      if (await safetyFile.exists()) {
        await safetyFile.copy(dbPath);
        await _dbHelper.database;
      }
      throw Exception('Restore failed integrity verification and was rolled back: $e');
    }
  }

  Future<void> _deleteSqliteSidecars(String dbPath) async {
    for (final suffix in const ['-wal', '-shm', '-journal']) {
      final sidecar = File('$dbPath$suffix');
      if (await sidecar.exists()) {
        await sidecar.delete();
      }
    }
  }

  Future<int> deleteBackup(BackupHistoryModel backup) async {
    final db = await _dbHelper.database;
    final file = File(backup.filePath);
    if (await file.exists()) {
      await file.delete();
    }
    return await db.delete(DatabaseTables.backupHistory, where: 'id = ?', whereArgs: [backup.id]);
  }

  /// Exports any table as a local CSV file.
  Future<String> exportTableCsv(String tableName) async {
    final db = await _dbHelper.database;
    final rows = await db.query(tableName);
    if (rows.isEmpty) {
      return ReportExportService.exportCsv(
        fileNamePrefix: 'export_$tableName',
        headers: ['Message'],
        rows: [
          ['No records found in $tableName']
        ],
      );
    }
    final headers = rows.first.keys.toList();
    final data = rows.map((r) => headers.map((h) => '${r[h] ?? ''}').toList()).toList();
    return ReportExportService.exportCsv(
      fileNamePrefix: 'export_$tableName',
      headers: headers,
      rows: data,
    );
  }

  /// Imports Expenses from a CSV file with validation, duplicate detection, and transaction safety.
  Future<ImportHistoryModel> importExpensesFromCsv(String csvPath) async {
    final file = File(csvPath);
    if (!await file.exists()) {
      throw Exception('CSV file not found.');
    }
    final rawContent = await file.readAsString();
    final rows = _parseCsvRecords(rawContent);
    if (rows.length < 2) {
      throw Exception('CSV file has no data rows.');
    }

    final headers = rows.first
        .map((h) => h.replaceFirst('\uFEFF', '').trim().toLowerCase())
        .toList();
    final titleIdx = headers.indexOf('title');
    final dateIdx = headers.indexOf('expense_date');
    final amtIdx = headers.indexOf('amount');
    final vehIdx = headers.indexOf('vehicle_id');
    final catIdx = headers.indexOf('category_name');

    if (titleIdx == -1 || dateIdx == -1 || amtIdx == -1 || vehIdx == -1) {
      throw Exception('Missing required CSV columns: vehicle_id, title, expense_date, amount');
    }

    final db = await _dbHelper.database;
    int imported = 0;
    int skipped = 0;
    final maxRequiredIdx = [vehIdx, titleIdx, dateIdx, amtIdx].reduce((a, b) => a > b ? a : b);

    await db.transaction((txn) async {
      final vehicleRows = await txn.query(DatabaseTables.vehicles, columns: ['id']);
      final validVehicleIds = vehicleRows.map((r) => r['id'] as String).toSet();

      for (int i = 1; i < rows.length; i++) {
        final cols = rows[i].map((c) => c.trim()).toList();
        if (cols.every((c) => c.isEmpty)) continue;
        if (cols.length <= maxRequiredIdx) {
          skipped++;
          continue;
        }
        final vId = cols[vehIdx];
        final title = cols[titleIdx];
        final date = cols[dateIdx];
        final amt = double.tryParse(cols[amtIdx]);
        final cat = (catIdx != -1 && cols.length > catIdx && cols[catIdx].isNotEmpty) ? cols[catIdx] : 'Other';

        if (vId.isEmpty || !validVehicleIds.contains(vId) || title.isEmpty || amt == null || amt < 0) {
          skipped++;
          continue;
        }

        // Duplicate detection
        final existing = await txn.query(
          DatabaseTables.expenses,
          where: 'vehicle_id = ? AND title = ? AND expense_date = ? AND amount = ?',
          whereArgs: [vId, title, date, amt],
          limit: 1,
        );
        if (existing.isNotEmpty) {
          skipped++;
          continue;
        }

        final now = DateTime.now().toIso8601String();
        final model = ExpenseModel(
          id: IdGenerator.generate('exp'),
          vehicleId: vId,
          title: title,
          categoryName: cat,
          expenseDate: date,
          amount: amt,
          createdAt: now,
          updatedAt: now,
        );
        await txn.insert(DatabaseTables.expenses, model.toMap());
        imported++;
      }
    });

    final record = ImportHistoryModel(
      id: IdGenerator.generate('imp'),
      fileName: p.basename(csvPath),
      targetModule: 'Expenses',
      importedCount: imported,
      skippedCount: skipped,
      createdAt: DateTime.now().toIso8601String(),
    );
    await db.insert(DatabaseTables.importHistory, record.toMap());
    return record;
  }

  Future<Map<String, dynamic>> getDatabaseInfo() async {
    final db = await _dbHelper.database;
    final dbPath = await _dbHelper.getDatabaseFilePath();
    final dbFile = File(dbPath);
    final dbBytes = await dbFile.exists() ? await dbFile.length() : 0;

    final docDir = await getApplicationDocumentsDirectory();
    int mediaBytes = 0;
    final mediaDir = Directory(p.join(docDir.path, 'media'));
    if (await mediaDir.exists()) {
      await for (final entity in mediaDir.list(recursive: true)) {
        if (entity is File) mediaBytes += await entity.length();
      }
    }

    int backupBytes = 0;
    final bkpDir = await _getBackupDir();
    if (await bkpDir.exists()) {
      await for (final entity in bkpDir.list(recursive: true)) {
        if (entity is File) backupBytes += await entity.length();
      }
    }

    final integrityRes = await db.rawQuery('PRAGMA integrity_check');
    final integrityOk = integrityRes.isNotEmpty && integrityRes.first.values.first == 'ok';

    final vehCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseTables.vehicles}')) ?? 0;
    final expCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseTables.expenses}')) ?? 0;
    final fuelCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseTables.fuelRecords}')) ?? 0;

    return {
      'dbSizeBytes': dbBytes,
      'mediaSizeBytes': mediaBytes,
      'backupSizeBytes': backupBytes,
      'integrityOk': integrityOk,
      'totalCoreRecords': vehCount + expCount + fuelCount,
    };
  }

  /// Lists locally saved CSV export files, newest first.
  Future<List<File>> listExportCsvFiles() async {
    final docDir = await getApplicationDocumentsDirectory();
    final exportDir = Directory(p.join(docDir.path, 'exports'));
    if (!await exportDir.exists()) return [];

    final filesWithDates = <({File file, DateTime modified})>[];
    await for (final entity in exportDir.list()) {
      if (entity is File && entity.path.toLowerCase().endsWith('.csv')) {
        final stat = await entity.stat();
        filesWithDates.add((file: entity, modified: stat.modified));
      }
    }
    filesWithDates.sort((a, b) => b.modified.compareTo(a.modified));
    return filesWithDates.map((e) => e.file).toList();
  }

  List<List<String>> _parseCsvRecords(String content) {
    final records = <List<String>>[];
    var currentRow = <String>[];
    var field = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < content.length; i++) {
      final char = content[i];
      if (inQuotes) {
        if (char == '"') {
          if (i + 1 < content.length && content[i + 1] == '"') {
            field.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          field.write(char);
        }
      } else {
        if (char == '"') {
          inQuotes = true;
        } else if (char == ',') {
          currentRow.add(field.toString());
          field = StringBuffer();
        } else if (char == '\r' || char == '\n') {
          if (char == '\r' && i + 1 < content.length && content[i + 1] == '\n') {
            i++;
          }
          currentRow.add(field.toString());
          field = StringBuffer();
          if (currentRow.any((cell) => cell.trim().isNotEmpty)) {
            records.add(currentRow);
          }
          currentRow = <String>[];
        } else {
          field.write(char);
        }
      }
    }

    if (field.isNotEmpty || currentRow.isNotEmpty) {
      currentRow.add(field.toString());
      if (currentRow.any((cell) => cell.trim().isNotEmpty)) {
        records.add(currentRow);
      }
    }
    return records;
  }
}
