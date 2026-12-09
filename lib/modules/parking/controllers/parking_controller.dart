import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../data/models/parking_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/parking_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class ParkingController extends GetxController {
  final ParkingRepository _repository = ParkingRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<ParkingSessionModel> sessions = <ParkingSessionModel>[].obs;
  final RxList<ParkingLocationModel> locations = <ParkingLocationModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;
  final RxMap<String, dynamic> statistics = <String, dynamic>{}.obs;
  final RxBool isLoading = false.obs;

  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString selectedTypeFilter = 'all'.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    await loadVehicles();
    await loadSessions();
    await loadLocations();
    await loadStatistics();
  }

  Future<void> loadVehicles() async {
    try {
      final list = await _vehicleRepository.getAllVehicles();
      allVehicles.assignAll(list);
      activeVehicles.assignAll(list.where((v) => v.status == 'Active').toList());
    } catch (_) {}
  }

  Future<void> loadSessions() async {
    try {
      isLoading.value = true;
      sessions.assignAll(await _repository.getSessions(
        vehicleId: selectedVehicleFilter.value,
        parkingType: selectedTypeFilter.value,
        searchQuery: searchQuery.value,
      ));
    } catch (e) {
      AppFeedback.showError('Failed to load parking sessions: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadLocations() async {
    try {
      locations.assignAll(await _repository.getLocations());
    } catch (e) {
      AppFeedback.showError('Failed to load saved locations: $e');
    }
  }

  Future<void> loadStatistics() async {
    try {
      statistics.assignAll(await _repository.getParkingStatistics(vehicleId: selectedVehicleFilter.value));
    } catch (_) {}
  }

  String getVehicleName(String vehicleId) {
    final v = allVehicles.firstWhereOrNull((v) => v.id == vehicleId) ??
        activeVehicles.firstWhereOrNull((v) => v.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }

  Future<bool> saveSession(ParkingSessionModel session, {required bool isEdit, bool recordAsExpense = true}) async {
    try {
      if (isEdit) {
        await _repository.updateSession(session, recordAsExpense: recordAsExpense);
        AppFeedback.showSuccess('Parking session updated');
      } else {
        await _repository.insertSession(session, recordAsExpense: recordAsExpense);
        AppFeedback.showSuccess('Parking session saved');
      }
      await loadSessions();
      await loadStatistics();
      _refreshDependents();
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save parking session: $e');
      return false;
    }
  }

  Future<bool> endActiveSession(ParkingSessionModel session, double cost) async {
    final now = DateTime.now();
    final endDate = now.toIso8601String().split('T').first;
    final endTime = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    DateTime? startDt = DateTime.tryParse('${session.startDate} ${session.startTime}:00');
    if (startDt == null) {
      final dateOnly = DateTime.tryParse(session.startDate);
      final parts = session.startTime.trim().split(':');
      if (dateOnly != null && parts.length >= 2) {
        final hh = int.tryParse(parts[0]) ?? 0;
        final mm = int.tryParse(parts[1]) ?? 0;
        startDt = DateTime(dateOnly.year, dateOnly.month, dateOnly.day, hh, mm);
      }
    }
    final mins = startDt != null ? now.difference(startDt).inMinutes.clamp(1, 100000) : 1;

    final updated = session.copyWith(
      endDate: endDate,
      endTime: endTime,
      durationMinutes: mins,
      cost: cost,
      status: 'Completed',
      updatedAt: now.toIso8601String(),
    );
    return saveSession(updated, isEdit: true, recordAsExpense: cost > 0);
  }

  Future<bool> deleteSession(String id) async {
    try {
      await _repository.deleteSession(id);
      await loadSessions();
      await loadStatistics();
      _refreshDependents();
      AppFeedback.showInfo('Parking session removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete session: $e');
      return false;
    }
  }

  Future<bool> saveLocation(ParkingLocationModel loc) async {
    try {
      await _repository.insertLocation(loc);
      await loadLocations();
      AppFeedback.showSuccess('Parking location saved');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save parking location: $e');
      return false;
    }
  }

  Future<bool> deleteLocation(String id) async {
    try {
      await _repository.deleteLocation(id);
      await loadLocations();
      AppFeedback.showInfo('Parking location removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete location: $e');
      return false;
    }
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedVehicleFilter.value = 'all';
    selectedTypeFilter.value = 'all';
    loadSessions();
    loadStatistics();
  }

  void onVehicleFilterChanged(String val) {
    selectedVehicleFilter.value = val;
    loadSessions();
    loadStatistics();
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;
    loadSessions();
  }

  void _refreshDependents() {
    ControllerSync.onRecordsChanged();
  }
}
