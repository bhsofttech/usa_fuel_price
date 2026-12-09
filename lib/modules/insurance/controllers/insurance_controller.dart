import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../data/models/insurance_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/insurance_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class InsuranceController extends GetxController {
  final InsuranceRepository _repository = InsuranceRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<InsurancePolicyModel> policies = <InsurancePolicyModel>[].obs;
  final RxList<InsurancePaymentModel> payments = <InsurancePaymentModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;
  final Rx<InsurancePolicyModel?> selectedPolicy = Rx<InsurancePolicyModel?>(null);
  final RxMap<String, dynamic> statistics = <String, dynamic>{}.obs;
  final RxBool isLoading = false.obs;
  final RxBool isDetailLoading = false.obs;

  // Filters & Sorting
  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString selectedTypeFilter = 'all'.obs;
  final RxString selectedStatusFilter = 'all'.obs;
  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'expiry_asc'.obs;
  final Rx<DateTimeRange?> selectedDateRange = Rx<DateTimeRange?>(null);

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    await loadVehicles();
    await loadPolicies();
    await loadStatistics();
  }

  Future<void> loadVehicles() async {
    try {
      final list = await _vehicleRepository.getAllVehicles();
      allVehicles.assignAll(list);
      activeVehicles.assignAll(list.where((v) => v.status == 'Active').toList());
    } catch (_) {}
  }

  Future<void> loadPolicies() async {
    try {
      isLoading.value = true;
      String? startDate;
      String? endDate;
      if (selectedDateRange.value != null) {
        startDate = selectedDateRange.value!.start.toIso8601String().split('T').first;
        endDate = selectedDateRange.value!.end.toIso8601String().split('T').first;
      }

      final list = await _repository.getPolicies(
        vehicleId: selectedVehicleFilter.value,
        insuranceType: selectedTypeFilter.value,
        status: selectedStatusFilter.value,
        searchQuery: searchQuery.value,
        startDate: startDate,
        endDate: endDate,
        sortBy: sortBy.value,
      );
      policies.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load insurance policies: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadPolicyDetail(String id) async {
    if (id.isEmpty) {
      selectedPolicy.value = null;
      payments.clear();
      return;
    }
    try {
      isDetailLoading.value = true;
      selectedPolicy.value = await _repository.getPolicyById(id);
      if (selectedPolicy.value != null) {
        final payList = await _repository.getPayments(policyId: id);
        payments.assignAll(payList);
      } else {
        payments.clear();
      }
    } catch (e) {
      selectedPolicy.value = null;
      AppFeedback.showError('Failed to load policy details: $e');
    } finally {
      isDetailLoading.value = false;
    }
  }

  Future<void> loadStatistics() async {
    try {
      final stats = await _repository.getStatistics(vehicleId: selectedVehicleFilter.value);
      statistics.assignAll(stats);
    } catch (_) {}
  }

  String getVehicleName(String vehicleId) {
    final v = allVehicles.firstWhereOrNull((v) => v.id == vehicleId) ??
        activeVehicles.firstWhereOrNull((v) => v.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }

  Future<bool> savePolicy(InsurancePolicyModel policy, {required bool isEdit, bool enableReminder = true}) async {
    try {
      if (isEdit) {
        await _repository.updatePolicy(policy, enableReminder: enableReminder);
        AppFeedback.showSuccess('Insurance policy updated');
      } else {
        await _repository.insertPolicy(policy, enableReminder: enableReminder);
        AppFeedback.showSuccess('Insurance policy saved');
      }
      await loadPolicies();
      await loadStatistics();
      _refreshDependents();
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save insurance policy: $e');
      return false;
    }
  }

  Future<bool> deletePolicy(String id) async {
    try {
      await _repository.deletePolicy(id);
      await loadPolicies();
      await loadStatistics();
      _refreshDependents();
      AppFeedback.showInfo('Insurance policy removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete policy: $e');
      return false;
    }
  }

  Future<bool> addPayment(
    InsurancePaymentModel payment, {
    required String policyTitle,
    bool recordAsExpense = true,
  }) async {
    try {
      await _repository.insertPayment(
        payment,
        policyTitle: policyTitle,
        recordAsExpense: recordAsExpense,
      );
      await loadPolicyDetail(payment.policyId);
      await loadStatistics();
      _refreshDependents();
      AppFeedback.showSuccess('Insurance payment recorded');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to record insurance payment: $e');
      return false;
    }
  }

  Future<bool> deletePayment(String paymentId, String policyId) async {
    try {
      await _repository.deletePayment(paymentId);
      await loadPolicyDetail(policyId);
      await loadStatistics();
      _refreshDependents();
      AppFeedback.showInfo('Payment removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete payment: $e');
      return false;
    }
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedVehicleFilter.value = 'all';
    selectedTypeFilter.value = 'all';
    selectedStatusFilter.value = 'all';
    selectedDateRange.value = null;
    loadPolicies();
    loadStatistics();
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;
    loadPolicies();
  }

  void onVehicleFilterChanged(String val) {
    selectedVehicleFilter.value = val;
    loadPolicies();
    loadStatistics();
  }

  void onTypeFilterChanged(String val) {
    selectedTypeFilter.value = val;
    loadPolicies();
  }

  void onStatusFilterChanged(String val) {
    selectedStatusFilter.value = val;
    loadPolicies();
  }

  void onSortChanged(String val) {
    sortBy.value = val;
    loadPolicies();
  }

  void _refreshDependents() {
    ControllerSync.onRecordsChanged();
  }
}
