import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../data/models/registration_document_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/registration_document_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class RegistrationDocumentController extends GetxController {
  final RegistrationDocumentRepository _repository = RegistrationDocumentRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<VehicleRegistrationModel> registrations = <VehicleRegistrationModel>[].obs;
  final RxList<VehicleDocumentModel> documents = <VehicleDocumentModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;
  final RxBool isLoadingRegistrations = false.obs;
  final RxBool isLoadingDocuments = false.obs;

  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString selectedDocCategoryFilter = 'all'.obs;
  final RxString selectedStatusFilter = 'all'.obs;
  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'updated_desc'.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    await loadVehicles();
    await Future.wait([loadRegistrations(), loadDocuments()]);
  }

  Future<void> loadVehicles() async {
    try {
      final list = await _vehicleRepository.getAllVehicles();
      allVehicles.assignAll(list);
      activeVehicles.assignAll(list.where((v) => v.status == 'Active').toList());
    } catch (_) {}
  }

  Future<void> loadRegistrations() async {
    try {
      isLoadingRegistrations.value = true;
      final list = await _repository.getRegistrations(
        vehicleId: selectedVehicleFilter.value,
        status: selectedStatusFilter.value,
        searchQuery: searchQuery.value,
      );
      registrations.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load registrations: $e');
    } finally {
      isLoadingRegistrations.value = false;
    }
  }

  Future<void> loadDocuments() async {
    try {
      isLoadingDocuments.value = true;
      final list = await _repository.getDocuments(
        vehicleId: selectedVehicleFilter.value,
        category: selectedDocCategoryFilter.value,
        status: selectedStatusFilter.value,
        searchQuery: searchQuery.value,
        sortBy: sortBy.value,
      );
      documents.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load documents: $e');
    } finally {
      isLoadingDocuments.value = false;
    }
  }

  String getVehicleName(String vehicleId) {
    final v = allVehicles.firstWhereOrNull((v) => v.id == vehicleId) ??
        activeVehicles.firstWhereOrNull((v) => v.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }

  Future<bool> saveRegistration(
    VehicleRegistrationModel reg, {
    required bool isEdit,
    bool recordAsExpense = true,
    bool enableReminder = true,
  }) async {
    try {
      if (isEdit) {
        await _repository.updateRegistration(reg, recordAsExpense: recordAsExpense, enableReminder: enableReminder);
        AppFeedback.showSuccess('Registration updated');
      } else {
        await _repository.insertRegistration(reg, recordAsExpense: recordAsExpense, enableReminder: enableReminder);
        AppFeedback.showSuccess('Registration saved');
      }
      await loadRegistrations();
      _refreshDependents();
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save registration: $e');
      return false;
    }
  }

  Future<bool> deleteRegistration(String id) async {
    try {
      await _repository.deleteRegistration(id);
      await loadRegistrations();
      _refreshDependents();
      AppFeedback.showInfo('Registration deleted', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete registration: $e');
      return false;
    }
  }

  Future<bool> saveDocument(VehicleDocumentModel doc, {required bool isEdit}) async {
    try {
      if (isEdit) {
        await _repository.updateDocument(doc);
        AppFeedback.showSuccess('Document updated');
      } else {
        await _repository.insertDocument(doc);
        AppFeedback.showSuccess('Document saved');
      }
      await loadDocuments();
      _refreshDependents();
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save document: $e');
      return false;
    }
  }

  Future<bool> deleteDocument(String id) async {
    try {
      await _repository.deleteDocument(id);
      await loadDocuments();
      _refreshDependents();
      AppFeedback.showInfo('Document deleted', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete document: $e');
      return false;
    }
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedVehicleFilter.value = 'all';
    selectedDocCategoryFilter.value = 'all';
    selectedStatusFilter.value = 'all';
    loadRegistrations();
    loadDocuments();
  }

  void onVehicleFilterChanged(String val) {
    selectedVehicleFilter.value = val;
    loadRegistrations();
    loadDocuments();
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;
    loadRegistrations();
    loadDocuments();
  }

  void onCategoryFilterChanged(String val) {
    selectedDocCategoryFilter.value = val;
    loadDocuments();
  }

  void _refreshDependents() {
    ControllerSync.onRecordsChanged();
  }
}
