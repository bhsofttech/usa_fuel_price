import 'package:sqflite/sqflite.dart';

import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../../core/utils/id_generator.dart';
import 'phase3_integration_helper.dart';
import '../models/expense_model.dart';
import '../models/repair_category_model.dart';
import '../models/repair_record_model.dart';
import '../services/storage_service.dart';

class RepairRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ==================== CATEGORIES ====================

  Future<List<RepairCategoryModel>> getAllCategories({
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
      DatabaseTables.repairCategories,
      where: where,
      whereArgs: whereArgs,
      orderBy: 'is_custom ASC, name ASC',
    );

    return maps.map((e) => RepairCategoryModel.fromMap(e)).toList();
  }

  Future<int> insertCategory(RepairCategoryModel category) async {
    final db = await _dbHelper.database;
    return await db.insert(
      DatabaseTables.repairCategories,
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> updateCategory(RepairCategoryModel category) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final res = await txn.update(
        DatabaseTables.repairCategories,
        category.toMap(),
        where: 'id = ?',
        whereArgs: [category.id],
      );

      await txn.update(
        DatabaseTables.repairRecords,
        {'category_name': category.name},
        where: 'category_id = ?',
        whereArgs: [category.id],
      );

      return res;
    });
  }

  Future<int> deleteCategory(String id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseTables.repairCategories,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> getRecordCountForCategory(String categoryId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseTables.repairRecords} WHERE category_id = ?',
      [categoryId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ==================== REPAIR RECORDS ====================

  Future<List<RepairRecordModel>> getRepairRecords({
    String? vehicleId,
    String? categoryId,
    String? shopName,
    String? status,
    String? searchQuery,
    String? startDate,
    String? endDate,
    String sortBy = 'date_desc',
  }) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      conditions.add('vehicle_id = ?');
      args.add(vehicleId);
    }

    if (categoryId != null && categoryId.isNotEmpty && categoryId != 'all') {
      conditions.add('category_id = ?');
      args.add(categoryId);
    }

    if (shopName != null && shopName.isNotEmpty) {
      conditions.add('repair_shop LIKE ?');
      args.add('%$shopName%');
    }

    if (status != null && status.isNotEmpty && status != 'all') {
      conditions.add('repair_status = ?');
      args.add(status);
    }

    if (startDate != null && startDate.isNotEmpty) {
      conditions.add('repair_date >= ?');
      args.add(startDate);
    }

    if (endDate != null && endDate.isNotEmpty) {
      conditions.add('repair_date <= ?');
      args.add(endDate);
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add(
        '(title LIKE ? OR description LIKE ? OR parts_replaced LIKE ? OR repair_shop LIKE ?)',
      );
      args.addAll([q, q, q, q]);
    }

    String orderBy;
    switch (sortBy) {
      case 'date_asc':
        orderBy = 'repair_date ASC';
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
      case 'date_desc':
      default:
        orderBy = 'repair_date DESC, created_at DESC';
    }

    final maps = await db.query(
      DatabaseTables.repairRecords,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: orderBy,
    );

    return maps.map((e) => RepairRecordModel.fromMap(e)).toList();
  }

  Future<RepairRecordModel?> getRepairRecordById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.repairRecords,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return RepairRecordModel.fromMap(maps.first);
  }

  Future<String> insertRepairRecord(
    RepairRecordModel record, {
    bool recordAsExpense = true,
  }) async {
    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      String? createdExpenseId;

      if (recordAsExpense && record.totalCost > 0) {
        final resolvedCatId = await Phase3IntegrationHelper.resolveExpenseCategoryId(
          txn,
          'repairs',
          fallbackName: 'Repairs',
        );
        createdExpenseId = IdGenerator.generate('exp');
        final expense = ExpenseModel(
          id: createdExpenseId,
          vehicleId: record.vehicleId,
          title: 'Repair: ${record.title}',
          categoryId: resolvedCatId,
          categoryName: 'Repairs - ${record.categoryName}',
          amount: record.totalCost,
          expenseDate: record.repairDate,
          odometer: record.odometer,
          vendor: record.repairShop,
          paymentMethodId: record.paymentMethodId,
          paymentMethodName: record.paymentMethodName,
          notes:
              'Auto-recorded from repair: ${record.title} (${record.repairShop})',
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

      final recordToInsert = record.copyWith(expenseId: createdExpenseId);
      await txn.insert(
        DatabaseTables.repairRecords,
        recordToInsert.toMap(),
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
        final currentOdo = (vehicleMap.first['current_odometer'] as num)
            .toDouble();
        if (record.odometer > currentOdo) {
          await txn.update(
            DatabaseTables.vehicles,
            {
              'current_odometer': record.odometer,
              'updated_at': DateTime.now().toIso8601String(),
            },
            where: 'id = ?',
            whereArgs: [record.vehicleId],
          );
        }
      }

      return record.id;
    });
  }

  Future<int> updateRepairRecord(RepairRecordModel record) async {
    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      if (record.expenseId != null) {
        final expUpdate = {
          'vehicle_id': record.vehicleId,
          'title': 'Repair: ${record.title}',
          'amount': record.totalCost,
          'expense_date': record.repairDate,
          'odometer': record.odometer,
          'vendor': record.repairShop,
          'category_name': 'Repairs - ${record.categoryName}',
          'payment_method_id': record.paymentMethodId,
          'payment_method_name': record.paymentMethodName,
          'receipt_path': record.receiptPath,
          'notes':
              'Auto-recorded from repair: ${record.title} (${record.repairShop})',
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
        record.odometer,
      );

      final res = await txn.update(
        DatabaseTables.repairRecords,
        record.toMap(),
        where: 'id = ?',
        whereArgs: [record.id],
      );

      // Check odometer
      final vehicleMap = await txn.query(
        DatabaseTables.vehicles,
        columns: ['current_odometer'],
        where: 'id = ?',
        whereArgs: [record.vehicleId],
        limit: 1,
      );
      if (vehicleMap.isNotEmpty) {
        final currentOdo = (vehicleMap.first['current_odometer'] as num)
            .toDouble();
        if (record.odometer > currentOdo) {
          await txn.update(
            DatabaseTables.vehicles,
            {
              'current_odometer': record.odometer,
              'updated_at': DateTime.now().toIso8601String(),
            },
            where: 'id = ?',
            whereArgs: [record.vehicleId],
          );
        }
      }

      return res;
    });
  }

  Future<int> deleteRepairRecord(String id) async {
    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.repairRecords,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;

      final expenseId = existing.first['expense_id'] as String?;
      final receiptPath = existing.first['receipt_path'] as String?;

      if (expenseId != null) {
        await txn.delete(
          DatabaseTables.expenses,
          where: 'id = ?',
          whereArgs: [expenseId],
        );
      }

      if (receiptPath != null && receiptPath.isNotEmpty) {
        await StorageService.deleteFile(receiptPath);
      }

      return await txn.delete(
        DatabaseTables.repairRecords,
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  // ==================== REPEATED REPAIR ANALYSIS ====================

  Future<List<Map<String, dynamic>>> getRepeatedRepairs({
    String? vehicleId,
  }) async {
    final db = await _dbHelper.database;
    String whereClause = '';
    List<dynamic> args = [];

    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      whereClause = 'WHERE vehicle_id = ?';
      args.add(vehicleId);
    }

    final query =
        '''
      SELECT 
        category_name,
        COUNT(*) as repair_count,
        SUM(total_cost) as total_spent,
        MIN(repair_date) as first_repair_date,
        MAX(repair_date) as latest_repair_date,
        MIN(odometer) as first_odometer,
        MAX(odometer) as latest_odometer
      FROM ${DatabaseTables.repairRecords}
      $whereClause
      GROUP BY category_name
      HAVING COUNT(*) > 1
      ORDER BY repair_count DESC, total_spent DESC
    ''';

    final results = await db.rawQuery(query, args);
    final repeatedList = <Map<String, dynamic>>[];

    for (final row in results) {
      final catName = row['category_name'] as String;
      final recordArgs = [catName];
      String vClause = '';
      if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
        vClause = 'AND vehicle_id = ?';
        recordArgs.add(vehicleId);
      }

      final records = await db.query(
        DatabaseTables.repairRecords,
        where: 'category_name = ? $vClause',
        whereArgs: recordArgs,
        orderBy: 'repair_date ASC',
      );

      repeatedList.add({
        'category_name': catName,
        'repair_count': row['repair_count'] as int,
        'total_spent': (row['total_spent'] as num).toDouble(),
        'first_repair_date': row['first_repair_date'] as String,
        'latest_repair_date': row['latest_repair_date'] as String,
        'first_odometer': (row['first_odometer'] as num).toDouble(),
        'latest_odometer': (row['latest_odometer'] as num).toDouble(),
        'records': records.map((e) => RepairRecordModel.fromMap(e)).toList(),
      });
    }

    return repeatedList;
  }

  // ==================== STATISTICS ====================

  Future<Map<String, dynamic>> getRepairStatistics({String? vehicleId}) async {
    final db = await _dbHelper.database;
    String where = '';
    List<dynamic> args = [];

    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      where = 'WHERE vehicle_id = ?';
      args.add(vehicleId);
    }

    final totalQuery =
        '''
      SELECT 
        COUNT(*) as total_count,
        COALESCE(SUM(total_cost), 0.0) as total_cost,
        COALESCE(SUM(labor_cost), 0.0) as total_labor,
        COALESCE(SUM(parts_cost), 0.0) as total_parts,
        COALESCE(SUM(additional_cost), 0.0) as total_additional,
        COALESCE(AVG(total_cost), 0.0) as avg_cost
      FROM ${DatabaseTables.repairRecords}
      $where
    ''';
    final totalRes = await db.rawQuery(totalQuery, args);
    final stats = totalRes.first;

    // Monthly summary for current year
    final currentYear = DateTime.now().year.toString();
    final yearWhere = where.isEmpty
        ? "WHERE repair_date LIKE '$currentYear%'"
        : "$where AND repair_date LIKE '$currentYear%'";

    final monthlyQuery =
        '''
      SELECT 
        SUBSTR(repair_date, 1, 7) as month,
        COUNT(*) as count,
        SUM(total_cost) as total
      FROM ${DatabaseTables.repairRecords}
      $yearWhere
      GROUP BY month
      ORDER BY month ASC
    ''';
    final monthlyRes = await db.rawQuery(monthlyQuery, args);

    // Category breakdown
    final catQuery =
        '''
      SELECT 
        category_name,
        COUNT(*) as count,
        SUM(total_cost) as total
      FROM ${DatabaseTables.repairRecords}
      $where
      GROUP BY category_name
      ORDER BY total DESC
    ''';
    final catRes = await db.rawQuery(catQuery, args);

    return {
      'totalCount': stats['total_count'] as int? ?? 0,
      'totalCost': (stats['total_cost'] as num?)?.toDouble() ?? 0.0,
      'totalLabor': (stats['total_labor'] as num?)?.toDouble() ?? 0.0,
      'totalParts': (stats['total_parts'] as num?)?.toDouble() ?? 0.0,
      'totalAdditional': (stats['total_additional'] as num?)?.toDouble() ?? 0.0,
      'avgCost': (stats['avg_cost'] as num?)?.toDouble() ?? 0.0,
      'monthlySummary': monthlyRes,
      'categoryBreakdown': catRes,
    };
  }
}
