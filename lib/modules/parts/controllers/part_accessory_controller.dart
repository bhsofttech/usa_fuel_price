import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../data/models/part_accessory_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/part_accessory_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class PartAccessoryController extends GetxController {
  final PartAccessoryRepository _repository = PartAccessoryRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<VehiclePartModel> parts = <VehiclePartModel>[].obs;
  final RxList<PartInstallationModel> installations = <PartInstallationModel>[].obs;
  final RxList<PartReplacementModel> replacements = <PartReplacementModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;
  final RxBool isLoading = false.obs;

  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString selectedCategoryFilter = 'all'.obs;
  final RxString selectedStatusFilter = 'all'.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    await loadVehicles();
    await loadParts();
  }

  Future<void> loadVehicles() async {
    try {
      final list = await _vehicleRepository.getAllVehicles();
      allVehicles.assignAll(list);
      activeVehicles.assignAll(list.where((v) => v.status == 'Active').toList());
    } catch (_) {}
  }

  Future<void> loadParts() async {
    try {
      isLoading.value = true;
      final list = await _repository.getParts(
        vehicleId: selectedVehicleFilter.value,
        category: selectedCategoryFilter.value,
        status: selectedStatusFilter.value,
        searchQuery: searchQuery.value,
      );
      parts.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load parts: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadPartHistory(String partId, String vehicleId) async {
    try {
      installations.assignAll(await _repository.getInstallations(partId: partId));
      replacements.assignAll(await _repository.getReplacements(vehicleId: vehicleId));
    } catch (e) {
      AppFeedback.showError('Failed to load part history: $e');
    }
  }

  String getVehicleName(String vehicleId) {
    final v = allVehicles.firstWhereOrNull((v) => v.id == vehicleId) ??
        activeVehicles.firstWhereOrNull((v) => v.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }

  Future<bool> savePart(
    VehiclePartModel part, {
    required bool isEdit,
    bool recordAsExpense = true,
  }) async {
    try {
      if (isEdit) {
        await _repository.updatePart(part, recordAsExpense: recordAsExpense);
        AppFeedback.showSuccess('Part/accessory updated');
      } else {
        await _repository.insertPart(part, recordAsExpense: recordAsExpense);
        AppFeedback.showSuccess('Part/accessory saved');
      }
      await loadParts();
      _refreshDependents();
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save part/accessory: $e');
      return false;
    }
  }

  Future<bool> deletePart(String id) async {
    try {
      await _repository.deletePart(id);
      await loadParts();
      _refreshDependents();
      AppFeedback.showInfo('Part removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete part: $e');
      return false;
    }
  }

  Future<bool> addInstallation(PartInstallationModel inst, String partName, {bool recordAsExpense = true}) async {
    try {
      await _repository.insertInstallation(inst, partName: partName, recordAsExpense: recordAsExpense);
      await loadPartHistory(inst.partId, inst.vehicleId);
      await loadParts();
      _refreshDependents();
      AppFeedback.showSuccess('Installation recorded');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to record installation: $e');
      return false;
    }
  }

  Future<bool> deleteInstallation(String id, String partId, String vehicleId) async {
    try {
      await _repository.deleteInstallation(id);
      await loadPartHistory(partId, vehicleId);
      await loadParts();
      _refreshDependents();
      AppFeedback.showInfo('Installation removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete installation: $e');
      return false;
    }
  }

  Future<bool> addReplacement(PartReplacementModel rep, String description, {bool recordAsExpense = true}) async {
    try {
      await _repository.insertReplacement(rep, description: description, recordAsExpense: recordAsExpense);
      await loadParts();
      _refreshDependents();
      AppFeedback.showSuccess('Replacement recorded');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to record replacement: $e');
      return false;
    }
  }

  Future<bool> deleteReplacement(String id) async {
    try {
      await _repository.deleteReplacement(id);
      await loadParts();
      _refreshDependents();
      AppFeedback.showInfo('Replacement removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete replacement: $e');
      return false;
    }
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedVehicleFilter.value = 'all';
    selectedCategoryFilter.value = 'all';
    selectedStatusFilter.value = 'all';
    loadParts();
  }

  void onVehicleFilterChanged(String val) {
    selectedVehicleFilter.value = val;
    loadParts();
  }

  void onCategoryFilterChanged(String val) {
    selectedCategoryFilter.value = val;
    loadParts();
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;
    loadParts();
  }

  void _refreshDependents() {
    ControllerSync.onRecordsChanged();
  }
}
