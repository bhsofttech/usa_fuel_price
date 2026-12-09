import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../../core/utils/formatters.dart';
import '../models/loan_lease_model.dart';
import '../services/storage_service.dart';
import 'phase3_integration_helper.dart';

class LoanLeaseRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ==================== LOANS ====================

  Future<List<VehicleLoanModel>> getLoans({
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
      conditions.add('(lender_name LIKE ? OR account_reference LIKE ?)');
      args.addAll([q, q]);
    }

    final maps = await db.query(
      DatabaseTables.vehicleLoans,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'start_date DESC',
    );
    return maps.map((e) => VehicleLoanModel.fromMap(e)).toList();
  }

  Future<VehicleLoanModel?> getLoanById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.vehicleLoans,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return VehicleLoanModel.fromMap(maps.first);
  }

  String _nextDueDate(int dueDay) {
    final now = DateTime.now();
    var target = DateTime(now.year, now.month, dueDay.clamp(1, 28));
    if (target.isBefore(DateTime(now.year, now.month, now.day))) {
      target = DateTime(now.year, now.month + 1, dueDay.clamp(1, 28));
    }
    return AppFormatters.dateToIso(target);
  }

  Future<String> insertLoan(VehicleLoanModel loan, {bool enableReminder = true}) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? reminderId;
      if (enableReminder && loan.status == 'Active') {
        reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
          txn,
          vehicleId: loan.vehicleId,
          title: 'Loan Payment Due: ${loan.lenderName}',
          category: 'Loan Payments',
          description: 'Monthly payment of ${AppFormatters.currency(loan.monthlyPayment)} due on day ${loan.paymentDueDay}',
          priority: 'High',
          dueDate: _nextDueDate(loan.paymentDueDay),
          daysBefore: 3,
          enabled: true,
        );
      }
      final toInsert = loan.copyWith(reminderId: reminderId);
      await txn.insert(
        DatabaseTables.vehicleLoans,
        toInsert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return toInsert.id;
    });
  }

  Future<int> updateLoan(VehicleLoanModel loan, {bool enableReminder = true}) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
        txn,
        existingReminderId: loan.reminderId,
        vehicleId: loan.vehicleId,
        title: 'Loan Payment Due: ${loan.lenderName}',
        category: 'Loan Payments',
        description: 'Monthly payment of ${AppFormatters.currency(loan.monthlyPayment)} due on day ${loan.paymentDueDay}',
        priority: 'High',
        dueDate: _nextDueDate(loan.paymentDueDay),
        daysBefore: 3,
        enabled: enableReminder && loan.status == 'Active',
      );
      final updated = loan.copyWith(
        reminderId: reminderId,
        updatedAt: DateTime.now().toIso8601String(),
      );
      return await txn.update(
        DatabaseTables.vehicleLoans,
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
    });
  }

  Future<int> deleteLoan(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.vehicleLoans,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      final loan = VehicleLoanModel.fromMap(existing.first);
      await Phase3IntegrationHelper.deleteLinkedReminder(txn, loan.reminderId);

      final payments = await txn.query(
        DatabaseTables.loanPayments,
        where: 'loan_id = ?',
        whereArgs: [id],
      );
      for (final p in payments) {
        await Phase3IntegrationHelper.deleteLinkedExpense(txn, p['expense_id'] as String?);
        await StorageService.deleteFile(p['receipt_path'] as String?);
      }
      await StorageService.deleteFile(loan.documentPath);
      return await txn.delete(DatabaseTables.vehicleLoans, where: 'id = ?', whereArgs: [id]);
    });
  }

  // ==================== LOAN PAYMENTS ====================

  Future<List<LoanPaymentModel>> getLoanPayments({String? loanId, String? vehicleId}) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];
    if (loanId != null && loanId.isNotEmpty) {
      conditions.add('loan_id = ?');
      args.add(loanId);
    }
    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      conditions.add('vehicle_id = ?');
      args.add(vehicleId);
    }
    final maps = await db.query(
      DatabaseTables.loanPayments,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'payment_date DESC',
    );
    return maps.map((e) => LoanPaymentModel.fromMap(e)).toList();
  }

  Future<String> insertLoanPayment(
    LoanPaymentModel payment, {
    required String lenderName,
    bool recordAsExpense = true,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId;
      if (recordAsExpense && payment.amount > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          vehicleId: payment.vehicleId,
          title: 'Loan Payment: $lenderName',
          categoryId: 'loan_payments',
          categoryName: 'Loan Payments',
          expenseDate: payment.paymentDate,
          amount: payment.amount,
          vendor: lenderName,
          paymentMethodId: payment.paymentMethodId,
          paymentMethodName: payment.paymentMethodName,
          receiptPath: payment.receiptPath,
          notes: payment.notes ?? 'Vehicle loan payment',
        );
      }
      final map = payment.toMap();
      map['expense_id'] = expenseId;
      await txn.insert(
        DatabaseTables.loanPayments,
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return payment.id;
    });
  }

  Future<int> deleteLoanPayment(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.loanPayments,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      await Phase3IntegrationHelper.deleteLinkedExpense(txn, existing.first['expense_id'] as String?);
      await StorageService.deleteFile(existing.first['receipt_path'] as String?);
      return await txn.delete(DatabaseTables.loanPayments, where: 'id = ?', whereArgs: [id]);
    });
  }

  /// Calculates estimated remaining balance without claiming exact lender payoff.
  Future<Map<String, dynamic>> getLoanBalanceSummary(VehicleLoanModel loan) async {
    final payments = await getLoanPayments(loanId: loan.id);
    double totalPaid = 0.0;
    double principalPaid = 0.0;
    double interestPaid = 0.0;
    bool hasExactPrincipal = false;

    for (final p in payments) {
      totalPaid += p.amount;
      if (p.principalAmount != null) {
        hasExactPrincipal = true;
        principalPaid += p.principalAmount!;
      }
      if (p.interestAmount != null) {
        interestPaid += p.interestAmount!;
      }
    }

    final financed = loan.financedAmount;
    final estimatedRemaining = hasExactPrincipal
        ? (financed - principalPaid).clamp(0.0, double.infinity)
        : (financed - totalPaid).clamp(0.0, double.infinity);

    return {
      'paymentCount': payments.length,
      'totalPaid': totalPaid,
      'principalPaid': principalPaid,
      'interestPaid': interestPaid,
      'estimatedRemaining': estimatedRemaining,
      'manualRemaining': loan.manualRemainingBalance,
      'hasExactPrincipal': hasExactPrincipal,
    };
  }

  // ==================== LEASES ====================

  Future<List<VehicleLeaseModel>> getLeases({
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
      conditions.add('(leasing_provider LIKE ? OR lease_reference LIKE ?)');
      args.addAll([q, q]);
    }

    final maps = await db.query(
      DatabaseTables.vehicleLeases,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'start_date DESC',
    );
    return maps.map((e) => VehicleLeaseModel.fromMap(e)).toList();
  }

  Future<VehicleLeaseModel?> getLeaseById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.vehicleLeases,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return VehicleLeaseModel.fromMap(maps.first);
  }

  Future<String> insertLease(VehicleLeaseModel lease, {bool enableReminder = true}) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? reminderId;
      if (enableReminder && lease.status == 'Active') {
        reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
          txn,
          vehicleId: lease.vehicleId,
          title: 'Lease End / Payment: ${lease.leasingProvider}',
          category: 'Lease Payments',
          description: 'Lease ends ${lease.endDate}; monthly payment ${AppFormatters.currency(lease.monthlyPayment)} due day ${lease.paymentDueDay}',
          priority: 'High',
          dueDate: _nextDueDate(lease.paymentDueDay),
          daysBefore: 3,
          enabled: true,
        );
      }
      final toInsert = lease.copyWith(reminderId: reminderId);
      await txn.insert(
        DatabaseTables.vehicleLeases,
        toInsert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return toInsert.id;
    });
  }

  Future<int> updateLease(VehicleLeaseModel lease, {bool enableReminder = true}) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final reminderId = await Phase3IntegrationHelper.upsertLinkedReminder(
        txn,
        existingReminderId: lease.reminderId,
        vehicleId: lease.vehicleId,
        title: 'Lease End / Payment: ${lease.leasingProvider}',
        category: 'Lease Payments',
        description: 'Lease ends ${lease.endDate}; monthly payment ${AppFormatters.currency(lease.monthlyPayment)} due day ${lease.paymentDueDay}',
        priority: 'High',
        dueDate: _nextDueDate(lease.paymentDueDay),
        daysBefore: 3,
        enabled: enableReminder && lease.status == 'Active',
      );
      final updated = lease.copyWith(
        reminderId: reminderId,
        updatedAt: DateTime.now().toIso8601String(),
      );
      return await txn.update(
        DatabaseTables.vehicleLeases,
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
    });
  }

  Future<int> deleteLease(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.vehicleLeases,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      final lease = VehicleLeaseModel.fromMap(existing.first);
      await Phase3IntegrationHelper.deleteLinkedReminder(txn, lease.reminderId);

      final payments = await txn.query(
        DatabaseTables.leasePayments,
        where: 'lease_id = ?',
        whereArgs: [id],
      );
      for (final p in payments) {
        await Phase3IntegrationHelper.deleteLinkedExpense(txn, p['expense_id'] as String?);
        await StorageService.deleteFile(p['receipt_path'] as String?);
      }
      await StorageService.deleteFile(lease.documentPath);
      return await txn.delete(DatabaseTables.vehicleLeases, where: 'id = ?', whereArgs: [id]);
    });
  }

  // ==================== LEASE PAYMENTS ====================

  Future<List<LeasePaymentModel>> getLeasePayments({String? leaseId, String? vehicleId}) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <dynamic>[];
    if (leaseId != null && leaseId.isNotEmpty) {
      conditions.add('lease_id = ?');
      args.add(leaseId);
    }
    if (vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all') {
      conditions.add('vehicle_id = ?');
      args.add(vehicleId);
    }
    final maps = await db.query(
      DatabaseTables.leasePayments,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'payment_date DESC',
    );
    return maps.map((e) => LeasePaymentModel.fromMap(e)).toList();
  }

  Future<String> insertLeasePayment(
    LeasePaymentModel payment, {
    required String providerName,
    bool recordAsExpense = true,
  }) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      String? expenseId;
      if (recordAsExpense && payment.amount > 0) {
        expenseId = await Phase3IntegrationHelper.upsertLinkedExpense(
          txn,
          vehicleId: payment.vehicleId,
          title: 'Lease Payment: $providerName',
          categoryId: 'lease_payments',
          categoryName: 'Lease Payments',
          expenseDate: payment.paymentDate,
          amount: payment.amount,
          vendor: providerName,
          paymentMethodId: payment.paymentMethodId,
          paymentMethodName: payment.paymentMethodName,
          receiptPath: payment.receiptPath,
          notes: payment.notes ?? 'Vehicle lease payment',
        );
      }
      final map = payment.toMap();
      map['expense_id'] = expenseId;
      await txn.insert(
        DatabaseTables.leasePayments,
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return payment.id;
    });
  }

  Future<int> deleteLeasePayment(String id) async {
    final db = await _dbHelper.database;
    return await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseTables.leasePayments,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return 0;
      await Phase3IntegrationHelper.deleteLinkedExpense(txn, existing.first['expense_id'] as String?);
      await StorageService.deleteFile(existing.first['receipt_path'] as String?);
      return await txn.delete(DatabaseTables.leasePayments, where: 'id = ?', whereArgs: [id]);
    });
  }
}
