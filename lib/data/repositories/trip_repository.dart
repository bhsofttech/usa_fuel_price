import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../../core/utils/formatters.dart';
import '../models/trip_model.dart';
import '../services/storage_service.dart';
import 'phase3_integration_helper.dart';

class TripRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<VehicleTripModel>> getTrips({
    String? vehicleId,
    String? tripType,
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
    if (tripType != null && tripType.isNotEmpty && tripType != 'all') {
      conditions.add('trip_type = ?');
      args.add(tripType);
    }
    if (startDate != null && startDate.isNotEmpty) {
      conditions.add('start_date >= ?');
      args.add(startDate);
    }
    if (endDate != null && endDate.isNotEmpty) {
      conditions.add('start_date <= ?');
      args.add(endDate);
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add('(trip_name LIKE ? OR start_location LIKE ? OR destination LIKE ? OR purpose LIKE ?)');
      args.addAll([q, q, q, q]);
    }

    String orderBy;
    switch (sortBy) {
      case 'distance_desc':
        orderBy = 'total_distance DESC';
        break;
      case 'cost_desc':
        orderBy = 'total_cost DESC';
        break;
      case 'date_asc':
        orderBy = 'start_date ASC';
        break;
      case 'date_desc':
      default:
        orderBy = 'start_date DESC, created_at DESC';
    }

    final maps = await db.query(
      DatabaseTables.vehicleTrips,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: orderBy,
    );
    return maps.map((e) => VehicleTripModel.fromMap(e)).toList();
  }

  Future<String> insertTrip(VehicleTripModel trip, {bool recordAsExpense = false}) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId;
      if (recordAsExpense && trip.totalCost > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          vehicleId: trip.vehicleId,
          title: 'Trip: ${trip.tripName}',
          categoryId: 'other',
          categoryName: 'Trip - ${trip.tripType}',
          expenseDate: trip.startDate,
          amount: trip.totalCost,
          odometer: trip.endOdometer ?? trip.startOdometer,
          paymentMethodId: trip.paymentMethodId,
          paymentMethodName: trip.paymentMethodName,
          receiptPath: trip.attachmentPath,
          notes: '${trip.startLocation} -> ${trip.destination}',
        );
      }

      final odo = trip.endOdometer ?? trip.startOdometer;
      await Phase3IntegrationHelper.updateVehicleOdometerIfHigher(txn, trip.vehicleId, odo);

      final toInsert = trip.copyWith(expenseId: expenseId);
      await txn.insert(
        DatabaseTables.vehicleTrips,
        toInsert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return toInsert.id;
    });
  }

  Future<int> updateTrip(VehicleTripModel trip, {bool recordAsExpense = false}) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId = trip.expenseId;
      if (recordAsExpense && trip.totalCost > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          existingExpenseId: trip.expenseId,
          vehicleId: trip.vehicleId,
          title: 'Trip: ${trip.tripName}',
          categoryId: 'other',
          categoryName: 'Trip - ${trip.tripType}',
          expenseDate: trip.startDate,
          amount: trip.totalCost,
          odometer: trip.endOdometer ?? trip.startOdometer,
          paymentMethodId: trip.paymentMethodId,
          paymentMethodName: trip.paymentMethodName,
          receiptPath: trip.attachmentPath,
          notes: '${trip.startLocation} -> ${trip.destination}',
        );
      } else if (!recordAsExpense && trip.expenseId != null) {
        await Phase3IntegrationHelper.deleteLinkedExpense(txn, trip.expenseId);
        expenseId = null;
      }

      final odo = trip.endOdometer ?? trip.startOdometer;
      await Phase3IntegrationHelper.updateVehicleOdometerIfHigher(txn, trip.vehicleId, odo);

      final updated = trip.copyWith(
        expenseId: expenseId,
        updatedAt: DateTime.now().toIso8601String(),
      );
      return await txn.update(
        DatabaseTables.vehicleTrips,
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
    });
  }

  Future<int> deleteTrip(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.vehicleTrips,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      final model = VehicleTripModel.fromMap(existing.first);
      await Phase3IntegrationHelper.deleteLinkedExpense(txn, model.expenseId);

      final tripExps = await txn.query(
        DatabaseTables.tripExpenses,
        where: 'trip_id = ?',
        whereArgs: [id],
      );
      for (final te in tripExps) {
        await Phase3IntegrationHelper.deleteLinkedExpense(txn, te['expense_id'] as String?);
        await StorageService.deleteFile(te['receipt_path'] as String?);
      }
      await StorageService.deleteFile(model.attachmentPath);
      return await txn.delete(DatabaseTables.vehicleTrips, where: 'id = ?', whereArgs: [id]);
    });
  }

  // ==================== TRIP EXPENSES ====================

  Future<List<TripExpenseModel>> getTripExpenses(String tripId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.tripExpenses,
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'expense_date DESC',
    );
    return maps.map((e) => TripExpenseModel.fromMap(e)).toList();
  }

  Future<String> insertTripExpense(TripExpenseModel exp, {bool recordAsExpense = true}) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId;
      if (recordAsExpense && exp.amount > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          vehicleId: exp.vehicleId,
          title: 'Trip Expense: ${exp.categoryName}',
          categoryId: 'other',
          categoryName: exp.categoryName,
          expenseDate: exp.expenseDate,
          amount: exp.amount,
          paymentMethodId: exp.paymentMethodId,
          paymentMethodName: exp.paymentMethodName,
          receiptPath: exp.receiptPath,
          notes: exp.notes,
        );
      }
      final map = exp.toMap();
      map['expense_id'] = expenseId;
      await txn.insert(
        DatabaseTables.tripExpenses,
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.rawUpdate(
        '''
        UPDATE ${DatabaseTables.vehicleTrips}
        SET total_cost = (
          COALESCE(fuel_cost, 0.0) + COALESCE(toll_cost, 0.0) + COALESCE(parking_cost, 0.0) + COALESCE(other_cost, 0.0)
          + COALESCE((SELECT SUM(amount) FROM ${DatabaseTables.tripExpenses} WHERE trip_id = ?), 0.0)
        ),
        updated_at = ?
        WHERE id = ?
        ''',
        [exp.tripId, exp.updatedAt, exp.tripId],
      );
      return exp.id;
    });
  }

  Future<int> deleteTripExpense(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.tripExpenses,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      final tripId = existing.first['trip_id'] as String;
      await Phase3IntegrationHelper.deleteLinkedExpense(txn, existing.first['expense_id'] as String?);
      await StorageService.deleteFile(existing.first['receipt_path'] as String?);
      final deleted = await txn.delete(DatabaseTables.tripExpenses, where: 'id = ?', whereArgs: [id]);
      await txn.rawUpdate(
        '''
        UPDATE ${DatabaseTables.vehicleTrips}
        SET total_cost = (
          COALESCE(fuel_cost, 0.0) + COALESCE(toll_cost, 0.0) + COALESCE(parking_cost, 0.0) + COALESCE(other_cost, 0.0)
          + COALESCE((SELECT SUM(amount) FROM ${DatabaseTables.tripExpenses} WHERE trip_id = ?), 0.0)
        ),
        updated_at = ?
        WHERE id = ?
        ''',
        [tripId, DateTime.now().toIso8601String(), tripId],
      );
      return deleted;
    });
  }

  Future<Map<String, dynamic>> getTripStatistics({String? vehicleId}) async {
    final db = await _dbHelper.database;
    final hasV = vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all';
    final where = hasV ? 'WHERE vehicle_id = ?' : '';
    final args = hasV ? [vehicleId] : [];

    final res = await db.rawQuery('''
      SELECT
        COUNT(*) as total_trips,
        COALESCE(SUM(total_distance), 0.0) as total_distance,
        COALESCE(SUM(total_cost), 0.0) as total_cost,
        COALESCE(AVG(total_distance), 0.0) as avg_distance,
        COALESCE(AVG(total_cost), 0.0) as avg_cost,
        COALESCE(MAX(total_distance), 0.0) as longest_trip,
        COALESCE(MIN(total_distance), 0.0) as shortest_trip,
        COALESCE(SUM(fuel_cost), 0.0) as fuel_cost,
        COALESCE(SUM(toll_cost), 0.0) as toll_cost,
        COALESCE(SUM(parking_cost), 0.0) as parking_cost
      FROM ${DatabaseTables.vehicleTrips}
      $where
    ''', args);

    final row = res.first;
    final bizWhere = where.isEmpty ? "WHERE trip_type = 'Business'" : "$where AND trip_type = 'Business'";
    final bizRes = await db.rawQuery(
      'SELECT COALESCE(SUM(total_cost), 0.0) as total FROM ${DatabaseTables.vehicleTrips} $bizWhere',
      args,
    );
    final perWhere = where.isEmpty ? "WHERE trip_type = 'Personal'" : "$where AND trip_type = 'Personal'";
    final perRes = await db.rawQuery(
      'SELECT COALESCE(SUM(total_cost), 0.0) as total FROM ${DatabaseTables.vehicleTrips} $perWhere',
      args,
    );

    final dedTrips = await db.rawQuery(
      'SELECT trip_type, total_distance, distance_unit FROM ${DatabaseTables.vehicleTrips} ${where.isEmpty ? "WHERE trip_type IN ('Business', 'Medical', 'Charity')" : "$where AND trip_type IN ('Business', 'Medical', 'Charity')"}',
      args,
    );
    double businessMiles = 0.0;
    double deductibleMiles = 0.0;
    double estIrsDeduction = 0.0;
    for (final r in dedTrips) {
      final type = (r['trip_type'] as String?) ?? '';
      final dist = (r['total_distance'] as num?)?.toDouble() ?? 0.0;
      final unit = (r['distance_unit'] as String?) ?? 'Miles';
      final miles = unit.toLowerCase().startsWith('km') ? dist / 1.609344 : dist;
      deductibleMiles += miles;
      if (type == 'Business') businessMiles += miles;
      estIrsDeduction += AppFormatters.estimateIrsDeduction(
        distance: dist,
        distanceUnit: unit,
        tripType: type,
      );
    }

    return {
      'totalTrips': row['total_trips'] as int? ?? 0,
      'totalDistance': (row['total_distance'] as num?)?.toDouble() ?? 0.0,
      'totalCost': (row['total_cost'] as num?)?.toDouble() ?? 0.0,
      'avgDistance': (row['avg_distance'] as num?)?.toDouble() ?? 0.0,
      'avgCost': (row['avg_cost'] as num?)?.toDouble() ?? 0.0,
      'longestTrip': (row['longest_trip'] as num?)?.toDouble() ?? 0.0,
      'shortestTrip': (row['shortest_trip'] as num?)?.toDouble() ?? 0.0,
      'fuelCost': (row['fuel_cost'] as num?)?.toDouble() ?? 0.0,
      'tollCost': (row['toll_cost'] as num?)?.toDouble() ?? 0.0,
      'parkingCost': (row['parking_cost'] as num?)?.toDouble() ?? 0.0,
      'businessCost': (bizRes.first['total'] as num?)?.toDouble() ?? 0.0,
      'personalCost': (perRes.first['total'] as num?)?.toDouble() ?? 0.0,
      'businessMiles': businessMiles,
      'deductibleMiles': deductibleMiles,
      'estimatedIrsDeduction': estIrsDeduction,
    };
  }
}
