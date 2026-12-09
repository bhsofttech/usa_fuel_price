import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/fuel_record_model.dart';
import '../services/storage_service.dart';

class FuelRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<FuelRecordModel>> getFuelRecords({
    String? vehicleId,
    String? searchQuery,
    String? startDate,
    String? endDate,
    String? paymentMethodId,
    bool? isFullTank,
    String? sortBy, // 'date_desc', 'date_asc', 'cost_desc', 'cost_asc', 'odometer_desc', 'odometer_asc'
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
      conditions.add('(${DatabaseTables.colFuelStationName} LIKE ? OR ${DatabaseTables.colFuelType} LIKE ? OR ${DatabaseTables.colNotes} LIKE ?)');
      args.addAll([q, q, q]);
    }

    if (startDate != null && startDate.isNotEmpty) {
      conditions.add('${DatabaseTables.colFuelDate} >= ?');
      args.add(startDate);
    }

    if (endDate != null && endDate.isNotEmpty) {
      conditions.add('${DatabaseTables.colFuelDate} <= ?');
      args.add(endDate);
    }

    if (paymentMethodId != null && paymentMethodId.isNotEmpty) {
      conditions.add('${DatabaseTables.colPaymentMethodId} = ?');
      args.add(paymentMethodId);
    }

    if (isFullTank != null) {
      conditions.add('${DatabaseTables.colIsFullTank} = ?');
      args.add(isFullTank ? 1 : 0);
    }

    String orderBy = '${DatabaseTables.colFuelDate} DESC, ${DatabaseTables.colOdometer} DESC';
    if (sortBy != null) {
      switch (sortBy) {
        case 'date_asc':
          orderBy = '${DatabaseTables.colFuelDate} ASC, ${DatabaseTables.colOdometer} ASC';
          break;
        case 'date_desc':
          orderBy = '${DatabaseTables.colFuelDate} DESC, ${DatabaseTables.colOdometer} DESC';
          break;
        case 'cost_desc':
          orderBy = '${DatabaseTables.colTotalCost} DESC';
          break;
        case 'cost_asc':
          orderBy = '${DatabaseTables.colTotalCost} ASC';
          break;
        case 'odometer_desc':
          orderBy = '${DatabaseTables.colOdometer} DESC';
          break;
        case 'odometer_asc':
          orderBy = '${DatabaseTables.colOdometer} ASC';
          break;
      }
    }

    final where = conditions.isNotEmpty ? conditions.join(' AND ') : null;
    final maps = await db.query(
      DatabaseTables.fuelRecords,
      where: where,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: orderBy,
    );

    final records = maps.map((e) => FuelRecordModel.fromMap(e)).toList();

    // Calculate consecutive mileage and fuel economy per vehicle
    return _computeMileageAndEconomy(records);
  }

  /// Calculates distance traveled and fuel economy between consecutive fill-ups
  List<FuelRecordModel> _computeMileageAndEconomy(List<FuelRecordModel> records) {
    if (records.isEmpty) return records;

    // Group records by vehicleId, sort chronologically (by odometer / date)
    final Map<String, List<FuelRecordModel>> vehicleGroups = {};
    for (final r in records) {
      vehicleGroups.putIfAbsent(r.vehicleId, () => []).add(r);
    }

    final Map<String, FuelRecordModel> enrichedMap = {};

    for (final group in vehicleGroups.values) {
      // Sort ascending to compute forward differences
      group.sort((a, b) {
        final dateComp = a.fuelDate.compareTo(b.fuelDate);
        if (dateComp != 0) return dateComp;
        return a.odometer.compareTo(b.odometer);
      });

      for (int i = 0; i < group.length; i++) {
        final current = group[i];
        double? distance;
        double? economy;

        if (i > 0) {
          final previous = group[i - 1];
          if (current.odometer > previous.odometer) {
            distance = current.odometer - previous.odometer;
            // Only calculate economy when both were full tanks and quantity > 0
            if (current.isFullTank && previous.isFullTank && current.fuelQuantity > 0) {
              economy = distance / current.fuelQuantity;
            }
          }
        }

        enrichedMap[current.id] = current.copyWith(
          distanceTraveled: distance,
          fuelEconomy: economy,
        );
      }
    }

    // Return in the original ordering
    return records.map((r) => enrichedMap[r.id] ?? r).toList();
  }

  Future<FuelRecordModel?> getFuelRecordById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.fuelRecords,
      where: '${DatabaseTables.colId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    final raw = FuelRecordModel.fromMap(maps.first);
    final vehicleRecords = await getFuelRecords(vehicleId: raw.vehicleId);
    for (final r in vehicleRecords) {
      if (r.id == raw.id) return r;
    }
    return raw;
  }

  Future<int> insertFuelRecord(FuelRecordModel record) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final res = await txn.insert(
        DatabaseTables.fuelRecords,
        record.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Auto-update vehicle current odometer if higher
      await txn.rawUpdate('''
        UPDATE ${DatabaseTables.vehicles}
        SET ${DatabaseTables.colCurrentOdometer} = ?,
            ${DatabaseTables.colUpdatedAt} = ?
        WHERE ${DatabaseTables.colId} = ? AND ${DatabaseTables.colCurrentOdometer} < ?
      ''', [record.odometer, DateTime.now().toIso8601String(), record.vehicleId, record.odometer]);

      return res;
    });
  }

  Future<int> updateFuelRecord(FuelRecordModel record) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final res = await txn.update(
        DatabaseTables.fuelRecords,
        record.toMap(),
        where: '${DatabaseTables.colId} = ?',
        whereArgs: [record.id],
      );

      // Check max odometer for this vehicle to keep current odometer accurate
      final maxOdoRes = await txn.rawQuery('''
        SELECT MAX(${DatabaseTables.colOdometer}) as max_odo
        FROM ${DatabaseTables.fuelRecords}
        WHERE ${DatabaseTables.colVehicleId} = ?
      ''', [record.vehicleId]);

      final maxOdo = (maxOdoRes.first['max_odo'] as num?)?.toDouble();
      if (maxOdo != null) {
        await txn.rawUpdate('''
          UPDATE ${DatabaseTables.vehicles}
          SET ${DatabaseTables.colCurrentOdometer} = ?,
              ${DatabaseTables.colUpdatedAt} = ?
          WHERE ${DatabaseTables.colId} = ? AND ${DatabaseTables.colCurrentOdometer} < ?
        ''', [maxOdo, DateTime.now().toIso8601String(), record.vehicleId, maxOdo]);
      }

      return res;
    });
  }

  Future<int> deleteFuelRecord(String id) async {
    final db = await _dbHelper.database;
    final record = await getFuelRecordById(id);
    if (record?.receiptPath != null) {
      await StorageService.instance.deleteLocalFile(record!.receiptPath);
    }

    return await db.delete(
      DatabaseTables.fuelRecords,
      where: '${DatabaseTables.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String, dynamic>> getFuelStatistics({String? vehicleId}) async {
    final db = await _dbHelper.database;
    String sql = '''
      SELECT 
        COUNT(*) as total_records,
        SUM(${DatabaseTables.colTotalCost}) as total_cost,
        SUM(${DatabaseTables.colFuelQuantity}) as total_quantity,
        AVG(${DatabaseTables.colPricePerUnit}) as avg_price_per_unit,
        AVG(${DatabaseTables.colTotalCost}) as avg_cost_per_fillup,
        SUM(CASE WHEN ${DatabaseTables.colIsFullTank} = 1 THEN 1 ELSE 0 END) as full_tank_count,
        SUM(CASE WHEN ${DatabaseTables.colIsFullTank} = 0 THEN 1 ELSE 0 END) as partial_tank_count
      FROM ${DatabaseTables.fuelRecords}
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
      'totalCost': (row['total_cost'] as num?)?.toDouble() ?? 0.0,
      'totalQuantity': (row['total_quantity'] as num?)?.toDouble() ?? 0.0,
      'avgPricePerUnit': (row['avg_price_per_unit'] as num?)?.toDouble() ?? 0.0,
      'avgCostPerFillup': (row['avg_cost_per_fillup'] as num?)?.toDouble() ?? 0.0,
      'fullTankCount': (row['full_tank_count'] as num?)?.toInt() ?? 0,
      'partialTankCount': (row['partial_tank_count'] as num?)?.toInt() ?? 0,
    };
  }
}
