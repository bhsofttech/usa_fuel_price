import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../controllers/analytics_controller.dart';

class AnalyticsHubView extends StatefulWidget {
  const AnalyticsHubView({super.key});

  @override
  State<AnalyticsHubView> createState() => _AnalyticsHubViewState();
}

class _AnalyticsHubViewState extends State<AnalyticsHubView> with SingleTickerProviderStateMixin {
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

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AnalyticsController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mileage, Fuel & Usage'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: PopupMenuButton<String>(
              tooltip: 'Export Report',
              onSelected: (type) async {
                final path = type == 'csv' ? await controller.exportUsageCsv() : await controller.exportUsagePdf();
                if (path != null) {
                  AppFeedback.showSuccess('Report saved locally to:\n$path', title: 'Report Exported');
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'csv', child: Text('Export CSV Report')),
                PopupMenuItem(value: 'pdf', child: Text('Export PDF Report')),
              ],
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.adaptiveSurface(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
                ),
                child: const Icon(Icons.download_rounded, size: 20),
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [
            Tab(text: 'Fuel Economy'),
            Tab(text: 'Usage & Cost'),
            Tab(text: 'Comparison'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Obx(() {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CompactDropdownPill<String>(
                    value: controller.selectedUnit.value,
                    prefixIcon: Icons.speed_rounded,
                    items: const [
                      DropdownMenuItem(value: 'MPG', child: Text('MPG (US)')),
                      DropdownMenuItem(value: 'KM/L', child: Text('KM/L')),
                      DropdownMenuItem(value: 'L/100KM', child: Text('L/100 KM')),
                    ],
                    onChanged: (v) {
                      if (v != null) controller.onUnitChanged(v);
                    },
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: CompactDropdownPill<String>(
                      value: controller.activeVehicles.any((v) => v.id == controller.selectedVehicleFilter.value)
                          ? controller.selectedVehicleFilter.value
                          : 'all',
                      items: [
                        const DropdownMenuItem(value: 'all', child: Text('All Cars')),
                        ...controller.activeVehicles.map(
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
              final fe = controller.fuelEconomy;
              final ua = controller.usageAnalytics;

              final unit = controller.selectedUnit.value;
              final segs = _segmentsForUnit(unit, fe);

              return TabBarView(
                controller: _tabCtrl,
                children: [
                  // Tab 1: Fuel Economy
                  (fe['recordCount'] as int? ?? 0) == 0
                      ? const EmptyStateWidget(
                          icon: Icons.local_gas_station_outlined,
                          title: 'No Fuel Data Yet',
                          message: 'Log full-tank fill-ups to calculate fuel economy trends and efficiency metrics.',
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                          children: [
                            HeroBannerCard(
                              title: 'Average Economy',
                              subtitle: '${fe['fullSegmentCount'] ?? 0} full-tank segments tracked',
                              primaryValue: '${_formatEconomy(unit, fe)} $unit',
                              primaryLabel: 'Fuel Cost / ${AppFormatters.distanceUnit}: ${Formatters.currency(fe['fuelCostPerDistance'] as num? ?? 0)}',
                              icon: Icons.local_gas_station_rounded,
                              gradientColors: const [AppColors.fuel, AppColors.accent],
                              stats: [
                                SummaryStatItem(label: 'Best', value: '${_bestForUnit(unit, fe)} $unit'),
                                SummaryStatItem(label: 'Lowest', value: '${_lowestForUnit(unit, fe)} $unit'),
                                SummaryStatItem(
                                  label: 'Fuel Spend',
                                  value: Formatters.currency(fe['totalFuelCost'] as num? ?? 0),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            DetailSectionCard(
                              title: 'Fuel Economy Summary (Full-to-Full)',
                              icon: Icons.analytics_outlined,
                              iconColor: AppColors.fuel,
                              children: [
                                DetailKeyValueRow(label: 'Average ($unit)', value: _formatEconomy(unit, fe), boldValue: true, showDivider: true),
                                DetailKeyValueRow(label: 'Best ($unit)', value: _bestForUnit(unit, fe), valueColor: AppColors.success, showDivider: true),
                                DetailKeyValueRow(label: 'Lowest ($unit)', value: _lowestForUnit(unit, fe), showDivider: true),
                                DetailKeyValueRow(label: 'Full-Tank Segments', value: '${fe['fullSegmentCount'] ?? 0}', showDivider: true),
                                DetailKeyValueRow(
                                  label: 'Total Fuel Purchased',
                                  value: '${(fe['totalFuelQty'] as num? ?? 0).toStringAsFixed(2)} ${AppFormatters.shortFuelUnit()}',
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Total Fuel Cost',
                                  value: Formatters.currency(fe['totalFuelCost'] as num? ?? 0),
                                  boldValue: true,
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Average Fuel Price',
                                  value: Formatters.currency(fe['avgPrice'] as num? ?? 0),
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Fuel Cost / ${AppFormatters.distanceUnit}',
                                  value: Formatters.currency(fe['fuelCostPerDistance'] as num? ?? 0),
                                  showDivider: (fe['evSegmentCount'] as int? ?? 0) > 0,
                                ),
                                if ((fe['evSegmentCount'] as int? ?? 0) > 0)
                                  DetailKeyValueRow(
                                    label: 'EV Efficiency (Avg mi/kWh)',
                                    value: '${(fe['evAvgMiPerKwh'] as num? ?? 0).toStringAsFixed(2)} mi/kWh',
                                    valueColor: AppColors.success,
                                    boldValue: true,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            if (segs.isNotEmpty)
                              DetailSectionCard(
                                title: '$unit Trend (Full-to-Full Segments)',
                                icon: Icons.show_chart_rounded,
                                iconColor: AppColors.accent,
                                children: [
                                  const SizedBox(height: 6),
                                  SizedBox(
                                    height: 210,
                                    child: LineChart(
                                      LineChartData(
                                        gridData: FlGridData(
                                          show: true,
                                          drawVerticalLine: false,
                                          getDrawingHorizontalLine: (v) => FlLine(
                                            color: AppColors.adaptiveBorderSoft(context),
                                            strokeWidth: 1,
                                            dashArray: const [4, 4],
                                          ),
                                        ),
                                        borderData: FlBorderData(show: false),
                                        lineTouchData: LineTouchData(
                                          touchTooltipData: LineTouchTooltipData(
                                            getTooltipColor: (_) => AppColors.adaptiveSurface(context),
                                            getTooltipItems: (spots) => spots.map((s) {
                                              return LineTooltipItem(
                                                '#${s.x.toInt() + 1}: ${s.y.toStringAsFixed(1)} $unit',
                                                TextStyle(
                                                  color: AppColors.adaptiveTextPrimary(context),
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                        titlesData: FlTitlesData(
                                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                          leftTitles: AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles: true,
                                              reservedSize: 40,
                                              getTitlesWidget: (v, _) => Text(
                                                v.toStringAsFixed(0),
                                                style: TextStyle(fontSize: 10, color: AppColors.adaptiveTextMuted(context)),
                                              ),
                                            ),
                                          ),
                                          bottomTitles: AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles: true,
                                              interval: segs.length > 8 ? (segs.length / 4).ceilToDouble() : 1,
                                              getTitlesWidget: (v, _) => Text(
                                                '#${v.toInt() + 1}',
                                                style: TextStyle(fontSize: 10, color: AppColors.adaptiveTextMuted(context)),
                                              ),
                                            ),
                                          ),
                                        ),
                                        lineBarsData: [
                                          LineChartBarData(
                                            isCurved: true,
                                            color: AppColors.accent,
                                            barWidth: 3,
                                            dotData: const FlDotData(show: true),
                                            belowBarData: BarAreaData(
                                              show: true,
                                              color: AppColors.accent.withValues(alpha: 0.14),
                                            ),
                                            spots: [
                                              for (int i = 0; i < segs.length; i++)
                                                FlSpot(i.toDouble(), segs[i]),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),

                  // Tab 2: Usage & Cost Efficiency
                  ((ua['tripCount'] as int? ?? 0) == 0 && (ua['totalOwnershipCost'] as num? ?? 0) == 0)
                      ? const EmptyStateWidget(
                          icon: Icons.insights_outlined,
                          title: 'No Usage Data Yet',
                          message: 'Log trips, fuel fill-ups, or expenses to see cost efficiency per distance.',
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                          children: [
                            HeroBannerCard(
                              title: 'Total Ownership Cost',
                              subtitle: 'Operating cost across fuel, maintenance, repairs & insurance',
                              primaryValue: Formatters.currency(ua['totalOwnershipCost'] as num? ?? 0),
                              primaryLabel: 'Cost per ${AppFormatters.distanceUnit}: ${Formatters.currency(ua['costPerUnit'] as num? ?? 0)}',
                              icon: Icons.insights_rounded,
                              gradientColors: const [AppColors.accentIndigo, AppColors.accent],
                              stats: [
                                SummaryStatItem(
                                  label: 'Odometer',
                                  value: '${(ua['odometerDistance'] as num? ?? 0).toStringAsFixed(0)} ${AppFormatters.distanceUnit}',
                                ),
                                SummaryStatItem(label: 'Trips', value: '${ua['tripCount'] ?? 0}'),
                              ],
                            ),
                            const SizedBox(height: 14),
                            DetailSectionCard(
                              title: 'Usage & Cost Efficiency',
                              icon: Icons.pie_chart_outline_rounded,
                              iconColor: AppColors.accentIndigo,
                              children: [
                                DetailKeyValueRow(
                                  label: 'Odometer Distance',
                                  value: '${(ua['odometerDistance'] as num? ?? 0).toStringAsFixed(1)} ${AppFormatters.distanceUnit}',
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Trip Distance',
                                  value: '${(ua['tripDistance'] as num? ?? 0).toStringAsFixed(1)} ${AppFormatters.distanceUnit}',
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(label: 'Total Trips', value: '${ua['tripCount'] ?? 0}', showDivider: true),
                                DetailKeyValueRow(
                                  label: 'Avg Trip Distance',
                                  value: '${(ua['avgTripDistance'] as num? ?? 0).toStringAsFixed(1)} ${AppFormatters.distanceUnit}',
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(label: 'Fuel Cost', value: Formatters.currency(ua['fuelCost'] as num? ?? 0), showDivider: true),
                                DetailKeyValueRow(label: 'Maintenance Cost', value: Formatters.currency(ua['maintCost'] as num? ?? 0), showDivider: true),
                                DetailKeyValueRow(label: 'Repair Cost', value: Formatters.currency(ua['repairCost'] as num? ?? 0), showDivider: true),
                                DetailKeyValueRow(label: 'Insurance Cost', value: Formatters.currency(ua['insuranceCost'] as num? ?? 0), showDivider: true),
                                DetailKeyValueRow(
                                  label: 'Total Ownership Cost',
                                  value: Formatters.currency(ua['totalOwnershipCost'] as num? ?? 0),
                                  boldValue: true,
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Cost per ${AppFormatters.distanceUnit}',
                                  value: Formatters.currency(ua['costPerUnit'] as num? ?? 0),
                                  valueColor: AppColors.accent,
                                  boldValue: true,
                                ),
                              ],
                            ),
                          ],
                        ),

                  // Tab 3: Multi-Vehicle Comparison
                  controller.vehicleComparison.isEmpty
                      ? const EmptyStateWidget(
                          icon: Icons.compare_arrows_rounded,
                          title: 'No Vehicles to Compare',
                          message: 'Add active vehicles to compare fuel efficiency, distance, and operating costs.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                          itemCount: controller.vehicleComparison.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (ctx, idx) {
                            final v = controller.vehicleComparison[idx];
                            return DetailSectionCard(
                              title: '${v['vehicleName']}',
                              icon: Icons.directions_car_rounded,
                              iconColor: AppColors.accent,
                              children: [
                                DetailKeyValueRow(
                                  label: 'Odometer',
                                  value: Formatters.distance(v['odometer'] as num),
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Tracked Distance',
                                  value: '${(v['effectiveDistance'] as num).toStringAsFixed(1)} ${AppFormatters.distanceUnit}',
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Avg $unit',
                                  value: controller.economyFromMap(v).toStringAsFixed(2),
                                  boldValue: true,
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Total Ownership Cost',
                                  value: Formatters.currency(v['totalOwnershipCost'] as num),
                                  boldValue: true,
                                  showDivider: true,
                                ),
                                DetailKeyValueRow(
                                  label: 'Cost / ${AppFormatters.distanceUnit}',
                                  value: Formatters.currency(v['costPerUnit'] as num),
                                  valueColor: AppColors.accent,
                                  boldValue: true,
                                ),
                              ],
                            );
                          },
                        ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  List<double> _segmentsForUnit(String unit, Map<String, dynamic> fe) {
    final raw = unit == 'KM/L'
        ? fe['kmlSegments']
        : (unit == 'L/100KM' ? fe['l100KmSegments'] : fe['mpgSegments']);
    if (raw is List) {
      return raw.map((e) => (e as num).toDouble()).toList();
    }
    return const [];
  }

  String _bestForUnit(String unit, Map<String, dynamic> fe) {
    if (unit == 'KM/L') return (fe['bestKml'] as num? ?? 0).toStringAsFixed(2);
    if (unit == 'L/100KM') return (fe['bestL100Km'] as num? ?? 0).toStringAsFixed(2);
    return (fe['bestMpg'] as num? ?? 0).toStringAsFixed(2);
  }

  String _lowestForUnit(String unit, Map<String, dynamic> fe) {
    if (unit == 'KM/L') return (fe['lowestKml'] as num? ?? 0).toStringAsFixed(2);
    if (unit == 'L/100KM') return (fe['lowestL100Km'] as num? ?? 0).toStringAsFixed(2);
    return (fe['lowestMpg'] as num? ?? 0).toStringAsFixed(2);
  }

  String _formatEconomy(String unit, Map<String, dynamic> fe) {
    if (unit == 'KM/L') return (fe['avgKml'] as num? ?? 0).toStringAsFixed(2);
    if (unit == 'L/100KM') return (fe['lPer100Km'] as num? ?? 0).toStringAsFixed(2);
    return (fe['avgMpg'] as num? ?? 0).toStringAsFixed(2);
  }
}
