import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../modules/analytics/controllers/analytics_controller.dart';
import '../../modules/battery/controllers/battery_controller.dart';
import '../../modules/budgets/controllers/budget_controller.dart';
import '../../modules/checklist/controllers/checklist_controller.dart';
import '../../modules/dashboard/controllers/dashboard_controller.dart';
import '../../modules/data_management/controllers/data_management_controller.dart';
import '../../modules/documents/controllers/registration_document_controller.dart';
import '../../modules/emergency/controllers/emergency_assistance_controller.dart';
import '../../modules/expenses/controllers/category_controller.dart';
import '../../modules/expenses/controllers/expense_controller.dart';
import '../../modules/financial_analytics/controllers/financial_analytics_controller.dart';
import '../../modules/fuel/controllers/fuel_controller.dart';
import '../../modules/inspections/controllers/vehicle_inspection_controller.dart';
import '../../modules/insurance/controllers/insurance_controller.dart';
import '../../modules/loan_lease/controllers/loan_lease_controller.dart';
import '../../modules/maintenance/controllers/maintenance_controller.dart';
import '../../modules/maintenance/controllers/reminder_controller.dart';
import '../../modules/notes/controllers/note_controller.dart';
import '../../modules/notes/controllers/timeline_controller.dart';
import '../../modules/parking/controllers/parking_controller.dart';
import '../../modules/parts/controllers/part_accessory_controller.dart';
import '../../modules/repairs/controllers/repair_controller.dart';
import '../../modules/settings/controllers/settings_controller.dart';
import '../../modules/tires/controllers/tire_controller.dart';
import '../../modules/trips/controllers/trip_controller.dart';
import '../../modules/valuation/controllers/valuation_resale_controller.dart';
import '../../modules/vehicles/controllers/vehicle_controller.dart';
import '../../modules/warranty/controllers/warranty_controller.dart';

class ControllerSync {
  ControllerSync._();

  static bool _isActive<T>() => Get.isRegistered<T>() && !Get.isPrepared<T>();

  static Future<void> _safeRun(Future<void> Function() task) async {
    try {
      await task();
    } catch (e) {
      debugPrint('ControllerSync refresh error: $e');
    }
  }

  static Future<void> onVehiclesChanged() async {
    final tasks = <Future<void>>[];

    if (_isActive<DashboardController>()) {
      tasks.add(_safeRun(() => Get.find<DashboardController>().loadDashboardData()));
    }
    if (_isActive<SettingsController>()) {
      tasks.add(_safeRun(() => Get.find<SettingsController>().loadStats()));
    }
    if (_isActive<FuelController>()) {
      final c = Get.find<FuelController>();
      tasks.add(_safeRun(() async {
        await c.loadVehicles();
        await c.loadFuelRecords();
        await c.loadStatistics();
      }));
    }
    if (_isActive<ExpenseController>()) {
      final c = Get.find<ExpenseController>();
      tasks.add(_safeRun(() async {
        await c.loadVehicles();
        await c.loadExpenses();
        await c.loadStatistics();
      }));
    }
    if (_isActive<MaintenanceController>()) {
      final c = Get.find<MaintenanceController>();
      tasks.add(_safeRun(() async {
        await c.loadVehicles();
        await c.loadRecords();
        await c.loadStatistics();
      }));
    }
    if (_isActive<ReminderController>()) {
      final c = Get.find<ReminderController>();
      tasks.add(_safeRun(() async {
        await c.loadVehicles();
        await c.loadReminders();
      }));
    }
    if (_isActive<RepairController>()) {
      final c = Get.find<RepairController>();
      tasks.add(_safeRun(() async {
        await c.loadVehicles();
        await c.loadRecords();
        await c.loadStatistics();
        await c.loadRepeatedRepairs();
      }));
    }
    if (_isActive<TireController>()) {
      final c = Get.find<TireController>();
      tasks.add(_safeRun(() async {
        await c.loadVehicles();
        await c.loadTireData();
      }));
    }
    if (_isActive<BatteryController>()) {
      final c = Get.find<BatteryController>();
      tasks.add(_safeRun(() async {
        await c.loadVehicles();
        await c.loadRecords();
      }));
    }
    if (_isActive<ChecklistController>()) {
      final c = Get.find<ChecklistController>();
      tasks.add(_safeRun(() async {
        await c.loadVehicles();
        await c.loadChecklists();
      }));
    }
    if (_isActive<NoteController>()) {
      final c = Get.find<NoteController>();
      tasks.add(_safeRun(() async {
        await c.loadVehicles();
        await c.loadNotes();
      }));
    }
    if (_isActive<TimelineController>()) {
      final c = Get.find<TimelineController>();
      tasks.add(_safeRun(() async {
        await c.loadVehicles();
        await c.loadTimeline();
      }));
    }
    if (_isActive<InsuranceController>()) {
      tasks.add(_safeRun(() => Get.find<InsuranceController>().loadAll()));
    }
    if (_isActive<RegistrationDocumentController>()) {
      tasks.add(_safeRun(() => Get.find<RegistrationDocumentController>().loadAll()));
    }
    if (_isActive<LoanLeaseController>()) {
      tasks.add(_safeRun(() => Get.find<LoanLeaseController>().loadAll()));
    }
    if (_isActive<PartAccessoryController>()) {
      tasks.add(_safeRun(() => Get.find<PartAccessoryController>().loadAll()));
    }
    if (_isActive<WarrantyController>()) {
      tasks.add(_safeRun(() => Get.find<WarrantyController>().loadAll()));
    }
    if (_isActive<VehicleInspectionController>()) {
      tasks.add(_safeRun(() => Get.find<VehicleInspectionController>().loadAll()));
    }
    if (_isActive<EmergencyAssistanceController>()) {
      tasks.add(_safeRun(() => Get.find<EmergencyAssistanceController>().loadAll()));
    }
    if (_isActive<TripController>()) {
      tasks.add(_safeRun(() => Get.find<TripController>().loadAll()));
    }
    if (_isActive<ParkingController>()) {
      tasks.add(_safeRun(() => Get.find<ParkingController>().loadAll()));
    }
    if (_isActive<ValuationResaleController>()) {
      tasks.add(_safeRun(() => Get.find<ValuationResaleController>().loadAll()));
    }
    if (_isActive<AnalyticsController>()) {
      tasks.add(_safeRun(() => Get.find<AnalyticsController>().loadAll()));
    }
    if (_isActive<FinancialAnalyticsController>()) {
      tasks.add(_safeRun(() => Get.find<FinancialAnalyticsController>().loadAll()));
    }
    if (_isActive<BudgetController>()) {
      tasks.add(_safeRun(() => Get.find<BudgetController>().loadAll()));
    }
    if (_isActive<DataManagementController>()) {
      tasks.add(_safeRun(() => Get.find<DataManagementController>().loadAll()));
    }

    if (tasks.isNotEmpty) {
      await Future.wait(tasks);
    }
  }

  static void onRecordsChanged() {
    if (_isActive<DashboardController>()) {
      Get.find<DashboardController>().loadDashboardData();
    }
    if (_isActive<VehicleController>()) {
      Get.find<VehicleController>().loadVehicles();
    }
    if (_isActive<BudgetController>()) {
      Get.find<BudgetController>().loadAll();
    }
    if (_isActive<AnalyticsController>()) {
      Get.find<AnalyticsController>().loadAll();
    }
    if (_isActive<FinancialAnalyticsController>()) {
      Get.find<FinancialAnalyticsController>().loadAll();
    }
    if (_isActive<TimelineController>()) {
      Get.find<TimelineController>().loadTimeline();
    }
  }

  static void onCategoriesOrPaymentsChanged() {
    if (_isActive<ExpenseController>()) {
      Get.find<ExpenseController>().loadCategories();
      Get.find<ExpenseController>().loadExpenses();
    }
    if (_isActive<FuelController>()) {
      Get.find<FuelController>().loadFuelRecords();
    }
    if (_isActive<CategoryController>()) {
      Get.find<CategoryController>().loadCategories();
    }
    if (_isActive<DashboardController>()) {
      Get.find<DashboardController>().loadDashboardData();
    }
  }
}
