import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../models/insurance_model.dart';
import '../services/storage_service.dart';
import 'phase3_integration_helper.dart';

class InsuranceRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ==================== POLICIES ====================

  Future<List<InsurancePolicyModel>> getPolicies({
    String? vehicleId,
    String? insuranceType,
    String? status,
    String? searchQuery,
    String? startDate,
    String? endDate,
    String sortBy = 'expiry_asc',
  }) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      conditions.add('vehicle_id = ?');
      args.add(vehicleId);
    }
    if (insuranceType != null && insuranceType.isNotEmpty && insuranceType != 'all') {
      conditions.add('insurance_type = ?');
      args.add(insuranceType);
    }
    if (status != null && status.isNotEmpty && status != 'all') {
      conditions.add('status = ?');
      args.add(status);
    }
    if (startDate != null && startDate.isNotEmpty) {
      conditions.add('start_date >= ?');
      args.add(startDate);
    }
    if (endDate != null && endDate.isNotEmpty) {
      conditions.add('expiry_date <= ?');
      args.add(endDate);
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add('(provider_name LIKE ? OR policy_name LIKE ? OR policy_number LIKE ? OR policyholder_name LIKE ?)');
      args.addAll([q, q, q, q]);
    }

    String orderBy;
    switch (sortBy) {
      case 'expiry_desc':
        orderBy = 'expiry_date DESC';
        break;
      case 'premium_desc':
        orderBy = 'premium_amount DESC';
        break;
      case 'premium_asc':
        orderBy = 'premium_amount ASC';
        break;
      case 'expiry_asc':
      default:
        orderBy = 'expiry_date ASC';
    }

    final maps = await db.query(
      DatabaseTables.insurancePolicies,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: orderBy,
    );

    return maps.map((e) {
      final model = InsurancePolicyModel.fromMap(e);
      final evaluated = model.evaluateStatus();
      return evaluated != model.status ? model.copyWith(status: evaluated) : model;
    }).toList();
  }

  Future<InsurancePolicyModel?> getPolicyById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.insurancePolicies,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    final model = InsurancePolicyModel.fromMap(maps.first);
    final evaluated = model.evaluateStatus();
    return evaluated != model.status ? model.copyWith(status: evaluated) : model;
  }

  Future<String> insertPolicy(InsurancePolicyModel policy, {bool enableReminder = true}) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? reminderId;
      if (enableReminder && policy.status != 'Cancelled' && policy.status != 'Archived') {
        reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
          txn,
          vehicleId: policy.vehicleId,
          title: 'Insurance Renewal: ${policy.providerName}',
          category: 'Insurance',
          description: 'Policy ${policy.policyNumber} expires on ${policy.expiryDate}',
          priority: 'High',
          dueDate: policy.expiryDate,
          daysBefore: policy.reminderDaysBefore,
          enabled: true,
        );
      }
      final toInsert = policy.copyWith(
        reminderId: reminderId,
        status: policy.evaluateStatus(),
      );
      await txn.insert(
        DatabaseTables.insurancePolicies,
        toInsert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return toInsert.id;
    });
  }

  Future<int> updatePolicy(InsurancePolicyModel policy, {bool enableReminder = true}) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final shouldRemind = enableReminder && policy.status != 'Cancelled' && policy.status != 'Archived';
      final reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
        txn,
        existingReminderId: policy.reminderId,
        vehicleId: policy.vehicleId,
        title: 'Insurance Renewal: ${policy.providerName}',
        category: 'Insurance',
        description: 'Policy ${policy.policyNumber} expires on ${policy.expiryDate}',
        priority: 'High',
        dueDate: policy.expiryDate,
        daysBefore: policy.reminderDaysBefore,
        enabled: shouldRemind,
      );
      final updated = policy.copyWith(
        reminderId: reminderId,
        status: policy.evaluateStatus(),
        updatedAt: DateTime.now().toIso8601String(),
      );
      return await txn.update(
        DatabaseTables.insurancePolicies,
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
    });
  }

  Future<int> deletePolicy(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.insurancePolicies,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;

      final model = InsurancePolicyModel.fromMap(existing.first);
      await Phase3IntegrationHelper.deleteLinkedReminder(txn, model.reminderId);

      // Clean up linked expenses of child payments before cascade deletes them
      final payments = await txn.query(
        DatabaseTables.insurancePayments,
        where: 'policy_id = ?',
        whereArgs: [id],
      );
      for (final p in payments) {
        await Phase3IntegrationHelper.deleteLinkedExpense(txn, p['expense_id'] as String?);
        await StorageService.deleteFile(p['receipt_path'] as String?);
      }

      await StorageService.deleteFile(model.policyDocumentPath);
      await StorageService.deleteFile(model.insuranceCardPath);

      return await txn.delete(
        DatabaseTables.insurancePolicies,
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  // ==================== PAYMENTS ====================

  Future<List<InsurancePaymentModel>> getPayments({String? policyId, String? vehicleId}) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];
    if (policyId != null && policyId.isNotEmpty) {
      conditions.add('policy_id = ?');
      args.add(policyId);
    }
    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      conditions.add('vehicle_id = ?');
      args.add(vehicleId);
    }
    final maps = await db.query(
      DatabaseTables.insurancePayments,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'payment_date DESC',
    );
    return maps.map((e) => InsurancePaymentModel.fromMap(e)).toList();
  }

  Future<String> insertPayment(
    InsurancePaymentModel payment, {
    required String policyTitle,
    bool recordAsExpense = true,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId;
      if (recordAsExpense && payment.amount > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          vehicleId: payment.vehicleId,
          title: 'Insurance: $policyTitle',
          categoryId: 'insurance',
          categoryName: 'Insurance',
          expenseDate: payment.paymentDate,
          amount: payment.amount,
          vendor: policyTitle,
          paymentMethodId: payment.paymentMethodId,
          paymentMethodName: payment.paymentMethodName,
          receiptPath: payment.receiptPath,
          notes: payment.notes ?? 'Insurance payment (${payment.paymentFrequency})',
        );
      }
      final toInsert = payment.copyWith(expenseId: expenseId);
      await txn.insert(
        DatabaseTables.insurancePayments,
        toInsert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return toInsert.id;
    });
  }

  Future<int> deletePayment(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.insurancePayments,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      await Phase3IntegrationHelper.deleteLinkedExpense(txn, existing.first['expense_id'] as String?);
      await StorageService.deleteFile(existing.first['receipt_path'] as String?);
      return await txn.delete(DatabaseTables.insurancePayments, where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<Map<String, dynamic>> getStatistics({String? vehicleId}) async {
    final db = await _dbHelper.database;
    final hasVehicle = vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all';
    final where = hasVehicle ? 'WHERE vehicle_id = ?' : '';
    final args = hasVehicle ? [vehicleId] : [];

    final currentYear = DateTime.now().year.toString();
    final currentMonth = DateTime.now().toIso8601String().substring(0, 7);

    final lifetimeRes = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0.0) as total, COUNT(*) as cnt FROM ${DatabaseTables.insurancePayments} $where',
      args,
    );
    final yearWhere = where.isEmpty ? "WHERE payment_date LIKE '$currentYear%'" : "$where AND payment_date LIKE '$currentYear%'";
    final yearRes = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0.0) as total FROM ${DatabaseTables.insurancePayments} $yearWhere',
      args,
    );
    final monthWhere = where.isEmpty ? "WHERE payment_date LIKE '$currentMonth%'" : "$where AND payment_date LIKE '$currentMonth%'";
    final monthRes = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0.0) as total FROM ${DatabaseTables.insurancePayments} $monthWhere',
      args,
    );

    return {
      'lifetimeTotal': (lifetimeRes.first['total'] as num?)?.toDouble() ?? 0.0,
      'paymentCount': lifetimeRes.first['cnt'] as int? ?? 0,
      'yearTotal': (yearRes.first['total'] as num?)?.toDouble() ?? 0.0,
      'monthTotal': (monthRes.first['total'] as num?)?.toDouble() ?? 0.0,
    };
  }
}
