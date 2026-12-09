import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/vehicle_inspection_model.dart';
import '../services/storage_service.dart';
import 'phase3_integration_helper.dart';

class VehicleInspectionRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<VehicleInspectionModel>> getInspections({
    String? vehicleId,
    String? inspectionType,
    String? result,
    String? status,
    String? searchQuery,
    String sortBy = 'date_desc',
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
    if (result != null && result.isNotEmpty && result != 'all') {
      conditions.add('result = ?');
      args.add(result);
    }
    if (status != null && status.isNotEmpty && status != 'all') {
      conditions.add('status = ?');
      args.add(status);
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add('(title LIKE ? OR provider LIKE ? OR certificate_number LIKE ? OR location LIKE ?)');
      args.addAll([q, q, q, q]);
    }

    String orderBy;
    switch (sortBy) {
      case 'expiry_asc':
        orderBy = 'CASE WHEN certificate_expiry_date IS NULL THEN 1 ELSE 0 END, certificate_expiry_date ASC';
        break;
      case 'cost_desc':
        orderBy = 'cost DESC';
        break;
      case 'date_desc':
      default:
        orderBy = 'inspection_date DESC';
    }

    final maps = await db.query(
      DatabaseTables.vehicleInspectionRecords,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: orderBy,
    );
    return maps.map((e) => VehicleInspectionModel.fromMap(e)).toList();
  }

  Future<VehicleInspectionModel?> getInspectionById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.vehicleInspectionRecords,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return VehicleInspectionModel.fromMap(maps.first);
  }

  Future<String> insertInspection(
    VehicleInspectionModel inspection, {
    bool recordAsExpense = true,
    bool enableReminder = true,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId;
      if (recordAsExpense && inspection.cost > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          vehicleId: inspection.vehicleId,
          title: 'Inspection: ${inspection.title}',
          categoryId: 'inspection',
          categoryName: 'Inspection',
          expenseDate: inspection.inspectionDate,
          amount: inspection.cost,
          odometer: inspection.odometer,
          vendor: inspection.provider,
          paymentMethodId: inspection.paymentMethodId,
          paymentMethodName: inspection.paymentMethodName,
          receiptPath: inspection.documentPath,
          notes: '${inspection.inspectionType} - ${inspection.result}',
        );
      }

      String? reminderId;
      if (enableReminder &&
          inspection.certificateExpiryDate != null &&
          inspection.certificateExpiryDate!.isNotEmpty &&
          inspection.status != 'Cancelled') {
        reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
          txn,
          vehicleId: inspection.vehicleId,
          title: 'Inspection Certificate Expiry: ${inspection.title}',
          category: 'Inspection',
          description: '${inspection.inspectionType} certificate expires on ${inspection.certificateExpiryDate}',
          priority: 'High',
          dueDate: inspection.certificateExpiryDate,
          daysBefore: inspection.reminderDaysBefore,
          enabled: true,
        );
      }

      await Phase3IntegrationHelper.updateVehicleOdometerIfHigher(
        txn,
        inspection.vehicleId,
        inspection.odometer,
      );

      final toInsert = inspection.copyWith(expenseId: expenseId, reminderId: reminderId);
      await txn.insert(
        DatabaseTables.vehicleInspectionRecords,
        toInsert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return toInsert.id;
    });
  }

  Future<int> updateInspection(
    VehicleInspectionModel inspection, {
    bool recordAsExpense = true,
    bool enableReminder = true,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId = inspection.expenseId;
      if (recordAsExpense && inspection.cost > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          existingExpenseId: inspection.expenseId,
          vehicleId: inspection.vehicleId,
          title: 'Inspection: ${inspection.title}',
          categoryId: 'inspection',
          categoryName: 'Inspection',
          expenseDate: inspection.inspectionDate,
          amount: inspection.cost,
          odometer: inspection.odometer,
          vendor: inspection.provider,
          paymentMethodId: inspection.paymentMethodId,
          paymentMethodName: inspection.paymentMethodName,
          receiptPath: inspection.documentPath,
          notes: '${inspection.inspectionType} - ${inspection.result}',
        );
      } else if (inspection.expenseId != null) {
        await Phase3IntegrationHelper.deleteLinkedExpense(txn, inspection.expenseId);
        expenseId = null;
      }

      final shouldRemind = enableReminder &&
          inspection.certificateExpiryDate != null &&
          inspection.certificateExpiryDate!.isNotEmpty &&
          inspection.status != 'Cancelled';
      final reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
        txn,
        existingReminderId: inspection.reminderId,
        vehicleId: inspection.vehicleId,
        title: 'Inspection Certificate Expiry: ${inspection.title}',
        category: 'Inspection',
        description: '${inspection.inspectionType} certificate expires on ${inspection.certificateExpiryDate}',
        priority: 'High',
        dueDate: inspection.certificateExpiryDate,
        daysBefore: inspection.reminderDaysBefore,
        enabled: shouldRemind,
      );

      await Phase3IntegrationHelper.updateVehicleOdometerIfHigher(
        txn,
        inspection.vehicleId,
        inspection.odometer,
      );

      final updated = inspection.copyWith(
        expenseId: expenseId,
        reminderId: reminderId,
        updatedAt: DateTime.now().toIso8601String(),
      );
      return await txn.update(
        DatabaseTables.vehicleInspectionRecords,
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
    });
  }

  Future<int> deleteInspection(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.vehicleInspectionRecords,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      final model = VehicleInspectionModel.fromMap(existing.first);
      await Phase3IntegrationHelper.deleteLinkedExpense(txn, model.expenseId);
      await Phase3IntegrationHelper.deleteLinkedReminder(txn, model.reminderId);
      await StorageService.deleteFile(model.documentPath);
      return await txn.delete(DatabaseTables.vehicleInspectionRecords, where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<Map<String, dynamic>> getStatistics({String? vehicleId}) async {
    final db = await _dbHelper.database;
    final hasV = vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all';
    final where = hasV ? 'WHERE vehicle_id = ?' : '';
    final args = hasV ? [vehicleId] : [];
    final res = await db.rawQuery(
      'SELECT COUNT(*) as cnt, COALESCE(SUM(cost), 0.0) as total FROM ${DatabaseTables.vehicleInspectionRecords} $where',
      args,
    );
    return {
      'count': res.first['cnt'] as int? ?? 0,
      'totalCost': (res.first['total'] as num?)?.toDouble() ?? 0.0,
    };
  }
}
