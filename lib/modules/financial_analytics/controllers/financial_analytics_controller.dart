import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/forecast_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/analytics_repository.dart';
import '../../../data/repositories/financial_analytics_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';
import '../../../data/services/report_export_service.dart';

class FinancialAnalyticsController extends GetxController {
  final FinancialAnalyticsRepository _repository = FinancialAnalyticsRepository();
  final AnalyticsRepository _analyticsRepo = AnalyticsRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();

  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;
  final RxMap<String, dynamic> ownershipCost = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> forecast = <String, dynamic>{}.obs;
  final Rx<VehicleForecastSettingsModel?> forecastSettings = Rx<VehicleForecastSettingsModel?>(null);
  final RxList<Map<String, dynamic>> vehicleComparison = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isExporting = false.obs;

  final RxString selectedVehicleFilter = 'all'.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    try {
      isLoading.value = true;
      final list = await _vehicleRepository.getAllVehicles();
      allVehicles.assignAll(list);
      activeVehicles.assignAll(list.where((v) => v.status == 'Active').toList());
      ownershipCost.assignAll(await _repository.getComprehensiveOwnershipCost(vehicleId: selectedVehicleFilter.value));
      final settings = await _repository.getForecastSettings(vehicleId: selectedVehicleFilter.value);
      forecastSettings.value = settings;
      forecast.assignAll(await _repository.computeForecast(vehicleId: selectedVehicleFilter.value, settings: settings));
      vehicleComparison.assignAll(await _analyticsRepo.getVehicleComparison());
    } catch (e) {
      AppFeedback.showError('Failed to load financials: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveForecastSettings(VehicleForecastSettingsModel settings) async {
    try {
      await _repository.saveForecastSettings(settings);
      forecastSettings.value = settings;
      forecast.assignAll(await _repository.computeForecast(vehicleId: selectedVehicleFilter.value, settings: settings));
      AppFeedback.showSuccess('Forecast recalculated with new settings', title: 'Updated');
    } catch (e) {
      AppFeedback.showError('Failed to update forecast settings: $e');
    }
  }

  void onVehicleFilterChanged(String val) {
    selectedVehicleFilter.value = val;
    loadAll();
  }

  Future<String?> exportReport({required String reportType, required String format}) async {
    if (isExporting.value) return null;
    try {
      isExporting.value = true;
      final vName = selectedVehicleFilter.value == 'all'
          ? 'All Vehicles'
          : (allVehicles.firstWhereOrNull((v) => v.id == selectedVehicleFilter.value)?.name ??
              activeVehicles.firstWhereOrNull((v) => v.id == selectedVehicleFilter.value)?.name ??
              selectedVehicleFilter.value);
      final slug = reportType.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_|_$'), '');
      final dataset = await _repository.getReportDataset(
        reportType: reportType,
        vehicleId: selectedVehicleFilter.value,
      );

      if (format == 'CSV') {
        final rows = <List<String>>[
          ...dataset.rows,
        ];
        return await ReportExportService.exportCsv(
          fileNamePrefix: slug.isNotEmpty ? slug : 'financial_statement',
          headers: dataset.headers,
          rows: rows,
        );
      }

      final lines = <String>[
        'Report: $reportType',
        'Vehicle Scope: $vName',
        'Generated: ${Formatters.date(DateTime.now())}',
        '------------------------------------------------------------',
        if (dataset.rows.isEmpty) 'No matching records found for the selected filter.',
        ...dataset.rows.map((r) => r.join(' | ')),
        '------------------------------------------------------------',
        'Forecast (${forecastSettings.value?.forecastMethod ?? 'Historical Average'}):',
        'Estimated Monthly Total: ${Formatters.currency(forecast['estMonthlyTotal'] as num? ?? 0)}',
        'Estimated Yearly Total: ${Formatters.currency(forecast['estYearlyTotal'] as num? ?? 0)}',
      ];
      return await ReportExportService.exportPdf(
        fileNamePrefix: slug.isNotEmpty ? slug : 'financial_statement',
        title: 'Car Expense Tracker - $reportType',
        lines: lines,
      );
    } catch (e) {
      AppFeedback.showError('Failed to export report: $e');
      return null;
    } finally {
      isExporting.value = false;
    }
  }
}
