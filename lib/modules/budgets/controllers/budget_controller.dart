import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../data/models/budget_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/budget_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class BudgetController extends GetxController {
  final BudgetRepository _repository = BudgetRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<VehicleBudgetModel> budgets = <VehicleBudgetModel>[].obs;
  final RxMap<String, double> spentByBudgetId = <String, double>{}.obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;
  final Rx<BudgetAlertSettingsModel?> alertSettings = Rx<BudgetAlertSettingsModel?>(null);
  final RxBool isLoading = false.obs;

  final RxString selectedVehicleFilter = 'all'.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    try {
      isLoading.value = true;
      final vehiclesList = await _vehicleRepository.getAllVehicles();
      allVehicles.assignAll(vehiclesList);
      activeVehicles.assignAll(vehiclesList.where((v) => v.status == 'Active').toList());
      final list = await _repository.getBudgets(vehicleId: selectedVehicleFilter.value);
      budgets.assignAll(list);

      final spentMap = <String, double>{};
      for (final b in list) {
        spentMap[b.id] = await _repository.calculateSpentForBudget(b);
      }
      spentByBudgetId.assignAll(spentMap);
      alertSettings.value = await _repository.getAlertSettings();
      await _repository.checkAndNotifyBudgetAlerts();
    } catch (e) {
      AppFeedback.showError('Failed to load budgets: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String getVehicleName(String? vehicleId) {
    if (vehicleId == null || vehicleId.isEmpty) return 'All Vehicles';
    final v = allVehicles.firstWhereOrNull((v) => v.id == vehicleId) ??
        activeVehicles.firstWhereOrNull((v) => v.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }

  Future<bool> saveBudget(VehicleBudgetModel budget, {required bool isEdit}) async {
    try {
      if (isEdit) {
        await _repository.updateBudget(budget);
        AppFeedback.showSuccess('Budget updated');
      } else {
        await _repository.insertBudget(budget);
        AppFeedback.showSuccess('Budget created');
      }
      await loadAll();
      ControllerSync.onRecordsChanged();
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save budget: $e');
      return false;
    }
  }

  Future<bool> deleteBudget(String id) async {
    try {
      await _repository.deleteBudget(id);
      await loadAll();
      ControllerSync.onRecordsChanged();
      AppFeedback.showInfo('Budget deleted', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete budget: $e');
      return false;
    }
  }

  Future<void> saveAlertSettings(BudgetAlertSettingsModel settings) async {
    try {
      await _repository.saveAlertSettings(settings);
      alertSettings.value = settings;
      AppFeedback.showSuccess('Budget alert preferences updated', title: 'Saved');
    } catch (e) {
      AppFeedback.showError('Failed to save alert settings: $e');
    }
  }

  void clearFilters() {
    selectedVehicleFilter.value = 'all';
    loadAll();
  }

  void onVehicleFilterChanged(String val) {
    selectedVehicleFilter.value = val;
    loadAll();
  }
}
