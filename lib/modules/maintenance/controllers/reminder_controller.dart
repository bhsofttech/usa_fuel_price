import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/id_generator.dart';
import '../../../data/models/maintenance_reminder_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/reminder_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import 'maintenance_controller.dart';

class ReminderController extends GetxController {
  final ReminderRepository _repository = ReminderRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<MaintenanceReminderModel> reminders = <MaintenanceReminderModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final Rx<MaintenanceReminderModel?> selectedReminder = Rx<MaintenanceReminderModel?>(null);
  final RxBool isLoading = false.obs;

  // Filters
  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString selectedStatusFilter = 'all'.obs;
  final RxString selectedPriorityFilter = 'all'.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadVehicles();
    loadReminders();
  }

  Future<void> loadVehicles() async {
    final list = await _vehicleRepository.getAllVehicles(status: 'Active');
    activeVehicles.assignAll(list);
    if (selectedVehicleFilter.value != 'all' &&
        !activeVehicles.any((v) => v.id == selectedVehicleFilter.value)) {
      selectedVehicleFilter.value = 'all';
    }
  }

  Future<void> loadReminders() async {
    try {
      isLoading.value = true;
      final list = await _repository.getReminders(
        vehicleId: selectedVehicleFilter.value != 'all' ? selectedVehicleFilter.value : null,
        status: selectedStatusFilter.value != 'all' ? selectedStatusFilter.value : null,
        priority: selectedPriorityFilter.value != 'all' ? selectedPriorityFilter.value : null,
        searchQuery: searchQuery.value,
      );
      reminders.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load reminders: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    loadReminders();
  }

  void onVehicleFilterChanged(String vehicleId) {
    selectedVehicleFilter.value = vehicleId;
    loadReminders();
  }

  void onStatusFilterChanged(String status) {
    selectedStatusFilter.value = status;
    loadReminders();
  }

  void onPriorityFilterChanged(String priority) {
    selectedPriorityFilter.value = priority;
    loadReminders();
  }

  Future<void> loadReminderDetails(String id) async {
    final rem = await _repository.getReminderById(id);
    selectedReminder.value = rem;
  }

  Future<bool> saveReminder({
    String? id,
    required String vehicleId,
    required String title,
    required String category,
    String? description,
    String priority = 'Medium',
    String? dueDate,
    double? dueOdometer,
    required String reminderType,
    int? recurrenceInterval,
    String? recurrenceUnit,
    bool notificationEnabled = true,
  }) async {
    final now = DateTime.now().toIso8601String();

    if (id == null) {
      final newRem = MaintenanceReminderModel(
        id: IdGenerator.generate('rem'),
        vehicleId: vehicleId,
        title: title.trim(),
        category: category,
        description: description?.trim().isNotEmpty == true ? description!.trim() : null,
        priority: priority,
        dueDate: dueDate,
        dueOdometer: dueOdometer,
        reminderType: reminderType,
        recurrenceInterval: recurrenceInterval,
        recurrenceUnit: recurrenceUnit,
        notificationEnabled: notificationEnabled,
        status: 'Upcoming',
        createdAt: now,
        updatedAt: now,
      );

      await _repository.insertReminder(newRem);
      AppFeedback.showSuccess('Reminder created');
    } else {
      final existing = await _repository.getReminderById(id);
      if (existing == null) return false;

      final updated = existing.copyWith(
        vehicleId: vehicleId,
        title: title.trim(),
        category: category,
        description: description?.trim().isNotEmpty == true ? description!.trim() : null,
        priority: priority,
        dueDate: dueDate,
        dueOdometer: dueOdometer,
        reminderType: reminderType,
        recurrenceInterval: recurrenceInterval,
        recurrenceUnit: recurrenceUnit,
        notificationEnabled: notificationEnabled,
        updatedAt: now,
      );

      await _repository.updateReminder(updated);
      AppFeedback.showSuccess('Reminder updated');
    }

    await loadReminders();
    _refreshDashboard();
    return true;
  }

  Future<void> completeReminder({
    required MaintenanceReminderModel reminder,
    required DateTime completedDate,
    required double completedOdometer,
    bool createServiceRecord = false,
    double? laborCost,
    double? partsCost,
    String? providerName,
    String? partsReplaced,
    String? notes,
    String? paymentMethodName,
  }) async {
    await _repository.completeReminder(
      reminder: reminder,
      completedDate: completedDate,
      completedOdometer: completedOdometer,
      createServiceRecord: createServiceRecord,
      laborCost: laborCost,
      partsCost: partsCost,
      providerName: providerName,
      partsReplaced: partsReplaced,
      notes: notes,
      paymentMethodName: paymentMethodName,
    );

    await loadReminders();
    _refreshDashboard();
    if (Get.isRegistered<MaintenanceController>()) {
      Get.find<MaintenanceController>().loadRecords();
    }
    AppFeedback.showSuccess('Reminder marked as completed', title: 'Completed');
  }

  Future<void> snoozeReminder(String id, int days) async {
    await _repository.snoozeReminder(id, days);
    await loadReminders();
    AppFeedback.showInfo('Reminder snoozed for $days days', title: 'Snoozed');
  }

  Future<void> cancelReminder(String id) async {
    await _repository.cancelReminder(id);
    await loadReminders();
    AppFeedback.showInfo('Reminder was cancelled', title: 'Cancelled');
  }

  Future<void> deleteReminder(String id) async {
    await _repository.deleteReminder(id);
    await loadReminders();
    _refreshDashboard();
    AppFeedback.showInfo('Reminder was removed', title: 'Deleted');
  }

  void _refreshDashboard() {
    if (Get.isRegistered<DashboardController>()) {
      Get.find<DashboardController>().loadDashboardData();
    }
  }

  String getVehicleName(String vehicleId) {
    final v = activeVehicles.firstWhereOrNull((veh) => veh.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }
}
