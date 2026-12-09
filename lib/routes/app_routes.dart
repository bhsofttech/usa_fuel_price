class AppRoutes {
  AppRoutes._();

  static const String main = '/';
  static const String dashboard = '/dashboard';

  // Vehicles
  static const String vehicleList = '/vehicles';
  static const String addVehicle = '/vehicles/add';
  static const String editVehicle = '/vehicles/edit';
  static const String vehicleDetail = '/vehicles/detail';

  // Fuel
  static const String fuelList = '/fuel';
  static const String addFuel = '/fuel/add';
  static const String editFuel = '/fuel/edit';
  static const String fuelDetail = '/fuel/detail';

  // Expenses
  static const String expenseList = '/expenses';
  static const String addExpense = '/expenses/add';
  static const String editExpense = '/expenses/edit';
  static const String expenseDetail = '/expenses/detail';
  static const String categoryManagement = '/categories';

  // Payment Methods
  static const String paymentMethods = '/payment-methods';

  // Settings
  static const String settings = '/settings';

  // ==================== PHASE 2 ROUTES ====================

  // Module 6: Maintenance & Services
  static const String maintenanceList = '/maintenance';
  static const String addMaintenance = '/maintenance/add';
  static const String editMaintenance = '/maintenance/edit';
  static const String maintenanceDetail = '/maintenance/detail';
  static const String maintenanceCategories = '/maintenance/categories';

  // Module 7: Service Reminders
  static const String reminderList = '/reminders';
  static const String addReminder = '/reminders/add';
  static const String reminderDetail = '/reminders/detail';

  // Module 8: Repairs
  static const String repairList = '/repairs';
  static const String addRepair = '/repairs/add';
  static const String editRepair = '/repairs/edit';
  static const String repairDetail = '/repairs/detail';
  static const String repeatedRepairs = '/repairs/repeated';
  static const String repairCategories = '/repairs/categories';

  // Module 9: Tires & Wheels
  static const String tireList = '/tires';
  static const String addTireSet = '/tires/add';
  static const String tireDetail = '/tires/detail';
  static const String addTireRotation = '/tires/rotation';
  static const String addTireReplacement = '/tires/replacement';

  // Module 10: Battery
  static const String batteryList = '/battery';
  static const String addBattery = '/battery/add';
  static const String batteryDetail = '/battery/detail';

  // Module 24: Vehicle Checklists & Condition
  static const String checklistList = '/checklists';
  static const String addChecklist = '/checklists/add';
  static const String checklistDetail = '/checklists/detail';

  // Module 26: Vehicle Notes & Activity Timeline
  static const String noteList = '/notes';
  static const String addNote = '/notes/add';
  static const String noteDetail = '/notes/detail';
  static const String activityTimeline = '/timeline';

  // ==================== PHASE 3 ROUTES ====================

  // Module 11: Insurance
  static const String insuranceList = '/insurance';
  static const String addInsurance = '/insurance/add';
  static const String insuranceDetail = '/insurance/detail';

  // Module 12: Registration & Documents
  static const String regDocList = '/documents';
  static const String addRegistration = '/documents/registration/add';
  static const String addDocument = '/documents/add';
  static const String documentDetail = '/documents/detail';

  // Module 16: Loan & Lease
  static const String loanLeaseList = '/loan-lease';
  static const String addLoan = '/loan-lease/loan/add';
  static const String addLease = '/loan-lease/lease/add';
  static const String loanLeaseDetail = '/loan-lease/detail';

  // Module 18: Parts & Accessories
  static const String partList = '/parts';
  static const String addPart = '/parts/add';
  static const String partDetail = '/parts/detail';

  // Module 19: Warranties
  static const String warrantyList = '/warranties';
  static const String addWarranty = '/warranties/add';
  static const String warrantyDetail = '/warranties/detail';

  // Module 20: Official Vehicle Inspections
  static const String officialInspectionList = '/official-inspections';
  static const String addOfficialInspection = '/official-inspections/add';
  static const String officialInspectionDetail = '/official-inspections/detail';

  // Module 25: Emergency & Roadside Assistance
  static const String emergencyHub = '/emergency';
  static const String addEmergencyContact = '/emergency/contact/add';
  static const String addRoadside = '/emergency/roadside/add';
  static const String addAccident = '/emergency/accident/add';
  static const String accidentDetail = '/emergency/accident/detail';

  // ==================== PHASE 4 ROUTES ====================

  // Module 21: Trips
  static const String tripList = '/trips';
  static const String addTrip = '/trips/add';
  static const String tripDetail = '/trips/detail';

  // Module 22 & 23: Analytics
  static const String analyticsHub = '/analytics';

  // Module 26: Parking
  static const String parkingList = '/parking';
  static const String addParkingSession = '/parking/add';

  // Module 27: Valuation & Resale
  static const String valuationResale = '/valuation-resale';

  // ==================== PHASE 5 ROUTES ====================

  // Module 28: Budgets
  static const String budgetList = '/budgets';

  // Module 29, 30 & 31: Financial Analytics, Forecasting & Reports
  static const String financialAnalytics = '/financial-analytics';

  // Module 32: Data Management & Backup
  static const String dataManagement = '/data-management';

  // Module 33: App Preferences
  static const String appPreferences = '/app-preferences';
}
