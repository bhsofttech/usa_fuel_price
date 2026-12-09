class VehicleBudgetModel {
  final String id;
  final String? vehicleId;
  final String budgetName;
  final String budgetType; // Monthly, Quarterly, Yearly, Custom
  final String expenseCategory;
  final double budgetAmount;
  final String startDate;
  final String endDate;
  final String recurrence;
  final bool isActive;
  final int lastAlertLevel; // 0, 50, 75, 90, 100, 101
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const VehicleBudgetModel({
    required this.id,
    this.vehicleId,
    required this.budgetName,
    required this.budgetType,
    required this.expenseCategory,
    required this.budgetAmount,
    required this.startDate,
    required this.endDate,
    this.recurrence = 'None',
    this.isActive = true,
    this.lastAlertLevel = 0,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'budget_name': budgetName,
      'budget_type': budgetType,
      'expense_category': expenseCategory,
      'budget_amount': budgetAmount,
      'start_date': startDate,
      'end_date': endDate,
      'recurrence': recurrence,
      'is_active': isActive ? 1 : 0,
      'last_alert_level': lastAlertLevel,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory VehicleBudgetModel.fromMap(Map<String, dynamic> map) {
    return VehicleBudgetModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String?,
      budgetName: map['budget_name'] as String,
      budgetType: map['budget_type'] as String,
      expenseCategory: map['expense_category'] as String,
      budgetAmount: (map['budget_amount'] as num).toDouble(),
      startDate: map['start_date'] as String,
      endDate: map['end_date'] as String,
      recurrence: (map['recurrence'] as String?) ?? 'None',
      isActive: (map['is_active'] as int?) == 1,
      lastAlertLevel: (map['last_alert_level'] as num?)?.toInt() ?? 0,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  VehicleBudgetModel copyWith({
    String? id,
    String? vehicleId,
    String? budgetName,
    String? budgetType,
    String? expenseCategory,
    double? budgetAmount,
    String? startDate,
    String? endDate,
    String? recurrence,
    bool? isActive,
    int? lastAlertLevel,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return VehicleBudgetModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      budgetName: budgetName ?? this.budgetName,
      budgetType: budgetType ?? this.budgetType,
      expenseCategory: expenseCategory ?? this.expenseCategory,
      budgetAmount: budgetAmount ?? this.budgetAmount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      recurrence: recurrence ?? this.recurrence,
      isActive: isActive ?? this.isActive,
      lastAlertLevel: lastAlertLevel ?? this.lastAlertLevel,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class BudgetAlertSettingsModel {
  final String id;
  final bool alert50;
  final bool alert75;
  final bool alert90;
  final bool alert100;
  final bool alertExceeded;
  final bool alertPeriodEnding;
  final String updatedAt;

  const BudgetAlertSettingsModel({
    this.id = 'default',
    this.alert50 = true,
    this.alert75 = true,
    this.alert90 = true,
    this.alert100 = true,
    this.alertExceeded = true,
    this.alertPeriodEnding = true,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'alert_50': alert50 ? 1 : 0,
      'alert_75': alert75 ? 1 : 0,
      'alert_90': alert90 ? 1 : 0,
      'alert_100': alert100 ? 1 : 0,
      'alert_exceeded': alertExceeded ? 1 : 0,
      'alert_period_ending': alertPeriodEnding ? 1 : 0,
      'updated_at': updatedAt,
    };
  }

  factory BudgetAlertSettingsModel.fromMap(Map<String, dynamic> map) {
    return BudgetAlertSettingsModel(
      id: map['id'] as String,
      alert50: (map['alert_50'] as int?) == 1,
      alert75: (map['alert_75'] as int?) == 1,
      alert90: (map['alert_90'] as int?) == 1,
      alert100: (map['alert_100'] as int?) == 1,
      alertExceeded: (map['alert_exceeded'] as int?) == 1,
      alertPeriodEnding: (map['alert_period_ending'] as int?) == 1,
      updatedAt: map['updated_at'] as String,
    );
  }
}
