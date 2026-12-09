import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../core/utils/id_generator.dart';
import '../../../data/models/expense_category_model.dart';
import '../../../data/models/expense_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/category_repository.dart';
import '../../../data/repositories/expense_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class ExpenseController extends GetxController {
  final ExpenseRepository _expenseRepository = ExpenseRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();
  final CategoryRepository _categoryRepository = CategoryRepository();

  final RxList<ExpenseModel> expenses = <ExpenseModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;
  final RxList<ExpenseCategoryModel> categories = <ExpenseCategoryModel>[].obs;
  final RxList<String> vendors = <String>[].obs;
  final Rx<ExpenseModel?> selectedExpense = Rx<ExpenseModel?>(null);
  final RxBool isDetailLoading = false.obs;
  final RxMap<String, dynamic> expenseStatistics = <String, dynamic>{}.obs;
  final RxBool isLoading = false.obs;

  // Filters & Sorting
  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString selectedCategoryFilter = 'all'.obs;
  final RxString selectedPaymentMethodFilter = 'all'.obs;
  final RxString selectedVendorFilter = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'date_desc'.obs;
  final Rx<DateTimeRange?> selectedDateRange = Rx<DateTimeRange?>(null);

  @override
  void onInit() {
    super.onInit();
    loadVehicles();
    loadCategories();
    loadExpenses();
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

  Future<void> loadCategories() async {
    final list = await _categoryRepository.getAllCategories();
    categories.assignAll(list);
  }

  Future<void> loadExpenses() async {
    try {
      isLoading.value = true;
      String? startDate;
      String? endDate;
      if (selectedDateRange.value != null) {
        startDate = selectedDateRange.value!.start.toIso8601String().split('T').first;
        endDate = selectedDateRange.value!.end.toIso8601String().split('T').first;
      }

      final list = await _expenseRepository.getExpenses(
        vehicleId: selectedVehicleFilter.value != 'all' ? selectedVehicleFilter.value : null,
        searchQuery: searchQuery.value,
        categoryId: selectedCategoryFilter.value != 'all' ? selectedCategoryFilter.value : null,
        paymentMethodId: selectedPaymentMethodFilter.value != 'all' ? selectedPaymentMethodFilter.value : null,
        vendor: selectedVendorFilter.value.isNotEmpty ? selectedVendorFilter.value : null,
        startDate: startDate,
        endDate: endDate,
        sortBy: sortBy.value,
      );
      expenses.assignAll(list);

      final uniqueVendors = await _expenseRepository.getUniqueVendors(
        vehicleId: selectedVehicleFilter.value != 'all' ? selectedVehicleFilter.value : null,
      );
      vendors.assignAll(uniqueVendors);
    } catch (e) {
      AppFeedback.showError('Failed to load expenses: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadStatistics() async {
    try {
      final stats = await _expenseRepository.getExpenseStatistics(
        vehicleId: selectedVehicleFilter.value != 'all' ? selectedVehicleFilter.value : null,
      );
      expenseStatistics.assignAll(stats);
    } catch (e) {
      debugPrint('Error loading expense stats: $e');
    }
  }

  bool get hasActiveFilters =>
      selectedVehicleFilter.value != 'all' ||
      selectedCategoryFilter.value != 'all' ||
      selectedPaymentMethodFilter.value != 'all' ||
      selectedVendorFilter.value.isNotEmpty ||
      searchQuery.value.trim().isNotEmpty ||
      selectedDateRange.value != null;

  void clearFilters() {
    selectedVehicleFilter.value = 'all';
    selectedCategoryFilter.value = 'all';
    selectedPaymentMethodFilter.value = 'all';
    selectedVendorFilter.value = '';
    searchQuery.value = '';
    selectedDateRange.value = null;
    loadExpenses();
    loadStatistics();
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    loadExpenses();
  }

  void onVehicleFilterChanged(String vehicleId) {
    selectedVehicleFilter.value = vehicleId;
    loadExpenses();
    loadStatistics();
  }

  void onCategoryFilterChanged(String categoryId) {
    selectedCategoryFilter.value = categoryId;
    loadExpenses();
  }

  void onPaymentMethodFilterChanged(String methodId) {
    selectedPaymentMethodFilter.value = methodId;
    loadExpenses();
  }

  void onVendorFilterChanged(String vendor) {
    selectedVendorFilter.value = vendor;
    loadExpenses();
  }

  void onSortChanged(String sort) {
    sortBy.value = sort;
    loadExpenses();
  }

  void onDateRangeChanged(DateTimeRange? range) {
    selectedDateRange.value = range;
    loadExpenses();
  }

  Future<void> loadExpenseDetails(String id) async {
    isDetailLoading.value = true;
    try {
      if (id.isEmpty) {
        selectedExpense.value = null;
        return;
      }
      final exp = await _expenseRepository.getExpenseById(id);
      selectedExpense.value = exp;
    } finally {
      isDetailLoading.value = false;
    }
  }

  Future<bool> saveExpense({
    String? id,
    required String vehicleId,
    required String title,
    String? categoryId,
    required String categoryName,
    required String expenseDate,
    required double amount,
    double? odometer,
    String? vendor,
    String? paymentMethodId,
    String? paymentMethodName,
    String? receiptPath,
    String? notes,
  }) async {
    final now = DateTime.now().toIso8601String();

    if (id == null) {
      final newExpense = ExpenseModel(
        id: IdGenerator.generate('exp'),
        vehicleId: vehicleId,
        title: title.trim(),
        categoryId: categoryId,
        categoryName: categoryName,
        expenseDate: expenseDate,
        amount: amount,
        odometer: odometer,
        vendor: vendor?.trim().isNotEmpty == true ? vendor!.trim() : null,
        paymentMethodId: paymentMethodId,
        paymentMethodName: paymentMethodName,
        receiptPath: receiptPath,
        notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
        createdAt: now,
        updatedAt: now,
      );

      await _expenseRepository.insertExpense(newExpense);
      AppFeedback.showSuccess('Expense recorded successfully');
    } else {
      final existing = await _expenseRepository.getExpenseById(id);
      if (existing == null) return false;

      final updated = existing.copyWith(
        vehicleId: vehicleId,
        title: title.trim(),
        categoryId: categoryId,
        categoryName: categoryName,
        expenseDate: expenseDate,
        amount: amount,
        odometer: odometer,
        vendor: vendor?.trim().isNotEmpty == true ? vendor!.trim() : null,
        paymentMethodId: paymentMethodId,
        paymentMethodName: paymentMethodName,
        receiptPath: receiptPath,
        notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
        updatedAt: now,
      );

      await _expenseRepository.updateExpense(updated);
      AppFeedback.showSuccess('Expense updated successfully');
    }

    await loadVehicles();
    await loadExpenses();
    await loadStatistics();
    ControllerSync.onRecordsChanged();
    return true;
  }

  Future<void> deleteExpense(String id) async {
    await _expenseRepository.deleteExpense(id);
    await loadExpenses();
    await loadStatistics();
    ControllerSync.onRecordsChanged();
    AppFeedback.showInfo('Expense deleted', title: 'Deleted');
  }

  String getVehicleName(String vehicleId) {
    final v = allVehicles.firstWhereOrNull((veh) => veh.id == vehicleId) ??
        activeVehicles.firstWhereOrNull((veh) => veh.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }
}
