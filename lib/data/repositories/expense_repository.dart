import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/expense_model.dart';
import '../services/storage_service.dart';

class ExpenseRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<ExpenseModel>> getExpenses({
    String? vehicleId,
    String? searchQuery,
    String? categoryId,
    String? paymentMethodId,
    String? vendor,
    String? startDate,
    String? endDate,
    String? sortBy, // 'date_desc', 'date_asc', 'amount_desc', 'amount_asc', 'title_asc'
  }) async {
    final db = await _dbHelper.database;
    final List<String> conditions = [];
    final List<dynamic> args = [];

    if (vehicleId != null && vehicleId != 'all') {
      conditions.add('${DatabaseTables.colVehicleId} = ?');
      args.add(vehicleId);
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add('(${DatabaseTables.colExpenseTitle} LIKE ? OR category_name LIKE ? OR ${DatabaseTables.colVendor} LIKE ? OR ${DatabaseTables.colNotes} LIKE ?)');
      args.addAll([q, q, q, q]);
    }

    if (categoryId != null && categoryId.isNotEmpty && categoryId != 'all') {
      conditions.add('${DatabaseTables.colCategoryId} = ?');
      args.add(categoryId);
    }

    if (paymentMethodId != null && paymentMethodId.isNotEmpty && paymentMethodId != 'all') {
      conditions.add('${DatabaseTables.colPaymentMethodId} = ?');
      args.add(paymentMethodId);
    }

    if (vendor != null && vendor.trim().isNotEmpty) {
      conditions.add('${DatabaseTables.colVendor} LIKE ?');
      args.add('%${vendor.trim()}%');
    }

    if (startDate != null && startDate.isNotEmpty) {
      conditions.add('${DatabaseTables.colExpenseDate} >= ?');
      args.add(startDate);
    }

    if (endDate != null && endDate.isNotEmpty) {
      conditions.add('${DatabaseTables.colExpenseDate} <= ?');
      args.add(endDate);
    }

    String orderBy = '${DatabaseTables.colExpenseDate} DESC, ${DatabaseTables.colCreatedAt} DESC';
    if (sortBy != null) {
      switch (sortBy) {
        case 'date_asc':
          orderBy = '${DatabaseTables.colExpenseDate} ASC';
          break;
        case 'date_desc':
          orderBy = '${DatabaseTables.colExpenseDate} DESC';
          break;
        case 'amount_desc':
          orderBy = '${DatabaseTables.colAmount} DESC';
          break;
        case 'amount_asc':
          orderBy = '${DatabaseTables.colAmount} ASC';
          break;
        case 'title_asc':
          orderBy = '${DatabaseTables.colExpenseTitle} ASC';
          break;
      }
    }

    final where = conditions.isNotEmpty ? conditions.join(' AND ') : null;
    final maps = await db.query(
      DatabaseTables.expenses,
      where: where,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: orderBy,
    );

    return maps.map((e) => ExpenseModel.fromMap(e)).toList();
  }

  Future<ExpenseModel?> getExpenseById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.expenses,
      where: '${DatabaseTables.colId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return ExpenseModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> insertExpense(ExpenseModel expense) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final res = await txn.insert(
        DatabaseTables.expenses,
        expense.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // If odometer is provided and higher than vehicle current odometer, update vehicle
      if (expense.odometer != null && expense.odometer! > 0) {
        await txn.rawUpdate('''
          UPDATE ${DatabaseTables.vehicles}
          SET ${DatabaseTables.colCurrentOdometer} = ?,
              ${DatabaseTables.colUpdatedAt} = ?
          WHERE ${DatabaseTables.colId} = ? AND ${DatabaseTables.colCurrentOdometer} < ?
        ''', [expense.odometer, DateTime.now().toIso8601String(), expense.vehicleId, expense.odometer]);
      }

      return res;
    });
  }

  Future<int> updateExpense(ExpenseModel expense) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final res = await txn.update(
        DatabaseTables.expenses,
        expense.toMap(),
        where: '${DatabaseTables.colId} = ?',
        whereArgs: [expense.id],
      );

      if (expense.odometer != null && expense.odometer! > 0) {
        await txn.rawUpdate('''
          UPDATE ${DatabaseTables.vehicles}
          SET ${DatabaseTables.colCurrentOdometer} = ?,
              ${DatabaseTables.colUpdatedAt} = ?
          WHERE ${DatabaseTables.colId} = ? AND ${DatabaseTables.colCurrentOdometer} < ?
        ''', [expense.odometer, DateTime.now().toIso8601String(), expense.vehicleId, expense.odometer]);
      }

      return res;
    });
  }

  Future<int> deleteExpense(String id) async {
    final db = await _dbHelper.database;
    final record = await getExpenseById(id);
    if (record?.receiptPath != null) {
      await StorageService.instance.deleteLocalFile(record!.receiptPath);
    }

    return await db.delete(
      DatabaseTables.expenses,
      where: '${DatabaseTables.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<List<String>> getUniqueVendors({String? vehicleId}) async {
    final db = await _dbHelper.database;
    String sql = 'SELECT DISTINCT ${DatabaseTables.colVendor} FROM ${DatabaseTables.expenses} WHERE ${DatabaseTables.colVendor} IS NOT NULL AND ${DatabaseTables.colVendor} != ""';
    List<dynamic> args = [];
    if (vehicleId != null && vehicleId != 'all') {
      sql += ' AND ${DatabaseTables.colVehicleId} = ?';
      args.add(vehicleId);
    }
    sql += ' ORDER BY ${DatabaseTables.colVendor} ASC';

    final res = await db.rawQuery(sql, args);
    return res.map((r) => r[DatabaseTables.colVendor] as String).toList();
  }

  Future<Map<String, dynamic>> getExpenseStatistics({String? vehicleId}) async {
    final db = await _dbHelper.database;
    String sql = '''
      SELECT 
        COUNT(*) as total_records,
        SUM(${DatabaseTables.colAmount}) as total_amount,
        AVG(${DatabaseTables.colAmount}) as avg_amount,
        MAX(${DatabaseTables.colAmount}) as max_amount,
        MIN(${DatabaseTables.colAmount}) as min_amount
      FROM ${DatabaseTables.expenses}
    ''';
    List<dynamic> args = [];
    if (vehicleId != null && vehicleId != 'all') {
      sql += ' WHERE ${DatabaseTables.colVehicleId} = ?';
      args.add(vehicleId);
    }

    final res = await db.rawQuery(sql, args);
    final row = res.first;

    return {
      'totalRecords': (row['total_records'] as num?)?.toInt() ?? 0,
      'totalAmount': (row['total_amount'] as num?)?.toDouble() ?? 0.0,
      'avgAmount': (row['avg_amount'] as num?)?.toDouble() ?? 0.0,
      'maxAmount': (row['max_amount'] as num?)?.toDouble() ?? 0.0,
      'minAmount': (row['min_amount'] as num?)?.toDouble() ?? 0.0,
    };
  }
}
