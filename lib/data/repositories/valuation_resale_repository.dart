import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/valuation_resale_model.dart';
import '../services/storage_service.dart';
import 'phase3_integration_helper.dart';

class ValuationResaleRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ==================== VALUATIONS ====================

  Future<List<VehicleValuationModel>> getValuations({String? vehicleId}) async {
    final db = await _dbHelper.database;
    final hasV = vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all';
    final maps = await db.query(
      DatabaseTables.vehicleValuations,
      where: hasV ? 'vehicle_id = ?' : null,
      whereArgs: hasV ? [vehicleId] : null,
      orderBy: 'valuation_date DESC',
    );
    return maps.map((e) => VehicleValuationModel.fromMap(e)).toList();
  }

  Future<String> insertValuation(VehicleValuationModel val) async {
    final db = await _dbHelper.database;
    await db.insert(
      DatabaseTables.vehicleValuations,
      val.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return val.id;
  }

  Future<int> deleteValuation(String id) async {
    final db = await _dbHelper.database;
    final existing = await db.query(DatabaseTables.vehicleValuations, where: 'id = ?', whereArgs: [id], limit: 1);
    if (existing.isNotEmpty) {
      await StorageService.deleteFile(existing.first['attachment_path'] as String?);
    }
    return await db.delete(DatabaseTables.vehicleValuations, where: 'id = ?', whereArgs: [id]);
  }

  // ==================== RESALE RECORDS ====================

  Future<List<VehicleResaleModel>> getResaleRecords({String? vehicleId}) async {
    final db = await _dbHelper.database;
    final hasV = vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all';
    final maps = await db.query(
      DatabaseTables.vehicleResaleRecords,
      where: hasV ? 'vehicle_id = ?' : null,
      whereArgs: hasV ? [vehicleId] : null,
      orderBy: 'updated_at DESC',
    );
    return maps.map((e) => VehicleResaleModel.fromMap(e)).toList();
  }

  Future<String> insertResale(VehicleResaleModel resale, {bool recordExpenses = false}) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId;
      if (recordExpenses && resale.sellingExpenses > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          vehicleId: resale.vehicleId,
          title: 'Resale Selling Expenses',
          categoryId: 'other',
          categoryName: 'Other - Resale',
          expenseDate: resale.sellingDate ?? resale.listingDate ?? DateTime.now().toIso8601String().split('T').first,
          amount: resale.sellingExpenses,
          receiptPath: resale.documentPath,
          notes: resale.notes ?? 'Vehicle resale expenses',
        );
      }

      if (resale.resaleStatus == 'Sold') {
        await txn.update(
          DatabaseTables.vehicles,
          {'status': 'Sold', 'updated_at': DateTime.now().toIso8601String()},
          where: 'id = ?',
          whereArgs: [resale.vehicleId],
        );
      }

      final map = resale.toMap();
      map['expense_id'] = expenseId;
      await txn.insert(
        DatabaseTables.vehicleResaleRecords,
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return resale.id;
    });
  }

  Future<int> deleteResale(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(DatabaseTables.vehicleResaleRecords, where: 'id = ?', whereArgs: [id], limit: 1);
      if (existing.isEmpty) return 0;
      await Phase3IntegrationHelper.deleteLinkedExpense(txn, existing.first['expense_id'] as String?);
      await StorageService.deleteFile(existing.first['document_path'] as String?);
      await StorageService.deleteFile(existing.first['photo_path'] as String?);
      return await txn.delete(DatabaseTables.vehicleResaleRecords, where: 'id = ?', whereArgs: [id]);
    });
  }

  /// Vehicle Ownership Financial Summary separating purchase price, financing, and operating costs.
  Future<Map<String, dynamic>> getOwnershipFinancialSummary(String vehicleId) async {
    final db = await _dbHelper.database;
    final vehRes = await db.query(DatabaseTables.vehicles, where: 'id = ?', whereArgs: [vehicleId], limit: 1);
    final purchasePrice = vehRes.isNotEmpty ? ((vehRes.first['purchase_price'] as num?)?.toDouble() ?? 0.0) : 0.0;

    final fuelRes = await db.rawQuery(
      'SELECT COALESCE(SUM(total_cost), 0.0) as total FROM ${DatabaseTables.fuelRecords} WHERE vehicle_id = ?',
      [vehicleId],
    );
    final expRes = await db.rawQuery('''
      SELECT
        COALESCE(SUM(CASE WHEN category_name LIKE 'Maintenance%' THEN amount ELSE 0.0 END), 0.0) as maint,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Repairs%' THEN amount ELSE 0.0 END), 0.0) as repairs,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Insurance%' THEN amount ELSE 0.0 END), 0.0) as insurance,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Registration%' THEN amount ELSE 0.0 END), 0.0) as registration,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Inspection%' THEN amount ELSE 0.0 END), 0.0) as inspection,
        COALESCE(SUM(CASE WHEN category_name LIKE 'Loan%' THEN amount ELSE 0.0 END), 0.0) as loan_payments,
        COALESCE(SUM(amount), 0.0) as all_expenses
      FROM ${DatabaseTables.expenses}
      WHERE vehicle_id = ?
    ''', [vehicleId]);

    final fuelTotal = (fuelRes.first['total'] as num?)?.toDouble() ?? 0.0;
    final row = expRes.first;
    final allExp = (row['all_expenses'] as num?)?.toDouble() ?? 0.0;
    final loanPayments = (row['loan_payments'] as num?)?.toDouble() ?? 0.0;

    // Operating + Ownership expenses (excluding loan principal/payments if purchasePrice is shown separately)
    final operatingExpenses = fuelTotal + (allExp - loanPayments);

    final vals = await getValuations(vehicleId: vehicleId);
    final latestEstValue = vals.isNotEmpty ? vals.first.estimatedMarketValue : null;

    return {
      'purchasePrice': purchasePrice,
      'fuelTotal': fuelTotal,
      'maintenanceTotal': (row['maint'] as num?)?.toDouble() ?? 0.0,
      'repairTotal': (row['repairs'] as num?)?.toDouble() ?? 0.0,
      'insuranceTotal': (row['insurance'] as num?)?.toDouble() ?? 0.0,
      'registrationTotal': (row['registration'] as num?)?.toDouble() ?? 0.0,
      'inspectionTotal': (row['inspection'] as num?)?.toDouble() ?? 0.0,
      'loanPaymentsTotal': loanPayments,
      'operatingExpenses': operatingExpenses,
      'latestEstimatedValue': latestEstValue,
      'estimatedDepreciation': latestEstValue != null && purchasePrice > 0 ? (purchasePrice - latestEstValue) : null,
    };
  }
}
