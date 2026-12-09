import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/app_settings_model.dart';

class AppSettingsRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<ApplicationSettingsModel> loadSettings() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.applicationSettings,
      where: "id = 'app_settings'",
      limit: 1,
    );
    if (maps.isEmpty) {
      final def = ApplicationSettingsModel(updatedAt: DateTime.now().toIso8601String());
      await db.insert(
        DatabaseTables.applicationSettings,
        def.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return def;
    }
    return ApplicationSettingsModel.fromMap(maps.first);
  }

  Future<void> saveSettings(ApplicationSettingsModel settings) async {
    final db = await _dbHelper.database;
    await db.insert(
      DatabaseTables.applicationSettings,
      settings.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
