import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../core/utils/id_generator.dart';
import '../../../data/models/expense_model.dart';
import '../../../data/models/fuel_record_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/expense_repository.dart';
import '../../../data/repositories/fuel_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class VehicleController extends GetxController {
  final VehicleRepository _vehicleRepository = VehicleRepository();
  final FuelRepository _fuelRepository = FuelRepository();
  final ExpenseRepository _expenseRepository = ExpenseRepository();

  final RxList<VehicleModel> vehicles = <VehicleModel>[].obs;
  final Rx<VehicleModel?> selectedVehicle = Rx<VehicleModel?>(null);
  final RxBool isLoading = false.obs;

  // Filters & Sorting
  final RxString selectedStatusFilter = 'Active'.obs;
  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'name_asc'.obs;

  // Detail view state
  final RxBool isDetailLoading = false.obs;
  final RxDouble vehicleTotalFuel = 0.0.obs;
  final RxDouble vehicleTotalGeneral = 0.0.obs;
  final RxList<FuelRecordModel> vehicleFuelHistory = <FuelRecordModel>[].obs;
  final RxList<ExpenseModel> vehicleExpenseHistory = <ExpenseModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadVehicles();
  }

  Future<void> loadVehicles() async {
    try {
      isLoading.value = true;
      final list = await _vehicleRepository.getAllVehicles(
        status: selectedStatusFilter.value,
        searchQuery: searchQuery.value,
        sortBy: sortBy.value,
      );
      vehicles.assignAll(list);

      // Refresh default/selected vehicle
      if (selectedVehicle.value != null) {
        final updated = list.firstWhereOrNull((v) => v.id == selectedVehicle.value!.id);
        if (updated != null) {
          selectedVehicle.value = updated;
        } else if (list.isNotEmpty) {
          selectedVehicle.value = list.firstWhereOrNull((v) => v.isDefault) ?? list.first;
        } else {
          selectedVehicle.value = null;
        }
      } else if (list.isNotEmpty) {
        selectedVehicle.value = list.firstWhereOrNull((v) => v.isDefault) ?? list.first;
      }
    } catch (e) {
      AppFeedback.showError('Failed to load vehicles: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    loadVehicles();
  }

  void onStatusFilterChanged(String status) {
    selectedStatusFilter.value = status;
    loadVehicles();
  }

  void onSortChanged(String sort) {
    sortBy.value = sort;
    loadVehicles();
  }

  Future<void> loadVehicleDetails(String vehicleId) async {
    isDetailLoading.value = true;
    try {
      if (vehicleId.isEmpty) {
        selectedVehicle.value = null;
        return;
      }
      final v = await _vehicleRepository.getVehicleById(vehicleId);
      selectedVehicle.value = v;
      if (v == null) return;

      // Load fuel history
      final fuels = await _fuelRepository.getFuelRecords(vehicleId: vehicleId);
      vehicleFuelHistory.assignAll(fuels);
      vehicleTotalFuel.value = fuels.fold(0.0, (sum, item) => sum + item.totalCost);

      // Load general expense history
      final expenses = await _expenseRepository.getExpenses(vehicleId: vehicleId);
      vehicleExpenseHistory.assignAll(expenses);
      vehicleTotalGeneral.value = expenses.fold(0.0, (sum, item) => sum + item.amount);
    } catch (e) {
      debugPrint('Error loading vehicle details: $e');
    } finally {
      isDetailLoading.value = false;
    }
  }

  Future<bool> isLicensePlateDuplicate(String licensePlate, {String? excludeId}) {
    return _vehicleRepository.checkDuplicateVehicle(
      licensePlate: licensePlate.trim().toUpperCase(),
      excludeId: excludeId,
    );
  }

  Future<bool> saveVehicle({
    String? id,
    required String name,
    required String make,
    required String model,
    required int year,
    String? trim,
    required String vehicleType,
    required String fuelType,
    required String licensePlate,
    String? vin,
    String? color,
    String? purchaseDate,
    double? purchasePrice,
    required double currentOdometer,
    String? engineCapacity,
    String? transmission,
    required String ownershipType,
    String? photoPath,
    String? notes,
    bool isDefault = false,
    String? plateState,
    String? titleStatus,
  }) async {
    final cleanPlate = licensePlate.trim().toUpperCase();
    final now = DateTime.now().toIso8601String();

    if (id == null) {
      // Add new vehicle
      final newVehicle = VehicleModel(
        id: IdGenerator.generate('veh'),
        name: name.trim(),
        make: make.trim(),
        model: model.trim(),
        year: year,
        trim: trim?.trim().isNotEmpty == true ? trim!.trim() : null,
        vehicleType: vehicleType,
        fuelType: fuelType,
        licensePlate: cleanPlate,
        vin: vin?.trim().isNotEmpty == true ? vin!.trim().toUpperCase() : null,
        color: color?.trim().isNotEmpty == true ? color!.trim() : null,
        purchaseDate: purchaseDate,
        purchasePrice: purchasePrice,
        currentOdometer: currentOdometer,
        engineCapacity: engineCapacity?.trim().isNotEmpty == true ? engineCapacity!.trim() : null,
        transmission: transmission,
        ownershipType: ownershipType,
        photoPath: photoPath,
        notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
        isDefault: isDefault,
        status: 'Active',
        plateState: plateState?.trim().isNotEmpty == true ? plateState!.trim().toUpperCase() : null,
        titleStatus: titleStatus?.trim().isNotEmpty == true ? titleStatus!.trim() : null,
        createdAt: now,
        updatedAt: now,
      );

      await _vehicleRepository.insertVehicle(newVehicle);
      AppFeedback.showSuccess('Vehicle added successfully');
    } else {
      // Update vehicle
      final existing = await _vehicleRepository.getVehicleById(id);
      if (existing == null) return false;

      final updated = existing.copyWith(
        name: name.trim(),
        make: make.trim(),
        model: model.trim(),
        year: year,
        trim: trim?.trim().isNotEmpty == true ? trim!.trim() : null,
        vehicleType: vehicleType,
        fuelType: fuelType,
        licensePlate: cleanPlate,
        vin: vin?.trim().isNotEmpty == true ? vin!.trim().toUpperCase() : null,
        color: color?.trim().isNotEmpty == true ? color!.trim() : null,
        purchaseDate: purchaseDate,
        purchasePrice: purchasePrice,
        currentOdometer: currentOdometer,
        engineCapacity: engineCapacity?.trim().isNotEmpty == true ? engineCapacity!.trim() : null,
        transmission: transmission,
        ownershipType: ownershipType,
        photoPath: photoPath,
        notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
        isDefault: isDefault,
        plateState: plateState?.trim().isNotEmpty == true ? plateState!.trim().toUpperCase() : null,
        titleStatus: titleStatus?.trim().isNotEmpty == true ? titleStatus!.trim() : null,
        updatedAt: now,
      );

      await _vehicleRepository.updateVehicle(updated);
      AppFeedback.showSuccess('Vehicle updated successfully');
    }

    await loadVehicles();
    await _refreshDashboard();
    return true;
  }

  Future<void> setDefaultVehicle(String id) async {
    await _vehicleRepository.setDefaultVehicle(id);
    await loadVehicles();
    await _refreshDashboard();
    AppFeedback.showSuccess('Default vehicle updated', title: 'Default Vehicle');
  }

  Future<void> archiveVehicle(String id) async {
    await _vehicleRepository.updateStatus(id, 'Archived');
    await loadVehicles();
    await _refreshDashboard();
    AppFeedback.showInfo('Vehicle was moved to archives', title: 'Archived');
  }

  Future<void> restoreVehicle(String id) async {
    await _vehicleRepository.updateStatus(id, 'Active');
    await loadVehicles();
    await _refreshDashboard();
    AppFeedback.showSuccess('Vehicle restored to active status', title: 'Restored');
  }

  Future<void> markAsSold(String id) async {
    await _vehicleRepository.updateStatus(id, 'Sold');
    await loadVehicles();
    await _refreshDashboard();
    AppFeedback.showInfo('Vehicle marked as sold', title: 'Sold');
  }

  Future<void> deleteVehicle(String id) async {
    await _vehicleRepository.deleteVehicle(id);
    await loadVehicles();
    await _refreshDashboard();
    AppFeedback.showInfo('Vehicle and associated records were deleted', title: 'Deleted');
  }

  Future<void> _refreshDashboard() {
    return ControllerSync.onVehiclesChanged();
  }
}
