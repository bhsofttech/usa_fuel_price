class DatabaseTables {
  DatabaseTables._();

  // Phase 1 Table names
  static const String vehicles = 'vehicles';
  static const String expenseCategories = 'expense_categories';
  static const String paymentMethods = 'payment_methods';
  static const String fuelRecords = 'fuel_records';
  static const String expenses = 'expenses';

  // Phase 2 Table names
  static const String maintenanceRecords = 'maintenance_records';
  static const String maintenanceCategories = 'maintenance_categories';
  static const String maintenanceReminders = 'maintenance_reminders';
  static const String repairRecords = 'repair_records';
  static const String repairCategories = 'repair_categories';
  static const String tireSets = 'tire_sets';
  static const String tireRotationRecords = 'tire_rotation_records';
  static const String tireReplacementRecords = 'tire_replacement_records';
  static const String batteryRecords = 'battery_records';
  static const String vehicleChecklists = 'vehicle_checklists';
  static const String vehicleChecklistItems = 'vehicle_checklist_items';
  static const String vehicleNotes = 'vehicle_notes';

  // Phase 3 Table names
  static const String insurancePolicies = 'insurance_policies';
  static const String insurancePayments = 'insurance_payments';
  static const String vehicleRegistrations = 'vehicle_registrations';
  static const String vehicleDocuments = 'vehicle_documents';
  static const String vehicleLoans = 'vehicle_loans';
  static const String loanPayments = 'loan_payments';
  static const String vehicleLeases = 'vehicle_leases';
  static const String leasePayments = 'lease_payments';
  static const String vehiclePartsAccessories = 'vehicle_parts_accessories';
  static const String partInstallationRecords = 'part_installation_records';
  static const String partReplacementRecords = 'part_replacement_records';
  static const String vehicleWarranties = 'vehicle_warranties';
  static const String warrantyClaims = 'warranty_claims';
  static const String vehicleInspectionRecords = 'vehicle_inspection_records';
  static const String emergencyContacts = 'emergency_contacts';
  static const String roadsideAssistancePlans = 'roadside_assistance_plans';
  static const String roadsideAssistanceEvents = 'roadside_assistance_events';
  static const String accidentRecords = 'accident_records';
  static const String accidentExpenses = 'accident_expenses';

  // Phase 4 Table names
  static const String vehicleTrips = 'vehicle_trips';
  static const String tripExpenses = 'trip_expenses';
  static const String vehicleConditionHistory = 'vehicle_condition_history';
  static const String parkingLocations = 'parking_locations';
  static const String parkingSessions = 'parking_sessions';
  static const String vehicleValuations = 'vehicle_valuations';
  static const String vehicleResaleRecords = 'vehicle_resale_records';

  // Phase 5 Table names
  static const String vehicleBudgets = 'vehicle_budgets';
  static const String budgetAlertSettings = 'budget_alert_settings';
  static const String vehicleForecastSettings = 'vehicle_forecast_settings';
  static const String applicationSettings = 'application_settings';
  static const String backupHistory = 'backup_history';
  static const String importHistory = 'import_history';

  // Vehicles Columns
  static const String colId = 'id';
  static const String colVehicleName = 'name';
  static const String colMake = 'make';
  static const String colModel = 'model';
  static const String colYear = 'year';
  static const String colTrim = 'trim';
  static const String colVehicleType = 'vehicle_type';
  static const String colFuelType = 'fuel_type';
  static const String colLicensePlate = 'license_plate';
  static const String colVin = 'vin';
  static const String colColor = 'color';
  static const String colPurchaseDate = 'purchase_date';
  static const String colPurchasePrice = 'purchase_price';
  static const String colCurrentOdometer = 'current_odometer';
  static const String colEngineCapacity = 'engine_capacity';
  static const String colTransmission = 'transmission';
  static const String colOwnershipType = 'ownership_type';
  static const String colPhotoPath = 'photo_path';
  static const String colNotes = 'notes';
  static const String colIsDefault = 'is_default';
  static const String colStatus = 'status';
  static const String colCreatedAt = 'created_at';
  static const String colUpdatedAt = 'updated_at';

  // Categories Columns
  static const String colCategoryName = 'name';
  static const String colCategoryIcon = 'icon_name';
  static const String colCategoryColor = 'color_hex';
  static const String colCategoryIsCustom = 'is_custom';

  // Payment Methods Columns
  static const String colPaymentMethodName = 'name';
  static const String colPaymentMethodIcon = 'icon_name';
  static const String colPaymentMethodIsDefault = 'is_default';
  static const String colPaymentMethodIsCustom = 'is_custom';

  // Fuel Records Columns
  static const String colVehicleId = 'vehicle_id';
  static const String colFuelDate = 'fuel_date';
  static const String colOdometer = 'odometer';
  static const String colFuelQuantity = 'fuel_quantity';
  static const String colFuelUnit = 'fuel_unit';
  static const String colPricePerUnit = 'price_per_unit';
  static const String colTotalCost = 'total_cost';
  static const String colFuelStationName = 'fuel_station_name';
  static const String colFuelStationLocation = 'fuel_station_location';
  static const String colIsFullTank = 'is_full_tank';
  static const String colPaymentMethodId = 'payment_method_id';
  static const String colReceiptPath = 'receipt_path';

  // Expenses Columns
  static const String colExpenseTitle = 'title';
  static const String colCategoryId = 'category_id';
  static const String colExpenseDate = 'expense_date';
  static const String colAmount = 'amount';
  static const String colVendor = 'vendor';

  // Phase 1 Create Statements
  static const String createVehiclesTable = '''
    CREATE TABLE $vehicles (
      $colId TEXT PRIMARY KEY,
      $colVehicleName TEXT NOT NULL,
      $colMake TEXT NOT NULL,
      $colModel TEXT NOT NULL,
      $colYear INTEGER NOT NULL,
      $colTrim TEXT,
      $colVehicleType TEXT NOT NULL,
      $colFuelType TEXT NOT NULL,
      $colLicensePlate TEXT NOT NULL,
      $colVin TEXT,
      $colColor TEXT,
      $colPurchaseDate TEXT,
      $colPurchasePrice REAL,
      $colCurrentOdometer REAL NOT NULL DEFAULT 0.0,
      $colEngineCapacity TEXT,
      $colTransmission TEXT,
      $colOwnershipType TEXT NOT NULL,
      $colPhotoPath TEXT,
      $colNotes TEXT,
      $colIsDefault INTEGER NOT NULL DEFAULT 0,
      $colStatus TEXT NOT NULL DEFAULT 'Active',
      plate_state TEXT,
      title_status TEXT,
      $colCreatedAt TEXT NOT NULL,
      $colUpdatedAt TEXT NOT NULL
    );
  ''';

  static const String createExpenseCategoriesTable = '''
    CREATE TABLE $expenseCategories (
      $colId TEXT PRIMARY KEY,
      $colCategoryName TEXT NOT NULL UNIQUE,
      $colCategoryIcon TEXT,
      $colCategoryColor INTEGER NOT NULL DEFAULT 4280656875,
      $colCategoryIsCustom INTEGER NOT NULL DEFAULT 0,
      $colCreatedAt TEXT NOT NULL
    );
  ''';

  static const String createPaymentMethodsTable = '''
    CREATE TABLE $paymentMethods (
      $colId TEXT PRIMARY KEY,
      $colPaymentMethodName TEXT NOT NULL UNIQUE,
      $colPaymentMethodIcon TEXT,
      $colPaymentMethodIsDefault INTEGER NOT NULL DEFAULT 0,
      $colPaymentMethodIsCustom INTEGER NOT NULL DEFAULT 0,
      $colCreatedAt TEXT NOT NULL
    );
  ''';

  static const String createFuelRecordsTable = '''
    CREATE TABLE $fuelRecords (
      $colId TEXT PRIMARY KEY,
      $colVehicleId TEXT NOT NULL,
      $colFuelDate TEXT NOT NULL,
      $colOdometer REAL NOT NULL,
      $colFuelType TEXT NOT NULL,
      fuel_grade TEXT,
      $colFuelQuantity REAL NOT NULL,
      $colFuelUnit TEXT NOT NULL,
      $colPricePerUnit REAL NOT NULL,
      $colTotalCost REAL NOT NULL,
      $colFuelStationName TEXT,
      $colFuelStationLocation TEXT,
      $colIsFullTank INTEGER NOT NULL DEFAULT 1,
      $colPaymentMethodId TEXT,
      payment_method_name TEXT,
      $colReceiptPath TEXT,
      $colNotes TEXT,
      $colCreatedAt TEXT NOT NULL,
      $colUpdatedAt TEXT NOT NULL,
      FOREIGN KEY ($colVehicleId) REFERENCES $vehicles ($colId) ON DELETE CASCADE,
      FOREIGN KEY ($colPaymentMethodId) REFERENCES $paymentMethods ($colId) ON DELETE SET NULL
    );
  ''';

  static const String createExpensesTable = '''
    CREATE TABLE $expenses (
      $colId TEXT PRIMARY KEY,
      $colVehicleId TEXT NOT NULL,
      $colExpenseTitle TEXT NOT NULL,
      $colCategoryId TEXT,
      category_name TEXT NOT NULL,
      $colExpenseDate TEXT NOT NULL,
      $colAmount REAL NOT NULL,
      $colOdometer REAL,
      $colVendor TEXT,
      $colPaymentMethodId TEXT,
      payment_method_name TEXT,
      $colReceiptPath TEXT,
      $colNotes TEXT,
      $colCreatedAt TEXT NOT NULL,
      $colUpdatedAt TEXT NOT NULL,
      FOREIGN KEY ($colVehicleId) REFERENCES $vehicles ($colId) ON DELETE CASCADE,
      FOREIGN KEY ($colCategoryId) REFERENCES $expenseCategories ($colId) ON DELETE SET NULL,
      FOREIGN KEY ($colPaymentMethodId) REFERENCES $paymentMethods ($colId) ON DELETE SET NULL
    );
  ''';

  // ==================== PHASE 2 CREATE STATEMENTS ====================

  static const String createMaintenanceCategoriesTable = '''
    CREATE TABLE $maintenanceCategories (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL UNIQUE,
      description TEXT,
      icon_name TEXT,
      color_hex INTEGER NOT NULL DEFAULT 4280656875,
      is_custom INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL
    );
  ''';

  static const String createMaintenanceRecordsTable = '''
    CREATE TABLE $maintenanceRecords (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      title TEXT NOT NULL,
      category_id TEXT,
      category_name TEXT NOT NULL,
      service_date TEXT NOT NULL,
      odometer REAL NOT NULL,
      provider_name TEXT NOT NULL,
      garage_name TEXT,
      location TEXT,
      labor_cost REAL NOT NULL DEFAULT 0.0,
      parts_cost REAL NOT NULL DEFAULT 0.0,
      additional_cost REAL NOT NULL DEFAULT 0.0,
      total_cost REAL NOT NULL,
      parts_replaced TEXT,
      description TEXT NOT NULL,
      notes TEXT,
      payment_method_id TEXT,
      payment_method_name TEXT,
      receipt_path TEXT,
      service_status TEXT NOT NULL DEFAULT 'Completed',
      expense_id TEXT,
      reminder_id TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (category_id) REFERENCES $maintenanceCategories (id) ON DELETE SET NULL,
      FOREIGN KEY (payment_method_id) REFERENCES $paymentMethods (id) ON DELETE SET NULL,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createMaintenanceRemindersTable = '''
    CREATE TABLE $maintenanceReminders (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      title TEXT NOT NULL,
      category TEXT NOT NULL,
      description TEXT,
      priority TEXT NOT NULL DEFAULT 'Medium',
      due_date TEXT,
      due_odometer REAL,
      reminder_type TEXT NOT NULL,
      recurrence_interval INTEGER,
      recurrence_unit TEXT,
      notification_enabled INTEGER NOT NULL DEFAULT 1,
      status TEXT NOT NULL DEFAULT 'Upcoming',
      snooze_until_date TEXT,
      completed_date TEXT,
      completed_odometer REAL,
      completed_service_id TEXT,
      parent_reminder_id TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (completed_service_id) REFERENCES $maintenanceRecords (id) ON DELETE SET NULL
    );
  ''';

  static const String createRepairCategoriesTable = '''
    CREATE TABLE $repairCategories (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL UNIQUE,
      icon_name TEXT,
      color_hex INTEGER NOT NULL DEFAULT 4292608550,
      is_custom INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL
    );
  ''';

  static const String createRepairRecordsTable = '''
    CREATE TABLE $repairRecords (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      title TEXT NOT NULL,
      category_id TEXT,
      category_name TEXT NOT NULL,
      repair_date TEXT NOT NULL,
      odometer REAL NOT NULL,
      repair_shop TEXT NOT NULL,
      mechanic_name TEXT,
      description TEXT NOT NULL,
      parts_replaced TEXT,
      parts_cost REAL NOT NULL DEFAULT 0.0,
      labor_cost REAL NOT NULL DEFAULT 0.0,
      additional_cost REAL NOT NULL DEFAULT 0.0,
      total_cost REAL NOT NULL,
      payment_method_id TEXT,
      payment_method_name TEXT,
      warranty_details TEXT,
      receipt_path TEXT,
      notes TEXT,
      repair_status TEXT NOT NULL DEFAULT 'Completed',
      expense_id TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (category_id) REFERENCES $repairCategories (id) ON DELETE SET NULL,
      FOREIGN KEY (payment_method_id) REFERENCES $paymentMethods (id) ON DELETE SET NULL,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createTireSetsTable = '''
    CREATE TABLE $tireSets (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      set_name TEXT NOT NULL,
      brand TEXT NOT NULL,
      model TEXT NOT NULL,
      tire_type TEXT NOT NULL,
      tire_size TEXT NOT NULL,
      position_configuration TEXT NOT NULL DEFAULT 'All 4 Tires',
      purchase_date TEXT,
      purchase_price REAL,
      installation_date TEXT NOT NULL,
      installation_odometer REAL NOT NULL,
      quantity INTEGER NOT NULL DEFAULT 4,
      vendor TEXT,
      warranty_duration TEXT,
      warranty_expiry_date TEXT,
      dot_code TEXT,
      tread_depth_32nds INTEGER,
      notes TEXT,
      status TEXT NOT NULL DEFAULT 'Installed',
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE
    );
  ''';

  static const String createTireRotationRecordsTable = '''
    CREATE TABLE $tireRotationRecords (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      tire_set_id TEXT,
      rotation_date TEXT NOT NULL,
      odometer REAL NOT NULL,
      rotation_type TEXT NOT NULL,
      service_provider TEXT,
      rotation_cost REAL NOT NULL DEFAULT 0.0,
      notes TEXT,
      receipt_path TEXT,
      expense_id TEXT,
      created_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (tire_set_id) REFERENCES $tireSets (id) ON DELETE CASCADE,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createTireReplacementRecordsTable = '''
    CREATE TABLE $tireReplacementRecords (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      old_tire_set_id TEXT,
      new_tire_set_id TEXT,
      replacement_date TEXT NOT NULL,
      odometer REAL NOT NULL,
      brand TEXT NOT NULL,
      model TEXT NOT NULL,
      size TEXT NOT NULL,
      quantity INTEGER NOT NULL DEFAULT 4,
      tire_price REAL NOT NULL,
      installation_cost REAL NOT NULL DEFAULT 0.0,
      total_cost REAL NOT NULL,
      vendor TEXT,
      warranty TEXT,
      notes TEXT,
      receipt_path TEXT,
      expense_id TEXT,
      created_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (old_tire_set_id) REFERENCES $tireSets (id) ON DELETE SET NULL,
      FOREIGN KEY (new_tire_set_id) REFERENCES $tireSets (id) ON DELETE SET NULL,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createBatteryRecordsTable = '''
    CREATE TABLE $batteryRecords (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      brand TEXT NOT NULL,
      model TEXT NOT NULL,
      battery_type TEXT NOT NULL,
      specification TEXT,
      serial_number TEXT,
      purchase_date TEXT,
      installation_date TEXT NOT NULL,
      installation_odometer REAL NOT NULL,
      purchase_price REAL NOT NULL,
      installation_cost REAL NOT NULL DEFAULT 0.0,
      total_cost REAL NOT NULL,
      vendor TEXT,
      warranty_duration TEXT,
      warranty_expiry_date TEXT,
      status TEXT NOT NULL DEFAULT 'Installed',
      notes TEXT,
      receipt_path TEXT,
      expense_id TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createVehicleChecklistsTable = '''
    CREATE TABLE $vehicleChecklists (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      title TEXT NOT NULL,
      inspection_date TEXT NOT NULL,
      odometer REAL NOT NULL,
      inspection_type TEXT NOT NULL,
      overall_condition TEXT NOT NULL,
      overall_notes TEXT,
      status TEXT NOT NULL DEFAULT 'Completed',
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE
    );
  ''';

  static const String createVehicleChecklistItemsTable = '''
    CREATE TABLE $vehicleChecklistItems (
      id TEXT PRIMARY KEY,
      checklist_id TEXT NOT NULL,
      section_name TEXT NOT NULL,
      item_name TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'Good',
      notes TEXT,
      photo_path TEXT,
      created_at TEXT NOT NULL,
      FOREIGN KEY (checklist_id) REFERENCES $vehicleChecklists (id) ON DELETE CASCADE
    );
  ''';

  static const String createVehicleNotesTable = '''
    CREATE TABLE $vehicleNotes (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      title TEXT NOT NULL,
      category TEXT NOT NULL,
      note_date TEXT NOT NULL,
      odometer REAL,
      description TEXT NOT NULL,
      photo_paths TEXT,
      document_paths TEXT,
      tags TEXT,
      additional_notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE
    );
  ''';

  // Indexes (Phase 1 + Phase 2 + Phase 3)
  static const List<String> createIndexes = [
    'CREATE INDEX IF NOT EXISTS idx_vehicles_status ON $vehicles ($colStatus);',
    'CREATE INDEX IF NOT EXISTS idx_vehicles_is_default ON $vehicles ($colIsDefault);',
    'CREATE INDEX IF NOT EXISTS idx_fuel_vehicle_date ON $fuelRecords ($colVehicleId, $colFuelDate DESC);',
    'CREATE INDEX IF NOT EXISTS idx_fuel_odometer ON $fuelRecords ($colVehicleId, $colOdometer DESC);',
    'CREATE INDEX IF NOT EXISTS idx_fuel_payment_method ON $fuelRecords ($colPaymentMethodId);',
    'CREATE INDEX IF NOT EXISTS idx_expenses_vehicle_date ON $expenses ($colVehicleId, $colExpenseDate DESC);',
    'CREATE INDEX IF NOT EXISTS idx_expenses_category ON $expenses ($colCategoryId);',
    'CREATE INDEX IF NOT EXISTS idx_expenses_payment_method ON $expenses ($colPaymentMethodId);',

    // Phase 2 Indexes
    'CREATE INDEX IF NOT EXISTS idx_maint_vehicle_date ON $maintenanceRecords (vehicle_id, service_date DESC);',
    'CREATE INDEX IF NOT EXISTS idx_maint_category ON $maintenanceRecords (category_id);',
    'CREATE INDEX IF NOT EXISTS idx_reminders_vehicle_status ON $maintenanceReminders (vehicle_id, status);',
    'CREATE INDEX IF NOT EXISTS idx_reminders_due_date ON $maintenanceReminders (due_date);',
    'CREATE INDEX IF NOT EXISTS idx_repairs_vehicle_date ON $repairRecords (vehicle_id, repair_date DESC);',
    'CREATE INDEX IF NOT EXISTS idx_repairs_category ON $repairRecords (category_id);',
    'CREATE INDEX IF NOT EXISTS idx_tire_sets_vehicle_status ON $tireSets (vehicle_id, status);',
    'CREATE INDEX IF NOT EXISTS idx_battery_vehicle_status ON $batteryRecords (vehicle_id, status);',
    'CREATE INDEX IF NOT EXISTS idx_checklists_vehicle_date ON $vehicleChecklists (vehicle_id, inspection_date DESC);',
    'CREATE INDEX IF NOT EXISTS idx_checklist_items_chk ON $vehicleChecklistItems (checklist_id);',
    'CREATE INDEX IF NOT EXISTS idx_notes_vehicle_date ON $vehicleNotes (vehicle_id, note_date DESC);',

    // Phase 3 Indexes
    'CREATE INDEX IF NOT EXISTS idx_ins_policies_vehicle_status ON $insurancePolicies (vehicle_id, status);',
    'CREATE INDEX IF NOT EXISTS idx_ins_policies_expiry ON $insurancePolicies (expiry_date);',
    'CREATE INDEX IF NOT EXISTS idx_ins_payments_policy ON $insurancePayments (policy_id, payment_date DESC);',
    'CREATE INDEX IF NOT EXISTS idx_reg_vehicle_status ON $vehicleRegistrations (vehicle_id, status);',
    'CREATE INDEX IF NOT EXISTS idx_reg_expiry ON $vehicleRegistrations (expiry_date);',
    'CREATE INDEX IF NOT EXISTS idx_docs_vehicle_cat ON $vehicleDocuments (vehicle_id, category);',
    'CREATE INDEX IF NOT EXISTS idx_docs_expiry ON $vehicleDocuments (expiry_date);',
    'CREATE INDEX IF NOT EXISTS idx_loans_vehicle_status ON $vehicleLoans (vehicle_id, status);',
    'CREATE INDEX IF NOT EXISTS idx_loan_payments_loan ON $loanPayments (loan_id, payment_date DESC);',
    'CREATE INDEX IF NOT EXISTS idx_leases_vehicle_status ON $vehicleLeases (vehicle_id, status);',
    'CREATE INDEX IF NOT EXISTS idx_lease_payments_lease ON $leasePayments (lease_id, payment_date DESC);',
    'CREATE INDEX IF NOT EXISTS idx_parts_vehicle_status ON $vehiclePartsAccessories (vehicle_id, status);',
    'CREATE INDEX IF NOT EXISTS idx_part_inst_part ON $partInstallationRecords (part_id, installation_date DESC);',
    'CREATE INDEX IF NOT EXISTS idx_warranties_vehicle_status ON $vehicleWarranties (vehicle_id, status);',
    'CREATE INDEX IF NOT EXISTS idx_warranty_claims_war ON $warrantyClaims (warranty_id, claim_date DESC);',
    'CREATE INDEX IF NOT EXISTS idx_inspections_vehicle_date ON $vehicleInspectionRecords (vehicle_id, inspection_date DESC);',
    'CREATE INDEX IF NOT EXISTS idx_contacts_vehicle ON $emergencyContacts (vehicle_id);',
    'CREATE INDEX IF NOT EXISTS idx_roadside_plans_vehicle ON $roadsideAssistancePlans (vehicle_id, status);',
    'CREATE INDEX IF NOT EXISTS idx_roadside_events_vehicle ON $roadsideAssistanceEvents (vehicle_id, assistance_date DESC);',
    'CREATE INDEX IF NOT EXISTS idx_accidents_vehicle_date ON $accidentRecords (vehicle_id, accident_date DESC);',
    'CREATE INDEX IF NOT EXISTS idx_accident_expenses_acc ON $accidentExpenses (accident_id);',

    // Phase 4 Indexes
    'CREATE INDEX IF NOT EXISTS idx_trips_vehicle_date ON $vehicleTrips (vehicle_id, start_date DESC);',
    'CREATE INDEX IF NOT EXISTS idx_trip_expenses_trip ON $tripExpenses (trip_id);',
    'CREATE INDEX IF NOT EXISTS idx_condition_hist_vehicle ON $vehicleConditionHistory (vehicle_id, recorded_date DESC);',
    'CREATE INDEX IF NOT EXISTS idx_parking_sessions_vehicle ON $parkingSessions (vehicle_id, start_date DESC);',
    'CREATE INDEX IF NOT EXISTS idx_valuations_vehicle_date ON $vehicleValuations (vehicle_id, valuation_date DESC);',
    'CREATE INDEX IF NOT EXISTS idx_resale_vehicle ON $vehicleResaleRecords (vehicle_id);',

    // Phase 5 Indexes
    'CREATE INDEX IF NOT EXISTS idx_budgets_vehicle_status ON $vehicleBudgets (vehicle_id, is_active);',
    'CREATE INDEX IF NOT EXISTS idx_backup_history_date ON $backupHistory (created_at DESC);',
  ];

  // ==================== PHASE 5 CREATE STATEMENTS ====================

  static const String createVehicleBudgetsTable = '''
    CREATE TABLE $vehicleBudgets (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT,
      budget_name TEXT NOT NULL,
      budget_type TEXT NOT NULL,
      expense_category TEXT NOT NULL,
      budget_amount REAL NOT NULL,
      start_date TEXT NOT NULL,
      end_date TEXT NOT NULL,
      recurrence TEXT NOT NULL DEFAULT 'None',
      is_active INTEGER NOT NULL DEFAULT 1,
      last_alert_level INTEGER NOT NULL DEFAULT 0,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE
    );
  ''';

  static const String createBudgetAlertSettingsTable = '''
    CREATE TABLE $budgetAlertSettings (
      id TEXT PRIMARY KEY,
      alert_50 INTEGER NOT NULL DEFAULT 1,
      alert_75 INTEGER NOT NULL DEFAULT 1,
      alert_90 INTEGER NOT NULL DEFAULT 1,
      alert_100 INTEGER NOT NULL DEFAULT 1,
      alert_exceeded INTEGER NOT NULL DEFAULT 1,
      alert_period_ending INTEGER NOT NULL DEFAULT 1,
      updated_at TEXT NOT NULL
    );
  ''';

  static const String createVehicleForecastSettingsTable = '''
    CREATE TABLE $vehicleForecastSettings (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT,
      forecast_months INTEGER NOT NULL DEFAULT 12,
      expected_monthly_distance REAL NOT NULL DEFAULT 1000.0,
      expected_fuel_price REAL NOT NULL DEFAULT 3.50,
      expected_fuel_mpg REAL NOT NULL DEFAULT 25.0,
      expected_monthly_maintenance REAL NOT NULL DEFAULT 50.0,
      expected_monthly_other REAL NOT NULL DEFAULT 0.0,
      forecast_method TEXT NOT NULL DEFAULT 'Historical Average',
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE
    );
  ''';

  static const String createApplicationSettingsTable = '''
    CREATE TABLE $applicationSettings (
      id TEXT PRIMARY KEY,
      theme_mode TEXT NOT NULL DEFAULT 'System',
      currency_symbol TEXT NOT NULL DEFAULT '\$',
      date_format TEXT NOT NULL DEFAULT 'MM/dd/yyyy',
      time_format TEXT NOT NULL DEFAULT '12h',
      distance_unit TEXT NOT NULL DEFAULT 'mi',
      fuel_unit TEXT NOT NULL DEFAULT 'US Gallons',
      fuel_economy_unit TEXT NOT NULL DEFAULT 'MPG',
      default_vehicle_id TEXT,
      default_trip_type TEXT NOT NULL DEFAULT 'Personal',
      notifications_enabled INTEGER NOT NULL DEFAULT 1,
      maint_reminders INTEGER NOT NULL DEFAULT 1,
      insurance_reminders INTEGER NOT NULL DEFAULT 1,
      reg_reminders INTEGER NOT NULL DEFAULT 1,
      loan_reminders INTEGER NOT NULL DEFAULT 1,
      lease_reminders INTEGER NOT NULL DEFAULT 1,
      warranty_reminders INTEGER NOT NULL DEFAULT 1,
      inspection_reminders INTEGER NOT NULL DEFAULT 1,
      checklist_reminders INTEGER NOT NULL DEFAULT 1,
      budget_alerts INTEGER NOT NULL DEFAULT 1,
      parking_reminders INTEGER NOT NULL DEFAULT 1,
      default_report_format TEXT NOT NULL DEFAULT 'PDF',
      irs_business_rate REAL NOT NULL DEFAULT 0.70,
      updated_at TEXT NOT NULL
    );
  ''';

  static const String createBackupHistoryTable = '''
    CREATE TABLE $backupHistory (
      id TEXT PRIMARY KEY,
      file_name TEXT NOT NULL,
      file_path TEXT NOT NULL,
      file_size_bytes INTEGER NOT NULL DEFAULT 0,
      record_count INTEGER NOT NULL DEFAULT 0,
      backup_type TEXT NOT NULL DEFAULT 'Manual',
      created_at TEXT NOT NULL
    );
  ''';

  static const String createImportHistoryTable = '''
    CREATE TABLE $importHistory (
      id TEXT PRIMARY KEY,
      file_name TEXT NOT NULL,
      target_module TEXT NOT NULL,
      imported_count INTEGER NOT NULL DEFAULT 0,
      skipped_count INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL
    );
  ''';

  // ==================== PHASE 4 CREATE STATEMENTS ====================

  static const String createVehicleTripsTable = '''
    CREATE TABLE $vehicleTrips (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      trip_name TEXT NOT NULL,
      trip_type TEXT NOT NULL,
      start_date TEXT NOT NULL,
      start_time TEXT,
      end_date TEXT,
      end_time TEXT,
      start_location TEXT NOT NULL,
      destination TEXT NOT NULL,
      start_odometer REAL NOT NULL,
      end_odometer REAL,
      total_distance REAL NOT NULL DEFAULT 0.0,
      distance_unit TEXT NOT NULL DEFAULT 'Miles',
      purpose TEXT,
      fuel_cost REAL NOT NULL DEFAULT 0.0,
      toll_cost REAL NOT NULL DEFAULT 0.0,
      parking_cost REAL NOT NULL DEFAULT 0.0,
      other_cost REAL NOT NULL DEFAULT 0.0,
      total_cost REAL NOT NULL DEFAULT 0.0,
      payment_method_id TEXT,
      payment_method_name TEXT,
      attachment_path TEXT,
      expense_id TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (payment_method_id) REFERENCES $paymentMethods (id) ON DELETE SET NULL,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createTripExpensesTable = '''
    CREATE TABLE $tripExpenses (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      trip_id TEXT NOT NULL,
      category_name TEXT NOT NULL,
      amount REAL NOT NULL,
      expense_date TEXT NOT NULL,
      payment_method_id TEXT,
      payment_method_name TEXT,
      receipt_path TEXT,
      notes TEXT,
      expense_id TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (trip_id) REFERENCES $vehicleTrips (id) ON DELETE CASCADE,
      FOREIGN KEY (payment_method_id) REFERENCES $paymentMethods (id) ON DELETE SET NULL,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createVehicleConditionHistoryTable = '''
    CREATE TABLE $vehicleConditionHistory (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      checklist_id TEXT,
      item_name TEXT NOT NULL,
      section_name TEXT NOT NULL,
      previous_status TEXT,
      current_status TEXT NOT NULL,
      priority TEXT NOT NULL DEFAULT 'Medium',
      recorded_date TEXT NOT NULL,
      odometer REAL,
      linked_repair_id TEXT,
      linked_maintenance_id TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE
    );
  ''';

  static const String createParkingLocationsTable = '''
    CREATE TABLE $parkingLocations (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT,
      location_name TEXT NOT NULL,
      address TEXT,
      parking_type TEXT NOT NULL,
      is_favorite INTEGER NOT NULL DEFAULT 1,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE SET NULL
    );
  ''';

  static const String createParkingSessionsTable = '''
    CREATE TABLE $parkingSessions (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      location_name TEXT NOT NULL,
      address TEXT,
      parking_type TEXT NOT NULL,
      start_date TEXT NOT NULL,
      start_time TEXT NOT NULL,
      end_date TEXT,
      end_time TEXT,
      duration_minutes INTEGER NOT NULL DEFAULT 0,
      cost REAL NOT NULL DEFAULT 0.0,
      payment_method_id TEXT,
      payment_method_name TEXT,
      reference_number TEXT,
      receipt_path TEXT,
      status TEXT NOT NULL DEFAULT 'Completed',
      reminder_id TEXT,
      expense_id TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (payment_method_id) REFERENCES $paymentMethods (id) ON DELETE SET NULL,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createVehicleValuationsTable = '''
    CREATE TABLE $vehicleValuations (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      valuation_date TEXT NOT NULL,
      purchase_price REAL NOT NULL DEFAULT 0.0,
      estimated_market_value REAL NOT NULL,
      valuation_source TEXT NOT NULL,
      attachment_path TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE
    );
  ''';

  static const String createVehicleResaleRecordsTable = '''
    CREATE TABLE $vehicleResaleRecords (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      resale_status TEXT NOT NULL DEFAULT 'Not For Sale',
      asking_price REAL,
      expected_selling_price REAL,
      actual_selling_price REAL,
      listing_date TEXT,
      selling_date TEXT,
      buyer_info TEXT,
      selling_location TEXT,
      selling_expenses REAL NOT NULL DEFAULT 0.0,
      outstanding_loan_balance REAL,
      document_path TEXT,
      photo_path TEXT,
      expense_id TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  // ==================== PHASE 3 CREATE STATEMENTS ====================

  static const String createInsurancePoliciesTable = '''
    CREATE TABLE $insurancePolicies (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      provider_name TEXT NOT NULL,
      policy_name TEXT NOT NULL,
      policy_number TEXT NOT NULL,
      insurance_type TEXT NOT NULL,
      policyholder_name TEXT NOT NULL,
      start_date TEXT NOT NULL,
      expiry_date TEXT NOT NULL,
      premium_amount REAL NOT NULL DEFAULT 0.0,
      payment_frequency TEXT NOT NULL,
      deductible_amount REAL,
      comprehensive_deductible REAL,
      liability_limits TEXT,
      coverage_details TEXT,
      agent_name TEXT,
      agent_phone TEXT,
      agent_email TEXT,
      provider_phone TEXT,
      provider_address TEXT,
      policy_document_path TEXT,
      insurance_card_path TEXT,
      payment_method_id TEXT,
      payment_method_name TEXT,
      status TEXT NOT NULL DEFAULT 'Active',
      reminder_days_before INTEGER DEFAULT 30,
      reminder_id TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (payment_method_id) REFERENCES $paymentMethods (id) ON DELETE SET NULL
    );
  ''';

  static const String createInsurancePaymentsTable = '''
    CREATE TABLE $insurancePayments (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      policy_id TEXT NOT NULL,
      payment_date TEXT NOT NULL,
      amount REAL NOT NULL,
      payment_frequency TEXT NOT NULL,
      payment_method_id TEXT,
      payment_method_name TEXT,
      payment_reference TEXT,
      receipt_path TEXT,
      notes TEXT,
      expense_id TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (policy_id) REFERENCES $insurancePolicies (id) ON DELETE CASCADE,
      FOREIGN KEY (payment_method_id) REFERENCES $paymentMethods (id) ON DELETE SET NULL,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createVehicleRegistrationsTable = '''
    CREATE TABLE $vehicleRegistrations (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      registration_number TEXT NOT NULL,
      registration_type TEXT NOT NULL,
      issue_date TEXT NOT NULL,
      expiry_date TEXT NOT NULL,
      authority TEXT,
      location TEXT,
      renewal_cost REAL,
      payment_date TEXT,
      payment_method_id TEXT,
      payment_method_name TEXT,
      document_path TEXT,
      status TEXT NOT NULL DEFAULT 'Active',
      reminder_days_before INTEGER DEFAULT 30,
      reminder_id TEXT,
      expense_id TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (payment_method_id) REFERENCES $paymentMethods (id) ON DELETE SET NULL,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createVehicleDocumentsTable = '''
    CREATE TABLE $vehicleDocuments (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      title TEXT NOT NULL,
      category TEXT NOT NULL,
      document_number TEXT,
      issue_date TEXT,
      expiry_date TEXT,
      issuing_authority TEXT,
      description TEXT,
      file_path TEXT,
      file_type TEXT,
      status TEXT NOT NULL DEFAULT 'Active',
      reminder_enabled INTEGER NOT NULL DEFAULT 0,
      reminder_days_before INTEGER DEFAULT 30,
      reminder_id TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE
    );
  ''';

  static const String createVehicleLoansTable = '''
    CREATE TABLE $vehicleLoans (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      lender_name TEXT NOT NULL,
      account_reference TEXT,
      principal_amount REAL NOT NULL,
      down_payment REAL NOT NULL DEFAULT 0.0,
      start_date TEXT NOT NULL,
      loan_term INTEGER NOT NULL,
      loan_term_unit TEXT NOT NULL DEFAULT 'Months',
      interest_rate REAL NOT NULL DEFAULT 0.0,
      monthly_payment REAL NOT NULL,
      payment_due_day INTEGER NOT NULL DEFAULT 1,
      end_date TEXT NOT NULL,
      manual_remaining_balance REAL,
      status TEXT NOT NULL DEFAULT 'Active',
      additional_fees REAL,
      document_path TEXT,
      reminder_id TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE
    );
  ''';

  static const String createLoanPaymentsTable = '''
    CREATE TABLE $loanPayments (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      loan_id TEXT NOT NULL,
      payment_date TEXT NOT NULL,
      amount REAL NOT NULL,
      principal_amount REAL,
      interest_amount REAL,
      additional_fees REAL,
      payment_method_id TEXT,
      payment_method_name TEXT,
      payment_reference TEXT,
      receipt_path TEXT,
      notes TEXT,
      expense_id TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (loan_id) REFERENCES $vehicleLoans (id) ON DELETE CASCADE,
      FOREIGN KEY (payment_method_id) REFERENCES $paymentMethods (id) ON DELETE SET NULL,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createVehicleLeasesTable = '''
    CREATE TABLE $vehicleLeases (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      leasing_provider TEXT NOT NULL,
      lease_reference TEXT,
      start_date TEXT NOT NULL,
      end_date TEXT NOT NULL,
      monthly_payment REAL NOT NULL,
      down_payment REAL NOT NULL DEFAULT 0.0,
      lease_term INTEGER NOT NULL,
      mileage_limit REAL NOT NULL,
      mileage_limit_unit TEXT NOT NULL DEFAULT 'Miles',
      start_odometer REAL NOT NULL DEFAULT 0.0,
      current_odometer REAL NOT NULL DEFAULT 0.0,
      excess_mileage_rate REAL,
      residual_value REAL,
      payment_due_day INTEGER NOT NULL DEFAULT 1,
      status TEXT NOT NULL DEFAULT 'Active',
      document_path TEXT,
      reminder_id TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE
    );
  ''';

  static const String createLeasePaymentsTable = '''
    CREATE TABLE $leasePayments (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      lease_id TEXT NOT NULL,
      payment_date TEXT NOT NULL,
      amount REAL NOT NULL,
      payment_method_id TEXT,
      payment_method_name TEXT,
      payment_reference TEXT,
      receipt_path TEXT,
      notes TEXT,
      expense_id TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (lease_id) REFERENCES $vehicleLeases (id) ON DELETE CASCADE,
      FOREIGN KEY (payment_method_id) REFERENCES $paymentMethods (id) ON DELETE SET NULL,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createVehiclePartsAccessoriesTable = '''
    CREATE TABLE $vehiclePartsAccessories (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      name TEXT NOT NULL,
      category TEXT NOT NULL,
      is_accessory INTEGER NOT NULL DEFAULT 0,
      brand TEXT NOT NULL,
      model TEXT NOT NULL,
      part_number TEXT,
      serial_number TEXT,
      purchase_date TEXT NOT NULL,
      purchase_price REAL NOT NULL DEFAULT 0.0,
      quantity INTEGER NOT NULL DEFAULT 1,
      vendor TEXT,
      installation_date TEXT,
      installation_odometer REAL,
      installation_cost REAL,
      warranty_duration TEXT,
      warranty_expiry_date TEXT,
      warranty_id TEXT,
      status TEXT NOT NULL DEFAULT 'Purchased',
      receipt_path TEXT,
      expense_id TEXT,
      reminder_id TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createPartInstallationRecordsTable = '''
    CREATE TABLE $partInstallationRecords (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      part_id TEXT NOT NULL,
      installation_date TEXT NOT NULL,
      installation_odometer REAL NOT NULL,
      location TEXT,
      provider TEXT,
      installation_cost REAL NOT NULL DEFAULT 0.0,
      receipt_path TEXT,
      notes TEXT,
      expense_id TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (part_id) REFERENCES $vehiclePartsAccessories (id) ON DELETE CASCADE,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createPartReplacementRecordsTable = '''
    CREATE TABLE $partReplacementRecords (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      previous_part_id TEXT,
      new_part_id TEXT,
      replacement_date TEXT NOT NULL,
      replacement_odometer REAL NOT NULL,
      replacement_cost REAL NOT NULL DEFAULT 0.0,
      installation_cost REAL NOT NULL DEFAULT 0.0,
      vendor TEXT,
      warranty TEXT,
      notes TEXT,
      expense_id TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createVehicleWarrantiesTable = '''
    CREATE TABLE $vehicleWarranties (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      warranty_name TEXT NOT NULL,
      provider TEXT NOT NULL,
      warranty_type TEXT NOT NULL,
      reference_number TEXT,
      start_date TEXT NOT NULL,
      expiry_date TEXT NOT NULL,
      duration TEXT NOT NULL,
      mileage_limit REAL,
      mileage_limit_unit TEXT,
      current_odometer REAL NOT NULL DEFAULT 0.0,
      coverage_description TEXT NOT NULL,
      cost REAL,
      document_path TEXT,
      status TEXT NOT NULL DEFAULT 'Active',
      reminder_days_before INTEGER DEFAULT 30,
      reminder_id TEXT,
      expense_id TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createWarrantyClaimsTable = '''
    CREATE TABLE $warrantyClaims (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      warranty_id TEXT NOT NULL,
      claim_title TEXT NOT NULL,
      claim_date TEXT NOT NULL,
      reference_number TEXT,
      description TEXT NOT NULL,
      provider TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'Submitted',
      claim_amount REAL,
      approved_amount REAL,
      resolution_date TEXT,
      document_path TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (warranty_id) REFERENCES $vehicleWarranties (id) ON DELETE CASCADE
    );
  ''';

  static const String createVehicleInspectionRecordsTable = '''
    CREATE TABLE $vehicleInspectionRecords (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      title TEXT NOT NULL,
      inspection_type TEXT NOT NULL,
      inspection_date TEXT NOT NULL,
      odometer REAL NOT NULL,
      provider TEXT NOT NULL,
      location TEXT,
      result TEXT NOT NULL DEFAULT 'Passed',
      cost REAL NOT NULL DEFAULT 0.0,
      payment_method_id TEXT,
      payment_method_name TEXT,
      certificate_number TEXT,
      certificate_issue_date TEXT,
      certificate_expiry_date TEXT,
      document_path TEXT,
      status TEXT NOT NULL DEFAULT 'Completed',
      reminder_days_before INTEGER DEFAULT 30,
      reminder_id TEXT,
      expense_id TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (payment_method_id) REFERENCES $paymentMethods (id) ON DELETE SET NULL,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createEmergencyContactsTable = '''
    CREATE TABLE $emergencyContacts (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT,
      contact_name TEXT NOT NULL,
      contact_type TEXT NOT NULL,
      phone_number TEXT NOT NULL,
      alternate_phone TEXT,
      email TEXT,
      address TEXT,
      relationship TEXT,
      is_favorite INTEGER NOT NULL DEFAULT 0,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE SET NULL
    );
  ''';

  static const String createRoadsideAssistancePlansTable = '''
    CREATE TABLE $roadsideAssistancePlans (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      provider_name TEXT NOT NULL,
      membership_number TEXT,
      plan_name TEXT,
      start_date TEXT,
      expiry_date TEXT,
      phone_number TEXT NOT NULL,
      alternate_phone TEXT,
      email TEXT,
      address TEXT,
      coverage_details TEXT NOT NULL,
      towing_limit REAL,
      distance_unit TEXT,
      plan_cost REAL,
      payment_method_id TEXT,
      payment_method_name TEXT,
      document_path TEXT,
      status TEXT NOT NULL DEFAULT 'Active',
      reminder_enabled INTEGER NOT NULL DEFAULT 0,
      reminder_id TEXT,
      expense_id TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (payment_method_id) REFERENCES $paymentMethods (id) ON DELETE SET NULL,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createRoadsideAssistanceEventsTable = '''
    CREATE TABLE $roadsideAssistanceEvents (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      plan_id TEXT,
      provider_name TEXT NOT NULL,
      assistance_date TEXT NOT NULL,
      odometer REAL,
      assistance_type TEXT NOT NULL,
      location TEXT NOT NULL,
      description TEXT NOT NULL,
      service_cost REAL NOT NULL DEFAULT 0.0,
      payment_method_id TEXT,
      payment_method_name TEXT,
      reference_number TEXT,
      receipt_path TEXT,
      expense_id TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (plan_id) REFERENCES $roadsideAssistancePlans (id) ON DELETE SET NULL,
      FOREIGN KEY (payment_method_id) REFERENCES $paymentMethods (id) ON DELETE SET NULL,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';

  static const String createAccidentRecordsTable = '''
    CREATE TABLE $accidentRecords (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      accident_date TEXT NOT NULL,
      accident_time TEXT,
      location TEXT NOT NULL,
      odometer REAL NOT NULL,
      accident_type TEXT NOT NULL,
      description TEXT NOT NULL,
      damage_description TEXT NOT NULL,
      other_party_info TEXT,
      other_party_contact TEXT,
      insurance_provider TEXT NOT NULL,
      claim_reference TEXT,
      police_report_reference TEXT,
      police_report_path TEXT,
      photo_paths TEXT,
      document_paths TEXT,
      status TEXT NOT NULL DEFAULT 'Recorded',
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE
    );
  ''';

  static const String createAccidentExpensesTable = '''
    CREATE TABLE $accidentExpenses (
      id TEXT PRIMARY KEY,
      vehicle_id TEXT NOT NULL,
      accident_id TEXT NOT NULL,
      title TEXT NOT NULL,
      expense_date TEXT NOT NULL,
      amount REAL NOT NULL,
      category_name TEXT NOT NULL,
      payment_method_id TEXT,
      payment_method_name TEXT,
      receipt_path TEXT,
      notes TEXT,
      expense_id TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES $vehicles (id) ON DELETE CASCADE,
      FOREIGN KEY (accident_id) REFERENCES $accidentRecords (id) ON DELETE CASCADE,
      FOREIGN KEY (payment_method_id) REFERENCES $paymentMethods (id) ON DELETE SET NULL,
      FOREIGN KEY (expense_id) REFERENCES $expenses (id) ON DELETE SET NULL
    );
  ''';
}
