import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/analytics_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';
import '../../../data/services/report_export_service.dart';

class AnalyticsController extends GetxController {
  final AnalyticsRepository _repository = AnalyticsRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxMap<String, dynamic> fuelEconomy = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> usageAnalytics = <String, dynamic>{}.obs;
  final RxList<Map<String, dynamic>> vehicleComparison = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;

  final RxString selectedVehicleFilter = 'all'.obs;
  late final RxString selectedUnit;

  @override
  void onInit() {
    super.onInit();
    selectedUnit = _initialUnit().obs;
    loadAll();
  }

  String _initialUnit() {
    final pref = AppFormatters.fuelEconomyUnit.toLowerCase();
    if (pref.contains('km/l')) return 'KM/L';
    if (pref.contains('100')) return 'L/100KM';
    return 'MPG';
  }

  Future<void> loadAll() async {
    try {
      isLoading.value = true;
      activeVehicles.assignAll(await _vehicleRepository.getAllVehicles(status: 'Active'));
      fuelEconomy.assignAll(await _repository.getFuelEconomyAnalytics(vehicleId: selectedVehicleFilter.value));
      usageAnalytics.assignAll(await _repository.getVehicleUsageAnalytics(vehicleId: selectedVehicleFilter.value));
      vehicleComparison.assignAll(await _repository.getVehicleComparison());
    } catch (e) {
      AppFeedback.showError('Failed to load analytics: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void onVehicleFilterChanged(String val) {
    selectedVehicleFilter.value = val;
    loadAll();
  }

  void onUnitChanged(String val) {
    selectedUnit.value = val;
  }

  double economyFromMap(Map<String, dynamic> m) {
    if (selectedUnit.value == 'KM/L') return (m['avgKml'] as num? ?? 0).toDouble();
    if (selectedUnit.value == 'L/100KM') return (m['lPer100Km'] as num? ?? 0).toDouble();
    return (m['avgMpg'] as num? ?? 0).toDouble();
  }

  Future<String?> exportUsageCsv() async {
    try {
      final unit = selectedUnit.value;
      final headers = [
        'Vehicle',
        'Distance (${AppFormatters.distanceUnit})',
        'Trips',
        'Fuel Cost',
        'Maintenance',
        'Repairs',
        'Total Ownership',
        'Avg $unit',
      ];
      final rows = vehicleComparison.map((v) => [
            '${v['vehicleName']}',
            (v['effectiveDistance'] as num).toStringAsFixed(1),
            '${v['tripCount']}',
            (v['fuelCost'] as num).toStringAsFixed(2),
            (v['maintCost'] as num).toStringAsFixed(2),
            (v['repairCost'] as num).toStringAsFixed(2),
            (v['totalOwnershipCost'] as num).toStringAsFixed(2),
            economyFromMap(v).toStringAsFixed(1),
          ]).toList();
      return await ReportExportService.exportCsv(fileNamePrefix: 'vehicle_usage_report', headers: headers, rows: rows);
    } catch (e) {
      AppFeedback.showError('Failed to export CSV: $e');
      return null;
    }
  }

  Future<String?> exportUsagePdf() async {
    try {
      final unit = selectedUnit.value;
      final scopeName = selectedVehicleFilter.value == 'all'
          ? 'All Vehicles'
          : (activeVehicles.firstWhereOrNull((v) => v.id == selectedVehicleFilter.value)?.name ?? selectedVehicleFilter.value);
      final lines = <String>[
        'Generated: ${Formatters.date(DateTime.now())}',
        'Vehicle Scope: $scopeName',
        '------------------------------------------------------------',
        'Total Distance: ${(usageAnalytics['effectiveDistance'] as num? ?? 0).toStringAsFixed(1)} ${AppFormatters.distanceUnit}',
        'Total Trips: ${usageAnalytics['tripCount'] ?? 0}',
        'Fuel Cost: ${Formatters.currency(usageAnalytics['fuelCost'] as num? ?? 0)}',
        'Maintenance Cost: ${Formatters.currency(usageAnalytics['maintCost'] as num? ?? 0)}',
        'Repair Cost: ${Formatters.currency(usageAnalytics['repairCost'] as num? ?? 0)}',
        'Total Ownership Cost: ${Formatters.currency(usageAnalytics['totalOwnershipCost'] as num? ?? 0)}',
        'Average $unit: ${economyFromMap(fuelEconomy).toStringAsFixed(2)}',
        '------------------------------------------------------------',
        'Vehicle Comparison:',
        ...vehicleComparison.map((v) =>
            '${v['vehicleName']}: Dist ${(v['effectiveDistance'] as num).toStringAsFixed(0)} ${AppFormatters.distanceUnit} | Cost ${Formatters.currency(v['totalOwnershipCost'] as num)} | $unit ${economyFromMap(v).toStringAsFixed(1)}'),
      ];
      return await ReportExportService.exportPdf(
        fileNamePrefix: 'vehicle_usage_report',
        title: 'Car Expense Tracker - Usage & Economy Report',
        lines: lines,
      );
    } catch (e) {
      AppFeedback.showError('Failed to export PDF: $e');
      return null;
    }
  }
}
