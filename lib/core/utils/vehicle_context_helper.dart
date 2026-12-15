import 'package:get/get.dart';
import '../../data/models/vehicle_model.dart';
import '../../modules/analytics/controllers/analytics_controller.dart';
import '../../modules/battery/controllers/battery_controller.dart';
import '../../modules/budgets/controllers/budget_controller.dart';
import '../../modules/checklist/controllers/checklist_controller.dart';
import '../../modules/dashboard/controllers/dashboard_controller.dart';
import '../../modules/documents/controllers/registration_document_controller.dart';
import '../../modules/emergency/controllers/emergency_assistance_controller.dart';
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
import '../../modules/tires/controllers/tire_controller.dart';
import '../../modules/trips/controllers/trip_controller.dart';
import '../../modules/valuation/controllers/valuation_resale_controller.dart';
import '../../modules/vehicles/controllers/vehicle_controller.dart';
import '../../modules/warranty/controllers/warranty_controller.dart';
import '../../routes/app_routes.dart';

/// Extracts a valid `vehicleId` passed via `Get.arguments`.
String? extractRouteVehicleId([dynamic args]) {
  final source = args ?? Get.arguments;
  if (source is Map && source['vehicleId'] is String) {
    final id = (source['vehicleId'] as String).trim();
    if (id.isNotEmpty && id != 'all') return id;
  }
  return null;
}

/// Resolves the smartest default vehicle for Add/Log screens without losing manual selection.
String? resolveDefaultVehicleId(
  List<VehicleModel> vehicles, {
  String? explicitVehicleId,
  String? controllerFilterVehicleId,
}) {
  if (vehicles.isEmpty) return null;

  bool isValid(String? id) =>
      id != null && id.isNotEmpty && id != 'all' && vehicles.any((v) => v.id == id);

  if (isValid(explicitVehicleId)) return explicitVehicleId;

  final routeId = extractRouteVehicleId();
  if (isValid(routeId)) return routeId;

  if (isValid(controllerFilterVehicleId)) return controllerFilterVehicleId;

  if (Get.isRegistered<DashboardController>()) {
    final dashId = Get.find<DashboardController>().selectedVehicleId.value;
    if (isValid(dashId)) return dashId;
  }

  if (Get.isRegistered<VehicleController>()) {
    final selected = Get.find<VehicleController>().selectedVehicle.value?.id;
    if (isValid(selected)) return selected;
  }

  final defaultVehicle = vehicles.firstWhereOrNull((v) => v.isDefault);
  return defaultVehicle?.id ?? vehicles.first.id;
}

/// Applies the active vehicle context to the target module controller (if registered)
/// and navigates to [route] carrying `{'vehicleId': vehicleId}` when present.
Future<T?>? openRouteWithVehicleContext<T>(String route, {String? vehicleId}) {
  final hasVehicle = vehicleId != null && vehicleId.isNotEmpty && vehicleId != 'all';
  if (hasVehicle) {
    _applyVehicleFilter(route, vehicleId);
  }
  return Get.toNamed<T>(
    route,
    arguments: hasVehicle ? {'vehicleId': vehicleId} : null,
  );
}

void _applyVehicleFilter(String route, String vehicleId) {
  switch (route) {
    case AppRoutes.fuelList:
      if (Get.isRegistered<FuelController>()) {
        Get.find<FuelController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.expenseList:
      if (Get.isRegistered<ExpenseController>()) {
        Get.find<ExpenseController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.maintenanceList:
      if (Get.isRegistered<MaintenanceController>()) {
        Get.find<MaintenanceController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.reminderList:
      if (Get.isRegistered<ReminderController>()) {
        Get.find<ReminderController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.repairList:
      if (Get.isRegistered<RepairController>()) {
        Get.find<RepairController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.tireList:
      if (Get.isRegistered<TireController>()) {
        Get.find<TireController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.batteryList:
      if (Get.isRegistered<BatteryController>()) {
        Get.find<BatteryController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.checklistList:
      if (Get.isRegistered<ChecklistController>()) {
        Get.find<ChecklistController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.noteList:
      if (Get.isRegistered<NoteController>()) {
        Get.find<NoteController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.activityTimeline:
      if (Get.isRegistered<TimelineController>()) {
        Get.find<TimelineController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.insuranceList:
      if (Get.isRegistered<InsuranceController>()) {
        Get.find<InsuranceController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.regDocList:
      if (Get.isRegistered<RegistrationDocumentController>()) {
        Get.find<RegistrationDocumentController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.loanLeaseList:
      if (Get.isRegistered<LoanLeaseController>()) {
        Get.find<LoanLeaseController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.partList:
      if (Get.isRegistered<PartAccessoryController>()) {
        Get.find<PartAccessoryController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.warrantyList:
      if (Get.isRegistered<WarrantyController>()) {
        Get.find<WarrantyController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.officialInspectionList:
      if (Get.isRegistered<VehicleInspectionController>()) {
        Get.find<VehicleInspectionController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.emergencyHub:
      if (Get.isRegistered<EmergencyAssistanceController>()) {
        Get.find<EmergencyAssistanceController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.tripList:
      if (Get.isRegistered<TripController>()) {
        Get.find<TripController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.parkingList:
      if (Get.isRegistered<ParkingController>()) {
        Get.find<ParkingController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.analyticsHub:
      if (Get.isRegistered<AnalyticsController>()) {
        Get.find<AnalyticsController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.valuationResale:
      if (Get.isRegistered<ValuationResaleController>()) {
        Get.find<ValuationResaleController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.budgetList:
      if (Get.isRegistered<BudgetController>()) {
        Get.find<BudgetController>().onVehicleFilterChanged(vehicleId);
      }
    case AppRoutes.financialAnalytics:
      if (Get.isRegistered<FinancialAnalyticsController>()) {
        Get.find<FinancialAnalyticsController>().onVehicleFilterChanged(vehicleId);
      }
  }
}
