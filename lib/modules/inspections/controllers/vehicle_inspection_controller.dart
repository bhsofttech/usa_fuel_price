import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../data/models/vehicle_inspection_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/vehicle_inspection_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class VehicleInspectionController extends GetxController {
  final VehicleInspectionRepository _repository = VehicleInspectionRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<VehicleInspectionModel> inspections = <VehicleInspectionModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;
  final RxMap<String, dynamic> statistics = <String, dynamic>{}.obs;
  final RxBool isLoading = false.obs;

  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString selectedTypeFilter = 'all'.obs;
  final RxString selectedResultFilter = 'all'.obs;
  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'date_desc'.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    await loadVehicles();
    await loadInspections();
    await loadStatistics();
  }

  Future<void> loadVehicles() async {
    try {
      final list = await _vehicleRepository.getAllVehicles();
      allVehicles.assignAll(list);
      activeVehicles.assignAll(list.where((v) => v.status == 'Active').toList());
    } catch (_) {}
  }

  Future<void> loadInspections() async {
    try {
      isLoading.value = true;
      final list = await _repository.getInspections(
        vehicleId: selectedVehicleFilter.value,
        inspectionType: selectedTypeFilter.value,
        result: selectedResultFilter.value,
        searchQuery: searchQuery.value,
        sortBy: sortBy.value,
      );
      inspections.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load inspections: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadStatistics() async {
    try {
      statistics.assignAll(await _repository.getStatistics(vehicleId: selectedVehicleFilter.value));
    } catch (_) {}
  }

  String getVehicleName(String vehicleId) {
    final v = allVehicles.firstWhereOrNull((v) => v.id == vehicleId) ??
        activeVehicles.firstWhereOrNull((v) => v.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }

  Future<bool> saveInspection(
    VehicleInspectionModel inspection, {
    required bool isEdit,
    bool recordAsExpense = true,
  }) async {
    try {
      if (isEdit) {
        await _repository.updateInspection(inspection, recordAsExpense: recordAsExpense);
        AppFeedback.showSuccess('Inspection updated');
      } else {
        await _repository.insertInspection(inspection, recordAsExpense: recordAsExpense);
        AppFeedback.showSuccess('Inspection saved');
      }
      await loadInspections();
      await loadStatistics();
      _refreshDependents();
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save inspection: $e');
      return false;
    }
  }

  Future<bool> deleteInspection(String id) async {
    try {
      await _repository.deleteInspection(id);
      await loadInspections();
      await loadStatistics();
      _refreshDependents();
      AppFeedback.showInfo('Inspection removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete inspection: $e');
      return false;
    }
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedVehicleFilter.value = 'all';
    selectedTypeFilter.value = 'all';
    selectedResultFilter.value = 'all';
    loadInspections();
    loadStatistics();
  }

  void onVehicleFilterChanged(String val) {
    selectedVehicleFilter.value = val;
    loadInspections();
    loadStatistics();
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;
    loadInspections();
  }

  void _refreshDependents() {
    ControllerSync.onRecordsChanged();
  }
}
