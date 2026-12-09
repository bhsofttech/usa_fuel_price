import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/condition_history_model.dart';

class ConditionHistoryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<VehicleConditionHistoryModel>> getConditionHistory({String? vehicleId, String? status}) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];
    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      conditions.add('vehicle_id = ?');
      args.add(vehicleId);
    }
    if (status != null && status.isNotEmpty && status != 'all') {
      conditions.add('current_status = ?');
      args.add(status);
    }
    final maps = await db.query(
      DatabaseTables.vehicleConditionHistory,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'recorded_date DESC, created_at DESC',
    );
    return maps.map((e) => VehicleConditionHistoryModel.fromMap(e)).toList();
  }

  Future<String> insertConditionEntry(VehicleConditionHistoryModel entry) async {
    final db = await _dbHelper.database;
    await db.insert(
      DatabaseTables.vehicleConditionHistory,
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return entry.id;
  }

  Future<int> deleteConditionEntry(String id) async {
    final db = await _dbHelper.database;
    return await db.delete(DatabaseTables.vehicleConditionHistory, where: 'id = ?', whereArgs: [id]);
  }
}
