import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:usa_gas_price/controller/garage_controller.dart';
import 'package:usa_gas_price/model/garage_models.dart';
import 'package:usa_gas_price/services/fuel_and_mileage_calculator_service.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

/// Export & Tax Reports Tab: generates audit-ready PDF and CSV reports for business mileage & fuel logs.
/// Strictly zero dummy data, zero remote calls, 100% offline generation & native sharing.
class ExportReportsTab extends StatefulWidget {
  const ExportReportsTab({super.key});

  @override
  State<ExportReportsTab> createState() => _ExportReportsTabState();
}

class _ExportReportsTabState extends State<ExportReportsTab> {
  final GarageController controller = Get.find<GarageController>();

  bool _isExporting = false;
  String? _exportingLabel;

  final NumberFormat _currencyFormat =
      NumberFormat.simpleCurrency(decimalDigits: 2, locale: 'en_US');
  final NumberFormat _numFormat = NumberFormat('#,##0.0', 'en_US');

  Future<void> _handleExport(String label, Future<void> Function() action) async {
    setState(() {
      _isExporting = true;
      _exportingLabel = label;
    });

    try {
      await action();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '$label generated successfully.',
              style: AppTextStyles.body(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: AppColors.sage,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Export failed: $e',
              style: AppTextStyles.body(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: AppColors.brick,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
          _exportingLabel = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final vehicles = controller.vehicles;
      final selectedVehicleId = controller.filterVehicleId.value;
      final selectedYear = controller.selectedTaxYear.value;
      final rateConfig = controller.getRateConfigForYear(selectedYear);

      // Business Mileage stats for selected year/vehicle
      final summary = FuelAndMileageCalculatorService.calculateTaxYearSummary(
        taxYear: selectedYear,
        trips: controller.businessTrips,
        rateConfig: rateConfig,
        vehicleId: selectedVehicleId,
      );

      // Fuel Fill-up stats
      final fillUps = controller.filteredFillUps;
      final fuelStats =
          FuelAndMileageCalculatorService.calculateFuelStats(fillUps);

      // EV Charging stats
      final chargingLogs = controller.filteredChargingLogs;
      final evStats =
          FuelAndMileageCalculatorService.calculateEvStats(chargingLogs);

      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
              children: [
                // Filter Controls (Tax Year & Vehicle)
                _buildFilterControls(vehicles, selectedVehicleId, selectedYear),
                const SizedBox(height: 16),

                // Report 1: IRS Business Mileage Tax Report
                _buildBusinessMileageReportCard(summary, rateConfig, selectedYear),
                const SizedBox(height: 16),

                // Report 2: Fuel Economy & Fill-Up Log
                _buildFuelReportCard(fuelStats, fillUps.length),
                const SizedBox(height: 16),

                // Report 3: EV Charging Sessions (if EV logs exist)
                if (chargingLogs.isNotEmpty ||
                    vehicles.any((v) => v.isElectric || v.isHybrid)) ...[
                  _buildEvReportCard(evStats, chargingLogs.length),
                  const SizedBox(height: 16),
                ],

                // IRS Compliance & Privacy Notice
                _buildComplianceNotice(),
                const SizedBox(height: 40),
              ],
            ),

            if (_isExporting)
              Container(
                color: Colors.black45,
                alignment: Alignment.center,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(color: AppColors.ink),
                      const SizedBox(height: 16),
                      Text(
                        _exportingLabel ?? 'Generating Report...',
                        style: AppTextStyles.body(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Preparing offline file for sharing',
                        style: AppTextStyles.eyebrow(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  // --- FILTER CONTROLS ---
  Widget _buildFilterControls(
    List<VehicleProfile> vehicles,
    String? selectedVehicleId,
    int selectedYear,
  ) {
    final currentYear = DateTime.now().year;
    final availableYears = <int>{
      currentYear,
      currentYear - 1,
      currentYear - 2,
      selectedYear,
      ...controller.taxRates.map((r) => r.taxYear),
      ...controller.businessTrips.map((t) => t.dateTime.year),
    }.toList()
      ..sort((a, b) => b.compareTo(a));

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune_rounded, size: 16, color: AppColors.ink),
              const SizedBox(width: 6),
              Text(
                'EXPORT PARAMETERS',
                style: AppTextStyles.eyebrow(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // Tax Year Selector
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: selectedYear,
                      isExpanded: true,
                      icon: const Icon(Icons.arrow_drop_down,
                          color: AppColors.ink, size: 20),
                      items: availableYears.map((yr) {
                        return DropdownMenuItem<int>(
                          value: yr,
                          child: Text(
                            '$yr Tax Year',
                            style: AppTextStyles.body(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          controller.selectedTaxYear.value = val;
                        }
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Vehicle Filter Dropdown
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      value: selectedVehicleId,
                      isExpanded: true,
                      icon: const Icon(Icons.arrow_drop_down,
                          color: AppColors.ink, size: 20),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(
                            'All Vehicles',
                            style: AppTextStyles.body(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        ...vehicles.map((v) {
                          return DropdownMenuItem<String?>(
                            value: v.id,
                            child: Text(
                              v.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.body(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                          );
                        }),
                      ],
                      onChanged: (val) {
                        controller.filterVehicleId.value = val;
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- REPORT 1: BUSINESS MILEAGE REPORT ---
  Widget _buildBusinessMileageReportCard(
    TaxYearMileageSummary summary,
    TaxYearRateConfig? rateConfig,
    int selectedYear,
  ) {
    final hasTrips = summary.businessTripCount > 0 || summary.personalTripCount > 0;
    final hasRate = rateConfig != null && rateConfig.ratePerMile > 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.description_rounded,
                    size: 20, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'IRS Business Mileage Tax Report',
                      style: AppTextStyles.display(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      '$selectedYear Tax Year · Schedule C Audit Ready',
                      style: AppTextStyles.eyebrow(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Generates a contemporaneous mileage log with start/end odometers, business purpose, clients, locations, monthly totals, and estimated deduction calculations.',
            style: AppTextStyles.body(
              fontSize: 11,
              color: AppColors.textMuted,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),

          // Summary Stats Preview
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cream.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('BUSINESS MILES',
                          style: AppTextStyles.eyebrow(
                              fontSize: 9, color: AppColors.textMuted)),
                      const SizedBox(height: 2),
                      Text('${_numFormat.format(summary.totalBusinessMiles)} mi',
                          style: AppTextStyles.body(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TRIPS RECORDED',
                          style: AppTextStyles.eyebrow(
                              fontSize: 9, color: AppColors.textMuted)),
                      const SizedBox(height: 2),
                      Text('${summary.businessTripCount} trips',
                          style: AppTextStyles.body(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('EST. DEDUCTION',
                          style: AppTextStyles.eyebrow(
                              fontSize: 9, color: AppColors.textMuted)),
                      const SizedBox(height: 2),
                      Text(
                        hasRate && summary.totalEstimatedDeduction != null
                            ? _currencyFormat.format(summary.totalEstimatedDeduction)
                            : (hasRate ? '\$0.00' : 'Rate Unset'),
                        style: AppTextStyles.body(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: hasRate ? AppColors.sage : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Action Buttons: PDF and CSV
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: hasTrips
                      ? () => _handleExport('IRS Mileage PDF Report',
                          () => controller.exportBusinessMileagePdf())
                      : null,
                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
                  label: const Text('Export PDF'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: AppTextStyles.body(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: hasTrips
                      ? () => _handleExport('IRS Mileage CSV Spreadsheet',
                          () => controller.exportBusinessMileageCsv())
                      : null,
                  icon: const Icon(Icons.table_chart_rounded, size: 16),
                  label: const Text('Export CSV'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    side: const BorderSide(color: AppColors.line),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: AppTextStyles.body(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- REPORT 2: FUEL LOG REPORT ---
  Widget _buildFuelReportCard(FuelEconomyStats stats, int fillUpCount) {
    final hasData = fillUpCount > 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.brick,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.local_gas_station_rounded,
                    size: 20, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fuel Economy & Fill-Up Log',
                      style: AppTextStyles.display(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      'Complete Gasoline & Diesel History',
                      style: AppTextStyles.eyebrow(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Exports all recorded pump transactions, station names, gallons, price per gallon, and true calculated full-tank MPG intervals.',
            style: AppTextStyles.body(
              fontSize: 11,
              color: AppColors.textMuted,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),

          // Stats Preview
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cream.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('FILL-UPS',
                          style: AppTextStyles.eyebrow(
                              fontSize: 9, color: AppColors.textMuted)),
                      const SizedBox(height: 2),
                      Text('$fillUpCount records',
                          style: AppTextStyles.body(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TOTAL GALLONS',
                          style: AppTextStyles.eyebrow(
                              fontSize: 9, color: AppColors.textMuted)),
                      const SizedBox(height: 2),
                      Text('${_numFormat.format(stats.totalGallons)} gal',
                          style: AppTextStyles.body(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TOTAL SPEND',
                          style: AppTextStyles.eyebrow(
                              fontSize: 9, color: AppColors.textMuted)),
                      const SizedBox(height: 2),
                      Text(
                        _currencyFormat.format(stats.totalFuelCost),
                        style: AppTextStyles.body(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Action Buttons: PDF and CSV
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: hasData
                      ? () => _handleExport('Fuel History PDF Report',
                          () => controller.exportFuelFillUpPdf())
                      : null,
                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
                  label: const Text('Export PDF'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: AppTextStyles.body(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: hasData
                      ? () => _handleExport('Fuel History CSV Spreadsheet',
                          () => controller.exportFuelFillUpCsv())
                      : null,
                  icon: const Icon(Icons.table_chart_rounded, size: 16),
                  label: const Text('Export CSV'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    side: const BorderSide(color: AppColors.line),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: AppTextStyles.body(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- REPORT 3: EV CHARGING REPORT ---
  Widget _buildEvReportCard(EvChargingStats stats, int sessionCount) {
    final hasData = sessionCount > 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.sage,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.electric_bolt_rounded,
                    size: 20, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'EV Charging Sessions Log',
                      style: AppTextStyles.display(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      'Energy Added & Charging Cost Breakdown',
                      style: AppTextStyles.eyebrow(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Exports all EV charging records including kWh added, charging level, derived \$/kWh, and electricity expenses.',
            style: AppTextStyles.body(
              fontSize: 11,
              color: AppColors.textMuted,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),

          // Stats Preview
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cream.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SESSIONS',
                          style: AppTextStyles.eyebrow(
                              fontSize: 9, color: AppColors.textMuted)),
                      const SizedBox(height: 2),
                      Text('$sessionCount sessions',
                          style: AppTextStyles.body(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TOTAL ENERGY',
                          style: AppTextStyles.eyebrow(
                              fontSize: 9, color: AppColors.textMuted)),
                      const SizedBox(height: 2),
                      Text('${_numFormat.format(stats.totalKwhAdded)} kWh',
                          style: AppTextStyles.body(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TOTAL COST',
                          style: AppTextStyles.eyebrow(
                              fontSize: 9, color: AppColors.textMuted)),
                      const SizedBox(height: 2),
                      Text(
                        _currencyFormat.format(stats.totalChargingCost),
                        style: AppTextStyles.body(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // CSV Action Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: hasData
                  ? () => _handleExport('EV Sessions CSV Spreadsheet',
                      () => controller.exportEvChargingCsv())
                  : null,
              icon: const Icon(Icons.table_chart_rounded, size: 16),
              label: const Text('Export EV Sessions CSV'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ink,
                side: const BorderSide(color: AppColors.line),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: AppTextStyles.body(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- COMPLIANCE NOTICE ---
  Widget _buildComplianceNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cream.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lock_outline_rounded,
                  size: 16, color: AppColors.ink),
              const SizedBox(width: 8),
              Text(
                '100% OFFLINE & PRIVATE EXPORTS',
                style: AppTextStyles.eyebrow(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'All PDF and CSV files are generated entirely on your device with no remote servers or external data collection. Use the native share sheet to save files to your device, print, or email directly to your accountant.',
            style: AppTextStyles.body(
              fontSize: 11,
              color: AppColors.textMuted,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
