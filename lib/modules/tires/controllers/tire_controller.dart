import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/id_generator.dart';
import '../../../data/models/tire_replacement_model.dart';
import '../../../data/models/tire_rotation_model.dart';
import '../../../data/models/tire_set_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/tire_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../expenses/controllers/expense_controller.dart';
import '../../vehicles/controllers/vehicle_controller.dart';

class TireController extends GetxController {
  final TireRepository _repository = TireRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<TireSetModel> tireSets = <TireSetModel>[].obs;
  final RxList<TireRotationModel> rotations = <TireRotationModel>[].obs;
  final RxList<TireReplacementModel> replacements = <TireReplacementModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final Rx<TireSetModel?> selectedTireSet = Rx<TireSetModel?>(null);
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
    loadTireData();
  }

  Future<void> loadVehicles() async {
    final list = await _vehicleRepository.getAllVehicles(status: 'Active');
    activeVehicles.assignAll(list);
    if (selectedVehicleFilter.value != 'all' &&
        !activeVehicles.any((v) => v.id == selectedVehicleFilter.value)) {
      selectedVehicleFilter.value = 'all';
    }
  }

  Future<void> loadTireData() async {
    try {
      isLoading.value = true;
      final vId = selectedVehicleFilter.value != 'all' ? selectedVehicleFilter.value : null;

      final sets = await _repository.getTireSets(
        vehicleId: vId,
        status: selectedStatusFilter.value != 'all' ? selectedStatusFilter.value : null,
        searchQuery: searchQuery.value,
      );
      tireSets.assignAll(sets);

      final rots = await _repository.getRotations(vehicleId: vId);
      rotations.assignAll(rots);

      final reps = await _repository.getReplacements(vehicleId: vId);
      replacements.assignAll(reps);

      final stats = await _repository.getTireAnalytics(vehicleId: vId);
      analytics.assignAll(stats);
    } catch (e) {
      AppFeedback.showError('Failed to load tire data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    loadTireData();
  }

  void onVehicleFilterChanged(String vehicleId) {
    selectedVehicleFilter.value = vehicleId;
    loadTireData();
  }

  void onStatusFilterChanged(String status) {
    selectedStatusFilter.value = status;
    loadTireData();
  }

  Future<void> loadTireSetDetails(String id) async {
    final set = await _repository.getTireSetById(id);
    selectedTireSet.value = set;
  }

  // Mileage and Wear calculations
  double getTireMileage(TireSetModel set) {
    final v = activeVehicles.firstWhereOrNull((veh) => veh.id == set.vehicleId);
    if (v == null) return 0.0;
    final diff = v.currentOdometer - set.installationOdometer;
    return diff > 0 ? diff : 0.0;
  }

  TireRotationModel? getLastRotation(String tireSetId) {
    return rotations.firstWhereOrNull((r) => r.tireSetId == tireSetId);
  }

  double getDistanceSinceLastRotation(TireSetModel set) {
    final lastRot = getLastRotation(set.id);
    final v = activeVehicles.firstWhereOrNull((veh) => veh.id == set.vehicleId);
    if (v == null) return 0.0;

    if (lastRot != null) {
      final diff = v.currentOdometer - lastRot.odometer;
      return diff > 0 ? diff : 0.0;
    } else {
      return getTireMileage(set);
    }
  }

  Future<bool> saveTireSet({
    String? id,
    required String vehicleId,
    required String setName,
    required String brand,
    required String model,
    required String tireType,
    required String tireSize,
    String positionConfiguration = 'All 4 Tires',
    String? purchaseDate,
    double? purchasePrice,
    required String installationDate,
    required double installationOdometer,
    int quantity = 4,
    String? vendor,
    String? warrantyDuration,
    String? dotCode,
    int? treadDepth32nds,
    String? notes,
    String status = 'Installed',
    bool recordAsExpense = true,
  }) async {
    final now = DateTime.now().toIso8601String();

    if (id == null) {
      final newSet = TireSetModel(
        id: IdGenerator.generate('tset'),
        vehicleId: vehicleId,
        setName: setName.trim(),
        brand: brand.trim(),
        model: model.trim(),
        tireType: tireType,
        tireSize: tireSize.trim(),
        positionConfiguration: positionConfiguration,
        purchaseDate: purchaseDate,
        purchasePrice: purchasePrice,
        installationDate: installationDate,
        installationOdometer: installationOdometer,
        quantity: quantity,
        vendor: vendor?.trim().isNotEmpty == true ? vendor!.trim() : null,
        warrantyDuration: warrantyDuration?.trim().isNotEmpty == true ? warrantyDuration!.trim() : null,
        dotCode: dotCode?.trim().isNotEmpty == true ? dotCode!.trim().toUpperCase() : null,
        treadDepth32nds: treadDepth32nds,
        notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
        status: status,
        createdAt: now,
        updatedAt: now,
      );

      await _repository.insertTireSet(newSet, recordAsExpense: recordAsExpense);
      AppFeedback.showSuccess('Tire set saved');
    } else {
      final existing = await _repository.getTireSetById(id);
      if (existing == null) return false;

      final updated = existing.copyWith(
        vehicleId: vehicleId,
        setName: setName.trim(),
        brand: brand.trim(),
        model: model.trim(),
        tireType: tireType,
        tireSize: tireSize.trim(),
        positionConfiguration: positionConfiguration,
        purchaseDate: purchaseDate,
        purchasePrice: purchasePrice,
        installationDate: installationDate,
        installationOdometer: installationOdometer,
        quantity: quantity,
        vendor: vendor?.trim().isNotEmpty == true ? vendor!.trim() : null,
        warrantyDuration: warrantyDuration?.trim().isNotEmpty == true ? warrantyDuration!.trim() : null,
        dotCode: dotCode?.trim().isNotEmpty == true ? dotCode!.trim().toUpperCase() : null,
        treadDepth32nds: treadDepth32nds,
        notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
        status: status,
        updatedAt: now,
      );

      await _repository.updateTireSet(updated);
      AppFeedback.showSuccess('Tire set updated');
    }

    await loadTireData();
    _refreshControllers();
    return true;
  }

  Future<void> updateSetStatus(String id, String newStatus) async {
    await _repository.updateTireSetStatus(id, newStatus);
    await loadTireData();
    AppFeedback.showInfo('Tire set marked as $newStatus', title: 'Status Changed');
  }

  Future<void> deleteTireSet(String id) async {
    await _repository.deleteTireSet(id);
    await loadTireData();
    _refreshControllers();
    AppFeedback.showInfo('Tire set removed', title: 'Deleted');
  }

  Future<bool> saveRotation({
    required String vehicleId,
    String? tireSetId,
    required String rotationDate,
    required double odometer,
    required String rotationType,
    String? serviceProvider,
    double rotationCost = 0.0,
    String? notes,
    String? receiptPath,
    bool recordAsExpense = true,
  }) async {
    final now = DateTime.now().toIso8601String();
    final rotation = TireRotationModel(
      id: IdGenerator.generate('trot'),
      vehicleId: vehicleId,
      tireSetId: tireSetId,
      rotationDate: rotationDate,
      odometer: odometer,
      rotationType: rotationType,
      serviceProvider: serviceProvider?.trim().isNotEmpty == true ? serviceProvider!.trim() : null,
      rotationCost: rotationCost,
      notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
      receiptPath: receiptPath,
      createdAt: now,
    );

    await _repository.insertRotation(rotation, recordAsExpense: recordAsExpense);
    await loadTireData();
    _refreshControllers();
    AppFeedback.showSuccess('Tire rotation recorded');
    return true;
  }

  Future<void> deleteRotation(String id) async {
    await _repository.deleteRotation(id);
    await loadTireData();
    _refreshControllers();
    AppFeedback.showInfo('Rotation record removed', title: 'Deleted');
  }

  Future<bool> saveReplacement({
    required String vehicleId,
    String? oldTireSetId,
    required String replacementDate,
    required double odometer,
    required String brand,
    required String model,
    required String size,
    int quantity = 4,
    required double tirePrice,
    double installationCost = 0.0,
    String? vendor,
    String? warranty,
    String? notes,
    String? receiptPath,
    bool recordAsExpense = true,
    bool archiveOldSet = true,
  }) async {
    final now = DateTime.now().toIso8601String();
    final totalCost = tirePrice + installationCost;

    final rep = TireReplacementModel(
      id: IdGenerator.generate('trep'),
      vehicleId: vehicleId,
      oldTireSetId: oldTireSetId,
      replacementDate: replacementDate,
      odometer: odometer,
      brand: brand.trim(),
      model: model.trim(),
      size: size.trim(),
      quantity: quantity,
      tirePrice: tirePrice,
      installationCost: installationCost,
      totalCost: totalCost,
      vendor: vendor?.trim().isNotEmpty == true ? vendor!.trim() : null,
      warranty: warranty?.trim().isNotEmpty == true ? warranty!.trim() : null,
      notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
      receiptPath: receiptPath,
      createdAt: now,
    );

    await _repository.insertReplacement(
      rep,
      recordAsExpense: recordAsExpense,
      archiveOldSet: archiveOldSet,
    );
    await loadTireData();
    _refreshControllers();
    AppFeedback.showSuccess('Tire replacement recorded');
    return true;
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
