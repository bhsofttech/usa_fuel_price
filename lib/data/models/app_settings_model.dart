class ApplicationSettingsModel {
  final String id;
  final String themeMode; // System, Light, Dark
  final String currencySymbol;
  final String dateFormat;
  final String timeFormat; // 24h, 12h
  final String distanceUnit; // mi, km
  final String fuelUnit; // Liters, US Gallons, Imperial Gallons
  final String fuelEconomyUnit; // MPG, KM/L, L/100KM
  final String? defaultVehicleId;
  final String defaultTripType;
  final bool notificationsEnabled;
  final bool maintReminders;
  final bool insuranceReminders;
  final bool regReminders;
  final bool loanReminders;
  final bool leaseReminders;
  final bool warrantyReminders;
  final bool inspectionReminders;
  final bool checklistReminders;
  final bool budgetAlerts;
  final bool parkingReminders;
  final String defaultReportFormat;
  final double irsBusinessRate;
  final String updatedAt;

  const ApplicationSettingsModel({
    this.id = 'app_settings',
    this.themeMode = 'System',
    this.currencySymbol = '\$',
    this.dateFormat = 'MM/dd/yyyy',
    this.timeFormat = '12h',
    this.distanceUnit = 'mi',
    this.fuelUnit = 'US Gallons',
    this.fuelEconomyUnit = 'MPG',
    this.defaultVehicleId,
    this.defaultTripType = 'Personal',
    this.notificationsEnabled = true,
    this.maintReminders = true,
    this.insuranceReminders = true,
    this.regReminders = true,
    this.loanReminders = true,
    this.leaseReminders = true,
    this.warrantyReminders = true,
    this.inspectionReminders = true,
    this.checklistReminders = true,
    this.budgetAlerts = true,
    this.parkingReminders = true,
    this.defaultReportFormat = 'PDF',
    this.irsBusinessRate = 0.70,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'theme_mode': themeMode,
      'currency_symbol': currencySymbol,
      'date_format': dateFormat,
      'time_format': timeFormat,
      'distance_unit': distanceUnit,
      'fuel_unit': fuelUnit,
      'fuel_economy_unit': fuelEconomyUnit,
      'default_vehicle_id': defaultVehicleId,
      'default_trip_type': defaultTripType,
      'notifications_enabled': notificationsEnabled ? 1 : 0,
      'maint_reminders': maintReminders ? 1 : 0,
      'insurance_reminders': insuranceReminders ? 1 : 0,
      'reg_reminders': regReminders ? 1 : 0,
      'loan_reminders': loanReminders ? 1 : 0,
      'lease_reminders': leaseReminders ? 1 : 0,
      'warranty_reminders': warrantyReminders ? 1 : 0,
      'inspection_reminders': inspectionReminders ? 1 : 0,
      'checklist_reminders': checklistReminders ? 1 : 0,
      'budget_alerts': budgetAlerts ? 1 : 0,
      'parking_reminders': parkingReminders ? 1 : 0,
      'default_report_format': defaultReportFormat,
      'irs_business_rate': irsBusinessRate,
      'updated_at': updatedAt,
    };
  }

  factory ApplicationSettingsModel.fromMap(Map<String, dynamic> map) {
    return ApplicationSettingsModel(
      id: (map['id'] as String?) ?? 'app_settings',
      themeMode: (map['theme_mode'] as String?) ?? 'System',
      currencySymbol: (map['currency_symbol'] as String?) ?? '\$',
      dateFormat: (map['date_format'] as String?) ?? 'MM/dd/yyyy',
      timeFormat: (map['time_format'] as String?) ?? '12h',
      distanceUnit: (map['distance_unit'] as String?) ?? 'mi',
      fuelUnit: (map['fuel_unit'] as String?) ?? 'US Gallons',
      fuelEconomyUnit: (map['fuel_economy_unit'] as String?) ?? 'MPG',
      defaultVehicleId: map['default_vehicle_id'] as String?,
      defaultTripType: (map['default_trip_type'] as String?) ?? 'Personal',
      notificationsEnabled: (map['notifications_enabled'] as int?) != 0,
      maintReminders: (map['maint_reminders'] as int?) != 0,
      insuranceReminders: (map['insurance_reminders'] as int?) != 0,
      regReminders: (map['reg_reminders'] as int?) != 0,
      loanReminders: (map['loan_reminders'] as int?) != 0,
      leaseReminders: (map['lease_reminders'] as int?) != 0,
      warrantyReminders: (map['warranty_reminders'] as int?) != 0,
      inspectionReminders: (map['inspection_reminders'] as int?) != 0,
      checklistReminders: (map['checklist_reminders'] as int?) != 0,
      budgetAlerts: (map['budget_alerts'] as int?) != 0,
      parkingReminders: (map['parking_reminders'] as int?) != 0,
      defaultReportFormat: (map['default_report_format'] as String?) ?? 'PDF',
      irsBusinessRate: (map['irs_business_rate'] as num?)?.toDouble() ?? 0.70,
      updatedAt: (map['updated_at'] as String?) ?? DateTime.now().toIso8601String(),
    );
  }

  ApplicationSettingsModel copyWith({
    String? themeMode,
    String? currencySymbol,
    String? dateFormat,
    String? timeFormat,
    String? distanceUnit,
    String? fuelUnit,
    String? fuelEconomyUnit,
    String? defaultVehicleId,
    String? defaultTripType,
    bool? notificationsEnabled,
    bool? maintReminders,
    bool? insuranceReminders,
    bool? regReminders,
    bool? loanReminders,
    bool? leaseReminders,
    bool? warrantyReminders,
    bool? inspectionReminders,
    bool? checklistReminders,
    bool? budgetAlerts,
    bool? parkingReminders,
    String? defaultReportFormat,
    double? irsBusinessRate,
  }) {
    return ApplicationSettingsModel(
      id: id,
      themeMode: themeMode ?? this.themeMode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      dateFormat: dateFormat ?? this.dateFormat,
      timeFormat: timeFormat ?? this.timeFormat,
      distanceUnit: distanceUnit ?? this.distanceUnit,
      fuelUnit: fuelUnit ?? this.fuelUnit,
      fuelEconomyUnit: fuelEconomyUnit ?? this.fuelEconomyUnit,
      defaultVehicleId: defaultVehicleId ?? this.defaultVehicleId,
      defaultTripType: defaultTripType ?? this.defaultTripType,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      maintReminders: maintReminders ?? this.maintReminders,
      insuranceReminders: insuranceReminders ?? this.insuranceReminders,
      regReminders: regReminders ?? this.regReminders,
      loanReminders: loanReminders ?? this.loanReminders,
      leaseReminders: leaseReminders ?? this.leaseReminders,
      warrantyReminders: warrantyReminders ?? this.warrantyReminders,
      inspectionReminders: inspectionReminders ?? this.inspectionReminders,
      checklistReminders: checklistReminders ?? this.checklistReminders,
      budgetAlerts: budgetAlerts ?? this.budgetAlerts,
      parkingReminders: parkingReminders ?? this.parkingReminders,
      defaultReportFormat: defaultReportFormat ?? this.defaultReportFormat,
      irsBusinessRate: irsBusinessRate ?? this.irsBusinessRate,
      updatedAt: DateTime.now().toIso8601String(),
    );
  }
}
