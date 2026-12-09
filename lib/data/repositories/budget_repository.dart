import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/budget_model.dart';
import '../services/notification_service.dart';

class BudgetRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<VehicleBudgetModel>> getBudgets({String? vehicleId, bool? activeOnly}) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      conditions.add('(vehicle_id = ? OR vehicle_id IS NULL)');
      args.add(vehicleId);
    }
    if (activeOnly == true) {
      conditions.add('is_active = 1');
    }

    final maps = await db.query(
      DatabaseTables.vehicleBudgets,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'is_active DESC, start_date DESC',
    );
    return maps.map((e) => VehicleBudgetModel.fromMap(e)).toList();
  }

  Future<String> insertBudget(VehicleBudgetModel budget) async {
    final db = await _dbHelper.database;
    await db.insert(
      DatabaseTables.vehicleBudgets,
      budget.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return budget.id;
  }

  Future<int> updateBudget(VehicleBudgetModel budget) async {
    final db = await _dbHelper.database;
    return await db.update(
      DatabaseTables.vehicleBudgets,
      budget.toMap(),
      where: 'id = ?',
      whereArgs: [budget.id],
    );
  }

  Future<int> deleteBudget(String id) async {
    final db = await _dbHelper.database;
    return await db.delete(DatabaseTables.vehicleBudgets, where: 'id = ?', whereArgs: [id]);
  }

  /// Calculates actual spending for a budget period from `expenses` and `fuel_records`
  /// without double-counting.
  Future<double> calculateSpentForBudget(VehicleBudgetModel b) async {
    final db = await _dbHelper.database;
    final hasV = b.vehicleId != null && b.vehicleId!.isNotEmpty;
    final vClause = hasV ? 'AND vehicle_id = ?' : '';
    final baseArgs = <dynamic>[b.startDate, b.endDate];
    if (hasV) baseArgs.add(b.vehicleId);

    double spent = 0.0;

    if (b.expenseCategory == 'All Categories' || b.expenseCategory == 'Fuel') {
      final fuelRes = await db.rawQuery(
        'SELECT COALESCE(SUM(total_cost), 0.0) as total FROM ${DatabaseTables.fuelRecords} WHERE fuel_date >= ? AND fuel_date <= ? $vClause',
        baseArgs,
      );
      spent += (fuelRes.first['total'] as num?)?.toDouble() ?? 0.0;
    }

    if (b.expenseCategory != 'Fuel') {
      String catClause = '';
      final expArgs = <dynamic>[b.startDate, b.endDate];
      if (hasV) expArgs.add(b.vehicleId);
      if (b.expenseCategory != 'All Categories') {
        final clause = _buildCategoryClause(b.expenseCategory, expArgs);
        catClause = 'AND ($clause)';
      }
      final expRes = await db.rawQuery(
        'SELECT COALESCE(SUM(amount), 0.0) as total FROM ${DatabaseTables.expenses} WHERE expense_date >= ? AND expense_date <= ? $vClause $catClause',
        expArgs,
      );
      spent += (expRes.first['total'] as num?)?.toDouble() ?? 0.0;
    }

    return spent;
  }

  String _buildCategoryClause(String category, List<dynamic> args) {
    switch (category) {
      case 'Inspections':
        args.add('Inspection%');
        return 'category_name LIKE ?';
      case 'Parts & Accessories':
        args.addAll(['Part%', 'Accessor%']);
        return 'category_name LIKE ? OR category_name LIKE ?';
      case 'Cleaning & Detailing':
        args.addAll(['Cleaning%', 'Car Wash%']);
        return 'category_name LIKE ? OR category_name LIKE ?';
      default:
        args.add('$category%');
        return 'category_name LIKE ?';
    }
  }

  Future<BudgetAlertSettingsModel> getAlertSettings() async {
    final db = await _dbHelper.database;
    final maps = await db.query(DatabaseTables.budgetAlertSettings, where: "id = 'default'", limit: 1);
    if (maps.isEmpty) {
      final def = BudgetAlertSettingsModel(updatedAt: DateTime.now().toIso8601String());
      await db.insert(DatabaseTables.budgetAlertSettings, def.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      return def;
    }
    return BudgetAlertSettingsModel.fromMap(maps.first);
  }

  Future<void> saveAlertSettings(BudgetAlertSettingsModel settings) async {
    final db = await _dbHelper.database;
    await db.insert(
      DatabaseTables.budgetAlertSettings,
      settings.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Evaluates active budgets and fires non-duplicate local notifications when thresholds are crossed.
  Future<void> checkAndNotifyBudgetAlerts() async {
    if (!NotificationService.instance.budgetAlertsEnabled) return;
    final budgets = await getBudgets(activeOnly: true);
    final settings = await getAlertSettings();

    for (final b in budgets) {
      if (b.budgetAmount <= 0) continue;
      final spent = await calculateSpentForBudget(b);
      final pct = (spent / b.budgetAmount) * 100;

      int newLevel = b.lastAlertLevel;
      String? msg;
      if (pct > 100 && b.lastAlertLevel < 101 && settings.alertExceeded) {
        newLevel = 101;
        msg = '${b.budgetName} exceeded (${pct.toStringAsFixed(0)}% used)';
      } else if (pct >= 100 && b.lastAlertLevel < 100 && settings.alert100) {
        newLevel = 100;
        msg = '${b.budgetName} reached 100% of budget';
      } else if (pct >= 90 && b.lastAlertLevel < 90 && settings.alert90) {
        newLevel = 90;
        msg = '${b.budgetName} reached 90% of budget';
      } else if (pct >= 75 && b.lastAlertLevel < 75 && settings.alert75) {
        newLevel = 75;
        msg = '${b.budgetName} reached 75% of budget';
      } else if (pct >= 50 && b.lastAlertLevel < 50 && settings.alert50) {
        newLevel = 50;
        msg = '${b.budgetName} reached 50% of budget';
      }

      if (msg != null && newLevel > b.lastAlertLevel) {
        await updateBudget(b.copyWith(lastAlertLevel: newLevel, updatedAt: DateTime.now().toIso8601String()));
        await NotificationService.instance.scheduleNotification(
          id: b.id.hashCode,
          title: 'Budget Alert: ${b.budgetName}',
          body: msg,
          scheduledDate: DateTime.now(),
          payload: b.id,
        );
      }
    }
  }
}
