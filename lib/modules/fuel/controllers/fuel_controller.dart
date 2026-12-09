import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../core/utils/id_generator.dart';
import '../../../data/models/fuel_record_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/fuel_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class FuelController extends GetxController {
  final FuelRepository _fuelRepository = FuelRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<FuelRecordModel> fuelRecords = <FuelRecordModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;
  final Rx<FuelRecordModel?> selectedRecord = Rx<FuelRecordModel?>(null);
  final RxBool isDetailLoading = false.obs;
  final RxMap<String, dynamic> fuelStatistics = <String, dynamic>{}.obs;
  final RxBool isLoading = false.obs;

  // Filters & Sorting
  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'date_desc'.obs;
  final Rx<DateTimeRange?> selectedDateRange = Rx<DateTimeRange?>(null);
  final Rx<bool?> selectedFullTankFilter = Rx<bool?>(null);
  final RxString selectedPaymentMethodFilter = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadVehicles();
    loadFuelRecords();
    loadStatistics();
  }

  Future<void> loadVehicles() async {
    final all = await _vehicleRepository.getAllVehicles(status: 'All');
    allVehicles.assignAll(all);
    activeVehicles.assignAll(all.where((v) => v.status == 'Active'));
    if (selectedVehicleFilter.value != 'all' &&
        !activeVehicles.any((v) => v.id == selectedVehicleFilter.value)) {
      selectedVehicleFilter.value = 'all';
    }
  }

  Future<void> loadFuelRecords() async {
    try {
      isLoading.value = true;
      String? startDate;
      String? endDate;
      if (selectedDateRange.value != null) {
        startDate = selectedDateRange.value!.start.toIso8601String().split('T').first;
        endDate = selectedDateRange.value!.end.toIso8601String().split('T').first;
      }

      final list = await _fuelRepository.getFuelRecords(
        vehicleId: selectedVehicleFilter.value != 'all' ? selectedVehicleFilter.value : null,
        searchQuery: searchQuery.value,
        startDate: startDate,
        endDate: endDate,
        paymentMethodId: selectedPaymentMethodFilter.value.isNotEmpty ? selectedPaymentMethodFilter.value : null,
        isFullTank: selectedFullTankFilter.value,
        sortBy: sortBy.value,
      );
      fuelRecords.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load fuel records: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadStatistics() async {
    try {
      final stats = await _fuelRepository.getFuelStatistics(
        vehicleId: selectedVehicleFilter.value != 'all' ? selectedVehicleFilter.value : null,
      );
      fuelStatistics.assignAll(stats);
    } catch (e) {
      debugPrint('Error loading fuel stats: $e');
    }
  }

  bool get hasActiveFilters =>
      selectedVehicleFilter.value != 'all' ||
      searchQuery.value.trim().isNotEmpty ||
      selectedDateRange.value != null ||
      selectedFullTankFilter.value != null ||
      selectedPaymentMethodFilter.value.isNotEmpty;

  void clearFilters() {
    selectedVehicleFilter.value = 'all';
    searchQuery.value = '';
    selectedDateRange.value = null;
    selectedFullTankFilter.value = null;
    selectedPaymentMethodFilter.value = '';
    loadFuelRecords();
    loadStatistics();
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    loadFuelRecords();
  }

  void onVehicleFilterChanged(String vehicleId) {
    selectedVehicleFilter.value = vehicleId;
    loadFuelRecords();
    loadStatistics();
  }

  void onSortChanged(String sort) {
    sortBy.value = sort;
    loadFuelRecords();
  }

  void onDateRangeChanged(DateTimeRange? range) {
    selectedDateRange.value = range;
    loadFuelRecords();
  }

  void onFullTankFilterChanged(bool? isFull) {
    selectedFullTankFilter.value = isFull;
    loadFuelRecords();
  }

  Future<void> loadRecordDetails(String id) async {
    isDetailLoading.value = true;
    try {
      if (id.isEmpty) {
        selectedRecord.value = null;
        return;
      }
      final record = await _fuelRepository.getFuelRecordById(id);
      selectedRecord.value = record;
    } finally {
      isDetailLoading.value = false;
    }
  }

  Future<bool> saveFuelRecord({
    String? id,
    required String vehicleId,
    required String fuelDate,
    required double odometer,
    required String fuelType,
    String? fuelGrade,
    required double fuelQuantity,
    required String fuelUnit,
    required double pricePerUnit,
    required double totalCost,
    String? fuelStationName,
    String? fuelStationLocation,
    bool isFullTank = true,
    String? paymentMethodId,
    String? paymentMethodName,
    String? receiptPath,
    String? notes,
  }) async {
    final now = DateTime.now().toIso8601String();

    if (id == null) {
      final newRecord = FuelRecordModel(
        id: IdGenerator.generate('fuel'),
        vehicleId: vehicleId,
        fuelDate: fuelDate,
        odometer: odometer,
        fuelType: fuelType,
        fuelGrade: fuelGrade?.trim().isNotEmpty == true ? fuelGrade!.trim() : null,
        fuelQuantity: fuelQuantity,
        fuelUnit: fuelUnit,
        pricePerUnit: pricePerUnit,
        totalCost: totalCost,
        fuelStationName: fuelStationName?.trim().isNotEmpty == true ? fuelStationName!.trim() : null,
        fuelStationLocation: fuelStationLocation?.trim().isNotEmpty == true ? fuelStationLocation!.trim() : null,
        isFullTank: isFullTank,
        paymentMethodId: paymentMethodId,
        paymentMethodName: paymentMethodName,
        receiptPath: receiptPath,
        notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
        createdAt: now,
        updatedAt: now,
      );

      await _fuelRepository.insertFuelRecord(newRecord);
      AppFeedback.showSuccess('Fuel record added successfully');
    } else {
      final existing = await _fuelRepository.getFuelRecordById(id);
      if (existing == null) return false;

      final updated = existing.copyWith(
        vehicleId: vehicleId,
        fuelDate: fuelDate,
        odometer: odometer,
        fuelType: fuelType,
        fuelGrade: fuelGrade?.trim().isNotEmpty == true ? fuelGrade!.trim() : null,
        fuelQuantity: fuelQuantity,
        fuelUnit: fuelUnit,
        pricePerUnit: pricePerUnit,
        totalCost: totalCost,
        fuelStationName: fuelStationName?.trim().isNotEmpty == true ? fuelStationName!.trim() : null,
        fuelStationLocation: fuelStationLocation?.trim().isNotEmpty == true ? fuelStationLocation!.trim() : null,
        isFullTank: isFullTank,
        paymentMethodId: paymentMethodId,
        paymentMethodName: paymentMethodName,
        receiptPath: receiptPath,
        notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
        updatedAt: now,
      );

      await _fuelRepository.updateFuelRecord(updated);
      AppFeedback.showSuccess('Fuel record updated successfully');
    }

    await loadVehicles();
    await loadFuelRecords();
    await loadStatistics();
    ControllerSync.onRecordsChanged();
    return true;
  }

  Future<void> deleteFuelRecord(String id) async {
    await _fuelRepository.deleteFuelRecord(id);
    await loadFuelRecords();
    await loadStatistics();
    ControllerSync.onRecordsChanged();
    AppFeedback.showInfo('Fuel record deleted', title: 'Deleted');
  }

  String getVehicleName(String vehicleId) {
    final v = allVehicles.firstWhereOrNull((veh) => veh.id == vehicleId) ??
        activeVehicles.firstWhereOrNull((veh) => veh.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }
}
