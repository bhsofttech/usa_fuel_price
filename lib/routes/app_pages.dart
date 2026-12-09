import 'package:get/get.dart';
import '../data/models/expense_model.dart';
import '../data/models/fuel_record_model.dart';
import '../data/models/vehicle_model.dart';
import '../modules/analytics/controllers/analytics_controller.dart';
import '../modules/analytics/views/analytics_hub_view.dart';
import '../modules/battery/controllers/battery_controller.dart';
import '../modules/budgets/controllers/budget_controller.dart';
import '../modules/budgets/views/budget_list_view.dart';
import '../modules/data_management/controllers/data_management_controller.dart';
import '../modules/data_management/views/data_management_view.dart';
import '../modules/documents/controllers/registration_document_controller.dart';
import '../modules/emergency/controllers/emergency_assistance_controller.dart';
import '../modules/financial_analytics/controllers/financial_analytics_controller.dart';
import '../modules/financial_analytics/views/financial_analytics_view.dart';
import '../modules/inspections/controllers/vehicle_inspection_controller.dart';
import '../modules/insurance/controllers/insurance_controller.dart';
import '../modules/loan_lease/controllers/loan_lease_controller.dart';
import '../modules/parking/controllers/parking_controller.dart';
import '../modules/parts/controllers/part_accessory_controller.dart';
import '../modules/settings/controllers/app_preferences_controller.dart';
import '../modules/trips/controllers/trip_controller.dart';
import '../modules/valuation/controllers/valuation_resale_controller.dart';
import '../modules/warranty/controllers/warranty_controller.dart';
import '../modules/battery/views/add_edit_battery_view.dart';
import '../modules/battery/views/battery_detail_view.dart';
import '../modules/battery/views/battery_list_view.dart';
import '../modules/checklist/controllers/checklist_controller.dart';
import '../modules/checklist/views/add_edit_checklist_view.dart';
import '../modules/checklist/views/checklist_detail_view.dart';
import '../modules/checklist/views/checklist_list_view.dart';
import '../modules/dashboard/controllers/dashboard_controller.dart';
import '../modules/dashboard/views/dashboard_view.dart';
import '../modules/documents/views/add_edit_document_view.dart';
import '../modules/documents/views/add_edit_registration_view.dart';
import '../modules/documents/views/document_detail_view.dart';
import '../modules/documents/views/registration_document_list_view.dart';
import '../modules/emergency/views/accident_detail_view.dart';
import '../modules/emergency/views/add_edit_accident_view.dart';
import '../modules/emergency/views/add_edit_contact_view.dart';
import '../modules/emergency/views/add_edit_roadside_view.dart';
import '../modules/emergency/views/emergency_hub_view.dart';
import '../modules/expenses/controllers/category_controller.dart';
import '../modules/expenses/controllers/expense_controller.dart';
import '../modules/expenses/views/add_edit_expense_view.dart';
import '../modules/expenses/views/category_management_view.dart';
import '../modules/expenses/views/expense_detail_view.dart';
import '../modules/expenses/views/expense_list_view.dart';
import '../modules/fuel/controllers/fuel_controller.dart';
import '../modules/fuel/views/add_edit_fuel_view.dart';
import '../modules/fuel/views/fuel_detail_view.dart';
import '../modules/fuel/views/fuel_list_view.dart';
import '../modules/inspections/views/add_edit_inspection_view.dart';
import '../modules/inspections/views/inspection_detail_view.dart';
import '../modules/inspections/views/inspection_list_view.dart';
import '../modules/insurance/views/add_edit_insurance_view.dart';
import '../modules/insurance/views/insurance_detail_view.dart';
import '../modules/insurance/views/insurance_list_view.dart';
import '../modules/loan_lease/views/add_edit_lease_view.dart';
import '../modules/loan_lease/views/add_edit_loan_view.dart';
import '../modules/loan_lease/views/loan_lease_detail_view.dart';
import '../modules/loan_lease/views/loan_lease_list_view.dart';
import '../modules/parts/views/add_edit_part_view.dart';
import '../modules/parts/views/part_detail_view.dart';
import '../modules/parts/views/part_list_view.dart';
import '../modules/warranty/views/add_edit_warranty_view.dart';
import '../modules/warranty/views/warranty_detail_view.dart';
import '../modules/warranty/views/warranty_list_view.dart';
import '../modules/main_nav/controllers/main_nav_controller.dart';
import '../modules/main_nav/views/main_nav_view.dart';
import '../modules/maintenance/controllers/maintenance_controller.dart';
import '../modules/maintenance/controllers/reminder_controller.dart';
import '../modules/maintenance/views/add_edit_maintenance_view.dart';
import '../modules/maintenance/views/add_edit_reminder_view.dart';
import '../modules/maintenance/views/maintenance_category_management_view.dart';
import '../modules/maintenance/views/maintenance_detail_view.dart';
import '../modules/maintenance/views/maintenance_list_view.dart';
import '../modules/maintenance/views/reminder_detail_view.dart';
import '../modules/maintenance/views/reminder_list_view.dart';
import '../modules/notes/controllers/note_controller.dart';
import '../modules/notes/controllers/timeline_controller.dart';
import '../modules/notes/views/activity_timeline_view.dart';
import '../modules/notes/views/add_edit_note_view.dart';
import '../modules/notes/views/note_detail_view.dart';
import '../modules/notes/views/note_list_view.dart';
import '../modules/parking/views/add_edit_parking_view.dart';
import '../modules/parking/views/parking_list_view.dart';
import '../modules/payment_methods/controllers/payment_method_controller.dart';
import '../modules/trips/views/add_edit_trip_view.dart';
import '../modules/trips/views/trip_detail_view.dart';
import '../modules/trips/views/trip_list_view.dart';
import '../modules/valuation/views/valuation_resale_view.dart';
import '../modules/payment_methods/views/payment_method_management_view.dart';
import '../modules/repairs/controllers/repair_controller.dart';
import '../modules/repairs/views/add_edit_repair_view.dart';
import '../modules/repairs/views/repair_category_management_view.dart';
import '../modules/repairs/views/repair_detail_view.dart';
import '../modules/repairs/views/repair_list_view.dart';
import '../modules/repairs/views/repeated_repairs_view.dart';
import '../modules/settings/views/app_preferences_view.dart';
import '../modules/settings/controllers/settings_controller.dart';
import '../modules/settings/views/settings_view.dart';
import '../modules/tires/controllers/tire_controller.dart';
import '../modules/tires/views/add_edit_tire_set_view.dart';
import '../modules/tires/views/add_tire_replacement_view.dart';
import '../modules/tires/views/add_tire_rotation_view.dart';
import '../modules/tires/views/tire_detail_view.dart';
import '../modules/tires/views/tire_list_view.dart';
import '../modules/vehicles/controllers/vehicle_controller.dart';
import '../modules/vehicles/views/add_edit_vehicle_view.dart';
import '../modules/vehicles/views/vehicle_detail_view.dart';
import '../modules/vehicles/views/vehicle_list_view.dart';
import 'app_routes.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(MainNavController(), permanent: true);
    Get.put(DashboardController(), permanent: true);
    Get.put(VehicleController(), permanent: true);
    Get.put(FuelController(), permanent: true);
    Get.put(ExpenseController(), permanent: true);
    Get.put(PaymentMethodController(), permanent: true);
    Get.put(CategoryController(), permanent: true);
    Get.put(SettingsController(), permanent: true);

    // Phase 2 Controllers
    Get.put(MaintenanceController(), permanent: true);
    Get.put(ReminderController(), permanent: true);
    Get.put(RepairController(), permanent: true);
    Get.put(TireController(), permanent: true);
    Get.put(BatteryController(), permanent: true);
    Get.put(ChecklistController(), permanent: true);
    Get.put(NoteController(), permanent: true);
    Get.put(TimelineController(), permanent: true);
    Get.put(AppPreferencesController(), permanent: true);

    // Phase 3-5 Controllers (lazy-initialized on first access, fenix keeps routes safe from any entry point)
    Get.lazyPut(() => InsuranceController(), fenix: true);
    Get.lazyPut(() => RegistrationDocumentController(), fenix: true);
    Get.lazyPut(() => LoanLeaseController(), fenix: true);
    Get.lazyPut(() => PartAccessoryController(), fenix: true);
    Get.lazyPut(() => WarrantyController(), fenix: true);
    Get.lazyPut(() => VehicleInspectionController(), fenix: true);
    Get.lazyPut(() => EmergencyAssistanceController(), fenix: true);
    Get.lazyPut(() => TripController(), fenix: true);
    Get.lazyPut(() => AnalyticsController(), fenix: true);
    Get.lazyPut(() => ParkingController(), fenix: true);
    Get.lazyPut(() => ValuationResaleController(), fenix: true);
    Get.lazyPut(() => BudgetController(), fenix: true);
    Get.lazyPut(() => FinancialAnalyticsController(), fenix: true);
    Get.lazyPut(() => DataManagementController(), fenix: true);
  }
}

class AppPages {
  AppPages._();

  static const initial = AppRoutes.main;

  static final routes = [
    GetPage(
      name: AppRoutes.main,
      page: () => const MainNavView(),
      binding: InitialBinding(),
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardView(),
    ),

    // Vehicles
    GetPage(
      name: AppRoutes.vehicleList,
      page: () => const VehicleListView(),
    ),
    GetPage(
      name: AppRoutes.addVehicle,
      page: () => const AddEditVehicleView(),
    ),
    GetPage(
      name: AppRoutes.editVehicle,
      page: () => AddEditVehicleView(
        vehicleToEdit: Get.arguments is VehicleModel ? Get.arguments as VehicleModel : null,
      ),
    ),
    GetPage(
      name: AppRoutes.vehicleDetail,
      page: () => VehicleDetailView(
        vehicleId: Get.arguments is String ? Get.arguments as String : '',
      ),
    ),

    // Fuel
    GetPage(
      name: AppRoutes.fuelList,
      page: () => const FuelListView(),
    ),
    GetPage(
      name: AppRoutes.addFuel,
      page: () => AddEditFuelView(
        initialVehicleId: Get.arguments is Map ? (Get.arguments as Map)['vehicleId'] as String? : null,
      ),
    ),
    GetPage(
      name: AppRoutes.editFuel,
      page: () => AddEditFuelView(
        recordToEdit: Get.arguments is FuelRecordModel ? Get.arguments as FuelRecordModel : null,
      ),
    ),
    GetPage(
      name: AppRoutes.fuelDetail,
      page: () => FuelDetailView(
        recordId: Get.arguments is String ? Get.arguments as String : '',
      ),
    ),

    // Expenses
    GetPage(
      name: AppRoutes.expenseList,
      page: () => const ExpenseListView(),
    ),
    GetPage(
      name: AppRoutes.addExpense,
      page: () => AddEditExpenseView(
        initialVehicleId: Get.arguments is Map ? (Get.arguments as Map)['vehicleId'] as String? : null,
      ),
    ),
    GetPage(
      name: AppRoutes.editExpense,
      page: () => AddEditExpenseView(
        expenseToEdit: Get.arguments is ExpenseModel ? Get.arguments as ExpenseModel : null,
      ),
    ),
    GetPage(
      name: AppRoutes.expenseDetail,
      page: () => ExpenseDetailView(
        expenseId: Get.arguments is String ? Get.arguments as String : '',
      ),
    ),
    GetPage(
      name: AppRoutes.categoryManagement,
      page: () => const CategoryManagementView(),
    ),

    // Payment Methods
    GetPage(
      name: AppRoutes.paymentMethods,
      page: () => const PaymentMethodManagementView(),
    ),

    // Settings
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
    ),

    // ==================== PHASE 2 PAGES ====================

    // Module 6: Maintenance
    GetPage(
      name: AppRoutes.maintenanceList,
      page: () => const MaintenanceListView(),
    ),
    GetPage(
      name: AppRoutes.addMaintenance,
      page: () => const AddEditMaintenanceView(),
    ),
    GetPage(
      name: AppRoutes.editMaintenance,
      page: () => const AddEditMaintenanceView(),
    ),
    GetPage(
      name: AppRoutes.maintenanceDetail,
      page: () => const MaintenanceDetailView(),
    ),
    GetPage(
      name: AppRoutes.maintenanceCategories,
      page: () => const MaintenanceCategoryManagementView(),
    ),

    // Module 7: Reminders
    GetPage(
      name: AppRoutes.reminderList,
      page: () => const ReminderListView(),
    ),
    GetPage(
      name: AppRoutes.addReminder,
      page: () => const AddEditReminderView(),
    ),
    GetPage(
      name: AppRoutes.reminderDetail,
      page: () => const ReminderDetailView(),
    ),

    // Module 8: Repairs
    GetPage(
      name: AppRoutes.repairList,
      page: () => const RepairListView(),
    ),
    GetPage(
      name: AppRoutes.addRepair,
      page: () => const AddEditRepairView(),
    ),
    GetPage(
      name: AppRoutes.editRepair,
      page: () => const AddEditRepairView(),
    ),
    GetPage(
      name: AppRoutes.repairDetail,
      page: () => const RepairDetailView(),
    ),
    GetPage(
      name: AppRoutes.repeatedRepairs,
      page: () => const RepeatedRepairsView(),
    ),
    GetPage(
      name: AppRoutes.repairCategories,
      page: () => const RepairCategoryManagementView(),
    ),

    // Module 9: Tires
    GetPage(
      name: AppRoutes.tireList,
      page: () => const TireListView(),
    ),
    GetPage(
      name: AppRoutes.addTireSet,
      page: () => const AddEditTireSetView(),
    ),
    GetPage(
      name: AppRoutes.tireDetail,
      page: () => const TireDetailView(),
    ),
    GetPage(
      name: AppRoutes.addTireRotation,
      page: () => const AddTireRotationView(),
    ),
    GetPage(
      name: AppRoutes.addTireReplacement,
      page: () => const AddTireReplacementView(),
    ),

    // Module 10: Battery
    GetPage(
      name: AppRoutes.batteryList,
      page: () => const BatteryListView(),
    ),
    GetPage(
      name: AppRoutes.addBattery,
      page: () => const AddEditBatteryView(),
    ),
    GetPage(
      name: AppRoutes.batteryDetail,
      page: () => const BatteryDetailView(),
    ),

    // Module 24: Checklists
    GetPage(
      name: AppRoutes.checklistList,
      page: () => const ChecklistListView(),
    ),
    GetPage(
      name: AppRoutes.addChecklist,
      page: () => const AddEditChecklistView(),
    ),
    GetPage(
      name: AppRoutes.checklistDetail,
      page: () => const ChecklistDetailView(),
    ),

    // Module 26: Notes & Timeline
    GetPage(
      name: AppRoutes.noteList,
      page: () => const NoteListView(),
    ),
    GetPage(
      name: AppRoutes.addNote,
      page: () => const AddEditNoteView(),
    ),
    GetPage(
      name: AppRoutes.noteDetail,
      page: () => const NoteDetailView(),
    ),
    GetPage(
      name: AppRoutes.activityTimeline,
      page: () => const ActivityTimelineView(),
    ),

    // ==================== PHASE 3 PAGES ====================

    // Module 11: Insurance
    GetPage(name: AppRoutes.insuranceList, page: () => const InsuranceListView()),
    GetPage(name: AppRoutes.addInsurance, page: () => const AddEditInsuranceView()),
    GetPage(name: AppRoutes.insuranceDetail, page: () => const InsuranceDetailView()),

    // Module 12: Registration & Documents
    GetPage(name: AppRoutes.regDocList, page: () => const RegistrationDocumentListView()),
    GetPage(name: AppRoutes.addRegistration, page: () => const AddEditRegistrationView()),
    GetPage(name: AppRoutes.addDocument, page: () => const AddEditDocumentView()),
    GetPage(name: AppRoutes.documentDetail, page: () => const DocumentDetailView()),

    // Module 16: Loan & Lease
    GetPage(name: AppRoutes.loanLeaseList, page: () => const LoanLeaseListView()),
    GetPage(name: AppRoutes.addLoan, page: () => const AddEditLoanView()),
    GetPage(name: AppRoutes.addLease, page: () => const AddEditLeaseView()),
    GetPage(name: AppRoutes.loanLeaseDetail, page: () => const LoanLeaseDetailView()),

    // Module 18: Parts & Accessories
    GetPage(name: AppRoutes.partList, page: () => const PartListView()),
    GetPage(name: AppRoutes.addPart, page: () => const AddEditPartView()),
    GetPage(name: AppRoutes.partDetail, page: () => const PartDetailView()),

    // Module 19: Warranties
    GetPage(name: AppRoutes.warrantyList, page: () => const WarrantyListView()),
    GetPage(name: AppRoutes.addWarranty, page: () => const AddEditWarrantyView()),
    GetPage(name: AppRoutes.warrantyDetail, page: () => const WarrantyDetailView()),

    // Module 20: Official Inspections
    GetPage(name: AppRoutes.officialInspectionList, page: () => const InspectionListView()),
    GetPage(name: AppRoutes.addOfficialInspection, page: () => const AddEditInspectionView()),
    GetPage(name: AppRoutes.officialInspectionDetail, page: () => const InspectionDetailView()),

    // Module 25: Emergency & Roadside Assistance
    GetPage(name: AppRoutes.emergencyHub, page: () => const EmergencyHubView()),
    GetPage(name: AppRoutes.addEmergencyContact, page: () => const AddEditContactView()),
    GetPage(name: AppRoutes.addRoadside, page: () => const AddEditRoadsideView()),
    GetPage(name: AppRoutes.addAccident, page: () => const AddEditAccidentView()),
    GetPage(name: AppRoutes.accidentDetail, page: () => const AccidentDetailView()),

    // ==================== PHASE 4 PAGES ====================

    // Module 21: Trips
    GetPage(name: AppRoutes.tripList, page: () => const TripListView()),
    GetPage(name: AppRoutes.addTrip, page: () => const AddEditTripView()),
    GetPage(name: AppRoutes.tripDetail, page: () => const TripDetailView()),

    // Module 22 & 23: Analytics
    GetPage(name: AppRoutes.analyticsHub, page: () => const AnalyticsHubView()),

    // Module 26: Parking
    GetPage(name: AppRoutes.parkingList, page: () => const ParkingListView()),
    GetPage(name: AppRoutes.addParkingSession, page: () => const AddEditParkingView()),

    // Module 27: Valuation & Resale
    GetPage(name: AppRoutes.valuationResale, page: () => const ValuationResaleView()),

    // ==================== PHASE 5 PAGES ====================

    GetPage(name: AppRoutes.budgetList, page: () => const BudgetListView()),
    GetPage(name: AppRoutes.financialAnalytics, page: () => const FinancialAnalyticsView()),
    GetPage(name: AppRoutes.dataManagement, page: () => const DataManagementView()),
    GetPage(name: AppRoutes.appPreferences, page: () => const AppPreferencesView()),
  ];
}
