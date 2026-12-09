import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/id_generator.dart';
import '../../../data/models/repair_category_model.dart';
import '../../../data/models/repair_record_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/repair_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../expenses/controllers/expense_controller.dart';
import '../../vehicles/controllers/vehicle_controller.dart';

class RepairController extends GetxController {
  final RepairRepository _repository = RepairRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<RepairRecordModel> records = <RepairRecordModel>[].obs;
  final RxList<RepairCategoryModel> categories = <RepairCategoryModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final Rx<RepairRecordModel?> selectedRecord = Rx<RepairRecordModel?>(null);
  final RxMap<String, dynamic> statistics = <String, dynamic>{}.obs;
  final RxList<Map<String, dynamic>> repeatedRepairs = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;

  // Filters & Sorting
  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString selectedCategoryFilter = 'all'.obs;
  final RxString selectedStatusFilter = 'all'.obs;
  final RxString selectedShopFilter = ''.obs;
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
    loadRepeatedRepairs();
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

      final list = await _repository.getRepairRecords(
        vehicleId: selectedVehicleFilter.value != 'all' ? selectedVehicleFilter.value : null,
        categoryId: selectedCategoryFilter.value != 'all' ? selectedCategoryFilter.value : null,
        status: selectedStatusFilter.value != 'all' ? selectedStatusFilter.value : null,
        shopName: selectedShopFilter.value.isNotEmpty ? selectedShopFilter.value : null,
        searchQuery: searchQuery.value,
        startDate: startDate,
        endDate: endDate,
        sortBy: sortBy.value,
      );
      records.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load repair records: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadStatistics() async {
    final stats = await _repository.getRepairStatistics(
      vehicleId: selectedVehicleFilter.value != 'all' ? selectedVehicleFilter.value : null,
    );
    statistics.assignAll(stats);
  }

  Future<void> loadRepeatedRepairs() async {
    final list = await _repository.getRepeatedRepairs(
      vehicleId: selectedVehicleFilter.value != 'all' ? selectedVehicleFilter.value : null,
    );
    repeatedRepairs.assignAll(list);
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    loadRecords();
  }

  void onVehicleFilterChanged(String vehicleId) {
    selectedVehicleFilter.value = vehicleId;
    loadRecords();
    loadStatistics();
    loadRepeatedRepairs();
  }

  void onCategoryFilterChanged(String catId) {
    selectedCategoryFilter.value = catId;
    loadRecords();
  }

  void onStatusFilterChanged(String status) {
    selectedStatusFilter.value = status;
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

  Future<void> loadRepairDetails(String id) async {
    final rec = await _repository.getRepairRecordById(id);
    selectedRecord.value = rec;
  }

  Future<bool> saveRepairRecord({
    String? id,
    required String vehicleId,
    required String title,
    String? categoryId,
    required String categoryName,
    required String repairDate,
    required double odometer,
    required String repairShop,
    String? mechanicName,
    required String description,
    String? partsReplaced,
    double partsCost = 0.0,
    double laborCost = 0.0,
    double additionalCost = 0.0,
    String? paymentMethodId,
    String? paymentMethodName,
    String? warrantyDetails,
    String? receiptPath,
    String? notes,
    String repairStatus = 'Completed',
    bool recordAsExpense = true,
  }) async {
    final now = DateTime.now().toIso8601String();
    final totalCost = laborCost + partsCost + additionalCost;

    if (id == null) {
      final newRecord = RepairRecordModel(
        id: IdGenerator.generate('rep'),
        vehicleId: vehicleId,
        title: title.trim(),
        categoryId: categoryId,
        categoryName: categoryName,
        repairDate: repairDate,
        odometer: odometer,
        repairShop: repairShop.trim(),
        mechanicName: mechanicName?.trim().isNotEmpty == true ? mechanicName!.trim() : null,
        description: description.trim(),
        partsReplaced: partsReplaced?.trim().isNotEmpty == true ? partsReplaced!.trim() : null,
        partsCost: partsCost,
        laborCost: laborCost,
        additionalCost: additionalCost,
        totalCost: totalCost,
        paymentMethodId: paymentMethodId,
        paymentMethodName: paymentMethodName,
        warrantyDetails: warrantyDetails?.trim().isNotEmpty == true ? warrantyDetails!.trim() : null,
        receiptPath: receiptPath,
        notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
        repairStatus: repairStatus,
        createdAt: now,
        updatedAt: now,
      );

      await _repository.insertRepairRecord(newRecord, recordAsExpense: recordAsExpense);
      AppFeedback.showSuccess('Repair record saved');
    } else {
      final existing = await _repository.getRepairRecordById(id);
      if (existing == null) return false;

      final updated = existing.copyWith(
        vehicleId: vehicleId,
        title: title.trim(),
        categoryId: categoryId,
        categoryName: categoryName,
        repairDate: repairDate,
        odometer: odometer,
        repairShop: repairShop.trim(),
        mechanicName: mechanicName?.trim().isNotEmpty == true ? mechanicName!.trim() : null,
        description: description.trim(),
        partsReplaced: partsReplaced?.trim().isNotEmpty == true ? partsReplaced!.trim() : null,
        partsCost: partsCost,
        laborCost: laborCost,
        additionalCost: additionalCost,
        totalCost: totalCost,
        paymentMethodId: paymentMethodId,
        paymentMethodName: paymentMethodName,
        warrantyDetails: warrantyDetails?.trim().isNotEmpty == true ? warrantyDetails!.trim() : null,
        receiptPath: receiptPath,
        notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
        repairStatus: repairStatus,
        updatedAt: now,
      );

      await _repository.updateRepairRecord(updated);
      AppFeedback.showSuccess('Repair record updated');
    }

    await loadRecords();
    await loadStatistics();
    await loadRepeatedRepairs();
    _refreshControllers();
    return true;
  }

  Future<void> deleteRecord(String id) async {
    await _repository.deleteRepairRecord(id);
    await loadRecords();
    await loadStatistics();
    await loadRepeatedRepairs();
    _refreshControllers();
    AppFeedback.showInfo('Repair record was removed', title: 'Deleted');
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

  // Category CRUD
  Future<bool> saveCategory({String? id, required String name, String? iconName, int? colorHex}) async {
    final now = DateTime.now().toIso8601String();
    if (id == null) {
      final newCat = RepairCategoryModel(
        id: IdGenerator.generate('rcat'),
        name: name.trim(),
        iconName: iconName ?? 'handyman_rounded',
        colorHex: colorHex ?? 4292608550,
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
        iconName: iconName ?? existing.iconName,
        colorHex: colorHex ?? existing.colorHex,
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
        'This category is used by $count repair record(s)',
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
