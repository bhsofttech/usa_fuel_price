import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/app_settings_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/app_settings_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';
import '../../../data/services/notification_service.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../expenses/controllers/expense_controller.dart';
import '../../fuel/controllers/fuel_controller.dart';

class AppPreferencesController extends GetxController {
  final AppSettingsRepository _repository = AppSettingsRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final Rx<ApplicationSettingsModel> settings = ApplicationSettingsModel(
    updatedAt: DateTime.now().toIso8601String(),
  ).obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  Future<void> loadSettings() async {
    try {
      isLoading.value = true;
      final loaded = await _repository.loadSettings();
      settings.value = loaded;
      activeVehicles.assignAll(await _vehicleRepository.getAllVehicles(status: 'Active'));
      _applyPreferences(loaded);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateSettings(ApplicationSettingsModel updated) async {
    final prev = settings.value;
    settings.value = updated;
    await _repository.saveSettings(updated);
    _applyPreferences(updated);

    final formatChanged = prev.currencySymbol != updated.currencySymbol ||
        prev.dateFormat != updated.dateFormat ||
        prev.timeFormat != updated.timeFormat ||
        prev.distanceUnit != updated.distanceUnit ||
        prev.fuelUnit != updated.fuelUnit ||
        prev.fuelEconomyUnit != updated.fuelEconomyUnit ||
        prev.irsBusinessRate != updated.irsBusinessRate;

    if (formatChanged) {
      if (Get.isRegistered<DashboardController>()) {
        Get.find<DashboardController>().loadDashboardData();
      }
      if (Get.isRegistered<FuelController>()) {
        Get.find<FuelController>().loadFuelRecords();
      }
      if (Get.isRegistered<ExpenseController>()) {
        Get.find<ExpenseController>().loadExpenses();
      }
      Get.forceAppUpdate();
    }
  }

  void _applyPreferences(ApplicationSettingsModel s) {
    AppFormatters.applySettings(s);
    NotificationService.instance.applySettings(s);
    _applyTheme(s.themeMode);
  }

  void _applyTheme(String mode) {
    if (mode == 'Dark') {
      Get.changeThemeMode(ThemeMode.dark);
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
      );
    } else if (mode == 'Light') {
      Get.changeThemeMode(ThemeMode.light);
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
      );
    } else {
      Get.changeThemeMode(ThemeMode.system);
    }
  }
}
