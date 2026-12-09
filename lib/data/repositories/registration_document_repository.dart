import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/registration_document_model.dart';
import '../services/storage_service.dart';
import 'phase3_integration_helper.dart';

class RegistrationDocumentRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ==================== REGISTRATIONS ====================

  Future<List<VehicleRegistrationModel>> getRegistrations({
    String? vehicleId,
    String? status,
    String? searchQuery,
    String sortBy = 'expiry_asc',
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
      conditions.add('(registration_number LIKE ? OR registration_type LIKE ? OR authority LIKE ?)');
      args.addAll([q, q, q]);
    }

    final orderBy = sortBy == 'expiry_desc' ? 'expiry_date DESC' : 'expiry_date ASC';
    final maps = await db.query(
      DatabaseTables.vehicleRegistrations,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: orderBy,
    );

    return maps.map((e) {
      final m = VehicleRegistrationModel.fromMap(e);
      final evaluated = m.evaluateStatus();
      return evaluated != m.status ? m.copyWith(status: evaluated) : m;
    }).toList();
  }

  Future<VehicleRegistrationModel?> getRegistrationById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.vehicleRegistrations,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    final m = VehicleRegistrationModel.fromMap(maps.first);
    final evaluated = m.evaluateStatus();
    return evaluated != m.status ? m.copyWith(status: evaluated) : m;
  }

  Future<String> insertRegistration(
    VehicleRegistrationModel reg, {
    bool recordAsExpense = true,
    bool enableReminder = true,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId;
      if (recordAsExpense && reg.renewalCost != null && reg.renewalCost! > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          vehicleId: reg.vehicleId,
          title: 'Registration: ${reg.registrationNumber}',
          categoryId: 'registration',
          categoryName: 'Registration',
          expenseDate: reg.paymentDate ?? reg.issueDate,
          amount: reg.renewalCost!,
          vendor: reg.authority,
          paymentMethodId: reg.paymentMethodId,
          paymentMethodName: reg.paymentMethodName,
          receiptPath: reg.documentPath,
          notes: 'Vehicle registration (${reg.registrationType})',
        );
      }

      String? reminderId;
      if (enableReminder && reg.status != 'Cancelled' && reg.status != 'Renewed') {
        reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
          txn,
          vehicleId: reg.vehicleId,
          title: 'Registration Renewal: ${reg.registrationNumber}',
          category: 'Registration',
          description: '${reg.registrationType} expires on ${reg.expiryDate}',
          priority: 'High',
          dueDate: reg.expiryDate,
          daysBefore: reg.reminderDaysBefore,
          enabled: true,
        );
      }

      final toInsert = reg.copyWith(
        expenseId: expenseId,
        reminderId: reminderId,
        status: reg.evaluateStatus(),
      );
      await txn.insert(
        DatabaseTables.vehicleRegistrations,
        toInsert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return toInsert.id;
    });
  }

  Future<int> updateRegistration(
    VehicleRegistrationModel reg, {
    bool recordAsExpense = true,
    bool enableReminder = true,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId = reg.expenseId;
      if (recordAsExpense && reg.renewalCost != null && reg.renewalCost! > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          existingExpenseId: reg.expenseId,
          vehicleId: reg.vehicleId,
          title: 'Registration: ${reg.registrationNumber}',
          categoryId: 'registration',
          categoryName: 'Registration',
          expenseDate: reg.paymentDate ?? reg.issueDate,
          amount: reg.renewalCost!,
          vendor: reg.authority,
          paymentMethodId: reg.paymentMethodId,
          paymentMethodName: reg.paymentMethodName,
          receiptPath: reg.documentPath,
          notes: 'Vehicle registration (${reg.registrationType})',
        );
      } else if (reg.expenseId != null) {
        await Phase3IntegrationHelper.deleteLinkedExpense(txn, reg.expenseId);
        expenseId = null;
      }

      final shouldRemind = enableReminder && reg.status != 'Cancelled' && reg.status != 'Renewed';
      final reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
        txn,
        existingReminderId: reg.reminderId,
        vehicleId: reg.vehicleId,
        title: 'Registration Renewal: ${reg.registrationNumber}',
        category: 'Registration',
        description: '${reg.registrationType} expires on ${reg.expiryDate}',
        priority: 'High',
        dueDate: reg.expiryDate,
        daysBefore: reg.reminderDaysBefore,
        enabled: shouldRemind,
      );

      final updated = reg.copyWith(
        expenseId: expenseId,
        reminderId: reminderId,
        status: reg.evaluateStatus(),
        updatedAt: DateTime.now().toIso8601String(),
      );
      return await txn.update(
        DatabaseTables.vehicleRegistrations,
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
    });
  }

  Future<int> deleteRegistration(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.vehicleRegistrations,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      final model = VehicleRegistrationModel.fromMap(existing.first);
      await Phase3IntegrationHelper.deleteLinkedExpense(txn, model.expenseId);
      await Phase3IntegrationHelper.deleteLinkedReminder(txn, model.reminderId);
      await StorageService.deleteFile(model.documentPath);
      return await txn.delete(DatabaseTables.vehicleRegistrations, where: 'id = ?', whereArgs: [id]);
    });
  }

  // ==================== DOCUMENTS ====================

  Future<List<VehicleDocumentModel>> getDocuments({
    String? vehicleId,
    String? category,
    String? status,
    String? searchQuery,
    String sortBy = 'updated_desc',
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
    if (status != null && status.isNotEmpty && status != 'all') {
      conditions.add('status = ?');
      args.add(status);
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add('(title LIKE ? OR document_number LIKE ? OR issuing_authority LIKE ? OR category LIKE ?)');
      args.addAll([q, q, q, q]);
    }

    String orderBy;
    switch (sortBy) {
      case 'expiry_asc':
        orderBy = 'CASE WHEN expiry_date IS NULL THEN 1 ELSE 0 END, expiry_date ASC';
        break;
      case 'title_asc':
        orderBy = 'title ASC';
        break;
      case 'updated_desc':
      default:
        orderBy = 'updated_at DESC';
    }

    final maps = await db.query(
      DatabaseTables.vehicleDocuments,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: orderBy,
    );

    return maps.map((e) {
      final m = VehicleDocumentModel.fromMap(e);
      final evaluated = m.evaluateStatus();
      return evaluated != m.status ? m.copyWith(status: evaluated) : m;
    }).toList();
  }

  Future<VehicleDocumentModel?> getDocumentById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.vehicleDocuments,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    final m = VehicleDocumentModel.fromMap(maps.first);
    final evaluated = m.evaluateStatus();
    return evaluated != m.status ? m.copyWith(status: evaluated) : m;
  }

  Future<String> insertDocument(VehicleDocumentModel doc) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
        txn,
        vehicleId: doc.vehicleId,
        title: 'Document Expiry: ${doc.title}',
        category: doc.category,
        description: '${doc.category} expires on ${doc.expiryDate}',
        priority: 'Medium',
        dueDate: doc.expiryDate,
        daysBefore: doc.reminderDaysBefore,
        enabled: doc.reminderEnabled && doc.expiryDate != null && doc.status != 'Archived',
      );
      final toInsert = doc.copyWith(
        reminderId: reminderId,
        status: doc.evaluateStatus(),
      );
      await txn.insert(
        DatabaseTables.vehicleDocuments,
        toInsert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return toInsert.id;
    });
  }

  Future<int> updateDocument(VehicleDocumentModel doc) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
        txn,
        existingReminderId: doc.reminderId,
        vehicleId: doc.vehicleId,
        title: 'Document Expiry: ${doc.title}',
        category: doc.category,
        description: '${doc.category} expires on ${doc.expiryDate}',
        priority: 'Medium',
        dueDate: doc.expiryDate,
        daysBefore: doc.reminderDaysBefore,
        enabled: doc.reminderEnabled && doc.expiryDate != null && doc.status != 'Archived',
      );
      final updated = doc.copyWith(
        reminderId: reminderId,
        status: doc.evaluateStatus(),
        updatedAt: DateTime.now().toIso8601String(),
      );
      return await txn.update(
        DatabaseTables.vehicleDocuments,
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
    });
  }

  Future<int> deleteDocument(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.vehicleDocuments,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      final model = VehicleDocumentModel.fromMap(existing.first);
      await Phase3IntegrationHelper.deleteLinkedReminder(txn, model.reminderId);
      await StorageService.deleteFile(model.filePath);
      return await txn.delete(DatabaseTables.vehicleDocuments, where: 'id = ?', whereArgs: [id]);
    });
  }
}
