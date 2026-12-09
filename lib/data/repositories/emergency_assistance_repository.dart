import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/emergency_assistance_model.dart';
import '../services/storage_service.dart';
import 'phase3_integration_helper.dart';

class EmergencyAssistanceRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ==================== EMERGENCY CONTACTS ====================

  Future<List<EmergencyContactModel>> getContacts({
    String? vehicleId,
    String? contactType,
    String? searchQuery,
  }) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      conditions.add('(vehicle_id = ? OR vehicle_id IS NULL)');
      args.add(vehicleId);
    }
    if (contactType != null && contactType.isNotEmpty && contactType != 'all') {
      conditions.add('contact_type = ?');
      args.add(contactType);
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add('(contact_name LIKE ? OR contact_type LIKE ? OR phone_number LIKE ?)');
      args.addAll([q, q, q]);
    }

    final maps = await db.query(
      DatabaseTables.emergencyContacts,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'is_favorite DESC, contact_name ASC',
    );
    return maps.map((e) => EmergencyContactModel.fromMap(e)).toList();
  }

  Future<String> insertContact(EmergencyContactModel contact) async {
    final db = await _dbHelper.database;
    await db.insert(
      DatabaseTables.emergencyContacts,
      contact.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return contact.id;
  }

  Future<int> updateContact(EmergencyContactModel contact) async {
    final db = await _dbHelper.database;
    return await db.update(
      DatabaseTables.emergencyContacts,
      contact.toMap(),
      where: 'id = ?',
      whereArgs: [contact.id],
    );
  }

  Future<int> deleteContact(String id) async {
    final db = await _dbHelper.database;
    return await db.delete(DatabaseTables.emergencyContacts, where: 'id = ?', whereArgs: [id]);
  }

  // ==================== ROADSIDE ASSISTANCE PLANS ====================

  Future<List<RoadsideAssistancePlanModel>> getPlans({
    String? vehicleId,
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
    if (status != null && status.isNotEmpty && status != 'all') {
      conditions.add('status = ?');
      args.add(status);
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add('(provider_name LIKE ? OR membership_number LIKE ? OR plan_name LIKE ?)');
      args.addAll([q, q, q]);
    }

    final maps = await db.query(
      DatabaseTables.roadsideAssistancePlans,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'created_at DESC',
    );
    return maps.map((e) => RoadsideAssistancePlanModel.fromMap(e)).toList();
  }

  Future<String> insertPlan(
    RoadsideAssistancePlanModel plan, {
    bool recordAsExpense = true,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId;
      if (recordAsExpense && plan.planCost != null && plan.planCost! > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          vehicleId: plan.vehicleId,
          title: 'Roadside Plan: ${plan.providerName}',
          categoryId: 'roadside_assistance',
          categoryName: 'Roadside Assistance',
          expenseDate: plan.startDate ?? DateTime.now().toIso8601String().split('T').first,
          amount: plan.planCost!,
          vendor: plan.providerName,
          paymentMethodId: plan.paymentMethodId,
          paymentMethodName: plan.paymentMethodName,
          receiptPath: plan.documentPath,
          notes: plan.planName ?? 'Roadside assistance membership',
        );
      }

      String? reminderId;
      if (plan.reminderEnabled && plan.expiryDate != null && plan.expiryDate!.isNotEmpty) {
        reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
          txn,
          vehicleId: plan.vehicleId,
          title: 'Roadside Plan Renewal: ${plan.providerName}',
          category: 'Roadside Assistance',
          description: 'Plan ${plan.planName ?? ''} expires on ${plan.expiryDate}',
          priority: 'Medium',
          dueDate: plan.expiryDate,
          daysBefore: 30,
          enabled: true,
        );
      }

      final map = plan.toMap();
      map['expense_id'] = expenseId;
      map['reminder_id'] = reminderId;
      map['status'] = plan.evaluateStatus();
      await txn.insert(
        DatabaseTables.roadsideAssistancePlans,
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return plan.id;
    });
  }

  Future<int> deletePlan(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.roadsideAssistancePlans,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      await Phase3IntegrationHelper.deleteLinkedExpense(txn, existing.first['expense_id'] as String?);
      await Phase3IntegrationHelper.deleteLinkedReminder(txn, existing.first['reminder_id'] as String?);
      await StorageService.deleteFile(existing.first['document_path'] as String?);
      return await txn.delete(DatabaseTables.roadsideAssistancePlans, where: 'id = ?', whereArgs: [id]);
    });
  }

  // ==================== ROADSIDE EVENTS ====================

  Future<List<RoadsideAssistanceEventModel>> getEvents({String? vehicleId}) async {
    final db = await _dbHelper.database;
    final hasV = vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all';
    final maps = await db.query(
      DatabaseTables.roadsideAssistanceEvents,
      where: hasV ? 'vehicle_id = ?' : null,
      whereArgs: hasV ? [vehicleId] : null,
      orderBy: 'assistance_date DESC',
    );
    return maps.map((e) => RoadsideAssistanceEventModel.fromMap(e)).toList();
  }

  Future<String> insertEvent(
    RoadsideAssistanceEventModel event, {
    bool recordAsExpense = true,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId;
      if (recordAsExpense && event.serviceCost > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          vehicleId: event.vehicleId,
          title: 'Roadside: ${event.assistanceType}',
          categoryId: 'roadside_assistance',
          categoryName: 'Roadside Assistance',
          expenseDate: event.assistanceDate,
          amount: event.serviceCost,
          odometer: event.odometer,
          vendor: event.providerName,
          paymentMethodId: event.paymentMethodId,
          paymentMethodName: event.paymentMethodName,
          receiptPath: event.receiptPath,
          notes: event.description,
        );
      }
      if (event.odometer != null) {
        await Phase3IntegrationHelper.updateVehicleOdometerIfHigher(txn, event.vehicleId, event.odometer!);
      }
      final map = event.toMap();
      map['expense_id'] = expenseId;
      await txn.insert(
        DatabaseTables.roadsideAssistanceEvents,
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return event.id;
    });
  }

  Future<int> deleteEvent(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.roadsideAssistanceEvents,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      await Phase3IntegrationHelper.deleteLinkedExpense(txn, existing.first['expense_id'] as String?);
      await StorageService.deleteFile(existing.first['receipt_path'] as String?);
      return await txn.delete(DatabaseTables.roadsideAssistanceEvents, where: 'id = ?', whereArgs: [id]);
    });
  }

  // ==================== ACCIDENTS ====================

  Future<List<AccidentRecordModel>> getAccidents({
    String? vehicleId,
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
    if (status != null && status.isNotEmpty && status != 'all') {
      conditions.add('status = ?');
      args.add(status);
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add('(location LIKE ? OR accident_type LIKE ? OR description LIKE ? OR insurance_provider LIKE ?)');
      args.addAll([q, q, q, q]);
    }

    final maps = await db.query(
      DatabaseTables.accidentRecords,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'accident_date DESC',
    );
    return maps.map((e) => AccidentRecordModel.fromMap(e)).toList();
  }

  Future<AccidentRecordModel?> getAccidentById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.accidentRecords,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return AccidentRecordModel.fromMap(maps.first);
  }

  Future<String> insertAccident(AccidentRecordModel record) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      await txn.insert(
        DatabaseTables.accidentRecords,
        record.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await Phase3IntegrationHelper.updateVehicleOdometerIfHigher(txn, record.vehicleId, record.odometer);
      return record.id;
    });
  }

  Future<int> updateAccident(AccidentRecordModel record) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      await Phase3IntegrationHelper.updateVehicleOdometerIfHigher(txn, record.vehicleId, record.odometer);
      return await txn.update(
        DatabaseTables.accidentRecords,
        record.toMap(),
        where: 'id = ?',
        whereArgs: [record.id],
      );
    });
  }

  Future<int> deleteAccident(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.accidentRecords,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      final model = AccidentRecordModel.fromMap(existing.first);

      final exps = await txn.query(
        DatabaseTables.accidentExpenses,
        where: 'accident_id = ?',
        whereArgs: [id],
      );
      for (final e in exps) {
        await Phase3IntegrationHelper.deleteLinkedExpense(txn, e['expense_id'] as String?);
        await StorageService.deleteFile(e['receipt_path'] as String?);
      }

      await StorageService.deleteFile(model.policeReportPath);
      for (final p in model.photoPaths) {
        await StorageService.deleteFile(p);
      }
      for (final d in model.documentPaths) {
        await StorageService.deleteFile(d);
      }

      return await txn.delete(DatabaseTables.accidentRecords, where: 'id = ?', whereArgs: [id]);
    });
  }

  // ==================== ACCIDENT EXPENSES ====================

  Future<List<AccidentExpenseModel>> getAccidentExpenses(String accidentId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.accidentExpenses,
      where: 'accident_id = ?',
      whereArgs: [accidentId],
      orderBy: 'expense_date DESC',
    );
    return maps.map((e) => AccidentExpenseModel.fromMap(e)).toList();
  }

  Future<String> insertAccidentExpense(AccidentExpenseModel exp, {bool recordAsExpense = true}) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId;
      if (recordAsExpense && exp.amount > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          vehicleId: exp.vehicleId,
          title: 'Accident: ${exp.title}',
          categoryId: 'repairs',
          categoryName: exp.categoryName,
          expenseDate: exp.expenseDate,
          amount: exp.amount,
          paymentMethodId: exp.paymentMethodId,
          paymentMethodName: exp.paymentMethodName,
          receiptPath: exp.receiptPath,
          notes: exp.notes ?? 'Accident-related expense',
        );
      }
      final map = exp.toMap();
      map['expense_id'] = expenseId;
      await txn.insert(
        DatabaseTables.accidentExpenses,
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return exp.id;
    });
  }

  Future<int> deleteAccidentExpense(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.accidentExpenses,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      await Phase3IntegrationHelper.deleteLinkedExpense(txn, existing.first['expense_id'] as String?);
      await StorageService.deleteFile(existing.first['receipt_path'] as String?);
      return await txn.delete(DatabaseTables.accidentExpenses, where: 'id = ?', whereArgs: [id]);
    });
  }
}
