import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/models/warranty_model.dart';
import '../../../data/repositories/vehicle_repository.dart';
import '../../../data/repositories/warranty_repository.dart';

class WarrantyController extends GetxController {
  final WarrantyRepository _repository = WarrantyRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<VehicleWarrantyModel> warranties = <VehicleWarrantyModel>[].obs;
  final RxList<WarrantyClaimModel> claims = <WarrantyClaimModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;
  final RxBool isLoading = false.obs;

  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString selectedTypeFilter = 'all'.obs;
  final RxString selectedStatusFilter = 'all'.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    await loadVehicles();
    await loadWarranties();
  }

  Future<void> loadVehicles() async {
    try {
      final list = await _vehicleRepository.getAllVehicles();
      allVehicles.assignAll(list);
      activeVehicles.assignAll(list.where((v) => v.status == 'Active').toList());
    } catch (_) {}
  }

  Future<void> loadWarranties() async {
    try {
      isLoading.value = true;
      final list = await _repository.getWarranties(
        vehicleId: selectedVehicleFilter.value,
        warrantyType: selectedTypeFilter.value,
        status: selectedStatusFilter.value,
        searchQuery: searchQuery.value,
      );
      warranties.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load warranties: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadClaims(String warrantyId) async {
    try {
      claims.assignAll(await _repository.getClaims(warrantyId: warrantyId));
    } catch (e) {
      AppFeedback.showError('Failed to load warranty claims: $e');
    }
  }

  String getVehicleName(String vehicleId) {
    final v = allVehicles.firstWhereOrNull((v) => v.id == vehicleId) ??
        activeVehicles.firstWhereOrNull((v) => v.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }

  Future<bool> saveWarranty(
    VehicleWarrantyModel warranty, {
    required bool isEdit,
    bool recordAsExpense = false,
  }) async {
    try {
      if (isEdit) {
        await _repository.updateWarranty(warranty, recordAsExpense: recordAsExpense);
        AppFeedback.showSuccess('Warranty updated');
      } else {
        await _repository.insertWarranty(warranty, recordAsExpense: recordAsExpense);
        AppFeedback.showSuccess('Warranty saved');
      }
      await loadWarranties();
      _refreshDependents();
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save warranty: $e');
      return false;
    }
  }

  Future<bool> deleteWarranty(String id) async {
    try {
      await _repository.deleteWarranty(id);
      await loadWarranties();
      _refreshDependents();
      AppFeedback.showInfo('Warranty removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete warranty: $e');
      return false;
    }
  }

  Future<bool> saveClaim(WarrantyClaimModel claim, {required bool isEdit}) async {
    try {
      if (isEdit) {
        await _repository.updateClaim(claim);
        AppFeedback.showSuccess('Claim updated');
      } else {
        await _repository.insertClaim(claim);
        AppFeedback.showSuccess('Claim added');
      }
      await loadClaims(claim.warrantyId);
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save warranty claim: $e');
      return false;
    }
  }

  Future<bool> deleteClaim(String claimId, String warrantyId) async {
    try {
      await _repository.deleteClaim(claimId);
      await loadClaims(warrantyId);
      AppFeedback.showInfo('Claim deleted', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete claim: $e');
      return false;
    }
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedVehicleFilter.value = 'all';
    selectedTypeFilter.value = 'all';
    selectedStatusFilter.value = 'all';
    loadWarranties();
  }

  void onVehicleFilterChanged(String val) {
    selectedVehicleFilter.value = val;
    loadWarranties();
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;
    loadWarranties();
  }

  void _refreshDependents() {
    ControllerSync.onRecordsChanged();
  }
}
