import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../constants/app_constants.dart';
import '../utils/id_generator.dart';
import 'database_tables.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  static String? testDbPath;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(testDbPath ?? AppConstants.dbName);
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    // If desktop (Windows, Linux, macOS), initialize sqflite_common_ffi
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    String path;
    if (fileName == inMemoryDatabasePath) {
      path = inMemoryDatabasePath;
    } else if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      final docDir = await getApplicationDocumentsDirectory();
      path = join(docDir.path, fileName);
    } else {
      final dbPath = await getDatabasesPath();
      path = join(dbPath, fileName);
    }

    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onConfigure: _onConfigure,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createDB(Database db, int version) async {
    // Phase 1 Tables
    await db.execute(DatabaseTables.createVehiclesTable);
    await db.execute(DatabaseTables.createExpenseCategoriesTable);
    await db.execute(DatabaseTables.createPaymentMethodsTable);
    await db.execute(DatabaseTables.createFuelRecordsTable);
    await db.execute(DatabaseTables.createExpensesTable);

    // Phase 2 Tables
    await _createPhase2Tables(db);

    // Phase 3 Tables
    await _createPhase3Tables(db);

    // Phase 4 Tables
    await _createPhase4Tables(db);

    // Phase 5 Tables
    await _createPhase5Tables(db);

    // Create all indexes
    for (final indexSql in DatabaseTables.createIndexes) {
      await db.execute(indexSql);
    }

    // Seed defaults
    await _seedDefaults(db);
    await _seedPhase2Defaults(db);
  }

  Future<void> _createPhase2Tables(Database db) async {
    await db.execute(DatabaseTables.createMaintenanceCategoriesTable);
    await db.execute(DatabaseTables.createMaintenanceRecordsTable);
    await db.execute(DatabaseTables.createMaintenanceRemindersTable);
    await db.execute(DatabaseTables.createRepairCategoriesTable);
    await db.execute(DatabaseTables.createRepairRecordsTable);
    await db.execute(DatabaseTables.createTireSetsTable);
    await db.execute(DatabaseTables.createTireRotationRecordsTable);
    await db.execute(DatabaseTables.createTireReplacementRecordsTable);
    await db.execute(DatabaseTables.createBatteryRecordsTable);
    await db.execute(DatabaseTables.createVehicleChecklistsTable);
    await db.execute(DatabaseTables.createVehicleChecklistItemsTable);
    await db.execute(DatabaseTables.createVehicleNotesTable);
  }

  Future<void> _createPhase3Tables(Database db) async {
    await db.execute(DatabaseTables.createInsurancePoliciesTable);
    await db.execute(DatabaseTables.createInsurancePaymentsTable);
    await db.execute(DatabaseTables.createVehicleRegistrationsTable);
    await db.execute(DatabaseTables.createVehicleDocumentsTable);
    await db.execute(DatabaseTables.createVehicleLoansTable);
    await db.execute(DatabaseTables.createLoanPaymentsTable);
    await db.execute(DatabaseTables.createVehicleLeasesTable);
    await db.execute(DatabaseTables.createLeasePaymentsTable);
    await db.execute(DatabaseTables.createVehiclePartsAccessoriesTable);
    await db.execute(DatabaseTables.createPartInstallationRecordsTable);
    await db.execute(DatabaseTables.createPartReplacementRecordsTable);
    await db.execute(DatabaseTables.createVehicleWarrantiesTable);
    await db.execute(DatabaseTables.createWarrantyClaimsTable);
    await db.execute(DatabaseTables.createVehicleInspectionRecordsTable);
    await db.execute(DatabaseTables.createEmergencyContactsTable);
    await db.execute(DatabaseTables.createRoadsideAssistancePlansTable);
    await db.execute(DatabaseTables.createRoadsideAssistanceEventsTable);
    await db.execute(DatabaseTables.createAccidentRecordsTable);
    await db.execute(DatabaseTables.createAccidentExpensesTable);
  }

  Future<void> _createPhase4Tables(Database db) async {
    await db.execute(DatabaseTables.createVehicleTripsTable);
    await db.execute(DatabaseTables.createTripExpensesTable);
    await db.execute(DatabaseTables.createVehicleConditionHistoryTable);
    await db.execute(DatabaseTables.createParkingLocationsTable);
    await db.execute(DatabaseTables.createParkingSessionsTable);
    await db.execute(DatabaseTables.createVehicleValuationsTable);
    await db.execute(DatabaseTables.createVehicleResaleRecordsTable);
  }

  Future<void> _createPhase5Tables(Database db) async {
    await db.execute(DatabaseTables.createVehicleBudgetsTable);
    await db.execute(DatabaseTables.createBudgetAlertSettingsTable);
    await db.execute(DatabaseTables.createVehicleForecastSettingsTable);
    await db.execute(DatabaseTables.createApplicationSettingsTable);
    await db.execute(DatabaseTables.createBackupHistoryTable);
    await db.execute(DatabaseTables.createImportHistoryTable);
  }

  Future<void> _seedDefaults(Database db) async {
    final now = DateTime.now().toIso8601String();

    // Batch insert default expense categories
    final catBatch = db.batch();
    for (final cat in AppConstants.defaultExpenseCategories) {
      catBatch.insert(
        DatabaseTables.expenseCategories,
        {
          DatabaseTables.colId: IdGenerator.generate('cat'),
          DatabaseTables.colCategoryName: cat['name'],
          DatabaseTables.colCategoryIcon: cat['icon'],
          DatabaseTables.colCategoryColor: cat['color'],
          DatabaseTables.colCategoryIsCustom: 0,
          DatabaseTables.colCreatedAt: now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await catBatch.commit(noResult: true);

    // Batch insert default payment methods
    final pmBatch = db.batch();
    for (final pm in AppConstants.defaultPaymentMethods) {
      pmBatch.insert(
        DatabaseTables.paymentMethods,
        {
          DatabaseTables.colId: IdGenerator.generate('pm'),
          DatabaseTables.colPaymentMethodName: pm['name'],
          DatabaseTables.colPaymentMethodIcon: pm['icon'],
          DatabaseTables.colPaymentMethodIsDefault: pm['isDefault'] == true ? 1 : 0,
          DatabaseTables.colPaymentMethodIsCustom: 0,
          DatabaseTables.colCreatedAt: now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await pmBatch.commit(noResult: true);
  }

  Future<void> _seedPhase2Defaults(Database db) async {
    final now = DateTime.now().toIso8601String();

    // Seed Maintenance Categories
    final maintCatBatch = db.batch();
    for (final cat in AppConstants.defaultServiceCategories) {
      maintCatBatch.insert(
        DatabaseTables.maintenanceCategories,
        {
          'id': IdGenerator.generate('mcat'),
          'name': cat['name'],
          'icon_name': cat['icon'],
          'color_hex': cat['color'],
          'is_custom': 0,
          'created_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await maintCatBatch.commit(noResult: true);

    // Seed Repair Categories
    final repCatBatch = db.batch();
    for (final cat in AppConstants.defaultRepairCategories) {
      repCatBatch.insert(
        DatabaseTables.repairCategories,
        {
          'id': IdGenerator.generate('rcat'),
          'name': cat['name'],
          'icon_name': cat['icon'],
          'color_hex': cat['color'],
          'is_custom': 0,
          'created_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await repCatBatch.commit(noResult: true);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Safe non-destructive upgrade from Phase 1 to Phase 2
      await _createPhase2Tables(db);
      for (final indexSql in DatabaseTables.createIndexes) {
        await db.execute(indexSql);
      }
      await _seedPhase2Defaults(db);
    }
    if (oldVersion < 3) {
      // Safe non-destructive upgrade from Phase 2 to Phase 3
      try {
        await db.execute('ALTER TABLE ${DatabaseTables.maintenanceCategories} ADD COLUMN description TEXT');
      } catch (_) {
        // Column may already exist on fresh v2+ installs
      }
      await _createPhase3Tables(db);
      for (final indexSql in DatabaseTables.createIndexes) {
        await db.execute(indexSql);
      }
    }
    if (oldVersion < 4) {
      // Safe non-destructive upgrade from Phase 3 to Phase 4
      await _createPhase4Tables(db);
      for (final indexSql in DatabaseTables.createIndexes) {
        await db.execute(indexSql);
      }
    }
    if (oldVersion < 5) {
      // Safe non-destructive upgrade from Phase 4 to Phase 5
      await _createPhase5Tables(db);
      for (final indexSql in DatabaseTables.createIndexes) {
        await db.execute(indexSql);
      }
    }
    if (oldVersion < 6) {
      // Safe non-destructive upgrade for USA localization & feature enhancements
      const alterStatements = [
        'ALTER TABLE ${DatabaseTables.vehicles} ADD COLUMN plate_state TEXT',
        'ALTER TABLE ${DatabaseTables.vehicles} ADD COLUMN title_status TEXT',
        'ALTER TABLE ${DatabaseTables.fuelRecords} ADD COLUMN fuel_grade TEXT',
        'ALTER TABLE ${DatabaseTables.tireSets} ADD COLUMN dot_code TEXT',
        'ALTER TABLE ${DatabaseTables.tireSets} ADD COLUMN tread_depth_32nds INTEGER',
        'ALTER TABLE ${DatabaseTables.insurancePolicies} ADD COLUMN comprehensive_deductible REAL',
        'ALTER TABLE ${DatabaseTables.insurancePolicies} ADD COLUMN liability_limits TEXT',
        'ALTER TABLE ${DatabaseTables.vehicleLeases} ADD COLUMN residual_value REAL',
        'ALTER TABLE ${DatabaseTables.applicationSettings} ADD COLUMN irs_business_rate REAL NOT NULL DEFAULT 0.70',
      ];
      for (final sql in alterStatements) {
        try {
          await db.execute(sql);
        } catch (_) {
          // Column may already exist on fresh v6+ installs
        }
      }
    }
  }

  Future<String> getDatabaseFilePath() async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      final docDir = await getApplicationDocumentsDirectory();
      return join(docDir.path, AppConstants.dbName);
    }
    final dbPath = await getDatabasesPath();
    return join(dbPath, AppConstants.dbName);
  }

  /// Close database connection
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
