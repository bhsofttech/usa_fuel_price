import 'package:sqflite/sqflite.dart';
import '../../core/database/database_tables.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/id_generator.dart';
import '../models/expense_model.dart';
import '../models/maintenance_reminder_model.dart';
import '../services/notification_service.dart';

/// Shared transaction helpers for Phase 3 repositories to integrate with
/// Phase 1 Expenses and Phase 2 Reminders without duplicating logic.
class Phase3IntegrationHelper {
  Phase3IntegrationHelper._();

  /// Resolves a category ID or slug (e.g., `'insurance'`, `'loan_payments'`)
  /// to a valid `expense_categories.id` so `expenses.category_id` foreign keys
  /// never fail when `PRAGMA foreign_keys = ON` is active.
  static Future<String?> resolveExpenseCategoryId(
    DatabaseExecutor db,
    String? categoryIdOrSlug, {
    String? fallbackName,
  }) async {
    if (categoryIdOrSlug != null && categoryIdOrSlug.isNotEmpty) {
      final byId = await db.query(
        DatabaseTables.expenseCategories,
        columns: ['id'],
        where: 'id = ?',
        whereArgs: [categoryIdOrSlug],
        limit: 1,
      );
      if (byId.isNotEmpty) return byId.first['id'] as String?;

      final normalized = categoryIdOrSlug.replaceAll('_', ' ').trim().toLowerCase();
      final byName = await db.query(
        DatabaseTables.expenseCategories,
        columns: ['id'],
        where: 'LOWER(name) = ?',
        whereArgs: [normalized],
        limit: 1,
      );
      if (byName.isNotEmpty) return byName.first['id'] as String?;
    }

    if (fallbackName != null && fallbackName.isNotEmpty) {
      final prefix = fallbackName.split(' - ').first.trim().toLowerCase();
      final byFallback = await db.query(
        DatabaseTables.expenseCategories,
        columns: ['id'],
        where: 'LOWER(name) = ?',
        whereArgs: [prefix],
        limit: 1,
      );
      if (byFallback.isNotEmpty) return byFallback.first['id'] as String?;
    }

    final other = await db.query(
      DatabaseTables.expenseCategories,
      columns: ['id'],
      where: 'LOWER(name) = ?',
      whereArgs: ['other'],
      limit: 1,
    );
    if (other.isNotEmpty) return other.first['id'] as String?;
    return null;
  }

  static Future<String> upsertLinkedExpense(
    Transaction txn, {
    String? existingExpenseId,
    required String vehicleId,
    required String title,
    String? categoryId,
    required String categoryName,
    required String expenseDate,
    required double amount,
    double? odometer,
    String? vendor,
    String? paymentMethodId,
    String? paymentMethodName,
    String? receiptPath,
    String? notes,
  }) async {
    final now = DateTime.now().toIso8601String();
    final resolvedCategoryId = await resolveExpenseCategoryId(
      txn,
      categoryId,
      fallbackName: categoryName,
    );
    if (existingExpenseId != null && existingExpenseId.isNotEmpty) {
      await txn.update(
        DatabaseTables.expenses,
        {
          'vehicle_id': vehicleId,
          'title': title,
          'category_id': resolvedCategoryId,
          'category_name': categoryName,
          'expense_date': expenseDate,
          'amount': amount,
          'odometer': odometer,
          'vendor': vendor,
          'payment_method_id': paymentMethodId,
          'payment_method_name': paymentMethodName,
          'receipt_path': receiptPath,
          'notes': notes,
          'updated_at': now,
        },
        where: 'id = ?',
        whereArgs: [existingExpenseId],
      );
      return existingExpenseId;
    }

    final expenseId = IdGenerator.generate('exp');
    final expense = ExpenseModel(
      id: expenseId,
      vehicleId: vehicleId,
      title: title,
      categoryId: resolvedCategoryId,
      categoryName: categoryName,
      expenseDate: expenseDate,
      amount: amount,
      odometer: odometer,
      vendor: vendor,
      paymentMethodId: paymentMethodId,
      paymentMethodName: paymentMethodName,
      receiptPath: receiptPath,
      notes: notes,
      createdAt: now,
      updatedAt: now,
    );
    await txn.insert(
      DatabaseTables.expenses,
      expense.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return expenseId;
  }

  static Future<void> deleteLinkedExpense(Transaction txn, String? expenseId) async {
    if (expenseId == null || expenseId.isEmpty) return;
    await txn.delete(
      DatabaseTables.expenses,
      where: 'id = ?',
      whereArgs: [expenseId],
    );
  }

  static Future<String?> upsertLinkedReminder(
    Transaction txn, {
    String? existingReminderId,
    required String vehicleId,
    required String title,
    required String category,
    String? description,
    String priority = 'Medium',
    String? dueDate,
    double? dueOdometer,
    int daysBefore = 30,
    bool enabled = true,
  }) async {
    if (!enabled || (dueDate == null && dueOdometer == null)) {
      if (existingReminderId != null && existingReminderId.isNotEmpty) {
        await txn.delete(
          DatabaseTables.maintenanceReminders,
          where: 'id = ?',
          whereArgs: [existingReminderId],
        );
        await NotificationService.instance.cancelNotification(existingReminderId.hashCode);
      }
      return null;
    }

    final now = DateTime.now().toIso8601String();
    String reminderType = 'Date-Based Reminder';
    if (dueDate != null && dueOdometer != null) {
      reminderType = 'Date and Mileage-Based Reminder';
    } else if (dueOdometer != null) {
      reminderType = 'Mileage-Based Reminder';
    }

    String? effectiveDueDate = dueDate;
    if (dueDate != null && daysBefore > 0) {
      final parsed = DateTime.tryParse(dueDate);
      if (parsed != null) {
        final notifyDate = parsed.subtract(Duration(days: daysBefore));
        effectiveDueDate = AppFormatters.dateToIso(
          notifyDate.isBefore(DateTime.now()) ? parsed : notifyDate,
        );
      }
    }

    final reminderId = (existingReminderId != null && existingReminderId.isNotEmpty)
        ? existingReminderId
        : IdGenerator.generate('rem');

    final reminder = MaintenanceReminderModel(
      id: reminderId,
      vehicleId: vehicleId,
      title: title,
      category: category,
      description: description,
      priority: priority,
      dueDate: effectiveDueDate,
      dueOdometer: dueOdometer,
      reminderType: reminderType,
      notificationEnabled: enabled,
      status: 'Upcoming',
      createdAt: now,
      updatedAt: now,
    );

    await txn.insert(
      DatabaseTables.maintenanceReminders,
      reminder.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    if (effectiveDueDate != null) {
      final dt = DateTime.tryParse(effectiveDueDate);
      if (dt != null) {
        await NotificationService.instance.scheduleNotification(
          id: reminderId.hashCode,
          title: title,
          body: description ?? '$category reminder due on ${AppFormatters.date(dt)}',
          scheduledDate: dt,
          payload: reminderId,
        );
      }
    }

    return reminderId;
  }

  static Future<void> deleteLinkedReminder(Transaction txn, String? reminderId) async {
    if (reminderId == null || reminderId.isEmpty) return;
    await txn.delete(
      DatabaseTables.maintenanceReminders,
      where: 'id = ?',
      whereArgs: [reminderId],
    );
    await NotificationService.instance.cancelNotification(reminderId.hashCode);
  }

  static Future<void> updateVehicleOdometerIfHigher(
    Transaction txn,
    String vehicleId,
    double odometer,
  ) async {
    final vehicleMap = await txn.query(
      DatabaseTables.vehicles,
      columns: ['current_odometer'],
      where: 'id = ?',
      whereArgs: [vehicleId],
      limit: 1,
    );
    if (vehicleMap.isNotEmpty) {
      final currentOdo = (vehicleMap.first['current_odometer'] as num).toDouble();
      if (odometer > currentOdo) {
        await txn.update(
          DatabaseTables.vehicles,
          {
            'current_odometer': odometer,
            'updated_at': DateTime.now().toIso8601String(),
          },
          where: 'id = ?',
          whereArgs: [vehicleId],
        );
      }
    }
  }
}
