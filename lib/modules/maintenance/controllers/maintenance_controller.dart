import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/id_generator.dart';
import '../../../data/models/maintenance_category_model.dart';
import '../../../data/models/maintenance_record_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/maintenance_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../expenses/controllers/expense_controller.dart';
import '../../vehicles/controllers/vehicle_controller.dart';

class MaintenanceController extends GetxController {
  final MaintenanceRepository _repository = MaintenanceRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<MaintenanceRecordModel> records = <MaintenanceRecordModel>[].obs;
  final RxList<MaintenanceCategoryModel> categories = <MaintenanceCategoryModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final Rx<MaintenanceRecordModel?> selectedRecord = Rx<MaintenanceRecordModel?>(null);
  final RxMap<String, dynamic> statistics = <String, dynamic>{}.obs;
  final RxBool isLoading = false.obs;

  // Filters & Sorting
  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString selectedCategoryFilter = 'all'.obs;
  final RxString selectedProviderFilter = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'date_desc'.obs;
  final Rx<DateTimeRange?> selectedDateRange = Rx<DateTimeRange?>(null);

  @override
  void onInit() {
    super.onInit();
    loadVehicles();
    loadCategories();
    loadRecords();
    loadStatistics();
  }

  Future<void> loadVehicles() async {
    final list = await _vehicleRepository.getAllVehicles(status: 'Active');
    activeVehicles.assignAll(list);
    if (selectedVehicleFilter.value != 'all' &&
        !activeVehicles.any((v) => v.id == selectedVehicleFilter.value)) {
      selectedVehicleFilter.value = 'all';
    }
  }

  Future<void> loadCategories() async {
    final list = await _repository.getAllCategories();
    categories.assignAll(list);
  }

  Future<void> loadRecords() async {
    try {
      isLoading.value = true;
      String? startDate;
      String? endDate;
      if (selectedDateRange.value != null) {
        startDate = selectedDateRange.value!.start.toIso8601String().split('T').first;
        endDate = selectedDateRange.value!.end.toIso8601String().split('T').first;
      }

      final list = await _repository.getMaintenanceRecords(
        vehicleId: selectedVehicleFilter.value != 'all' ? selectedVehicleFilter.value : null,
        categoryId: selectedCategoryFilter.value != 'all' ? selectedCategoryFilter.value : null,
        providerName: selectedProviderFilter.value.isNotEmpty ? selectedProviderFilter.value : null,
        searchQuery: searchQuery.value,
        startDate: startDate,
        endDate: endDate,
        sortBy: sortBy.value,
      );
      records.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load maintenance records: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadStatistics() async {
    final stats = await _repository.getMaintenanceStatistics(
      vehicleId: selectedVehicleFilter.value != 'all' ? selectedVehicleFilter.value : null,
    );
    statistics.assignAll(stats);
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    loadRecords();
  }

  void onVehicleFilterChanged(String vehicleId) {
    selectedVehicleFilter.value = vehicleId;
    loadRecords();
    loadStatistics();
  }

  void onCategoryFilterChanged(String catId) {
    selectedCategoryFilter.value = catId;
    loadRecords();
  }

  void onSortChanged(String sort) {
    sortBy.value = sort;
    loadRecords();
  }

  void onDateRangeChanged(DateTimeRange? range) {
    selectedDateRange.value = range;
    loadRecords();
  }

  Future<void> loadRecordDetails(String id) async {
    final rec = await _repository.getMaintenanceRecordById(id);
    selectedRecord.value = rec;
  }

  Future<bool> saveRecord({
    String? id,
    required String vehicleId,
    required String title,
    String? categoryId,
    required String categoryName,
    required String serviceDate,
    required double odometer,
    required String providerName,
    String? garageName,
    String? location,
    double laborCost = 0.0,
    double partsCost = 0.0,
    double additionalCost = 0.0,
    required double totalCost,
    String? partsReplaced,
    required String description,
    String? notes,
    String? paymentMethodId,
    String? paymentMethodName,
    String? receiptPath,
    String serviceStatus = 'Completed',
    bool recordAsExpense = true,
  }) async {
    final now = DateTime.now().toIso8601String();

    if (id == null) {
      final newRecord = MaintenanceRecordModel(
        id: IdGenerator.generate('mrec'),
        vehicleId: vehicleId,
        title: title.trim(),
        categoryId: categoryId,
        categoryName: categoryName,
        serviceDate: serviceDate,
        odometer: odometer,
        providerName: providerName.trim(),
        garageName: garageName?.trim().isNotEmpty == true ? garageName!.trim() : null,
        location: location?.trim().isNotEmpty == true ? location!.trim() : null,
        laborCost: laborCost,
        partsCost: partsCost,
        additionalCost: additionalCost,
        totalCost: totalCost,
        partsReplaced: partsReplaced?.trim().isNotEmpty == true ? partsReplaced!.trim() : null,
        description: description.trim(),
        notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
        paymentMethodId: paymentMethodId,
        paymentMethodName: paymentMethodName,
        receiptPath: receiptPath,
        serviceStatus: serviceStatus,
        createdAt: now,
        updatedAt: now,
      );

      await _repository.insertMaintenanceRecord(newRecord, recordAsExpense: recordAsExpense);
      AppFeedback.showSuccess('Service record added');
    } else {
      final existing = await _repository.getMaintenanceRecordById(id);
      if (existing == null) return false;

      final updated = existing.copyWith(
        vehicleId: vehicleId,
        title: title.trim(),
        categoryId: categoryId,
        categoryName: categoryName,
        serviceDate: serviceDate,
        odometer: odometer,
        providerName: providerName.trim(),
        garageName: garageName?.trim().isNotEmpty == true ? garageName!.trim() : null,
        location: location?.trim().isNotEmpty == true ? location!.trim() : null,
        laborCost: laborCost,
        partsCost: partsCost,
        additionalCost: additionalCost,
        totalCost: totalCost,
        partsReplaced: partsReplaced?.trim().isNotEmpty == true ? partsReplaced!.trim() : null,
        description: description.trim(),
        notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
        paymentMethodId: paymentMethodId,
        paymentMethodName: paymentMethodName,
        receiptPath: receiptPath,
        serviceStatus: serviceStatus,
        updatedAt: now,
      );

      await _repository.updateMaintenanceRecord(updated);
      AppFeedback.showSuccess('Service record updated');
    }

    await loadRecords();
    await loadStatistics();
    _refreshControllers();
    return true;
  }

  Future<void> deleteRecord(String id) async {
    await _repository.deleteMaintenanceRecord(id);
    await loadRecords();
    await loadStatistics();
    _refreshControllers();
    AppFeedback.showInfo('Service record was removed', title: 'Deleted');
  }

  void _refreshControllers() {
    if (Get.isRegistered<DashboardController>()) {
      Get.find<DashboardController>().loadDashboardData();
    }
    if (Get.isRegistered<VehicleController>()) {
      Get.find<VehicleController>().loadVehicles();
    }
    if (Get.isRegistered<ExpenseController>()) {
      Get.find<ExpenseController>().loadExpenses();
    }
  }

  String getVehicleName(String vehicleId) {
    final v = activeVehicles.firstWhereOrNull((veh) => veh.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }

  // ================= Category CRUD =================
  Future<bool> saveCategory({String? id, required String name, String? description, String? iconName, String? colorHex}) async {
    final now = DateTime.now().toIso8601String();
    final parsedColor = colorHex != null
        ? (int.tryParse(colorHex.replaceAll('#', ''), radix: 16) != null
            ? (int.parse(colorHex.replaceAll('#', ''), radix: 16) | 0xFF000000)
            : 0xFF2563EB)
        : 0xFF2563EB;

    if (id == null) {
      final newCat = MaintenanceCategoryModel(
        id: IdGenerator.generate(),
        name: name.trim(),
        description: description?.trim().isNotEmpty == true ? description!.trim() : null,
        iconName: iconName ?? 'build_rounded',
        colorHex: parsedColor,
        isCustom: true,
        createdAt: now,
      );
      final res = await _repository.insertCategory(newCat);
      if (res > 0) {
        AppFeedback.showSuccess('Category "${name.trim()}" added');
        await loadCategories();
        return true;
      }
    } else {
      final existing = categories.firstWhereOrNull((c) => c.id == id);
      if (existing == null) return false;
      final updated = existing.copyWith(
        name: name.trim(),
        description: description?.trim().isNotEmpty == true ? description!.trim() : null,
        iconName: iconName ?? existing.iconName,
        colorHex: colorHex != null ? parsedColor : existing.colorHex,
      );
      final res = await _repository.updateCategory(updated);
      if (res > 0) {
        AppFeedback.showSuccess('Category updated');
        await loadCategories();
        await loadRecords();
        return true;
      }
    }
    return false;
  }

  Future<bool> deleteCategory(String id) async {
    final count = await _repository.getRecordCountForCategory(id);
    if (count > 0) {
      AppFeedback.showWarning(
        'This category is used by $count service record(s)',
        title: 'Cannot Delete',
      );
      return false;
    }
    final res = await _repository.deleteCategory(id);
    if (res > 0) {
      AppFeedback.showInfo('Category removed', title: 'Deleted');
      await loadCategories();
      return true;
    }
    return false;
  }
}
