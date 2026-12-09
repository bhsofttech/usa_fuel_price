import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../data/models/dashboard_summary_model.dart';

class ExpenseChartWidget extends StatelessWidget {
  final List<MonthlyExpenseData> monthlyData;

  const ExpenseChartWidget({super.key, required this.monthlyData});

  @override
  Widget build(BuildContext context) {
    if (monthlyData.isEmpty || monthlyData.every((m) => m.totalExpense == 0)) {
      return CustomCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 26),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.adaptiveSurfaceVariant(context),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.bar_chart_rounded, size: 32, color: AppColors.adaptiveTextMuted(context)),
            ),
            const SizedBox(height: 10),
            Text(
              'No Expense History',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: AppColors.adaptiveTextSecondary(context),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Monthly spending bars appear once you log fuel or expenses.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextMuted(context)),
            ),
          ],
        ),
      );
    }

    final double maxVal = monthlyData.map((e) => e.totalExpense).reduce((a, b) => a > b ? a : b);
    final double maxY = maxVal > 0 ? (maxVal * 1.25) : 100.0;
    final tooltipBg = AppColors.isDark(context) ? AppColors.darkSurfaceElevated : AppColors.primaryDark;
    final accentColor = AppColors.adaptiveAccent(context);

    return CustomCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly Spending',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.adaptiveTextPrimary(context),
                        letterSpacing: -0.2,
                      ),
                    ),
                    Text(
                      'Last 6 months breakdown',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.adaptiveTextMuted(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _buildLegendIndicator(context, 'Fuel', AppColors.fuel),
              const SizedBox(width: 10),
              _buildLegendIndicator(context, 'Other', accentColor),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 175,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    tooltipRoundedRadius: 10,
                    getTooltipColor: (_) => tooltipBg,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final item = monthlyData[groupIndex];
                      return BarTooltipItem(
                        '${item.monthLabel}\nTotal: ${AppFormatters.currency(item.totalExpense)}\nFuel: ${AppFormatters.currency(item.fuelExpense)}\nOther: ${AppFormatters.currency(item.generalExpense)}',
                        const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600, height: 1.35),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 44,
                      getTitlesWidget: (val, meta) {
                        if (val == 0 || val == maxY) return const SizedBox.shrink();
                        return Text(
                          AppFormatters.compactCurrency(val),
                          style: TextStyle(
                            fontSize: 10.5,
                            color: AppColors.adaptiveTextMuted(context),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= monthlyData.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 7),
                          child: Text(
                            monthlyData[index].monthLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.adaptiveTextSecondary(context),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 3,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: AppColors.adaptiveBorder(context),
                    strokeWidth: 0.8,
                    dashArray: [4, 4],
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(monthlyData.length, (index) {
                  final data = monthlyData[index];
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: data.totalExpense,
                        width: 18,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: maxY,
                          color: AppColors.adaptiveSurfaceVariant(context).withValues(alpha: 0.5),
                        ),
                        rodStackItems: [
                          BarChartRodStackItem(0, data.fuelExpense, AppColors.fuel),
                          BarChartRodStackItem(data.fuelExpense, data.totalExpense, accentColor),
                        ],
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

  Widget _buildLegendIndicator(BuildContext context, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
