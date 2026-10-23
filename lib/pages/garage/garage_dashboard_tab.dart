import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:usa_gas_price/controller/garage_controller.dart';
import 'package:usa_gas_price/model/garage_models.dart';
import 'package:usa_gas_price/pages/garage/modals/add_edit_business_trip_modal.dart';
import 'package:usa_gas_price/pages/garage/modals/add_edit_charging_modal.dart';
import 'package:usa_gas_price/pages/garage/modals/add_edit_fill_up_modal.dart';
import 'package:usa_gas_price/pages/garage/modals/add_edit_vehicle_modal.dart';
import 'package:usa_gas_price/services/fuel_and_mileage_calculator_service.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

/// Comprehensive Analytics Dashboard for Fuel Economy, Business Mileage, and Multi-Vehicle Fleet.
/// Displays spending trends, MPG curves, tax deduction metrics, and fleet comparisons.
/// Strictly zero dummy data, zero prefilled values, 100% offline.
class GarageDashboardTab extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const GarageDashboardTab({super.key, this.onSwitchTab});

  @override
  State<GarageDashboardTab> createState() => _GarageDashboardTabState();
}

class _GarageDashboardTabState extends State<GarageDashboardTab> {
  final GarageController controller = Get.find<GarageController>();

  final NumberFormat _currencyFormat =
      NumberFormat.simpleCurrency(decimalDigits: 2, locale: 'en_US');
  final NumberFormat _numFormat = NumberFormat('#,##0.0', 'en_US');
  final NumberFormat _intFormat = NumberFormat('#,##0', 'en_US');

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final vehicles = controller.vehicles;
      final fillUps = controller.fillUps;
      final chargingLogs = controller.chargingLogs;
      final businessTrips = controller.businessTrips;
      final taxYear = controller.selectedTaxYear.value;
      final rateConfig = controller.getRateConfigForYear(taxYear);

      // Aggregate Fleet Metrics
      final activeCount = vehicles.where((v) => !v.isArchived).length;
      final totalFuelSpend = fillUps.fold<double>(0.0, (sum, f) => sum + f.totalCost);
      final totalChargingSpend =
          chargingLogs.fold<double>(0.0, (sum, c) => sum + c.totalCost);
      final totalEnergySpend = totalFuelSpend + totalChargingSpend;

      final summary = FuelAndMileageCalculatorService.calculateTaxYearSummary(
        taxYear: taxYear,
        trips: businessTrips,
        rateConfig: rateConfig,
      );

      final totalTrackedMiles = fillUps.fold<double>(
              0.0, (sum, f) => sum + (f.distanceSincePrevious ?? 0.0)) +
          chargingLogs.fold<double>(
              0.0, (sum, c) => sum + (c.distanceSincePrevious ?? 0.0));

      final hasData = vehicles.isNotEmpty ||
          fillUps.isNotEmpty ||
          chargingLogs.isNotEmpty ||
          businessTrips.isNotEmpty;

      return Scaffold(
        backgroundColor: Colors.transparent,
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
          children: [
            // Fleet Overview Banner Card
            _buildFleetHeroCard(
              vehicleCount: vehicles.length,
              activeCount: activeCount,
              totalSpend: totalEnergySpend,
              totalMiles: totalTrackedMiles,
              taxYear: taxYear,
              totalDeduction: summary.totalEstimatedDeduction,
              hasRate: rateConfig != null && rateConfig.ratePerMile > 0,
            ),
            const SizedBox(height: 14),

            // Quick Action Shortcuts Bar
            _buildQuickActionsBar(vehicles),
            const SizedBox(height: 18),

            if (!hasData) ...[
              _buildEmptyFleetPrompt(),
              const SizedBox(height: 80),
            ] else ...[
              // Chart 1: Monthly Fuel & Energy Spending (Bar Chart)
              _buildMonthlySpendChart(fillUps, chargingLogs),
              const SizedBox(height: 16),

              // Chart 2: MPG Trend Line Chart
              _buildMpgTrendChart(fillUps),
              const SizedBox(height: 16),

              // Chart 3: Monthly Business Mileage Bar Chart
              _buildBusinessMileageChart(summary),
              const SizedBox(height: 16),

              // Vehicle Fleet Comparison Table
              _buildFleetComparisonSection(vehicles, fillUps, chargingLogs, businessTrips),
              const SizedBox(height: 80),
            ],
          ],
        ),
      );
    });
  }

  // --- HERO OVERVIEW CARD ---
  Widget _buildFleetHeroCard({
    required int vehicleCount,
    required int activeCount,
    required double totalSpend,
    required double totalMiles,
    required int taxYear,
    required double? totalDeduction,
    required bool hasRate,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'FLEET & EXPENSE OVERVIEW',
                style: AppTextStyles.eyebrow(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textOnInkMuted,
                  letterSpacing: 0.8,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.inkSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$activeCount Active / $vehicleCount Total',
                  style: AppTextStyles.eyebrow(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textOnInkSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                _currencyFormat.format(totalSpend),
                style: AppTextStyles.display(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'total energy spend',
                style: AppTextStyles.body(
                  fontSize: 12,
                  color: AppColors.textOnInkSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildHeroStatTile(
                  label: 'TRACKED MILES',
                  value: '${_intFormat.format(totalMiles)} mi',
                  color: Colors.white,
                ),
              ),
              Container(width: 1, height: 32, color: Colors.white24),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: _buildHeroStatTile(
                    label: '$taxYear TAX DEDUCTION',
                    value: hasRate && totalDeduction != null
                        ? _currencyFormat.format(totalDeduction)
                        : (hasRate ? '\$0.00' : 'Rate Unset'),
                    color: AppColors.navSelected,
                  ),
                ),
              ),
              Container(width: 1, height: 32, color: Colors.white24),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: _buildHeroStatTile(
                    label: 'VEHICLES',
                    value: '$vehicleCount',
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroStatTile({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.eyebrow(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: AppColors.textOnInkMuted,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: AppTextStyles.body(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  // --- QUICK ACTIONS BAR ---
  Widget _buildQuickActionsBar(List<VehicleProfile> vehicles) {
    final hasEv = vehicles.any((v) => v.isElectric || v.isHybrid);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildActionButton(
            icon: Icons.local_gas_station_rounded,
            label: '+ Fill-Up',
            color: AppColors.ink,
            textColor: Colors.white,
            onTap: () => AddEditFillUpModal.show(context),
          ),
          if (hasEv) ...[
            const SizedBox(width: 8),
            _buildActionButton(
              icon: Icons.electric_bolt_rounded,
              label: '+ EV Charge',
              color: AppColors.sage,
              textColor: Colors.white,
              onTap: () => AddEditChargingModal.show(context),
            ),
          ],
          const SizedBox(width: 8),
          _buildActionButton(
            icon: Icons.add_road_rounded,
            label: '+ Log Trip',
            color: AppColors.card,
            textColor: AppColors.ink,
            borderColor: AppColors.line,
            onTap: () => AddEditBusinessTripModal.show(context),
          ),
          const SizedBox(width: 8),
          _buildActionButton(
            icon: Icons.directions_car_rounded,
            label: '+ Add Vehicle',
            color: AppColors.card,
            textColor: AppColors.ink,
            borderColor: AppColors.line,
            onTap: () => AddEditVehicleModal.show(context),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required Color textColor,
    Color? borderColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor ?? color),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: textColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.body(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- EMPTY FLEET PROMPT ---
  Widget _buildEmptyFleetPrompt() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.cream,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.analytics_outlined,
              size: 40,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Garage Analytics Empty',
            style: AppTextStyles.display(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No vehicles, fill-ups, or business trips have been logged yet. Add your first vehicle or record a fill-up to view interactive MPG curves and spending analytics.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body(
              fontSize: 12,
              color: AppColors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () => AddEditVehicleModal.show(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Add First Vehicle'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              textStyle: AppTextStyles.body(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- CHART 1: MONTHLY FUEL SPENDING ---
  Widget _buildMonthlySpendChart(
      List<FuelFillUpModel> fillUps, List<EvChargingLogModel> charging) {
    final now = DateTime.now();
    // Build last 6 months data points
    final List<DateTime> months = [];
    for (int i = 5; i >= 0; i--) {
      months.add(DateTime(now.year, now.month - i, 1));
    }

    final monthLabels = months.map((m) => DateFormat('MMM').format(m)).toList();
    final gasSpend = List<double>.filled(6, 0.0);
    final evSpend = List<double>.filled(6, 0.0);

    for (final f in fillUps) {
      for (int i = 0; i < 6; i++) {
        final targetMonth = months[i];
        if (f.dateTime.year == targetMonth.year &&
            f.dateTime.month == targetMonth.month) {
          gasSpend[i] += f.totalCost;
        }
      }
    }

    for (final c in charging) {
      for (int i = 0; i < 6; i++) {
        final targetMonth = months[i];
        if (c.dateTime.year == targetMonth.year &&
            c.dateTime.month == targetMonth.month) {
          evSpend[i] += c.totalCost;
        }
      }
    }

    double maxSpend = 0.0;
    for (int i = 0; i < 6; i++) {
      final totalMonth = gasSpend[i] + evSpend[i];
      if (totalMonth > maxSpend) maxSpend = totalMonth;
    }
    if (maxSpend == 0.0) maxSpend = 100.0;
    final chartMaxY = (maxSpend * 1.25).ceilToDouble();

    final hasAnySpend = gasSpend.any((v) => v > 0) || evSpend.any((v) => v > 0);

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Fuel & Energy Spending',
                style: AppTextStyles.display(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              Text(
                'Past 6 Months',
                style: AppTextStyles.eyebrow(
                  fontSize: 10,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Actual dollar amounts spent on fuel and charging sessions.',
            style: AppTextStyles.body(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          if (!hasAnySpend)
            Container(
              height: 140,
              alignment: Alignment.center,
              child: Text(
                'No fuel or charging expenses recorded in the past 6 months.',
                style: AppTextStyles.body(fontSize: 11, color: AppColors.textMuted),
              ),
            )
          else
            SizedBox(
              height: 170,
              child: BarChart(
                BarChartData(
                  maxY: chartMaxY,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (val) => FlLine(
                      color: AppColors.line.withValues(alpha: 0.5),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 42,
                        getTitlesWidget: (val, meta) {
                          if (val == 0) return const SizedBox();
                          return Text(
                            '\$${val.toInt()}',
                            style: const TextStyle(
                                fontSize: 9, color: AppColors.textMuted),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (val, meta) {
                          final idx = val.toInt();
                          if (idx >= 0 && idx < monthLabels.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                monthLabels[idx],
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(6, (idx) {
                    final total = gasSpend[idx] + evSpend[idx];
                    return BarChartGroupData(
                      x: idx,
                      barRods: [
                        BarChartRodData(
                          toY: total,
                          color: AppColors.ink,
                          width: 18,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4)),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- CHART 2: MPG TREND LINE CHART ---
  Widget _buildMpgTrendChart(List<FuelFillUpModel> fillUps) {
    // Collect fill-ups that have valid calculated MPG
    final validMpgFillUps = fillUps.where((f) => f.calculatedMpg != null).toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

    final hasPoints = validMpgFillUps.length >= 2;

    double maxMpg = 0.0;
    double minMpg = 999.0;
    for (final f in validMpgFillUps) {
      final mpg = f.calculatedMpg!;
      if (mpg > maxMpg) maxMpg = mpg;
      if (mpg < minMpg) minMpg = mpg;
    }
    if (!hasPoints) {
      maxMpg = 40.0;
      minMpg = 10.0;
    }

    final chartMaxY = (maxMpg * 1.2).ceilToDouble();
    final chartMinY = (minMpg * 0.8).floorToDouble().clamp(0.0, 999.0);

    final spots = <FlSpot>[];
    for (int i = 0; i < validMpgFillUps.length; i++) {
      spots.add(FlSpot(i.toDouble(), validMpgFillUps[i].calculatedMpg!));
    }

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Fuel Economy (MPG) Trend',
                style: AppTextStyles.display(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              if (hasPoints)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.correctBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${validMpgFillUps.length} Intervals',
                    style: AppTextStyles.eyebrow(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.sage,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'True full-tank MPG calculated across consecutive fill-ups.',
            style: AppTextStyles.body(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          if (!hasPoints)
            Container(
              height: 130,
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.show_chart_rounded,
                      size: 28, color: AppColors.line),
                  const SizedBox(height: 6),
                  Text(
                    'Requires at least 2 consecutive full-tank fill-ups to plot MPG trend.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body(
                        fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              height: 170,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: (validMpgFillUps.length - 1).toDouble(),
                  minY: chartMinY,
                  maxY: chartMaxY,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (val) => FlLine(
                      color: AppColors.line.withValues(alpha: 0.5),
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 38,
                        getTitlesWidget: (val, meta) {
                          if (val == chartMinY) return const SizedBox();
                          return Text(
                            '${val.toInt()} mpg',
                            style: const TextStyle(
                                fontSize: 9, color: AppColors.textMuted),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (val, meta) {
                          final idx = val.toInt();
                          if (idx >= 0 && idx < validMpgFillUps.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                DateFormat('MM/dd')
                                    .format(validMpgFillUps[idx].dateTime),
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      curveSmoothness: 0.3,
                      color: AppColors.sage,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 4,
                            color: Colors.white,
                            strokeWidth: 2,
                            strokeColor: AppColors.sage,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppColors.sage.withValues(alpha: 0.12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- CHART 3: MONTHLY BUSINESS MILEAGE CHART ---
  Widget _buildBusinessMileageChart(TaxYearMileageSummary summary) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];

    double maxMiles = 0.0;
    for (int m = 1; m <= 12; m++) {
      final miles = summary.businessMilesByMonth[m] ?? 0.0;
      if (miles > maxMiles) maxMiles = miles;
    }
    if (maxMiles == 0.0) maxMiles = 100.0;
    final chartMaxY = (maxMiles * 1.25).ceilToDouble();

    final hasMiles = summary.totalBusinessMiles > 0;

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Business Mileage (${summary.taxYear})',
                style: AppTextStyles.display(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              Text(
                '${_numFormat.format(summary.totalBusinessMiles)} mi total',
                style: AppTextStyles.eyebrow(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Monthly distribution of deductible business miles.',
            style: AppTextStyles.body(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          if (!hasMiles)
            Container(
              height: 130,
              alignment: Alignment.center,
              child: Text(
                'No business miles logged for the ${summary.taxYear} tax year.',
                style: AppTextStyles.body(fontSize: 11, color: AppColors.textMuted),
              ),
            )
          else
            SizedBox(
              height: 160,
              child: BarChart(
                BarChartData(
                  maxY: chartMaxY,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (val) => FlLine(
                      color: AppColors.line.withValues(alpha: 0.5),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 38,
                        getTitlesWidget: (val, meta) {
                          if (val == 0) return const SizedBox();
                          return Text(
                            '${val.toInt()}m',
                            style: const TextStyle(
                                fontSize: 9, color: AppColors.textMuted),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (val, meta) {
                          final idx = val.toInt();
                          if (idx >= 0 && idx < 12) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                months[idx],
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: AppColors.ink,
                                ),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(12, (idx) {
                    final monthNum = idx + 1;
                    final mVal = summary.businessMilesByMonth[monthNum] ?? 0.0;
                    return BarChartGroupData(
                      x: idx,
                      barRods: [
                        BarChartRodData(
                          toY: mVal,
                          color: AppColors.brick,
                          width: 14,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(3)),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- FLEET VEHICLE COMPARISON ---
  Widget _buildFleetComparisonSection(
    List<VehicleProfile> vehicles,
    List<FuelFillUpModel> fillUps,
    List<EvChargingLogModel> charging,
    List<BusinessTripModel> trips,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Vehicle Fleet Comparison',
          style: AppTextStyles.display(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        ...vehicles.map((v) {
          final vFillUps = fillUps.where((f) => f.vehicleId == v.id).toList();
          final vCharging = charging.where((c) => c.vehicleId == v.id).toList();
          final vTrips = trips.where((t) => t.vehicleId == v.id).toList();

          final fuelStats =
              FuelAndMileageCalculatorService.calculateFuelStats(vFillUps);
          final evStats =
              FuelAndMileageCalculatorService.calculateEvStats(vCharging);

          final totalCost = fuelStats.totalFuelCost + evStats.totalChargingCost;
          final totalBizMiles = vTrips.fold<double>(
              0.0,
              (sum, t) =>
                  t.category == MileageCategory.business
                      ? sum + t.businessMiles
                      : sum);

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          v.isElectric
                              ? Icons.electric_bolt_rounded
                              : Icons.directions_car_rounded,
                          size: 16,
                          color: v.isElectric ? AppColors.sage : AppColors.ink,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          v.displayName,
                          style: AppTextStyles.body(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: v.isArchived
                            ? AppColors.cream
                            : AppColors.correctBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        v.isArchived ? 'ARCHIVED' : 'ACTIVE',
                        style: AppTextStyles.eyebrow(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: v.isArchived
                              ? AppColors.textMuted
                              : AppColors.sage,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(color: AppColors.line, height: 1),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildComparisonTile(
                        label: 'TOTAL EXPENSE',
                        value: _currencyFormat.format(totalCost),
                      ),
                    ),
                    Expanded(
                      child: _buildComparisonTile(
                        label: v.isElectric ? 'AVG EFFICIENCY' : 'AVG MPG',
                        value: v.isElectric
                            ? (evStats.averageKwhPer100Miles != null
                                ? '${_numFormat.format(evStats.averageKwhPer100Miles)} kWh/100m'
                                : '--')
                            : (fuelStats.averageMpg != null
                                ? '${_numFormat.format(fuelStats.averageMpg)} mpg'
                                : '--'),
                      ),
                    ),
                    Expanded(
                      child: _buildComparisonTile(
                        label: 'BIZ MILES',
                        value: '${_numFormat.format(totalBizMiles)} mi',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildComparisonTile({
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.eyebrow(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.body(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}
