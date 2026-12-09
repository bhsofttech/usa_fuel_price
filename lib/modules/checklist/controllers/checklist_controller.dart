import 'package:get/get.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../core/utils/id_generator.dart';
import '../../../data/models/checklist_item_model.dart';
import '../../../data/models/vehicle_checklist_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/checklist_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class ChecklistController extends GetxController {
  final ChecklistRepository _repository = ChecklistRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<VehicleChecklistModel> checklists = <VehicleChecklistModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;
  final Rx<VehicleChecklistModel?> selectedChecklist = Rx<VehicleChecklistModel?>(null);
  final RxList<Map<String, dynamic>> persistentIssues = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isDetailLoading = false.obs;

  // Filters
  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString selectedTypeFilter = 'all'.obs;
  final RxString selectedConditionFilter = 'all'.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadVehicles();
    loadChecklists();
  }

  Future<void> loadVehicles() async {
    try {
      final list = await _vehicleRepository.getAllVehicles();
      allVehicles.assignAll(list);
      activeVehicles.assignAll(list.where((v) => v.status == 'Active').toList());
    } catch (_) {}
  }

  Future<void> loadChecklists() async {
    try {
      isLoading.value = true;
      final vId = selectedVehicleFilter.value != 'all' ? selectedVehicleFilter.value : null;

      final list = await _repository.getChecklists(
        vehicleId: vId,
        inspectionType: selectedTypeFilter.value != 'all' ? selectedTypeFilter.value : null,
        condition: selectedConditionFilter.value != 'all' ? selectedConditionFilter.value : null,
        searchQuery: searchQuery.value,
      );
      checklists.assignAll(list);

      if (vId != null) {
        final issues = await _repository.getPersistentIssues(vId);
        persistentIssues.assignAll(issues);
      } else {
        persistentIssues.clear();
      }
    } catch (e) {
      AppFeedback.showError('Failed to load checklists: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    loadChecklists();
  }

  void onVehicleFilterChanged(String vehicleId) {
    selectedVehicleFilter.value = vehicleId;
    loadChecklists();
  }

  void onTypeFilterChanged(String type) {
    selectedTypeFilter.value = type;
    loadChecklists();
  }

  void onConditionFilterChanged(String condition) {
    selectedConditionFilter.value = condition;
    loadChecklists();
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedVehicleFilter.value = 'all';
    selectedTypeFilter.value = 'all';
    selectedConditionFilter.value = 'all';
    loadChecklists();
  }

  Future<void> loadChecklistDetails(String id) async {
    if (id.isEmpty) {
      selectedChecklist.value = null;
      return;
    }
    try {
      isDetailLoading.value = true;
      final c = await _repository.getChecklistById(id);
      selectedChecklist.value = c;
    } catch (e) {
      selectedChecklist.value = null;
      AppFeedback.showError('Failed to load inspection details: $e');
    } finally {
      isDetailLoading.value = false;
    }
  }

  // Prepares default inspection items across all predefined sections
  List<ChecklistItemModel> createDefaultItems(String checklistId) {
    final items = <ChecklistItemModel>[];
    final now = DateTime.now().toIso8601String();

    AppConstants.predefinedChecklistSections.forEach((section, itemNames) {
      for (final name in itemNames) {
        items.add(ChecklistItemModel(
          id: IdGenerator.generate('citem'),
          checklistId: checklistId,
          sectionName: section,
          itemName: name,
          status: 'Good',
          createdAt: now,
        ));
      }
    });

    return items;
  }

  // Calculate overall condition from items
  String computeOverallCondition(List<ChecklistItemModel> items) {
    if (items.any((i) => i.status == 'Critical')) return 'Critical';
    if (items.any((i) => i.status == 'Needs Attention')) return 'Needs Attention';
    if (items.every((i) => i.status == 'Good' || i.status == 'Not Applicable')) return 'Excellent';
    return 'Good';
  }

  Future<bool> saveChecklist({
    String? id,
    required String vehicleId,
    required String title,
    required String inspectionDate,
    required double odometer,
    required String inspectionType,
    required String overallCondition,
    String? overallNotes,
    required List<ChecklistItemModel> items,
  }) async {
    try {
      final now = DateTime.now().toIso8601String();

      if (id == null) {
        final checklistId = IdGenerator.generate('chk');
        final updatedItems = items.map((i) => i.copyWith(checklistId: checklistId)).toList();

        final checklist = VehicleChecklistModel(
          id: checklistId,
          vehicleId: vehicleId,
          title: title.trim(),
          inspectionDate: inspectionDate,
          odometer: odometer,
          inspectionType: inspectionType,
          overallCondition: overallCondition,
          overallNotes: overallNotes?.trim().isNotEmpty == true ? overallNotes!.trim() : null,
          status: 'Completed',
          createdAt: now,
          updatedAt: now,
        );

        await _repository.insertChecklist(checklist, updatedItems);
        AppFeedback.showSuccess('Inspection checklist saved');
      } else {
        final existing = await _repository.getChecklistById(id);
        if (existing == null) {
          AppFeedback.showError('Checklist not found');
          return false;
        }

        final updated = existing.copyWith(
          vehicleId: vehicleId,
          title: title.trim(),
          inspectionDate: inspectionDate,
          odometer: odometer,
          inspectionType: inspectionType,
          overallCondition: overallCondition,
          overallNotes: overallNotes?.trim().isNotEmpty == true ? overallNotes!.trim() : null,
          updatedAt: now,
        );

        final updatedItems = items.map((item) => item.copyWith(checklistId: id)).toList();
        await _repository.updateChecklist(updated, updatedItems);
        AppFeedback.showSuccess('Inspection updated');
      }

      await loadChecklists();
      _refreshControllers();
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save checklist: $e');
      return false;
    }
  }

  Future<void> deleteChecklist(String id) async {
    try {
      await _repository.deleteChecklist(id);
      await loadChecklists();
      _refreshControllers();
      AppFeedback.showInfo('Checklist was removed', title: 'Deleted');
    } catch (e) {
      AppFeedback.showError('Failed to delete checklist: $e');
    }
  }

  void _refreshControllers() {
    ControllerSync.onRecordsChanged();
  }

  String getVehicleName(String vehicleId) {
    final v = allVehicles.firstWhereOrNull((veh) => veh.id == vehicleId) ??
        activeVehicles.firstWhereOrNull((veh) => veh.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }
}
