import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../data/models/trip_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/trip_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class TripController extends GetxController {
  final TripRepository _repository = TripRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<VehicleTripModel> trips = <VehicleTripModel>[].obs;
  final RxList<TripExpenseModel> tripExpenses = <TripExpenseModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;
  final RxMap<String, dynamic> statistics = <String, dynamic>{}.obs;
  final RxBool isLoading = false.obs;

  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString selectedTypeFilter = 'all'.obs;
  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'date_desc'.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    await loadVehicles();
    await loadTrips();
    await loadStatistics();
  }

  Future<void> loadVehicles() async {
    try {
      final list = await _vehicleRepository.getAllVehicles();
      allVehicles.assignAll(list);
      activeVehicles.assignAll(list.where((v) => v.status == 'Active').toList());
    } catch (_) {}
  }

  Future<void> loadTrips() async {
    try {
      isLoading.value = true;
      final list = await _repository.getTrips(
        vehicleId: selectedVehicleFilter.value,
        tripType: selectedTypeFilter.value,
        searchQuery: searchQuery.value,
        sortBy: sortBy.value,
      );
      trips.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load trips: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadStatistics() async {
    try {
      statistics.assignAll(await _repository.getTripStatistics(vehicleId: selectedVehicleFilter.value));
    } catch (_) {}
  }

  Future<void> loadTripExpenses(String tripId) async {
    try {
      tripExpenses.assignAll(await _repository.getTripExpenses(tripId));
    } catch (e) {
      AppFeedback.showError('Failed to load trip expenses: $e');
    }
  }

  String getVehicleName(String vehicleId) {
    final v = allVehicles.firstWhereOrNull((v) => v.id == vehicleId) ??
        activeVehicles.firstWhereOrNull((v) => v.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }

  Future<bool> saveTrip(VehicleTripModel trip, {required bool isEdit, bool recordAsExpense = false}) async {
    try {
      if (isEdit) {
        await _repository.updateTrip(trip, recordAsExpense: recordAsExpense);
        AppFeedback.showSuccess('Trip updated');
      } else {
        await _repository.insertTrip(trip, recordAsExpense: recordAsExpense);
        AppFeedback.showSuccess('Trip saved');
      }
      await loadTrips();
      await loadStatistics();
      _refreshDependents();
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save trip: $e');
      return false;
    }
  }

  Future<bool> deleteTrip(String id) async {
    try {
      await _repository.deleteTrip(id);
      await loadTrips();
      await loadStatistics();
      _refreshDependents();
      AppFeedback.showInfo('Trip deleted', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete trip: $e');
      return false;
    }
  }

  Future<bool> addTripExpense(TripExpenseModel exp, {bool recordAsExpense = true}) async {
    try {
      await _repository.insertTripExpense(exp, recordAsExpense: recordAsExpense);
      await loadTripExpenses(exp.tripId);
      await loadTrips();
      await loadStatistics();
      _refreshDependents();
      AppFeedback.showSuccess('Trip expense added');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to add trip expense: $e');
      return false;
    }
  }

  Future<bool> deleteTripExpense(String id, String tripId) async {
    try {
      await _repository.deleteTripExpense(id);
      await loadTripExpenses(tripId);
      await loadTrips();
      await loadStatistics();
      _refreshDependents();
      AppFeedback.showInfo('Trip expense deleted', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete trip expense: $e');
      return false;
    }
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedVehicleFilter.value = 'all';
    selectedTypeFilter.value = 'all';
    loadTrips();
    loadStatistics();
  }

  void onVehicleFilterChanged(String val) {
    selectedVehicleFilter.value = val;
    loadTrips();
    loadStatistics();
  }

  void onTypeFilterChanged(String val) {
    selectedTypeFilter.value = val;
    loadTrips();
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;
    loadTrips();
  }

  void onSortChanged(String val) {
    sortBy.value = val;
    loadTrips();
  }

  void _refreshDependents() {
    ControllerSync.onRecordsChanged();
  }
}
