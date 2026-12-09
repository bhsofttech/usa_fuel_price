import 'package:sqflite/sqflite.dart';

import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../../core/utils/id_generator.dart';
import 'phase3_integration_helper.dart';
import '../models/expense_model.dart';
import '../models/tire_replacement_model.dart';
import '../models/tire_rotation_model.dart';
import '../models/tire_set_model.dart';

class TireRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ==================== TIRE SETS ====================

  Future<List<TireSetModel>> getTireSets({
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
      conditions.add(
        '(set_name LIKE ? OR brand LIKE ? OR model LIKE ? OR tire_size LIKE ?)',
      );
      args.addAll([q, q, q, q]);
    }

    final maps = await db.query(
      DatabaseTables.tireSets,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: "CASE status WHEN 'Installed' THEN 1 WHEN 'Stored' THEN 2 ELSE 3 END, installation_date DESC",
    );

    return maps.map((e) => TireSetModel.fromMap(e)).toList();
  }

  Future<TireSetModel?> getTireSetById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.tireSets,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return TireSetModel.fromMap(maps.first);
  }

  Future<String> insertTireSet(
    TireSetModel set, {
    bool recordAsExpense = true,
  }) async {
    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      await txn.insert(
        DatabaseTables.tireSets,
        set.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // If price > 0 and recordAsExpense, add an expense entry
      if (recordAsExpense &&
          set.purchasePrice != null &&
          set.purchasePrice! > 0) {
        final resolvedCatId = await Phase3IntegrationHelper.resolveExpenseCategoryId(
          txn,
          'tires',
          fallbackName: 'Tires',
        );
        final expense = ExpenseModel(
          id: IdGenerator.generate('exp'),
          vehicleId: set.vehicleId,
          title: 'Tire Set: ${set.brand} ${set.model}',
          categoryId: resolvedCatId,
          categoryName: 'Tires - New Tire Set',
          amount: set.purchasePrice!,
          expenseDate: set.purchaseDate ?? set.installationDate,
          odometer: set.installationOdometer,
          notes:
              'Auto-recorded tire set: ${set.brand} ${set.model} (${set.tireSize})',
          createdAt: set.createdAt,
          updatedAt: set.updatedAt,
        );
        await txn.insert(
          DatabaseTables.expenses,
          expense.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      // Update vehicle odometer if higher
      final vehicleMap = await txn.query(
        DatabaseTables.vehicles,
        columns: ['current_odometer'],
        where: 'id = ?',
        whereArgs: [set.vehicleId],
        limit: 1,
      );
      if (vehicleMap.isNotEmpty) {
        final currentOdo = (vehicleMap.first['current_odometer'] as num)
            .toDouble();
        if (set.installationOdometer > currentOdo) {
          await txn.update(
            DatabaseTables.vehicles,
            {
              'current_odometer': set.installationOdometer,
              'updated_at': DateTime.now().toIso8601String(),
            },
            where: 'id = ?',
            whereArgs: [set.vehicleId],
          );
        }
      }

      return set.id;
    });
  }

  Future<int> updateTireSet(TireSetModel set) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final res = await txn.update(
        DatabaseTables.tireSets,
        set.toMap(),
        where: 'id = ?',
        whereArgs: [set.id],
      );
      await Phase3IntegrationHelper.updateVehicleOdometerIfHigher(
        txn,
        set.vehicleId,
        set.installationOdometer,
      );
      return res;
    });
  }

  Future<int> deleteTireSet(String id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseTables.tireSets,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateTireSetStatus(String id, String newStatus) async {
    final db = await _dbHelper.database;
    await db.update(
      DatabaseTables.tireSets,
      {'status': newStatus, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== ROTATIONS ====================

  Future<List<TireRotationModel>> getRotations({
    String? vehicleId,
    String? tireSetId,
  }) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      conditions.add('vehicle_id = ?');
      args.add(vehicleId);
    }

    if (tireSetId != null && tireSetId.isNotEmpty) {
      conditions.add('tire_set_id = ?');
      args.add(tireSetId);
    }

    final maps = await db.query(
      DatabaseTables.tireRotationRecords,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'rotation_date DESC, odometer DESC',
    );

    return maps.map((e) => TireRotationModel.fromMap(e)).toList();
  }

  Future<String> insertRotation(
    TireRotationModel rotation, {
    bool recordAsExpense = true,
  }) async {
    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      String? createdExpenseId;

      if (recordAsExpense && rotation.rotationCost > 0) {
        final resolvedCatId = await Phase3IntegrationHelper.resolveExpenseCategoryId(
          txn,
          'maintenance',
          fallbackName: 'Maintenance',
        );
        createdExpenseId = IdGenerator.generate('exp');
        final expense = ExpenseModel(
          id: createdExpenseId,
          vehicleId: rotation.vehicleId,
          title: 'Tire Rotation: ${rotation.rotationType}',
          categoryId: resolvedCatId,
          categoryName: 'Maintenance - Tire Rotation',
          amount: rotation.rotationCost,
          expenseDate: rotation.rotationDate,
          odometer: rotation.odometer,
          notes: 'Tire rotation: ${rotation.rotationType}',
          receiptPath: rotation.receiptPath,
          createdAt: rotation.createdAt,
          updatedAt: rotation.createdAt,
        );
        await txn.insert(
          DatabaseTables.expenses,
          expense.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      final toInsert = rotation.copyWith(expenseId: createdExpenseId);
      await txn.insert(
        DatabaseTables.tireRotationRecords,
        toInsert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Update vehicle odometer if higher
      final vehicleMap = await txn.query(
        DatabaseTables.vehicles,
        columns: ['current_odometer'],
        where: 'id = ?',
        whereArgs: [rotation.vehicleId],
        limit: 1,
      );
      if (vehicleMap.isNotEmpty) {
        final currentOdo = (vehicleMap.first['current_odometer'] as num)
            .toDouble();
        if (rotation.odometer > currentOdo) {
          await txn.update(
            DatabaseTables.vehicles,
            {
              'current_odometer': rotation.odometer,
              'updated_at': DateTime.now().toIso8601String(),
            },
            where: 'id = ?',
            whereArgs: [rotation.vehicleId],
          );
        }
      }

      return rotation.id;
    });
  }

  Future<int> deleteRotation(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.tireRotationRecords,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;

      final expenseId = existing.first['expense_id'] as String?;
      if (expenseId != null) {
        await txn.delete(
          DatabaseTables.expenses,
          where: 'id = ?',
          whereArgs: [expenseId],
        );
      }

      return await txn.delete(
        DatabaseTables.tireRotationRecords,
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  // ==================== REPLACEMENTS ====================

  Future<List<TireReplacementModel>> getReplacements({
    String? vehicleId,
  }) async {
    final db = await _dbHelper.database;
    String? where;
    List<dynamic>? args;

    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      where = 'vehicle_id = ?';
      args = [vehicleId];
    }

    final maps = await db.query(
      DatabaseTables.tireReplacementRecords,
      where: where,
      whereArgs: args,
      orderBy: 'replacement_date DESC',
    );

    return maps.map((e) => TireReplacementModel.fromMap(e)).toList();
  }

  Future<String> insertReplacement(
    TireReplacementModel replacement, {
    bool recordAsExpense = true,
    bool archiveOldSet = true,
  }) async {
    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      String? createdExpenseId;

      if (recordAsExpense && replacement.totalCost > 0) {
        final resolvedCatId = await Phase3IntegrationHelper.resolveExpenseCategoryId(
          txn,
          'tires',
          fallbackName: 'Tires',
        );
        createdExpenseId = IdGenerator.generate('exp');
        final expense = ExpenseModel(
          id: createdExpenseId,
          vehicleId: replacement.vehicleId,
          title: 'Tire Replacement: ${replacement.brand} ${replacement.model}',
          categoryId: resolvedCatId,
          categoryName: 'Tires - Replacement',
          amount: replacement.totalCost,
          expenseDate: replacement.replacementDate,
          odometer: replacement.odometer,
          notes: 'Tire replacement: ${replacement.brand} ${replacement.model}',
          receiptPath: replacement.receiptPath,
          createdAt: replacement.createdAt,
          updatedAt: replacement.createdAt,
        );
        await txn.insert(
          DatabaseTables.expenses,
          expense.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      // If requested, mark old set as Retired
      if (archiveOldSet && replacement.oldTireSetId != null) {
        await txn.update(
          DatabaseTables.tireSets,
          {'status': 'Retired', 'updated_at': DateTime.now().toIso8601String()},
          where: 'id = ?',
          whereArgs: [replacement.oldTireSetId],
        );
      }

      // Automatically create the new TireSet
      final newSetId = IdGenerator.generate('tset');
      final newTireSet = TireSetModel(
        id: newSetId,
        vehicleId: replacement.vehicleId,
        setName: '${replacement.brand} ${replacement.model}',
        brand: replacement.brand,
        model: replacement.model,
        tireType: 'All-Season',
        tireSize: replacement.size,
        positionConfiguration: 'All 4 Tires',
        purchaseDate: replacement.replacementDate,
        purchasePrice: replacement.totalCost,
        installationDate: replacement.replacementDate,
        installationOdometer: replacement.odometer,
        quantity: replacement.quantity,
        vendor: replacement.vendor,
        warrantyDuration: replacement.warranty,
        notes: replacement.notes,
        status: 'Installed',
        createdAt: replacement.createdAt,
        updatedAt: replacement.createdAt,
      );
      await txn.insert(
        DatabaseTables.tireSets,
        newTireSet.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      final toInsert = replacement.copyWith(
        newTireSetId: newSetId,
        expenseId: createdExpenseId,
      );
      await txn.insert(
        DatabaseTables.tireReplacementRecords,
        toInsert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Update vehicle odometer if higher
      final vehicleMap = await txn.query(
        DatabaseTables.vehicles,
        columns: ['current_odometer'],
        where: 'id = ?',
        whereArgs: [replacement.vehicleId],
        limit: 1,
      );
      if (vehicleMap.isNotEmpty) {
        final currentOdo = (vehicleMap.first['current_odometer'] as num)
            .toDouble();
        if (replacement.odometer > currentOdo) {
          await txn.update(
            DatabaseTables.vehicles,
            {
              'current_odometer': replacement.odometer,
              'updated_at': DateTime.now().toIso8601String(),
            },
            where: 'id = ?',
            whereArgs: [replacement.vehicleId],
          );
        }
      }

      return replacement.id;
    });
  }

  // ==================== TIRE ANALYTICS ====================

  Future<Map<String, dynamic>> getTireAnalytics({String? vehicleId}) async {
    final db = await _dbHelper.database;
    String where = '';
    List<dynamic> args = [];

    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      where = 'WHERE vehicle_id = ?';
      args.add(vehicleId);
    }

    // Installed tire sets
    final installedSets = await db.query(
      DatabaseTables.tireSets,
      where: where.isEmpty
          ? "status = 'Installed'"
          : "vehicle_id = ? AND status = 'Installed'",
      whereArgs: args.isNotEmpty ? args : null,
    );

    // Total spent on tire sets & replacements & rotations
    final setCostRes = await db.rawQuery(
      'SELECT COALESCE(SUM(purchase_price), 0.0) as total FROM ${DatabaseTables.tireSets} $where',
      args,
    );
    final rotCostRes = await db.rawQuery(
      'SELECT COALESCE(SUM(rotation_cost), 0.0) as total FROM ${DatabaseTables.tireRotationRecords} $where',
      args,
    );
    final repCostRes = await db.rawQuery(
      'SELECT COALESCE(SUM(total_cost), 0.0) as total FROM ${DatabaseTables.tireReplacementRecords} $where',
      args,
    );

    final setSpent = (setCostRes.first['total'] as num?)?.toDouble() ?? 0.0;
    final rotSpent = (rotCostRes.first['total'] as num?)?.toDouble() ?? 0.0;
    final repSpent = (repCostRes.first['total'] as num?)?.toDouble() ?? 0.0;

    return {
      'installedSets': installedSets
          .map((e) => TireSetModel.fromMap(e))
          .toList(),
      'totalSpent': setSpent + rotSpent + repSpent,
      'setSpend': setSpent,
      'rotationSpend': rotSpent,
      'replacementSpend': repSpent,
    };
  }
}
