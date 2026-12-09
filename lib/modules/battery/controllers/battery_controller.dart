import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/id_generator.dart';
import '../../../data/models/battery_record_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/battery_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../expenses/controllers/expense_controller.dart';
import '../../vehicles/controllers/vehicle_controller.dart';

class BatteryController extends GetxController {
  final BatteryRepository _repository = BatteryRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<BatteryRecordModel> records = <BatteryRecordModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final Rx<BatteryRecordModel?> selectedRecord = Rx<BatteryRecordModel?>(null);
  final RxMap<String, dynamic> analytics = <String, dynamic>{}.obs;
  final RxBool isLoading = false.obs;

  // Filters
  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString selectedStatusFilter = 'all'.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadVehicles();
    loadRecords();
  }

  Future<void> loadVehicles() async {
    final list = await _vehicleRepository.getAllVehicles(status: 'Active');
    activeVehicles.assignAll(list);
    if (selectedVehicleFilter.value != 'all' &&
        !activeVehicles.any((v) => v.id == selectedVehicleFilter.value)) {
      selectedVehicleFilter.value = 'all';
    }
  }

  Future<void> loadRecords() async {
    try {
      isLoading.value = true;
      final vId = selectedVehicleFilter.value != 'all' ? selectedVehicleFilter.value : null;

      final list = await _repository.getBatteryRecords(
        vehicleId: vId,
        status: selectedStatusFilter.value != 'all' ? selectedStatusFilter.value : null,
        searchQuery: searchQuery.value,
      );
      records.assignAll(list);

      final stats = await _repository.getBatteryAnalytics(vehicleId: vId);
      analytics.assignAll(stats);
    } catch (e) {
      AppFeedback.showError('Failed to load battery records: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    loadRecords();
  }

  void onVehicleFilterChanged(String vehicleId) {
    selectedVehicleFilter.value = vehicleId;
    loadRecords();
  }

  void onStatusFilterChanged(String status) {
    selectedStatusFilter.value = status;
    loadRecords();
  }

  Future<void> loadBatteryDetails(String id) async {
    final b = await _repository.getBatteryRecordById(id);
    selectedRecord.value = b;
  }

  // Age calculation
  String getBatteryAge(BatteryRecordModel battery) {
    final install = DateTime.tryParse(battery.installationDate);
    if (install == null) return 'Unknown age';
    final now = DateTime.now();
    final diffDays = now.difference(install).inDays;
    final years = diffDays ~/ 365;
    final months = (diffDays % 365) ~/ 30;

    if (years > 0) {
      return '$years yr $months mo';
    } else {
      return '$months months';
    }
  }

  // Warranty Status
  String getWarrantyStatus(BatteryRecordModel battery) {
    if (battery.warrantyExpiryDate == null || battery.warrantyExpiryDate!.isEmpty) {
      return 'No warranty';
    }
    final exp = DateTime.tryParse(battery.warrantyExpiryDate!);
    if (exp == null) return 'No warranty';
    final now = DateTime.now();

    final diff = exp.difference(now).inDays;
    if (diff < 0) {
      return 'Expired';
    } else if (diff <= 60) {
      return 'Expiring in $diff days';
    } else {
      return 'Active ($diff days left)';
    }
  }

  Future<bool> saveBatteryRecord({
    String? id,
    required String vehicleId,
    required String brand,
    required String model,
    required String batteryType,
    String? specification,
    String? serialNumber,
    String? purchaseDate,
    required String installationDate,
    required double installationOdometer,
    required double purchasePrice,
    double installationCost = 0.0,
    String? vendor,
    String? warrantyDuration,
    String? warrantyExpiryDate,
    String status = 'Installed',
    String? notes,
    String? receiptPath,
    bool recordAsExpense = true,
  }) async {
    final now = DateTime.now().toIso8601String();
    final totalCost = purchasePrice + installationCost;

    if (id == null) {
      final newRecord = BatteryRecordModel(
        id: IdGenerator.generate('bat'),
        vehicleId: vehicleId,
        brand: brand.trim(),
        model: model.trim(),
        batteryType: batteryType,
        specification: specification?.trim().isNotEmpty == true ? specification!.trim() : null,
        serialNumber: serialNumber?.trim().isNotEmpty == true ? serialNumber!.trim() : null,
        purchaseDate: purchaseDate,
        installationDate: installationDate,
        installationOdometer: installationOdometer,
        purchasePrice: purchasePrice,
        installationCost: installationCost,
        totalCost: totalCost,
        vendor: vendor?.trim().isNotEmpty == true ? vendor!.trim() : null,
        warrantyDuration: warrantyDuration?.trim().isNotEmpty == true ? warrantyDuration!.trim() : null,
        warrantyExpiryDate: warrantyExpiryDate,
        status: status,
        notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
        receiptPath: receiptPath,
        createdAt: now,
        updatedAt: now,
      );

      await _repository.insertBatteryRecord(newRecord, recordAsExpense: recordAsExpense);
      AppFeedback.showSuccess('Battery record saved');
    } else {
      final existing = await _repository.getBatteryRecordById(id);
      if (existing == null) return false;

      final updated = existing.copyWith(
        vehicleId: vehicleId,
        brand: brand.trim(),
        model: model.trim(),
        batteryType: batteryType,
        specification: specification?.trim().isNotEmpty == true ? specification!.trim() : null,
        serialNumber: serialNumber?.trim().isNotEmpty == true ? serialNumber!.trim() : null,
        purchaseDate: purchaseDate,
        installationDate: installationDate,
        installationOdometer: installationOdometer,
        purchasePrice: purchasePrice,
        installationCost: installationCost,
        totalCost: totalCost,
        vendor: vendor?.trim().isNotEmpty == true ? vendor!.trim() : null,
        warrantyDuration: warrantyDuration?.trim().isNotEmpty == true ? warrantyDuration!.trim() : null,
        warrantyExpiryDate: warrantyExpiryDate,
        status: status,
        notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
        receiptPath: receiptPath,
        updatedAt: now,
      );

      await _repository.updateBatteryRecord(updated);
      AppFeedback.showSuccess('Battery record updated');
    }

    await loadRecords();
    _refreshControllers();
    return true;
  }

  Future<void> updateStatus(String id, String newStatus) async {
    await _repository.updateBatteryStatus(id, newStatus);
    await loadRecords();
    AppFeedback.showInfo('Battery marked as $newStatus', title: 'Status Updated');
  }

  Future<void> deleteRecord(String id) async {
    await _repository.deleteBatteryRecord(id);
    await loadRecords();
    _refreshControllers();
    AppFeedback.showInfo('Battery record was removed', title: 'Deleted');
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
}
