import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../core/utils/id_generator.dart';
import '../../../data/models/payment_method_model.dart';
import '../../../data/repositories/payment_method_repository.dart';

class PaymentMethodController extends GetxController {
  final PaymentMethodRepository _repository = PaymentMethodRepository();

  final RxList<PaymentMethodModel> paymentMethods = <PaymentMethodModel>[].obs;
  final RxList<PaymentMethodUsageStats> usageStats = <PaymentMethodUsageStats>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadPaymentMethods();
    loadUsageStats();
  }

  Future<void> loadPaymentMethods() async {
    try {
      isLoading.value = true;
      final list = await _repository.getAllPaymentMethods(
        searchQuery: searchQuery.value,
      );
      paymentMethods.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load payment methods: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadUsageStats({String? vehicleId}) async {
    try {
      final stats = await _repository.getUsageStats(vehicleId: vehicleId);
      usageStats.assignAll(stats);
    } catch (e) {
      debugPrint('Error loading usage stats: $e');
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    loadPaymentMethods();
  }

  Future<bool> isNameTaken(String name, {String? excludeId}) =>
      _repository.isPaymentMethodNameTaken(name.trim(), excludeId: excludeId);

  Future<bool> addPaymentMethod({
    required String name,
    String? iconName,
    bool isDefault = false,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      AppFeedback.showWarning('Payment method name cannot be empty', title: 'Validation');
      return false;
    }

    try {
      final isTaken = await _repository.isPaymentMethodNameTaken(cleanName);
      if (isTaken) {
        AppFeedback.showWarning('A payment method with this name already exists', title: 'Duplicate');
        return false;
      }

      final newMethod = PaymentMethodModel(
        id: IdGenerator.generate('pm'),
        name: cleanName,
        iconName: iconName ?? 'payment_outlined',
        isDefault: isDefault,
        isCustom: true,
        createdAt: DateTime.now().toIso8601String(),
      );

      await _repository.insertPaymentMethod(newMethod);
      await loadPaymentMethods();
      await loadUsageStats();
      ControllerSync.onCategoriesOrPaymentsChanged();
      AppFeedback.showSuccess('Payment method added');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to add payment method: $e');
      return false;
    }
  }

  Future<bool> updatePaymentMethod(
    PaymentMethodModel method, {
    required String newName,
    String? iconName,
    bool? isDefault,
  }) async {
    final cleanName = newName.trim();
    if (cleanName.isEmpty) {
      AppFeedback.showWarning('Payment method name cannot be empty', title: 'Validation');
      return false;
    }

    try {
      final isTaken = await _repository.isPaymentMethodNameTaken(cleanName, excludeId: method.id);
      if (isTaken) {
        AppFeedback.showWarning('A payment method with this name already exists', title: 'Duplicate');
        return false;
      }

      final updated = method.copyWith(
        name: cleanName,
        iconName: iconName ?? method.iconName,
        isDefault: isDefault ?? method.isDefault,
      );

      await _repository.updatePaymentMethod(updated);
      await loadPaymentMethods();
      await loadUsageStats();
      ControllerSync.onCategoriesOrPaymentsChanged();
      AppFeedback.showSuccess('Payment method updated');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to update payment method: $e');
      return false;
    }
  }

  Future<void> setDefault(String id) async {
    try {
      await _repository.setDefaultPaymentMethod(id);
      await loadPaymentMethods();
      ControllerSync.onCategoriesOrPaymentsChanged();
      AppFeedback.showSuccess('Default payment method updated');
    } catch (e) {
      AppFeedback.showError('Failed to set default payment method: $e');
    }
  }

  Future<bool> deletePaymentMethod(PaymentMethodModel method) async {
    try {
      await _repository.deletePaymentMethod(method.id);
      await loadPaymentMethods();
      await loadUsageStats();
      ControllerSync.onCategoriesOrPaymentsChanged();
      AppFeedback.showSuccess('${method.name} was removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError(
        e.toString().replaceAll('Exception: ', ''),
        title: 'Cannot Delete',
      );
      return false;
    }
  }
}
