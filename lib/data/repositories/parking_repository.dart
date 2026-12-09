import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/parking_model.dart';
import '../services/storage_service.dart';
import 'phase3_integration_helper.dart';

class ParkingRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<ParkingSessionModel>> getSessions({
    String? vehicleId,
    String? parkingType,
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
    if (parkingType != null && parkingType.isNotEmpty && parkingType != 'all') {
      conditions.add('parking_type = ?');
      args.add(parkingType);
    }
    if (status != null && status.isNotEmpty && status != 'all') {
      conditions.add('status = ?');
      args.add(status);
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add('(location_name LIKE ? OR address LIKE ? OR reference_number LIKE ?)');
      args.addAll([q, q, q]);
    }

    final maps = await db.query(
      DatabaseTables.parkingSessions,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: "CASE status WHEN 'Active' THEN 0 ELSE 1 END, start_date DESC, start_time DESC",
    );
    return maps.map((e) => ParkingSessionModel.fromMap(e)).toList();
  }

  Future<String> insertSession(ParkingSessionModel session, {bool recordAsExpense = true}) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId;
      if (recordAsExpense && session.cost > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          vehicleId: session.vehicleId,
          title: 'Parking: ${session.locationName}',
          categoryId: 'parking',
          categoryName: 'Parking',
          expenseDate: session.startDate,
          amount: session.cost,
          vendor: session.locationName,
          paymentMethodId: session.paymentMethodId,
          paymentMethodName: session.paymentMethodName,
          receiptPath: session.receiptPath,
          notes: '${session.parkingType} (${session.durationFormatted})',
        );
      }
      final toInsert = session.copyWith(expenseId: expenseId);
      await txn.insert(
        DatabaseTables.parkingSessions,
        toInsert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return toInsert.id;
    });
  }

  Future<int> updateSession(ParkingSessionModel session, {bool recordAsExpense = true}) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId = session.expenseId;
      if (recordAsExpense && session.cost > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          existingExpenseId: session.expenseId,
          vehicleId: session.vehicleId,
          title: 'Parking: ${session.locationName}',
          categoryId: 'parking',
          categoryName: 'Parking',
          expenseDate: session.startDate,
          amount: session.cost,
          vendor: session.locationName,
          paymentMethodId: session.paymentMethodId,
          paymentMethodName: session.paymentMethodName,
          receiptPath: session.receiptPath,
          notes: '${session.parkingType} (${session.durationFormatted})',
        );
      } else if (!recordAsExpense && session.expenseId != null) {
        await Phase3IntegrationHelper.deleteLinkedExpense(txn, session.expenseId);
        expenseId = null;
      }

      final updated = session.copyWith(
        expenseId: expenseId,
        updatedAt: DateTime.now().toIso8601String(),
      );
      return await txn.update(
        DatabaseTables.parkingSessions,
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
    });
  }

  Future<int> deleteSession(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.parkingSessions,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      await Phase3IntegrationHelper.deleteLinkedExpense(txn, existing.first['expense_id'] as String?);
      await Phase3IntegrationHelper.deleteLinkedReminder(txn, existing.first['reminder_id'] as String?);
      await StorageService.deleteFile(existing.first['receipt_path'] as String?);
      return await txn.delete(DatabaseTables.parkingSessions, where: 'id = ?', whereArgs: [id]);
    });
  }

  // ==================== FAVORITE LOCATIONS ====================

  Future<List<ParkingLocationModel>> getLocations() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.parkingLocations,
      orderBy: 'is_favorite DESC, location_name ASC',
    );
    return maps.map((e) => ParkingLocationModel.fromMap(e)).toList();
  }

  Future<String> insertLocation(ParkingLocationModel loc) async {
    final db = await _dbHelper.database;
    await db.insert(
      DatabaseTables.parkingLocations,
      loc.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return loc.id;
  }

  Future<int> deleteLocation(String id) async {
    final db = await _dbHelper.database;
    return await db.delete(DatabaseTables.parkingLocations, where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>> getParkingStatistics({String? vehicleId}) async {
    final db = await _dbHelper.database;
    final hasV = vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all';
    final where = hasV ? 'WHERE vehicle_id = ?' : '';
    final args = hasV ? [vehicleId] : [];
    final res = await db.rawQuery('''
      SELECT
        COUNT(*) as total_sessions,
        COALESCE(SUM(duration_minutes), 0) as total_minutes,
        COALESCE(SUM(cost), 0.0) as total_cost,
        COALESCE(AVG(cost), 0.0) as avg_cost
      FROM ${DatabaseTables.parkingSessions}
      $where
    ''', args);
    final row = res.first;
    return {
      'totalSessions': row['total_sessions'] as int? ?? 0,
      'totalMinutes': row['total_minutes'] as int? ?? 0,
      'totalCost': (row['total_cost'] as num?)?.toDouble() ?? 0.0,
      'avgCost': (row['avg_cost'] as num?)?.toDouble() ?? 0.0,
    };
  }
}
