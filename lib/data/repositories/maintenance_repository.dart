import 'package:sqflite/sqflite.dart';

import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../../core/utils/id_generator.dart';
import 'phase3_integration_helper.dart';
import '../models/expense_model.dart';
import '../models/maintenance_category_model.dart';
import '../models/maintenance_record_model.dart';
import '../services/storage_service.dart';

class MaintenanceRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ==================== CATEGORIES ====================

  Future<List<MaintenanceCategoryModel>> getAllCategories({
    String? searchQuery,
  }) async {
    final db = await _dbHelper.database;
    String? where;
    List<dynamic>? whereArgs;

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      where = 'name LIKE ?';
      whereArgs = ['%${searchQuery.trim()}%'];
    }

    final maps = await db.query(
      DatabaseTables.maintenanceCategories,
      where: where,
      whereArgs: whereArgs,
      orderBy: 'is_custom ASC, name ASC',
    );

    return maps.map((e) => MaintenanceCategoryModel.fromMap(e)).toList();
  }

  Future<int> insertCategory(MaintenanceCategoryModel category) async {
    final db = await _dbHelper.database;
    return await db.insert(
      DatabaseTables.maintenanceCategories,
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> updateCategory(MaintenanceCategoryModel category) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final res = await txn.update(
        DatabaseTables.maintenanceCategories,
        category.toMap(),
        where: 'id = ?',
        whereArgs: [category.id],
      );

      await txn.update(
        DatabaseTables.maintenanceRecords,
        {'category_name': category.name},
        where: 'category_id = ?',
        whereArgs: [category.id],
      );

      return res;
    });
  }

  Future<int> getRecordCountForCategory(String categoryId) async {
    final db = await _dbHelper.database;
    final count = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM ${DatabaseTables.maintenanceRecords} WHERE category_id = ?',
      [categoryId],
    )) ?? 0;
    return count;
  }

  Future<int> deleteCategory(String categoryId) async {
    final db = await _dbHelper.database;
    final count =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM ${DatabaseTables.maintenanceRecords} WHERE category_id = ?',
            [categoryId],
          ),
        ) ??
        0;

    if (count > 0) {
      throw Exception(
        'Cannot delete category: It is associated with $count existing maintenance record(s).',
      );
    }

    return await db.delete(
      DatabaseTables.maintenanceCategories,
      where: 'id = ?',
      whereArgs: [categoryId],
    );
  }

  // ==================== RECORDS ====================

  Future<List<MaintenanceRecordModel>> getMaintenanceRecords({
    String? vehicleId,
    String? categoryId,
    String? providerName,
    String? searchQuery,
    String? startDate,
    String? endDate,
    double? minOdometer,
    double? maxOdometer,
    String?
    sortBy, // 'date_desc', 'date_asc', 'cost_desc', 'cost_asc', 'odometer_desc'
  }) async {
    final db = await _dbHelper.database;
    final List<String> conditions = [];
    final List<dynamic> args = [];

    if (vehicleId != null && vehicleId != 'all') {
      conditions.add('vehicle_id = ?');
      args.add(vehicleId);
    }

    if (categoryId != null && categoryId != 'all') {
      conditions.add('category_id = ?');
      args.add(categoryId);
    }

    if (providerName != null && providerName.trim().isNotEmpty) {
      conditions.add('(provider_name LIKE ? OR garage_name LIKE ?)');
      args.addAll(['%${providerName.trim()}%', '%${providerName.trim()}%']);
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add(
        '(title LIKE ? OR category_name LIKE ? OR description LIKE ? OR parts_replaced LIKE ? OR notes LIKE ?)',
      );
      args.addAll([q, q, q, q, q]);
    }

    if (startDate != null && startDate.isNotEmpty) {
      conditions.add('service_date >= ?');
      args.add(startDate);
    }

    if (endDate != null && endDate.isNotEmpty) {
      conditions.add('service_date <= ?');
      args.add(endDate);
    }

    if (minOdometer != null) {
      conditions.add('odometer >= ?');
      args.add(minOdometer);
    }

    if (maxOdometer != null) {
      conditions.add('odometer <= ?');
      args.add(maxOdometer);
    }

    String orderBy = 'service_date DESC, created_at DESC';
    if (sortBy != null) {
      switch (sortBy) {
        case 'date_asc':
          orderBy = 'service_date ASC';
          break;
        case 'date_desc':
          orderBy = 'service_date DESC';
          break;
        case 'cost_desc':
          orderBy = 'total_cost DESC';
          break;
        case 'cost_asc':
          orderBy = 'total_cost ASC';
          break;
        case 'odometer_desc':
          orderBy = 'odometer DESC';
          break;
        case 'odometer_asc':
          orderBy = 'odometer ASC';
          break;
      }
    }

    final where = conditions.isNotEmpty ? conditions.join(' AND ') : null;
    final maps = await db.query(
      DatabaseTables.maintenanceRecords,
      where: where,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: orderBy,
    );

    return maps.map((e) => MaintenanceRecordModel.fromMap(e)).toList();
  }

  Future<MaintenanceRecordModel?> getMaintenanceRecordById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.maintenanceRecords,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return MaintenanceRecordModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> insertMaintenanceRecord(
    MaintenanceRecordModel record, {
    bool recordAsExpense = true,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? linkedExpenseId;

      if (recordAsExpense) {
        // Create an integrated expense record linked directly
        linkedExpenseId = IdGenerator.generate('exp');
        final exp = ExpenseModel(
          id: linkedExpenseId,
          vehicleId: record.vehicleId,
          title: 'Service: ${record.title}',
          categoryName: 'Maintenance',
          expenseDate: record.serviceDate,
          amount: record.totalCost,
          odometer: record.odometer,
          vendor: record.providerName,
          paymentMethodId: record.paymentMethodId,
          paymentMethodName: record.paymentMethodName,
          receiptPath: record.receiptPath,
          notes: record.notes,
          createdAt: record.createdAt,
          updatedAt: record.updatedAt,
        );
        await txn.insert(
          DatabaseTables.expenses,
          exp.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      final recordToInsert = record.copyWith(expenseId: linkedExpenseId);
      final res = await txn.insert(
        DatabaseTables.maintenanceRecords,
        recordToInsert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Auto-advance vehicle current odometer if higher
      await txn.rawUpdate(
        '''
        UPDATE ${DatabaseTables.vehicles}
        SET ${DatabaseTables.colCurrentOdometer} = ?,
            ${DatabaseTables.colUpdatedAt} = ?
        WHERE ${DatabaseTables.colId} = ? AND ${DatabaseTables.colCurrentOdometer} < ?
      ''',
        [
          record.odometer,
          DateTime.now().toIso8601String(),
          record.vehicleId,
          record.odometer,
        ],
      );

      return res;
    });
  }

  Future<int> updateMaintenanceRecord(MaintenanceRecordModel record) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final res = await txn.update(
        DatabaseTables.maintenanceRecords,
        record.toMap(),
        where: 'id = ?',
        whereArgs: [record.id],
      );

      // Update linked expense if present
      if (record.expenseId != null) {
        await txn.update(
          DatabaseTables.expenses,
          {
            'vehicle_id': record.vehicleId,
            'title': 'Service: ${record.title}',
            'expense_date': record.serviceDate,
            'amount': record.totalCost,
            'odometer': record.odometer,
            'vendor': record.providerName,
            'payment_method_id': record.paymentMethodId,
            'payment_method_name': record.paymentMethodName,
            'receipt_path': record.receiptPath,
            'notes': record.notes,
            'updated_at': DateTime.now().toIso8601String(),
          },
          where: 'id = ?',
          whereArgs: [record.expenseId],
        );
      }

      await Phase3IntegrationHelper.updateVehicleOdometerIfHigher(
        txn,
        record.vehicleId,
        record.odometer,
      );

      return res;
    });
  }

  Future<int> deleteMaintenanceRecord(String id) async {
    final db = await _dbHelper.database;
    final record = await getMaintenanceRecordById(id);
    if (record == null) return 0;

    if (record.receiptPath != null) {
      await StorageService.instance.deleteLocalFile(record.receiptPath);
    }

    return await db.transaction((txn) async {
      if (record.expenseId != null) {
        await txn.delete(
          DatabaseTables.expenses,
          where: 'id = ?',
          whereArgs: [record.expenseId],
        );
      }

      return await txn.delete(
        DatabaseTables.maintenanceRecords,
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<Map<String, dynamic>> getMaintenanceStatistics({
    String? vehicleId,
  }) async {
    final db = await _dbHelper.database;
    String sql =
        '''
      SELECT 
        COUNT(*) as total_services,
        SUM(total_cost) as total_cost,
        SUM(labor_cost) as total_labor,
        SUM(parts_cost) as total_parts,
        AVG(total_cost) as avg_cost
      FROM ${DatabaseTables.maintenanceRecords}
    ''';
    List<dynamic> args = [];
    if (vehicleId != null && vehicleId != 'all') {
      sql += ' WHERE vehicle_id = ?';
      args.add(vehicleId);
    }

    final res = await db.rawQuery(sql, args);
    final row = res.first;

    return {
      'totalServices': (row['total_services'] as num?)?.toInt() ?? 0,
      'totalCost': (row['total_cost'] as num?)?.toDouble() ?? 0.0,
      'totalLabor': (row['total_labor'] as num?)?.toDouble() ?? 0.0,
      'totalParts': (row['total_parts'] as num?)?.toDouble() ?? 0.0,
      'avgCost': (row['avg_cost'] as num?)?.toDouble() ?? 0.0,
    };
  }
}
