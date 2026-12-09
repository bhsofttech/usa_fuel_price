import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/forecast_model.dart';
import '../controllers/financial_analytics_controller.dart';

class FinancialAnalyticsView extends StatefulWidget {
  const FinancialAnalyticsView({super.key});

  @override
  State<FinancialAnalyticsView> createState() => _FinancialAnalyticsViewState();
}

class _FinancialAnalyticsViewState extends State<FinancialAnalyticsView> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _showForecastSettingsDialog(FinancialAnalyticsController controller) async {
    final s = controller.forecastSettings.value;
    if (s == null) return;
    var method = s.forecastMethod;
    final monthsCtrl = TextEditingController(text: s.forecastMonths.toString());
    final distCtrl = TextEditingController(text: s.expectedMonthlyDistance.toStringAsFixed(0));
    final priceCtrl = TextEditingController(text: s.expectedFuelPrice.toStringAsFixed(2));
    final mpgCtrl = TextEditingController(text: s.expectedFuelMpg.toStringAsFixed(1));
    final maintCtrl = TextEditingController(text: s.expectedMonthlyMaintenance.toStringAsFixed(2));
    final otherCtrl = TextEditingController(text: s.expectedMonthlyOther.toStringAsFixed(2));
    String? errMsg;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Forecast Settings'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: method,
                  decoration: const InputDecoration(labelText: 'Forecasting Method'),
                  items: AppConstants.forecastMethods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                  onChanged: (v) {
                    if (v != null) setS(() => method = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: monthsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Forecast Horizon (Months)'),
                  onChanged: (_) {
                    if (errMsg != null) setS(() => errMsg = null);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: distCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: 'Expected Monthly Distance (${AppFormatters.distanceUnit})'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: 'Expected Fuel Price (${AppFormatters.currencySymbol})'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: mpgCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: 'Expected Fuel Economy (${AppFormatters.fuelEconomyUnit})'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: maintCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: 'Expected Monthly Maintenance (${AppFormatters.currencySymbol})'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: otherCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: 'Expected Monthly Other (${AppFormatters.currencySymbol})'),
                ),
                if (errMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(errMsg!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final m = int.tryParse(monthsCtrl.text.trim());
                if (m == null || m <= 0 || m > 120) {
                  setS(() => errMsg = 'Forecast horizon must be between 1 and 120 months.');
                  return;
                }
                final updated = VehicleForecastSettingsModel(
                  id: s.id,
                  vehicleId: s.vehicleId,
                  forecastMonths: m,
                  expectedMonthlyDistance: double.tryParse(distCtrl.text.trim()) ?? 1000.0,
                  expectedFuelPrice: double.tryParse(priceCtrl.text.trim()) ?? 3.50,
                  expectedFuelMpg: double.tryParse(mpgCtrl.text.trim()) ?? 25.0,
                  expectedMonthlyMaintenance: double.tryParse(maintCtrl.text.trim()) ?? 50.0,
                  expectedMonthlyOther: double.tryParse(otherCtrl.text.trim()) ?? 0.0,
                  forecastMethod: method,
                  updatedAt: DateTime.now().toIso8601String(),
                );
                await controller.saveForecastSettings(updated);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Recalculate'),
            ),
          ],
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      monthsCtrl.dispose();
      distCtrl.dispose();
      priceCtrl.dispose();
      mpgCtrl.dispose();
      maintCtrl.dispose();
      otherCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FinancialAnalyticsController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Financials, Forecast & Reports'),
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [
            Tab(text: 'Ownership Cost'),
            Tab(text: 'Forecasting'),
            Tab(text: 'Reports'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Obx(() {
              final vehicles = controller.activeVehicles;
              final currentValue = vehicles.any((v) => v.id == controller.selectedVehicleFilter.value)
                  ? controller.selectedVehicleFilter.value
                  : 'all';
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Vehicle Scope',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.adaptiveTextSecondary(context),
                    ),
                  ),
                  CompactDropdownPill<String>(
                    value: currentValue,
                    items: [
                      const DropdownMenuItem(value: 'all', child: Text('All Vehicles')),
                      ...vehicles.map(
                        (v) => DropdownMenuItem(
                          value: v.id,
                          child: Text(v.name, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) controller.onVehicleFilterChanged(val);
                    },
                  ),
                ],
              );
            }),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final oc = controller.ownershipCost;
              final fc = controller.forecast;
              final horizonMonths = controller.forecastSettings.value?.forecastMonths ?? 12;

              return TabBarView(
                controller: _tabCtrl,
                children: [
                  // Tab 1: Comprehensive Ownership Cost
                  ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    children: [
                      HeroBannerCard(
                        title: 'Total Ownership Cost',
                        subtitle: 'Purchase price + lifetime operating & financing cost',
                        primaryValue: Formatters.currency(oc['totalOwnershipCost'] as num? ?? 0),
                        primaryLabel: 'Cost / ${AppFormatters.distanceUnit}: ${Formatters.currency(oc['costPerDistance'] as num? ?? 0)}',
                        icon: Icons.account_balance_wallet_rounded,
                        gradientColors: const [AppColors.accent, AppColors.accentIndigo],
                        stats: [
                          SummaryStatItem(
                            label: 'Purchase Price',
                            value: Formatters.currency(oc['purchasePrice'] as num? ?? 0),
                          ),
                          SummaryStatItem(
                            label: 'Operating Cost',
                            value: Formatters.currency(oc['operatingCost'] as num? ?? 0),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      DetailSectionCard(
                        title: 'Ownership Cost Breakdown',
                        icon: Icons.receipt_long_rounded,
                        iconColor: AppColors.accent,
                        children: [
                          DetailKeyValueRow(
                            label: 'Vehicle Purchase Price',
                            value: Formatters.currency(oc['purchasePrice'] as num? ?? 0),
                            showDivider: true,
                          ),
                          DetailKeyValueRow(label: 'Fuel Expenses', value: Formatters.currency(oc['fuelTotal'] as num? ?? 0), showDivider: true),
                          DetailKeyValueRow(label: 'Maintenance Expenses', value: Formatters.currency(oc['maintTotal'] as num? ?? 0), showDivider: true),
                          DetailKeyValueRow(label: 'Repair Expenses', value: Formatters.currency(oc['repairTotal'] as num? ?? 0), showDivider: true),
                          DetailKeyValueRow(label: 'Insurance Premiums', value: Formatters.currency(oc['insuranceTotal'] as num? ?? 0), showDivider: true),
                          DetailKeyValueRow(label: 'Registration Expenses', value: Formatters.currency(oc['registrationTotal'] as num? ?? 0), showDivider: true),
                          DetailKeyValueRow(label: 'Inspections', value: Formatters.currency(oc['inspectionTotal'] as num? ?? 0), showDivider: true),
                          DetailKeyValueRow(
                            label: 'Parking & Tolls',
                            value: Formatters.currency((oc['parkingTotal'] as num? ?? 0) + (oc['tollTotal'] as num? ?? 0)),
                            showDivider: true,
                          ),
                          DetailKeyValueRow(label: 'Parts & Accessories', value: Formatters.currency(oc['partsAccTotal'] as num? ?? 0), showDivider: true),
                          DetailKeyValueRow(
                            label: 'Loan Interest & Fees',
                            value: Formatters.currency((oc['loanInterest'] as num? ?? 0) + (oc['loanFees'] as num? ?? 0)),
                            showDivider: true,
                          ),
                          if ((oc['leasePaymentsTotal'] as num? ?? 0) > 0)
                            DetailKeyValueRow(
                              label: 'Lease Payments',
                              value: Formatters.currency(oc['leasePaymentsTotal'] as num? ?? 0),
                              showDivider: true,
                            ),
                          DetailKeyValueRow(
                            label: 'Total Operating Cost',
                            value: Formatters.currency(oc['operatingCost'] as num? ?? 0),
                            boldValue: true,
                            showDivider: true,
                          ),
                          DetailKeyValueRow(
                            label: 'Total Ownership Cost',
                            value: Formatters.currency(oc['totalOwnershipCost'] as num? ?? 0),
                            boldValue: true,
                            valueColor: AppColors.accent,
                            showDivider: true,
                          ),
                          DetailKeyValueRow(
                            label: 'Cost per ${AppFormatters.distanceUnit}',
                            value: Formatters.currency(oc['costPerDistance'] as num? ?? 0),
                            boldValue: true,
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Tab 2: Maintenance & Expense Forecasting
                  ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    children: [
                      HeroBannerCard(
                        title: 'Estimated Monthly Run-Rate',
                        subtitle: controller.forecastSettings.value?.forecastMethod ?? 'Historical Average',
                        primaryValue: Formatters.currency(fc['estMonthlyTotal'] as num? ?? 0),
                        primaryLabel: 'Est. Yearly Total: ${Formatters.currency(fc['estYearlyTotal'] as num? ?? 0)}',
                        icon: Icons.auto_graph_rounded,
                        gradientColors: const [AppColors.accentIndigo, AppColors.accent],
                        stats: [
                          SummaryStatItem(
                            label: 'Monthly Fuel',
                            value: Formatters.currency(fc['estMonthlyFuel'] as num? ?? 0),
                          ),
                          SummaryStatItem(
                            label: '$horizonMonths-Mo Est.',
                            value: Formatters.currency(fc['estPeriodTotal'] as num? ?? 0),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      DetailSectionCard(
                        title: 'Maintenance Forecast (Estimated)',
                        icon: Icons.build_circle_outlined,
                        iconColor: AppColors.maintenance,
                        trailing: TextButton.icon(
                          onPressed: () => _showForecastSettingsDialog(controller),
                          icon: const Icon(Icons.tune_rounded, size: 16),
                          label: const Text('Settings'),
                        ),
                        children: [
                          if (fc['hasEnoughMaintData'] != true)
                            Text(
                              'Insufficient maintenance history (need at least 2 service records to estimate intervals).',
                              style: TextStyle(fontSize: 12.5, color: AppColors.adaptiveTextSecondary(context)),
                            )
                          else ...[
                            DetailKeyValueRow(
                              label: 'Avg Interval (Days)',
                              value: '${(fc['avgIntervalDays'] as num).toStringAsFixed(0)} days',
                              showDivider: true,
                            ),
                            DetailKeyValueRow(
                              label: 'Avg Interval (${AppFormatters.distanceUnit})',
                              value: '${(fc['avgIntervalOdo'] as num).toStringAsFixed(0)} ${AppFormatters.distanceUnit}',
                              showDivider: true,
                            ),
                            DetailKeyValueRow(
                              label: 'Est. Next Service Date',
                              value: Formatters.dateFromString(fc['estNextMaintDate'] as String?),
                              boldValue: true,
                              showDivider: true,
                            ),
                            DetailKeyValueRow(
                              label: 'Est. Next Odometer',
                              value: '${(fc['estNextMaintOdo'] as num? ?? 0).toStringAsFixed(0)} ${AppFormatters.distanceUnit}',
                              boldValue: true,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 14),
                      DetailSectionCard(
                        title: 'Expense Forecast Breakdown',
                        icon: Icons.insights_outlined,
                        iconColor: AppColors.accentIndigo,
                        children: [
                          DetailKeyValueRow(label: 'Est. Monthly Fuel', value: Formatters.currency(fc['estMonthlyFuel'] as num? ?? 0), showDivider: true),
                          DetailKeyValueRow(label: 'Est. Monthly Maintenance', value: Formatters.currency(fc['estMonthlyMaint'] as num? ?? 0), showDivider: true),
                          DetailKeyValueRow(label: 'Est. Monthly Repairs', value: Formatters.currency(fc['estMonthlyRepair'] as num? ?? 0), showDivider: true),
                          DetailKeyValueRow(label: 'Est. Monthly Insurance', value: Formatters.currency(fc['estMonthlyInsurance'] as num? ?? 0), showDivider: true),
                          DetailKeyValueRow(
                            label: 'Est. Monthly Total',
                            value: Formatters.currency(fc['estMonthlyTotal'] as num? ?? 0),
                            boldValue: true,
                            showDivider: true,
                          ),
                          DetailKeyValueRow(
                            label: 'Est. Yearly Total',
                            value: Formatters.currency(fc['estYearlyTotal'] as num? ?? 0),
                            valueColor: AppColors.accent,
                            boldValue: true,
                            showDivider: horizonMonths != 12,
                          ),
                          if (horizonMonths != 12)
                            DetailKeyValueRow(
                              label: 'Est. $horizonMonths-Month Total',
                              value: Formatters.currency(fc['estPeriodTotal'] as num? ?? 0),
                              boldValue: true,
                            ),
                        ],
                      ),
                    ],
                  ),

                  // Tab 3: Advanced Reports & Financial Statements
                  ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    children: [
                      for (final title in [
                        'Vehicle Ownership Cost Statement',
                        'Monthly & Yearly Expense Report',
                        'Fuel Economy & Mileage Report',
                        'Maintenance & Repair Report',
                        'Insurance, Registration & Loan Summary',
                        'Trip & Parking Expense Report',
                      ])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: CustomCard(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.accent.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: const Icon(Icons.insert_chart_outlined_rounded, color: AppColors.accent, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton(
                                  onPressed: controller.isExporting.value
                                      ? null
                                      : () async {
                                          final path = await controller.exportReport(reportType: title, format: 'CSV');
                                          if (path != null) {
                                            Clipboard.setData(ClipboardData(text: path));
                                            AppFeedback.showSuccess('Path copied to clipboard:\n$path', title: 'CSV Exported');
                                          }
                                        },
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text('CSV', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                ),
                                const SizedBox(width: 6),
                                FilledButton.tonal(
                                  onPressed: controller.isExporting.value
                                      ? null
                                      : () async {
                                          final path = await controller.exportReport(reportType: title, format: 'PDF');
                                          if (path != null) {
                                            Clipboard.setData(ClipboardData(text: path));
                                            AppFeedback.showSuccess('Path copied to clipboard:\n$path', title: 'PDF Exported');
                                          }
                                        },
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text('PDF', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
