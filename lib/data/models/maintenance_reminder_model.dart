class MaintenanceReminderModel {
  final String id;
  final String vehicleId;
  final String title;
  final String category;
  final String? description;
  final String priority; // Low, Medium, High, Critical
  final String? dueDate;
  final double? dueOdometer;
  final String reminderType; // Date-Based, Mileage-Based, Date and Mileage-Based
  final int? recurrenceInterval;
  final String? recurrenceUnit; // Days, Weeks, Months, Years, Miles, Kilometers
  final bool notificationEnabled;
  final String status; // Upcoming, Due Soon, Overdue, Completed, Snoozed, Cancelled
  final String? snoozeUntilDate;
  final String? completedDate;
  final double? completedOdometer;
  final String? completedServiceId;
  final String? parentReminderId;
  final String createdAt;
  final String updatedAt;

  MaintenanceReminderModel({
    required this.id,
    required this.vehicleId,
    required this.title,
    required this.category,
    this.description,
    this.priority = 'Medium',
    this.dueDate,
    this.dueOdometer,
    required this.reminderType,
    this.recurrenceInterval,
    this.recurrenceUnit,
    this.notificationEnabled = true,
    this.status = 'Upcoming',
    this.snoozeUntilDate,
    this.completedDate,
    this.completedOdometer,
    this.completedServiceId,
    this.parentReminderId,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isRecurring => recurrenceInterval != null && recurrenceInterval! > 0 && recurrenceUnit != null && recurrenceUnit != 'None';
  bool get isCompleted => status == 'Completed';
  String? get lastCompletedDate => completedDate;
  double? get lastCompletedOdometer => completedOdometer;

  /// Evaluates status dynamically against current vehicle odometer and current time
  String evaluateStatus(double currentVehicleOdometer) {
    if (status == 'Completed' || status == 'Cancelled') return status;

    if (status == 'Snoozed' && snoozeUntilDate != null) {
      final snoozeDate = DateTime.tryParse(snoozeUntilDate!);
      if (snoozeDate != null && DateTime.now().isBefore(snoozeDate)) {
        return 'Snoozed';
      }
    }

    bool isDateOverdue = false;
    bool isOdoOverdue = false;
    bool isDateDueSoon = false;
    bool isOdoDueSoon = false;

    if (dueDate != null && dueDate!.isNotEmpty) {
      final due = DateTime.tryParse(dueDate!);
      if (due != null) {
        final now = DateTime.now();
        if (now.isAfter(due)) {
          isDateOverdue = true;
        } else if (due.difference(now).inDays <= 7) {
          isDateDueSoon = true;
        }
      }
    }

    if (dueOdometer != null && dueOdometer! > 0) {
      if (currentVehicleOdometer >= dueOdometer!) {
        isOdoOverdue = true;
      } else if (dueOdometer! - currentVehicleOdometer <= 500) {
        isOdoDueSoon = true;
      }
    }

    if (reminderType == 'Date-Based Reminder') {
      if (isDateOverdue) return 'Overdue';
      if (isDateDueSoon) return 'Due Soon';
    } else if (reminderType == 'Mileage-Based Reminder') {
      if (isOdoOverdue) return 'Overdue';
      if (isOdoDueSoon) return 'Due Soon';
    } else {
      // Date and Mileage Based
      if (isDateOverdue || isOdoOverdue) return 'Overdue';
      if (isDateDueSoon || isOdoDueSoon) return 'Due Soon';
    }

    return 'Upcoming';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'title': title,
      'category': category,
      'description': description,
      'priority': priority,
      'due_date': dueDate,
      'due_odometer': dueOdometer,
      'reminder_type': reminderType,
      'recurrence_interval': recurrenceInterval,
      'recurrence_unit': recurrenceUnit,
      'notification_enabled': notificationEnabled ? 1 : 0,
      'status': status,
      'snooze_until_date': snoozeUntilDate,
      'completed_date': completedDate,
      'completed_odometer': completedOdometer,
      'completed_service_id': completedServiceId,
      'parent_reminder_id': parentReminderId,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory MaintenanceReminderModel.fromMap(Map<String, dynamic> map) {
    return MaintenanceReminderModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      title: map['title'] as String,
      category: map['category'] as String,
      description: map['description'] as String?,
      priority: (map['priority'] as String?) ?? 'Medium',
      dueDate: map['due_date'] as String?,
      dueOdometer: (map['due_odometer'] as num?)?.toDouble(),
      reminderType: (map['reminder_type'] as String?) ?? 'Date-Based Reminder',
      recurrenceInterval: (map['recurrence_interval'] as num?)?.toInt(),
      recurrenceUnit: map['recurrence_unit'] as String?,
      notificationEnabled: (map['notification_enabled'] as int?) == 1,
      status: (map['status'] as String?) ?? 'Upcoming',
      snoozeUntilDate: map['snooze_until_date'] as String?,
      completedDate: map['completed_date'] as String?,
      completedOdometer: (map['completed_odometer'] as num?)?.toDouble(),
      completedServiceId: map['completed_service_id'] as String?,
      parentReminderId: map['parent_reminder_id'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  MaintenanceReminderModel copyWith({
    String? id,
    String? vehicleId,
    String? title,
    String? category,
    String? description,
    String? priority,
    String? dueDate,
    double? dueOdometer,
    String? reminderType,
    int? recurrenceInterval,
    String? recurrenceUnit,
    bool? notificationEnabled,
    String? status,
    String? snoozeUntilDate,
    String? completedDate,
    double? completedOdometer,
    String? completedServiceId,
    String? parentReminderId,
    String? createdAt,
    String? updatedAt,
  }) {
    return MaintenanceReminderModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      dueOdometer: dueOdometer ?? this.dueOdometer,
      reminderType: reminderType ?? this.reminderType,
      recurrenceInterval: recurrenceInterval ?? this.recurrenceInterval,
      recurrenceUnit: recurrenceUnit ?? this.recurrenceUnit,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      status: status ?? this.status,
      snoozeUntilDate: snoozeUntilDate ?? this.snoozeUntilDate,
      completedDate: completedDate ?? this.completedDate,
      completedOdometer: completedOdometer ?? this.completedOdometer,
      completedServiceId: completedServiceId ?? this.completedServiceId,
      parentReminderId: parentReminderId ?? this.parentReminderId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
