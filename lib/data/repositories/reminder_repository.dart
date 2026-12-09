import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/database_tables.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/id_generator.dart';
import '../models/maintenance_record_model.dart';
import '../models/maintenance_reminder_model.dart';
import '../services/notification_service.dart';
import 'vehicle_repository.dart';

class ReminderRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final VehicleRepository _vehicleRepository = VehicleRepository();

  Future<List<MaintenanceReminderModel>> getReminders({
    String? vehicleId,
    String? status, // 'all', 'Upcoming', 'Overdue', 'Completed', etc.
    String? priority,
    String? searchQuery,
    String? sortBy, // 'due_asc', 'due_desc', 'priority_desc'
  }) async {
    final db = await _dbHelper.database;
    final List<String> conditions = [];
    final List<dynamic> args = [];

    if (vehicleId != null && vehicleId != 'all') {
      conditions.add('vehicle_id = ?');
      args.add(vehicleId);
    }

    if (status != null && status != 'all') {
      conditions.add('status = ?');
      args.add(status);
    }

    if (priority != null && priority != 'all') {
      conditions.add('priority = ?');
      args.add(priority);
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = '%${searchQuery.trim()}%';
      conditions.add('(title LIKE ? OR category LIKE ? OR description LIKE ?)');
      args.addAll([q, q, q]);
    }

    String orderBy = 'due_date ASC, created_at DESC';
    if (sortBy != null) {
      switch (sortBy) {
        case 'due_asc':
          orderBy = 'due_date ASC';
          break;
        case 'due_desc':
          orderBy = 'due_date DESC';
          break;
        case 'priority_desc':
          orderBy = "CASE priority WHEN 'Critical' THEN 1 WHEN 'High' THEN 2 WHEN 'Medium' THEN 3 ELSE 4 END ASC";
          break;
      }
    }

    final where = conditions.isNotEmpty ? conditions.join(' AND ') : null;
    final maps = await db.query(
      DatabaseTables.maintenanceReminders,
      where: where,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: orderBy,
    );

    final reminders = maps.map((e) => MaintenanceReminderModel.fromMap(e)).toList();

    // Dynamically evaluate and update statuses against vehicle odometers
    final vehicles = await _vehicleRepository.getAllVehicles();
    final Map<String, double> vehicleOdometers = {for (var v in vehicles) v.id: v.currentOdometer};

    return reminders.map((r) {
      final currentOdo = vehicleOdometers[r.vehicleId] ?? 0.0;
      final evaluated = r.evaluateStatus(currentOdo);
      if (evaluated != r.status && r.status != 'Completed' && r.status != 'Cancelled') {
        // update in background
        db.update(
          DatabaseTables.maintenanceReminders,
          {'status': evaluated},
          where: 'id = ?',
          whereArgs: [r.id],
        );
        return r.copyWith(status: evaluated);
      }
      return r;
    }).toList();
  }

  Future<MaintenanceReminderModel?> getReminderById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseTables.maintenanceReminders,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return MaintenanceReminderModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> insertReminder(MaintenanceReminderModel reminder) async {
    final db = await _dbHelper.database;
    final res = await db.insert(
      DatabaseTables.maintenanceReminders,
      reminder.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Schedule notification if enabled and date is provided
    if (reminder.notificationEnabled && reminder.dueDate != null) {
      final due = DateTime.tryParse(reminder.dueDate!);
      if (due != null) {
        await NotificationService.instance.scheduleNotification(
          id: reminder.id.hashCode,
          title: 'Service Due: ${reminder.title}',
          body: '${reminder.category} reminder due on ${AppFormatters.date(due)}',
          scheduledDate: due,
        );
      }
    }

    return res;
  }

  Future<int> updateReminder(MaintenanceReminderModel reminder) async {
    final db = await _dbHelper.database;
    final res = await db.update(
      DatabaseTables.maintenanceReminders,
      reminder.toMap(),
      where: 'id = ?',
      whereArgs: [reminder.id],
    );

    // Update notification
    await NotificationService.instance.cancelNotification(reminder.id.hashCode);
    if (reminder.notificationEnabled && reminder.dueDate != null && reminder.status != 'Completed' && reminder.status != 'Cancelled') {
      final due = DateTime.tryParse(reminder.dueDate!);
      if (due != null) {
        await NotificationService.instance.scheduleNotification(
          id: reminder.id.hashCode,
          title: 'Service Due: ${reminder.title}',
          body: '${reminder.category} reminder due on ${AppFormatters.date(due)}',
          scheduledDate: due,
        );
      }
    }

    return res;
  }

  Future<int> deleteReminder(String id) async {
    final db = await _dbHelper.database;
    await NotificationService.instance.cancelNotification(id.hashCode);
    return await db.delete(
      DatabaseTables.maintenanceReminders,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> snoozeReminder(String id, int days) async {
    final db = await _dbHelper.database;
    final snoozeDate = DateTime.now().add(Duration(days: days));
    await db.update(
      DatabaseTables.maintenanceReminders,
      {
        'status': 'Snoozed',
        'snooze_until_date': AppFormatters.dateToIso(snoozeDate),
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> cancelReminder(String id) async {
    final db = await _dbHelper.database;
    await NotificationService.instance.cancelNotification(id.hashCode);
    await db.update(
      DatabaseTables.maintenanceReminders,
      {
        'status': 'Cancelled',
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Complete reminder workflow: records completion, creates service record if requested, and generates recurring next reminder
  Future<void> completeReminder({
    required MaintenanceReminderModel reminder,
    required DateTime completedDate,
    required double completedOdometer,
    bool createServiceRecord = false,
    double? laborCost,
    double? partsCost,
    String? providerName,
    String? partsReplaced,
    String? notes,
    String? paymentMethodName,
  }) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      String? createdServiceId;

      if (createServiceRecord) {
        createdServiceId = IdGenerator.generate('mrec');
        final total = (laborCost ?? 0.0) + (partsCost ?? 0.0);
        final serviceRecord = MaintenanceRecordModel(
          id: createdServiceId,
          vehicleId: reminder.vehicleId,
          title: reminder.title,
          categoryName: reminder.category,
          serviceDate: AppFormatters.dateToIso(completedDate),
          odometer: completedOdometer,
          providerName: providerName ?? 'Self / Garage',
          laborCost: laborCost ?? 0.0,
          partsCost: partsCost ?? 0.0,
          totalCost: total,
          partsReplaced: partsReplaced,
          description: 'Completed from reminder: ${reminder.title}',
          notes: notes,
          paymentMethodName: paymentMethodName,
          serviceStatus: 'Completed',
          reminderId: reminder.id,
          createdAt: DateTime.now().toIso8601String(),
          updatedAt: DateTime.now().toIso8601String(),
        );

        await txn.insert(DatabaseTables.maintenanceRecords, serviceRecord.toMap());

        // Also advance vehicle odometer if higher
        await txn.rawUpdate('''
          UPDATE ${DatabaseTables.vehicles}
          SET ${DatabaseTables.colCurrentOdometer} = ?,
              ${DatabaseTables.colUpdatedAt} = ?
          WHERE ${DatabaseTables.colId} = ? AND ${DatabaseTables.colCurrentOdometer} < ?
        ''', [completedOdometer, DateTime.now().toIso8601String(), reminder.vehicleId, completedOdometer]);
      }

      // Mark current reminder as Completed
      await txn.update(
        DatabaseTables.maintenanceReminders,
        {
          'status': 'Completed',
          'completed_date': AppFormatters.dateToIso(completedDate),
          'completed_odometer': completedOdometer,
          'completed_service_id': createdServiceId,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [reminder.id],
      );

      // Cancel current notification
      await NotificationService.instance.cancelNotification(reminder.id.hashCode);

      // If recurring, generate next reminder in chain
      if (reminder.isRecurring) {
        DateTime? nextDate;
        double? nextOdometer;

        if (reminder.dueDate != null) {
          final currentDue = DateTime.tryParse(reminder.dueDate!) ?? completedDate;
          switch (reminder.recurrenceUnit) {
            case 'Days':
              nextDate = currentDue.add(Duration(days: reminder.recurrenceInterval!));
              break;
            case 'Weeks':
              nextDate = currentDue.add(Duration(days: reminder.recurrenceInterval! * 7));
              break;
            case 'Months':
              nextDate = DateTime(currentDue.year, currentDue.month + reminder.recurrenceInterval!, currentDue.day);
              break;
            case 'Years':
              nextDate = DateTime(currentDue.year + reminder.recurrenceInterval!, currentDue.month, currentDue.day);
              break;
            default:
              break;
          }
        }

        if (reminder.dueOdometer != null) {
          final baseOdo = reminder.dueOdometer! > completedOdometer ? reminder.dueOdometer! : completedOdometer;
          if (reminder.recurrenceUnit == 'Miles' || reminder.recurrenceUnit == 'Kilometers') {
            nextOdometer = baseOdo + reminder.recurrenceInterval!;
          } else {
            nextOdometer = baseOdo;
          }
        }

        final nextReminder = MaintenanceReminderModel(
          id: IdGenerator.generate('rem'),
          vehicleId: reminder.vehicleId,
          title: reminder.title,
          category: reminder.category,
          description: reminder.description,
          priority: reminder.priority,
          dueDate: nextDate != null ? AppFormatters.dateToIso(nextDate) : null,
          dueOdometer: nextOdometer,
          reminderType: reminder.reminderType,
          recurrenceInterval: reminder.recurrenceInterval,
          recurrenceUnit: reminder.recurrenceUnit,
          notificationEnabled: reminder.notificationEnabled,
          status: 'Upcoming',
          parentReminderId: reminder.id,
          createdAt: DateTime.now().toIso8601String(),
          updatedAt: DateTime.now().toIso8601String(),
        );

        await txn.insert(DatabaseTables.maintenanceReminders, nextReminder.toMap());

        if (nextReminder.notificationEnabled && nextDate != null) {
          await NotificationService.instance.scheduleNotification(
            id: nextReminder.id.hashCode,
            title: 'Service Due: ${nextReminder.title}',
            body: '${nextReminder.category} reminder due on ${AppFormatters.date(nextDate)}',
            scheduledDate: nextDate,
          );
        }
      }
    });
  }
}
