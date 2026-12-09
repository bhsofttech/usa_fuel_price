import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/vehicle_note_model.dart';
import '../services/storage_service.dart';
import 'phase3_integration_helper.dart';

class NoteRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<VehicleNoteModel>> getNotes({
    String? vehicleId,
    String? category,
    String? searchQuery,
    String? tag,
  }) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      conditions.add('vehicle_id = ?');
      args.add(vehicleId);
    }

    if (category != null && category.isNotEmpty && category != 'all') {
      conditions.add('category = ?');
      args.add(category);
    }

    if (tag != null && tag.isNotEmpty) {
      conditions.add('tags LIKE ?');
      args.add('%$tag%');
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add('(title LIKE ? OR description LIKE ? OR tags LIKE ? OR additional_notes LIKE ?)');
      args.addAll([q, q, q, q]);
    }

    final maps = await db.query(
      DatabaseTables.vehicleNotes,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'note_date DESC, created_at DESC',
    );

    return maps.map((e) => VehicleNoteModel.fromMap(e)).toList();
  }

  Future<VehicleNoteModel?> getNoteById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.vehicleNotes,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return VehicleNoteModel.fromMap(maps.first);
  }

  Future<String> insertNote(VehicleNoteModel note) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      await txn.insert(
        DatabaseTables.vehicleNotes,
        note.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // If odometer specified and higher, update vehicle
      if (note.odometer != null && note.odometer! > 0) {
        final vehicleMap = await txn.query(
          DatabaseTables.vehicles,
          columns: ['current_odometer'],
          where: 'id = ?',
          whereArgs: [note.vehicleId],
          limit: 1,
        );
        if (vehicleMap.isNotEmpty) {
          final currentOdo = (vehicleMap.first['current_odometer'] as num).toDouble();
          if (note.odometer! > currentOdo) {
            await txn.update(
              DatabaseTables.vehicles,
              {'current_odometer': note.odometer!, 'updated_at': DateTime.now().toIso8601String()},
              where: 'id = ?',
              whereArgs: [note.vehicleId],
            );
          }
        }
      }
    });

    return note.id;
  }

  Future<int> updateNote(VehicleNoteModel note) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final res = await txn.update(
        DatabaseTables.vehicleNotes,
        note.toMap(),
        where: 'id = ?',
        whereArgs: [note.id],
      );
      if (note.odometer != null) {
        await Phase3IntegrationHelper.updateVehicleOdometerIfHigher(
          txn,
          note.vehicleId,
          note.odometer!,
        );
      }
      return res;
    });
  }

  Future<int> deleteNote(String id) async {
    final db = await _dbHelper.database;
    final existing = await getNoteById(id);
    if (existing != null) {
      for (final p in existing.photoList) {
        await StorageService.deleteFile(p);
      }
    }
    return await db.delete(
      DatabaseTables.vehicleNotes,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
