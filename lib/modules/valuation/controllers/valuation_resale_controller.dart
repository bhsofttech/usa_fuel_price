import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../data/models/valuation_resale_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/valuation_resale_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class ValuationResaleController extends GetxController {
  final ValuationResaleRepository _repository = ValuationResaleRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<VehicleValuationModel> valuations = <VehicleValuationModel>[].obs;
  final RxList<VehicleResaleModel> resaleRecords = <VehicleResaleModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;
  final RxMap<String, dynamic> ownershipSummary = <String, dynamic>{}.obs;
  final RxString summaryVehicleName = ''.obs;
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
      final activeOnly = vehiclesList.where((v) => v.status == 'Active').toList();
      activeVehicles.assignAll(activeOnly);
      valuations.assignAll(await _repository.getValuations(vehicleId: selectedVehicleFilter.value));
      resaleRecords.assignAll(await _repository.getResaleRecords(vehicleId: selectedVehicleFilter.value));

      final targetVeh = selectedVehicleFilter.value != 'all'
          ? vehiclesList.firstWhereOrNull((v) => v.id == selectedVehicleFilter.value)
          : (activeOnly.firstWhereOrNull((v) => v.isDefault) ?? activeOnly.firstOrNull ?? vehiclesList.firstOrNull);
      if (targetVeh != null) {
        summaryVehicleName.value = targetVeh.name;
        ownershipSummary.assignAll(await _repository.getOwnershipFinancialSummary(targetVeh.id));
      } else {
        summaryVehicleName.value = '';
        ownershipSummary.clear();
      }
    } catch (e) {
      AppFeedback.showError('Failed to load valuation data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String getVehicleName(String vehicleId) {
    final v = allVehicles.firstWhereOrNull((v) => v.id == vehicleId) ??
        activeVehicles.firstWhereOrNull((v) => v.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }

  Future<bool> saveValuation(VehicleValuationModel val) async {
    try {
      await _repository.insertValuation(val);
      await loadAll();
      _refreshDependents();
      AppFeedback.showSuccess('Valuation saved');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save valuation: $e');
      return false;
    }
  }

  Future<bool> deleteValuation(String id) async {
    try {
      await _repository.deleteValuation(id);
      await loadAll();
      _refreshDependents();
      AppFeedback.showInfo('Valuation deleted', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete valuation: $e');
      return false;
    }
  }

  Future<bool> saveResale(VehicleResaleModel resale, {bool recordExpenses = false}) async {
    try {
      await _repository.insertResale(resale, recordExpenses: recordExpenses);
      await loadAll();
      _refreshDependents();
      AppFeedback.showSuccess('Resale record saved');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save resale record: $e');
      return false;
    }
  }

  Future<bool> deleteResale(String id) async {
    try {
      await _repository.deleteResale(id);
      await loadAll();
      _refreshDependents();
      AppFeedback.showInfo('Resale record deleted', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete resale record: $e');
      return false;
    }
  }

  void onVehicleFilterChanged(String val) {
    selectedVehicleFilter.value = val;
    loadAll();
  }

  void _refreshDependents() {
    ControllerSync.onVehiclesChanged();
  }
}
