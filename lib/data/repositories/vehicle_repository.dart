import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/vehicle_model.dart';
import '../services/storage_service.dart';

class VehicleRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<VehicleModel>> getAllVehicles({
    String? status,
    String? searchQuery,
    String? sortBy,
  }) async {
    final db = await _dbHelper.database;
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (status != null && status != 'All') {
      whereClause = '${DatabaseTables.colStatus} = ?';
      whereArgs.add(status);
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final query = '%${searchQuery.trim()}%';
      final searchCondition =
          '(${DatabaseTables.colVehicleName} LIKE ? OR ${DatabaseTables.colMake} LIKE ? OR ${DatabaseTables.colModel} LIKE ? OR ${DatabaseTables.colLicensePlate} LIKE ?)';
      if (whereClause.isNotEmpty) {
        whereClause += ' AND $searchCondition';
      } else {
        whereClause = searchCondition;
      }
      whereArgs.addAll([query, query, query, query]);
    }

    String orderBy = '${DatabaseTables.colIsDefault} DESC, ${DatabaseTables.colCreatedAt} DESC';
    if (sortBy != null) {
      switch (sortBy) {
        case 'name_asc':
          orderBy = '${DatabaseTables.colVehicleName} ASC';
          break;
        case 'name_desc':
          orderBy = '${DatabaseTables.colVehicleName} DESC';
          break;
        case 'year_desc':
          orderBy = '${DatabaseTables.colYear} DESC';
          break;
        case 'year_asc':
          orderBy = '${DatabaseTables.colYear} ASC';
          break;
        case 'odometer_desc':
          orderBy = '${DatabaseTables.colCurrentOdometer} DESC';
          break;
        case 'odometer_asc':
          orderBy = '${DatabaseTables.colCurrentOdometer} ASC';
          break;
      }
    }

    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseTables.vehicles,
      where: whereClause.isNotEmpty ? whereClause : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: orderBy,
    );

    return maps.map((e) => VehicleModel.fromMap(e)).toList();
  }

  Future<VehicleModel?> getVehicleById(String id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseTables.vehicles,
      where: '${DatabaseTables.colId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return VehicleModel.fromMap(maps.first);
    }
    return null;
  }

  Future<VehicleModel?> getDefaultVehicle() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseTables.vehicles,
      where: '${DatabaseTables.colIsDefault} = 1 AND ${DatabaseTables.colStatus} = ?',
      whereArgs: ['Active'],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return VehicleModel.fromMap(maps.first);
    }

    // Fallback to first active vehicle
    final List<Map<String, dynamic>> fallback = await db.query(
      DatabaseTables.vehicles,
      where: '${DatabaseTables.colStatus} = ?',
      whereArgs: ['Active'],
      orderBy: '${DatabaseTables.colCreatedAt} ASC',
      limit: 1,
    );
    if (fallback.isNotEmpty) {
      return VehicleModel.fromMap(fallback.first);
    }
    return null;
  }

  Future<bool> checkDuplicateVehicle({
    required String licensePlate,
    String? excludeId,
  }) async {
    final db = await _dbHelper.database;
    String where = '${DatabaseTables.colLicensePlate} = ?';
    List<dynamic> args = [licensePlate.trim().toUpperCase()];

    if (excludeId != null) {
      where += ' AND ${DatabaseTables.colId} != ?';
      args.add(excludeId);
    }

    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseTables.vehicles,
      where: where,
      whereArgs: args,
      limit: 1,
    );

    return maps.isNotEmpty;
  }

  Future<int> insertVehicle(VehicleModel vehicle) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      // Check total vehicles count
      final countResult = await txn.rawQuery('SELECT COUNT(*) as count FROM ${DatabaseTables.vehicles}');
      final total = Sqflite.firstIntValue(countResult) ?? 0;

      // If this is the only vehicle or marked as default, set default
      bool shouldBeDefault = vehicle.isDefault || total == 0;
      if (shouldBeDefault) {
        await txn.update(
          DatabaseTables.vehicles,
          {DatabaseTables.colIsDefault: 0},
        );
      }

      final vehicleToInsert = vehicle.copyWith(isDefault: shouldBeDefault);
      return await txn.insert(
        DatabaseTables.vehicles,
        vehicleToInsert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<int> updateVehicle(VehicleModel vehicle) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      if (vehicle.isDefault) {
        await txn.update(
          DatabaseTables.vehicles,
          {DatabaseTables.colIsDefault: 0},
        );
      }

      return await txn.update(
        DatabaseTables.vehicles,
        vehicle.toMap(),
        where: '${DatabaseTables.colId} = ?',
        whereArgs: [vehicle.id],
      );
    });
  }

  Future<int> setDefaultVehicle(String vehicleId) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      await txn.update(
        DatabaseTables.vehicles,
        {DatabaseTables.colIsDefault: 0},
      );
      return await txn.update(
        DatabaseTables.vehicles,
        {DatabaseTables.colIsDefault: 1},
        where: '${DatabaseTables.colId} = ?',
        whereArgs: [vehicleId],
      );
    });
  }

  Future<int> updateStatus(String vehicleId, String status) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final res = await txn.update(
        DatabaseTables.vehicles,
        {
          DatabaseTables.colStatus: status,
          DatabaseTables.colUpdatedAt: DateTime.now().toIso8601String(),
          if (status != 'Active') DatabaseTables.colIsDefault: 0,
        },
        where: '${DatabaseTables.colId} = ?',
        whereArgs: [vehicleId],
      );

      // If default was changed to Archived/Sold, ensure an active vehicle is default
      if (status != 'Active') {
        final activeVehicles = await txn.query(
          DatabaseTables.vehicles,
          where: '${DatabaseTables.colStatus} = ? AND ${DatabaseTables.colIsDefault} = 1',
          whereArgs: ['Active'],
        );
        if (activeVehicles.isEmpty) {
          final firstActive = await txn.query(
            DatabaseTables.vehicles,
            where: '${DatabaseTables.colStatus} = ?',
            whereArgs: ['Active'],
            limit: 1,
          );
          if (firstActive.isNotEmpty) {
            await txn.update(
              DatabaseTables.vehicles,
              {DatabaseTables.colIsDefault: 1},
              where: '${DatabaseTables.colId} = ?',
              whereArgs: [firstActive.first[DatabaseTables.colId]],
            );
          }
        }
      }

      return res;
    });
  }

  Future<int> updateCurrentOdometer(String vehicleId, double newOdometer) async {
    final db = await _dbHelper.database;
    return await db.rawUpdate('''
      UPDATE ${DatabaseTables.vehicles}
      SET ${DatabaseTables.colCurrentOdometer} = ?,
          ${DatabaseTables.colUpdatedAt} = ?
      WHERE ${DatabaseTables.colId} = ? AND ${DatabaseTables.colCurrentOdometer} < ?
    ''', [newOdometer, DateTime.now().toIso8601String(), vehicleId, newOdometer]);
  }

  Future<int> deleteVehicle(String vehicleId) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      // Find photo path to delete locally
      final vehicleMaps = await txn.query(
        DatabaseTables.vehicles,
        where: '${DatabaseTables.colId} = ?',
        whereArgs: [vehicleId],
        limit: 1,
      );
      if (vehicleMaps.isNotEmpty) {
        final photo = vehicleMaps.first[DatabaseTables.colPhotoPath] as String?;
        await StorageService.instance.deleteLocalFile(photo);
      }

      // Foreign keys are enabled so fuel_records and expenses cascade delete
      final result = await txn.delete(
        DatabaseTables.vehicles,
        where: '${DatabaseTables.colId} = ?',
        whereArgs: [vehicleId],
      );

      // Reassign default vehicle if needed
      final activeDefault = await txn.query(
        DatabaseTables.vehicles,
        where: '${DatabaseTables.colStatus} = ? AND ${DatabaseTables.colIsDefault} = 1',
        whereArgs: ['Active'],
      );
      if (activeDefault.isEmpty) {
        final firstActive = await txn.query(
          DatabaseTables.vehicles,
          where: '${DatabaseTables.colStatus} = ?',
          whereArgs: ['Active'],
          limit: 1,
        );
        if (firstActive.isNotEmpty) {
          await txn.update(
            DatabaseTables.vehicles,
            {DatabaseTables.colIsDefault: 1},
            where: '${DatabaseTables.colId} = ?',
            whereArgs: [firstActive.first[DatabaseTables.colId]],
          );
        }
      }

      return result;
    });
  }

  Future<int> getTotalVehiclesCount({bool activeOnly = false}) async {
    final db = await _dbHelper.database;
    String sql = 'SELECT COUNT(*) FROM ${DatabaseTables.vehicles}';
    if (activeOnly) {
      sql += " WHERE ${DatabaseTables.colStatus} = 'Active'";
    }
    final res = await db.rawQuery(sql);
    return Sqflite.firstIntValue(res) ?? 0;
  }
}
