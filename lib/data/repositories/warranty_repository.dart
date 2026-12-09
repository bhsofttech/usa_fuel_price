import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/warranty_model.dart';
import '../services/storage_service.dart';
import 'phase3_integration_helper.dart';

class WarrantyRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<VehicleWarrantyModel>> getWarranties({
    String? vehicleId,
    String? warrantyType,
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
    if (warrantyType != null && warrantyType.isNotEmpty && warrantyType != 'all') {
      conditions.add('warranty_type = ?');
      args.add(warrantyType);
    }
    if (status != null && status.isNotEmpty && status != 'all') {
      conditions.add('status = ?');
      args.add(status);
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add('(warranty_name LIKE ? OR provider LIKE ? OR reference_number LIKE ?)');
      args.addAll([q, q, q]);
    }

    final orderBy = sortBy == 'expiry_desc' ? 'expiry_date DESC' : 'expiry_date ASC';
    final maps = await db.query(
      DatabaseTables.vehicleWarranties,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: orderBy,
    );

    return maps.map((e) {
      final m = VehicleWarrantyModel.fromMap(e);
      final evaluated = m.evaluateStatus();
      return evaluated != m.status ? m.copyWith(status: evaluated) : m;
    }).toList();
  }

  Future<VehicleWarrantyModel?> getWarrantyById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.vehicleWarranties,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    final m = VehicleWarrantyModel.fromMap(maps.first);
    final evaluated = m.evaluateStatus();
    return evaluated != m.status ? m.copyWith(status: evaluated) : m;
  }

  Future<String> insertWarranty(
    VehicleWarrantyModel warranty, {
    bool recordAsExpense = false,
    bool enableReminder = true,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId;
      if (recordAsExpense && warranty.cost != null && warranty.cost! > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          vehicleId: warranty.vehicleId,
          title: 'Warranty: ${warranty.warrantyName}',
          categoryId: 'other',
          categoryName: 'Other - Warranty',
          expenseDate: warranty.startDate,
          amount: warranty.cost!,
          vendor: warranty.provider,
          receiptPath: warranty.documentPath,
          notes: '${warranty.warrantyType} (${warranty.duration})',
        );
      }

      String? reminderId;
      if (enableReminder && warranty.status != 'Cancelled' && warranty.status != 'Archived') {
        reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
          txn,
          vehicleId: warranty.vehicleId,
          title: 'Warranty Expiry: ${warranty.warrantyName}',
          category: 'Warranty',
          description: '${warranty.warrantyType} with ${warranty.provider} expires ${warranty.expiryDate}',
          priority: 'Medium',
          dueDate: warranty.expiryDate,
          dueOdometer: warranty.mileageLimit,
          daysBefore: warranty.reminderDaysBefore,
          enabled: true,
        );
      }

      final toInsert = warranty.copyWith(
        expenseId: expenseId,
        reminderId: reminderId,
        status: warranty.evaluateStatus(),
      );
      await txn.insert(
        DatabaseTables.vehicleWarranties,
        toInsert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return toInsert.id;
    });
  }

  Future<int> updateWarranty(
    VehicleWarrantyModel warranty, {
    bool recordAsExpense = false,
    bool enableReminder = true,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId = warranty.expenseId;
      if (recordAsExpense && warranty.cost != null && warranty.cost! > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          existingExpenseId: warranty.expenseId,
          vehicleId: warranty.vehicleId,
          title: 'Warranty: ${warranty.warrantyName}',
          categoryId: 'other',
          categoryName: 'Other - Warranty',
          expenseDate: warranty.startDate,
          amount: warranty.cost!,
          vendor: warranty.provider,
          receiptPath: warranty.documentPath,
          notes: '${warranty.warrantyType} (${warranty.duration})',
        );
      } else if (warranty.expenseId != null) {
        await Phase3IntegrationHelper.deleteLinkedExpense(txn, warranty.expenseId);
        expenseId = null;
      }

      final shouldRemind = enableReminder && warranty.status != 'Cancelled' && warranty.status != 'Archived';
      final reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
        txn,
        existingReminderId: warranty.reminderId,
        vehicleId: warranty.vehicleId,
        title: 'Warranty Expiry: ${warranty.warrantyName}',
        category: 'Warranty',
        description: '${warranty.warrantyType} with ${warranty.provider} expires ${warranty.expiryDate}',
        priority: 'Medium',
        dueDate: warranty.expiryDate,
        dueOdometer: warranty.mileageLimit,
        daysBefore: warranty.reminderDaysBefore,
        enabled: shouldRemind,
      );

      final updated = warranty.copyWith(
        expenseId: expenseId,
        reminderId: reminderId,
        status: warranty.evaluateStatus(),
        updatedAt: DateTime.now().toIso8601String(),
      );
      return await txn.update(
        DatabaseTables.vehicleWarranties,
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
    });
  }

  Future<int> deleteWarranty(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.vehicleWarranties,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      final model = VehicleWarrantyModel.fromMap(existing.first);
      await Phase3IntegrationHelper.deleteLinkedExpense(txn, model.expenseId);
      await Phase3IntegrationHelper.deleteLinkedReminder(txn, model.reminderId);

      final claims = await txn.query(
        DatabaseTables.warrantyClaims,
        where: 'warranty_id = ?',
        whereArgs: [id],
      );
      for (final c in claims) {
        await StorageService.deleteFile(c['document_path'] as String?);
      }

      await StorageService.deleteFile(model.documentPath);
      return await txn.delete(DatabaseTables.vehicleWarranties, where: 'id = ?', whereArgs: [id]);
    });
  }

  // ==================== CLAIMS ====================

  Future<List<WarrantyClaimModel>> getClaims({String? warrantyId, String? vehicleId, String? status}) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];
    if (warrantyId != null && warrantyId.isNotEmpty) {
      conditions.add('warranty_id = ?');
      args.add(warrantyId);
    }
    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      conditions.add('vehicle_id = ?');
      args.add(vehicleId);
    }
    if (status != null && status.isNotEmpty && status != 'all') {
      conditions.add('status = ?');
      args.add(status);
    }
    final maps = await db.query(
      DatabaseTables.warrantyClaims,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'claim_date DESC',
    );
    return maps.map((e) => WarrantyClaimModel.fromMap(e)).toList();
  }

  Future<String> insertClaim(WarrantyClaimModel claim) async {
    final db = await _dbHelper.database;
    await db.insert(
      DatabaseTables.warrantyClaims,
      claim.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return claim.id;
  }

  Future<int> updateClaim(WarrantyClaimModel claim) async {
    final db = await _dbHelper.database;
    return await db.update(
      DatabaseTables.warrantyClaims,
      claim.toMap(),
      where: 'id = ?',
      whereArgs: [claim.id],
    );
  }

  Future<int> deleteClaim(String id) async {
    final db = await _dbHelper.database;
    final existing = await db.query(
      DatabaseTables.warrantyClaims,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      await StorageService.deleteFile(existing.first['document_path'] as String?);
    }
    return await db.delete(DatabaseTables.warrantyClaims, where: 'id = ?', whereArgs: [id]);
  }
}
