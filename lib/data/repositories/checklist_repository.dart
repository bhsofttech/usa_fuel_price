import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/checklist_item_model.dart';
import '../models/vehicle_checklist_model.dart';

class ChecklistRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<VehicleChecklistModel>> getChecklists({
    String? vehicleId,
    String? inspectionType,
    String? condition,
    String? searchQuery,
  }) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      conditions.add('vehicle_id = ?');
      args.add(vehicleId);
    }

    if (inspectionType != null && inspectionType.isNotEmpty && inspectionType != 'all') {
      conditions.add('inspection_type = ?');
      args.add(inspectionType);
    }

    if (condition != null && condition.isNotEmpty && condition != 'all') {
      conditions.add('overall_condition = ?');
      args.add(condition);
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add('(title LIKE ? OR overall_notes LIKE ?)');
      args.addAll([q, q]);
    }

    final maps = await db.query(
      DatabaseTables.vehicleChecklists,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'inspection_date DESC, created_at DESC',
    );

    final checklists = <VehicleChecklistModel>[];
    for (final map in maps) {
      final id = map['id'] as String;
      final itemMaps = await db.query(
        DatabaseTables.vehicleChecklistItems,
        where: 'checklist_id = ?',
        whereArgs: [id],
      );
      final items = itemMaps.map((e) => ChecklistItemModel.fromMap(e)).toList();
      checklists.add(VehicleChecklistModel.fromMap(map, items: items));
    }

    return checklists;
  }

  Future<VehicleChecklistModel?> getChecklistById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.vehicleChecklists,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;

    final itemMaps = await db.query(
      DatabaseTables.vehicleChecklistItems,
      where: 'checklist_id = ?',
      whereArgs: [id],
      orderBy: 'section_name ASC, item_name ASC',
    );
    final items = itemMaps.map((e) => ChecklistItemModel.fromMap(e)).toList();

    return VehicleChecklistModel.fromMap(maps.first, items: items);
  }

  Future<String> insertChecklist(VehicleChecklistModel checklist, List<ChecklistItemModel> items) async {
    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      await txn.insert(
        DatabaseTables.vehicleChecklists,
        checklist.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      for (final item in items) {
        await txn.insert(
          DatabaseTables.vehicleChecklistItems,
          item.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      // Update vehicle odometer if higher
      final vehicleMap = await txn.query(
        DatabaseTables.vehicles,
        columns: ['current_odometer'],
        where: 'id = ?',
        whereArgs: [checklist.vehicleId],
        limit: 1,
      );
      if (vehicleMap.isNotEmpty) {
        final currentOdo = (vehicleMap.first['current_odometer'] as num).toDouble();
        if (checklist.odometer > currentOdo) {
          await txn.update(
            DatabaseTables.vehicles,
            {'current_odometer': checklist.odometer, 'updated_at': DateTime.now().toIso8601String()},
            where: 'id = ?',
            whereArgs: [checklist.vehicleId],
          );
        }
      }

      return checklist.id;
    });
  }

  Future<int> updateChecklist(VehicleChecklistModel checklist, List<ChecklistItemModel> items) async {
    final db = await _dbHelper.database;

    return await db.transaction((txn) async {
      await txn.delete(
        DatabaseTables.vehicleChecklistItems,
        where: 'checklist_id = ?',
        whereArgs: [checklist.id],
      );

      for (final item in items) {
        await txn.insert(
          DatabaseTables.vehicleChecklistItems,
          item.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      return await txn.update(
        DatabaseTables.vehicleChecklists,
        checklist.toMap(),
        where: 'id = ?',
        whereArgs: [checklist.id],
      );
    });
  }

  Future<int> deleteChecklist(String id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseTables.vehicleChecklists,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Persistent Issues Analysis (Items that failed in multiple inspections)
  Future<List<Map<String, dynamic>>> getPersistentIssues(String vehicleId) async {
    final db = await _dbHelper.database;
    final query = '''
      SELECT 
        i.item_name,
        i.section_name,
        COUNT(*) as failure_count,
        MAX(c.inspection_date) as last_date
      FROM ${DatabaseTables.vehicleChecklistItems} i
      JOIN ${DatabaseTables.vehicleChecklists} c ON i.checklist_id = c.id
      WHERE c.vehicle_id = ? AND (i.status = 'Needs Attention' OR i.status = 'Critical')
      GROUP BY i.item_name, i.section_name
      HAVING COUNT(*) > 1
      ORDER BY failure_count DESC
    ''';

    return await db.rawQuery(query, [vehicleId]);
  }
}
