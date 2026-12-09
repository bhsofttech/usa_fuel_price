import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/part_accessory_model.dart';
import '../services/storage_service.dart';
import 'phase3_integration_helper.dart';

class PartAccessoryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<VehiclePartModel>> getParts({
    String? vehicleId,
    String? category,
    String? status,
    bool? isAccessory,
    String? searchQuery,
    String sortBy = 'purchase_desc',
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
    if (isAccessory != null) {
      conditions.add('is_accessory = ?');
      args.add(isAccessory ? 1 : 0);
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add('(name LIKE ? OR brand LIKE ? OR model LIKE ? OR part_number LIKE ? OR vendor LIKE ?)');
      args.addAll([q, q, q, q, q]);
    }

    String orderBy;
    switch (sortBy) {
      case 'cost_desc':
        orderBy = '(purchase_price * quantity) DESC';
        break;
      case 'name_asc':
        orderBy = 'name ASC';
        break;
      case 'purchase_desc':
      default:
        orderBy = 'purchase_date DESC';
    }

    final maps = await db.query(
      DatabaseTables.vehiclePartsAccessories,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: orderBy,
    );
    return maps.map((e) => VehiclePartModel.fromMap(e)).toList();
  }

  Future<VehiclePartModel?> getPartById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.vehiclePartsAccessories,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return VehiclePartModel.fromMap(maps.first);
  }

  Future<String> insertPart(
    VehiclePartModel part, {
    bool recordAsExpense = true,
    bool enableWarrantyReminder = true,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId;
      final total = part.totalCost;
      if (recordAsExpense && total > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          vehicleId: part.vehicleId,
          title: '${part.isAccessory ? 'Accessory' : 'Part'}: ${part.name}',
          categoryId: part.isAccessory ? 'accessories' : 'repairs',
          categoryName: part.isAccessory ? 'Accessories' : 'Repairs - Parts',
          expenseDate: part.purchaseDate,
          amount: total,
          odometer: part.installationOdometer,
          vendor: part.vendor,
          receiptPath: part.receiptPath,
          notes: '${part.brand} ${part.model} (Qty: ${part.quantity})',
        );
      }

      String? reminderId;
      if (enableWarrantyReminder &&
          part.warrantyExpiryDate != null &&
          part.warrantyExpiryDate!.isNotEmpty &&
          (part.warrantyId == null || part.warrantyId!.isEmpty)) {
        reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
          txn,
          vehicleId: part.vehicleId,
          title: 'Part Warranty Expiry: ${part.name}',
          category: 'Warranty',
          description: 'Warranty for ${part.brand} ${part.model} expires on ${part.warrantyExpiryDate}',
          priority: 'Low',
          dueDate: part.warrantyExpiryDate,
          daysBefore: 30,
          enabled: true,
        );
      }

      if (part.installationOdometer != null) {
        await Phase3IntegrationHelper.updateVehicleOdometerIfHigher(
          txn,
          part.vehicleId,
          part.installationOdometer!,
        );
      }

      final toInsert = part.copyWith(expenseId: expenseId, reminderId: reminderId);
      await txn.insert(
        DatabaseTables.vehiclePartsAccessories,
        toInsert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return toInsert.id;
    });
  }

  Future<int> updatePart(
    VehiclePartModel part, {
    bool recordAsExpense = true,
    bool enableWarrantyReminder = true,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId = part.expenseId;
      final total = part.totalCost;
      if (recordAsExpense && total > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          existingExpenseId: part.expenseId,
          vehicleId: part.vehicleId,
          title: '${part.isAccessory ? 'Accessory' : 'Part'}: ${part.name}',
          categoryId: part.isAccessory ? 'accessories' : 'repairs',
          categoryName: part.isAccessory ? 'Accessories' : 'Repairs - Parts',
          expenseDate: part.purchaseDate,
          amount: total,
          odometer: part.installationOdometer,
          vendor: part.vendor,
          receiptPath: part.receiptPath,
          notes: '${part.brand} ${part.model} (Qty: ${part.quantity})',
        );
      } else if (part.expenseId != null) {
        await Phase3IntegrationHelper.deleteLinkedExpense(txn, part.expenseId);
        expenseId = null;
      }

      final shouldRemind = enableWarrantyReminder &&
          part.warrantyExpiryDate != null &&
          part.warrantyExpiryDate!.isNotEmpty &&
          (part.warrantyId == null || part.warrantyId!.isEmpty);
      final reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
        txn,
        existingReminderId: part.reminderId,
        vehicleId: part.vehicleId,
        title: 'Part Warranty Expiry: ${part.name}',
        category: 'Warranty',
        description: 'Warranty for ${part.brand} ${part.model} expires on ${part.warrantyExpiryDate}',
        priority: 'Low',
        dueDate: part.warrantyExpiryDate,
        daysBefore: 30,
        enabled: shouldRemind,
      );

      final updated = part.copyWith(
        expenseId: expenseId,
        reminderId: reminderId,
        updatedAt: DateTime.now().toIso8601String(),
      );
      return await txn.update(
        DatabaseTables.vehiclePartsAccessories,
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
    });
  }

  Future<int> deletePart(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.vehiclePartsAccessories,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      final model = VehiclePartModel.fromMap(existing.first);
      await Phase3IntegrationHelper.deleteLinkedExpense(txn, model.expenseId);
      await Phase3IntegrationHelper.deleteLinkedReminder(txn, model.reminderId);

      final installs = await txn.query(
        DatabaseTables.partInstallationRecords,
        where: 'part_id = ?',
        whereArgs: [id],
      );
      for (final inst in installs) {
        await Phase3IntegrationHelper.deleteLinkedExpense(txn, inst['expense_id'] as String?);
        await StorageService.deleteFile(inst['receipt_path'] as String?);
      }

      await StorageService.deleteFile(model.receiptPath);
      return await txn.delete(DatabaseTables.vehiclePartsAccessories, where: 'id = ?', whereArgs: [id]);
    });
  }

  // ==================== INSTALLATIONS ====================

  Future<List<PartInstallationModel>> getInstallations({String? partId, String? vehicleId}) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];
    if (partId != null && partId.isNotEmpty) {
      conditions.add('part_id = ?');
      args.add(partId);
    }
    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      conditions.add('vehicle_id = ?');
      args.add(vehicleId);
    }
    final maps = await db.query(
      DatabaseTables.partInstallationRecords,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'installation_date DESC',
    );
    return maps.map((e) => PartInstallationModel.fromMap(e)).toList();
  }

  Future<String> insertInstallation(
    PartInstallationModel inst, {
    required String partName,
    bool recordAsExpense = true,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId;
      if (recordAsExpense && inst.installationCost > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          vehicleId: inst.vehicleId,
          title: 'Part Install: $partName',
          categoryId: 'maintenance',
          categoryName: 'Maintenance - Part Installation',
          expenseDate: inst.installationDate,
          amount: inst.installationCost,
          odometer: inst.installationOdometer,
          vendor: inst.provider,
          receiptPath: inst.receiptPath,
          notes: inst.notes ?? 'Installed $partName',
        );
      }
      final map = inst.toMap();
      map['expense_id'] = expenseId;
      await txn.insert(
        DatabaseTables.partInstallationRecords,
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.update(
        DatabaseTables.vehiclePartsAccessories,
        {
          'status': 'Installed',
          'installation_date': inst.installationDate,
          'installation_odometer': inst.installationOdometer,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [inst.partId],
      );
      await Phase3IntegrationHelper.updateVehicleOdometerIfHigher(
        txn,
        inst.vehicleId,
        inst.installationOdometer,
      );
      return inst.id;
    });
  }

  Future<int> deleteInstallation(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.partInstallationRecords,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      await Phase3IntegrationHelper.deleteLinkedExpense(txn, existing.first['expense_id'] as String?);
      await StorageService.deleteFile(existing.first['receipt_path'] as String?);
      return await txn.delete(DatabaseTables.partInstallationRecords, where: 'id = ?', whereArgs: [id]);
    });
  }

  // ==================== REPLACEMENTS ====================

  Future<List<PartReplacementModel>> getReplacements({String? vehicleId}) async {
    final db = await _dbHelper.database;
    final hasV = vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all';
    final maps = await db.query(
      DatabaseTables.partReplacementRecords,
      where: hasV ? 'vehicle_id = ?' : null,
      whereArgs: hasV ? [vehicleId] : null,
      orderBy: 'replacement_date DESC',
    );
    return maps.map((e) => PartReplacementModel.fromMap(e)).toList();
  }

  Future<String> insertReplacement(
    PartReplacementModel rep, {
    required String description,
    bool recordAsExpense = true,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId;
      if (recordAsExpense && rep.totalCost > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          vehicleId: rep.vehicleId,
          title: 'Part Replacement: $description',
          categoryId: 'repairs',
          categoryName: 'Repairs - Part Replacement',
          expenseDate: rep.replacementDate,
          amount: rep.totalCost,
          odometer: rep.replacementOdometer,
          vendor: rep.vendor,
          notes: rep.notes ?? description,
        );
      }
      final map = rep.toMap();
      map['expense_id'] = expenseId;
      await txn.insert(
        DatabaseTables.partReplacementRecords,
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      if (rep.previousPartId != null && rep.previousPartId!.isNotEmpty) {
        await txn.update(
          DatabaseTables.vehiclePartsAccessories,
          {'status': 'Replaced', 'updated_at': DateTime.now().toIso8601String()},
          where: 'id = ?',
          whereArgs: [rep.previousPartId],
        );
      }
      await Phase3IntegrationHelper.updateVehicleOdometerIfHigher(
        txn,
        rep.vehicleId,
        rep.replacementOdometer,
      );
      return rep.id;
    });
  }

  Future<int> deleteReplacement(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.partReplacementRecords,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      await Phase3IntegrationHelper.deleteLinkedExpense(txn, existing.first['expense_id'] as String?);
      return await txn.delete(DatabaseTables.partReplacementRecords, where: 'id = ?', whereArgs: [id]);
    });
  }
}
