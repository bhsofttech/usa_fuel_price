import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../data/models/activity_timeline_item_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/timeline_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class TimelineController extends GetxController {
  final TimelineRepository _repository = TimelineRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<ActivityTimelineItemModel> timelineItems = <ActivityTimelineItemModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;
  final RxBool isLoading = false.obs;

  // Filters
  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString selectedTypeFilter = 'all'.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadVehicles();
    loadTimeline();
  }

  Future<void> loadVehicles() async {
    try {
      final list = await _vehicleRepository.getAllVehicles();
      allVehicles.assignAll(list);
      activeVehicles.assignAll(list.where((v) => v.status == 'Active').toList());
    } catch (_) {}
  }

  Future<void> loadTimeline() async {
    try {
      isLoading.value = true;
      final vId = selectedVehicleFilter.value != 'all' ? selectedVehicleFilter.value : null;

      final list = await _repository.getTimelineItems(
        vehicleId: vId,
        activityType: selectedTypeFilter.value != 'all' ? selectedTypeFilter.value : null,
        searchQuery: searchQuery.value,
      );
      timelineItems.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load timeline: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedVehicleFilter.value = 'all';
    selectedTypeFilter.value = 'all';
    loadTimeline();
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    loadTimeline();
  }

  void onVehicleFilterChanged(String vehicleId) {
    selectedVehicleFilter.value = vehicleId;
    loadTimeline();
  }

  void onTypeFilterChanged(String type) {
    selectedTypeFilter.value = type;
    loadTimeline();
  }

  String getVehicleName(String vehicleId) {
    final v = allVehicles.firstWhereOrNull((veh) => veh.id == vehicleId) ??
        activeVehicles.firstWhereOrNull((veh) => veh.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }
}
