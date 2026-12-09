import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../../core/utils/id_generator.dart';
import 'phase3_integration_helper.dart';
import '../models/battery_record_model.dart';
import '../models/expense_model.dart';
import '../services/storage_service.dart';

class BatteryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<BatteryRecordModel>> getBatteryRecords({
    String? vehicleId,
    String? status,
    String? searchQuery,
  }) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      conditions.add('vehicle_id = ?');
      args.add(vehicleId);
    }

    if (status != null && status.isNotEmpty && status != 'all') {
      conditions.add('status = ?');
      args.add(status);
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add('(brand LIKE ? OR model LIKE ? OR specification LIKE ? OR vendor LIKE ?)');
      args.addAll([q, q, q, q]);
    }

    final maps = await db.query(
      DatabaseTables.batteryRecords,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: "CASE status WHEN 'Installed' THEN 1 WHEN 'Stored' THEN 2 ELSE 3 END, installation_date DESC",
    );

    return maps.map((e) => BatteryRecordModel.fromMap(e)).toList();
  }

  Future<BatteryRecordModel?> getBatteryRecordById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.batteryRecords,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return BatteryRecordModel.fromMap(maps.first);
  }

  Future<String> insertBatteryRecord(BatteryRecordModel record, {bool recordAsExpense = true}) async {
    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      String? createdExpenseId;

      if (recordAsExpense && record.totalCost > 0) {
        final resolvedCatId = await Phase3IntegrationHelper.resolveExpenseCategoryId(
          txn,
          'battery',
          fallbackName: 'Battery',
        );
        createdExpenseId = IdGenerator.generate('exp');
        final expense = ExpenseModel(
          id: createdExpenseId,
          vehicleId: record.vehicleId,
          title: 'Battery: ${record.brand} ${record.model}',
          categoryId: resolvedCatId,
          categoryName: 'Battery - ${record.brand} ${record.model}',
          expenseDate: record.installationDate,
          amount: record.totalCost,
          odometer: record.installationOdometer,
          vendor: record.vendor,
          notes: 'Battery replacement: ${record.batteryType} (${record.specification ?? ''})',
          receiptPath: record.receiptPath,
          createdAt: record.createdAt,
          updatedAt: record.updatedAt,
        );
        await txn.insert(
          DatabaseTables.expenses,
          expense.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      final toInsert = record.copyWith(expenseId: createdExpenseId);
      await txn.insert(
        DatabaseTables.batteryRecords,
        toInsert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Update vehicle odometer if higher
      final vehicleMap = await txn.query(
        DatabaseTables.vehicles,
        columns: ['current_odometer'],
        where: 'id = ?',
        whereArgs: [record.vehicleId],
        limit: 1,
      );
      if (vehicleMap.isNotEmpty) {
        final currentOdo = (vehicleMap.first['current_odometer'] as num).toDouble();
        if (record.installationOdometer > currentOdo) {
          await txn.update(
            DatabaseTables.vehicles,
            {'current_odometer': record.installationOdometer, 'updated_at': DateTime.now().toIso8601String()},
            where: 'id = ?',
            whereArgs: [record.vehicleId],
          );
        }
      }

      return record.id;
    });
  }

  Future<int> updateBatteryRecord(BatteryRecordModel record) async {
    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      if (record.expenseId != null) {
        final expUpdate = {
          'vehicle_id': record.vehicleId,
          'title': 'Battery: ${record.brand} ${record.model}',
          'amount': record.totalCost,
          'expense_date': record.installationDate,
          'odometer': record.installationOdometer,
          'vendor': record.vendor,
          'category_name': 'Battery - ${record.brand} ${record.model}',
          'receipt_path': record.receiptPath,
          'updated_at': DateTime.now().toIso8601String(),
        };
        await txn.update(
          DatabaseTables.expenses,
          expUpdate,
          where: 'id = ?',
          whereArgs: [record.expenseId],
        );
      }

      await Phase3IntegrationHelper.updateVehicleOdometerIfHigher(
        txn,
        record.vehicleId,
        record.installationOdometer,
      );

      return await txn.update(
        DatabaseTables.batteryRecords,
        record.toMap(),
        where: 'id = ?',
        whereArgs: [record.id],
      );
    });
  }

  Future<int> deleteBatteryRecord(String id) async {
    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.batteryRecords,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;

      final expenseId = existing.first['expense_id'] as String?;
      final receiptPath = existing.first['receipt_path'] as String?;

      if (expenseId != null) {
        await txn.delete(DatabaseTables.expenses, where: 'id = ?', whereArgs: [expenseId]);
      }
      if (receiptPath != null && receiptPath.isNotEmpty) {
        await StorageService.deleteFile(receiptPath);
      }

      return await txn.delete(
        DatabaseTables.batteryRecords,
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<void> updateBatteryStatus(String id, String newStatus) async {
    final db = await _dbHelper.database;
    await db.update(
      DatabaseTables.batteryRecords,
      {'status': newStatus, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String, dynamic>> getBatteryAnalytics({String? vehicleId}) async {
    final db = await _dbHelper.database;
    String where = '';
    List<dynamic> args = [];

    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      where = 'WHERE vehicle_id = ?';
      args.add(vehicleId);
    }

    final totalRes = await db.rawQuery(
      'SELECT COUNT(*) as count, COALESCE(SUM(total_cost), 0.0) as total FROM ${DatabaseTables.batteryRecords} $where',
      args,
    );

    final installedRes = await db.query(
      DatabaseTables.batteryRecords,
      where: where.isEmpty ? "status = 'Installed'" : "vehicle_id = ? AND status = 'Installed'",
      whereArgs: args.isNotEmpty ? args : null,
      limit: 1,
    );

    return {
      'totalCount': (totalRes.first['count'] as num?)?.toInt() ?? 0,
      'totalCost': (totalRes.first['total'] as num?)?.toDouble() ?? 0.0,
      'currentBattery': installedRes.isNotEmpty ? BatteryRecordModel.fromMap(installedRes.first) : null,
    };
  }
}
