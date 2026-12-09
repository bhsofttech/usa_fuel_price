import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/payment_method_model.dart';

class PaymentMethodUsageStats {
  final PaymentMethodModel paymentMethod;
  final int fuelCount;
  final double fuelTotal;
  final int expenseCount;
  final double expenseTotal;

  PaymentMethodUsageStats({
    required this.paymentMethod,
    required this.fuelCount,
    required this.fuelTotal,
    required this.expenseCount,
    required this.expenseTotal,
  });

  int get totalTransactions => fuelCount + expenseCount;
  double get totalSpent => fuelTotal + expenseTotal;
}

class PaymentMethodRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<PaymentMethodModel>> getAllPaymentMethods({String? searchQuery}) async {
    final db = await _dbHelper.database;
    String? where;
    List<dynamic>? whereArgs;

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      where = '${DatabaseTables.colPaymentMethodName} LIKE ?';
      whereArgs = ['%${searchQuery.trim()}%'];
    }

    final maps = await db.query(
      DatabaseTables.paymentMethods,
      where: where,
      whereArgs: whereArgs,
      orderBy: '${DatabaseTables.colPaymentMethodIsDefault} DESC, ${DatabaseTables.colPaymentMethodName} ASC',
    );

    return maps.map((e) => PaymentMethodModel.fromMap(e)).toList();
  }

  Future<PaymentMethodModel?> getPaymentMethodById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.paymentMethods,
      where: '${DatabaseTables.colId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return PaymentMethodModel.fromMap(maps.first);
    }
    return null;
  }

  Future<PaymentMethodModel?> getDefaultPaymentMethod() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.paymentMethods,
      where: '${DatabaseTables.colPaymentMethodIsDefault} = 1',
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return PaymentMethodModel.fromMap(maps.first);
    }
    final all = await db.query(DatabaseTables.paymentMethods, limit: 1);
    if (all.isNotEmpty) {
      return PaymentMethodModel.fromMap(all.first);
    }
    return null;
  }

  Future<bool> isPaymentMethodNameTaken(String name, {String? excludeId}) async {
    final db = await _dbHelper.database;
    String where = 'LOWER(${DatabaseTables.colPaymentMethodName}) = ?';
    List<dynamic> args = [name.trim().toLowerCase()];
    if (excludeId != null) {
      where += ' AND ${DatabaseTables.colId} != ?';
      args.add(excludeId);
    }
    final maps = await db.query(
      DatabaseTables.paymentMethods,
      where: where,
      whereArgs: args,
      limit: 1,
    );
    return maps.isNotEmpty;
  }

  Future<int> insertPaymentMethod(PaymentMethodModel method) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      if (method.isDefault) {
        await txn.update(
          DatabaseTables.paymentMethods,
          {DatabaseTables.colPaymentMethodIsDefault: 0},
        );
      }
      return await txn.insert(
        DatabaseTables.paymentMethods,
        method.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
    });
  }

  Future<int> updatePaymentMethod(PaymentMethodModel method) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      if (method.isDefault) {
        await txn.update(
          DatabaseTables.paymentMethods,
          {DatabaseTables.colPaymentMethodIsDefault: 0},
        );
      }

      final res = await txn.update(
        DatabaseTables.paymentMethods,
        method.toMap(),
        where: '${DatabaseTables.colId} = ?',
        whereArgs: [method.id],
      );

      // Keep payment_method_name synced in fuel_records and expenses
      await txn.update(
        DatabaseTables.fuelRecords,
        {'payment_method_name': method.name},
        where: '${DatabaseTables.colPaymentMethodId} = ?',
        whereArgs: [method.id],
      );

      await txn.update(
        DatabaseTables.expenses,
        {'payment_method_name': method.name},
        where: '${DatabaseTables.colPaymentMethodId} = ?',
        whereArgs: [method.id],
      );

      return res;
    });
  }

  Future<int> setDefaultPaymentMethod(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      await txn.update(
        DatabaseTables.paymentMethods,
        {DatabaseTables.colPaymentMethodIsDefault: 0},
      );
      return await txn.update(
        DatabaseTables.paymentMethods,
        {DatabaseTables.colPaymentMethodIsDefault: 1},
        where: '${DatabaseTables.colId} = ?',
        whereArgs: [id],
      );
    });
  }

  Future<int> getUsageCount(String paymentMethodId) async {
    final db = await _dbHelper.database;
    final fuelRes = await db.rawQuery(
      'SELECT COUNT(*) FROM ${DatabaseTables.fuelRecords} WHERE ${DatabaseTables.colPaymentMethodId} = ?',
      [paymentMethodId],
    );
    final expenseRes = await db.rawQuery(
      'SELECT COUNT(*) FROM ${DatabaseTables.expenses} WHERE ${DatabaseTables.colPaymentMethodId} = ?',
      [paymentMethodId],
    );

    final fuelCount = Sqflite.firstIntValue(fuelRes) ?? 0;
    final expenseCount = Sqflite.firstIntValue(expenseRes) ?? 0;
    return fuelCount + expenseCount;
  }

  Future<int> deletePaymentMethod(String id) async {
    final db = await _dbHelper.database;
    final count = await getUsageCount(id);
    if (count > 0) {
      throw Exception('Cannot delete payment method: It is associated with $count existing fuel and/or expense record(s).');
    }

    return await db.delete(
      DatabaseTables.paymentMethods,
      where: '${DatabaseTables.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<List<PaymentMethodUsageStats>> getUsageStats({String? vehicleId}) async {
    final allMethods = await getAllPaymentMethods();
    final db = await _dbHelper.database;

    final List<PaymentMethodUsageStats> list = [];

    for (final method in allMethods) {
      String fuelSql = '''
        SELECT COUNT(*) as count, SUM(${DatabaseTables.colTotalCost}) as total
        FROM ${DatabaseTables.fuelRecords}
        WHERE ${DatabaseTables.colPaymentMethodId} = ?
      ''';
      String expenseSql = '''
        SELECT COUNT(*) as count, SUM(${DatabaseTables.colAmount}) as total
        FROM ${DatabaseTables.expenses}
        WHERE ${DatabaseTables.colPaymentMethodId} = ?
      ''';
      List<dynamic> fuelArgs = [method.id];
      List<dynamic> expenseArgs = [method.id];

      if (vehicleId != null && vehicleId != 'all') {
        fuelSql += ' AND ${DatabaseTables.colVehicleId} = ?';
        expenseSql += ' AND ${DatabaseTables.colVehicleId} = ?';
        fuelArgs.add(vehicleId);
        expenseArgs.add(vehicleId);
      }

      final fuelRes = await db.rawQuery(fuelSql, fuelArgs);
      final expenseRes = await db.rawQuery(expenseSql, expenseArgs);

      final fCount = (fuelRes.first['count'] as num?)?.toInt() ?? 0;
      final fTotal = (fuelRes.first['total'] as num?)?.toDouble() ?? 0.0;
      final eCount = (expenseRes.first['count'] as num?)?.toInt() ?? 0;
      final eTotal = (expenseRes.first['total'] as num?)?.toDouble() ?? 0.0;

      list.add(PaymentMethodUsageStats(
        paymentMethod: method,
        fuelCount: fCount,
        fuelTotal: fTotal,
        expenseCount: eCount,
        expenseTotal: eTotal,
      ));
    }

    return list;
  }
}
