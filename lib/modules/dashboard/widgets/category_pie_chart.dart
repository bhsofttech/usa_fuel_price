import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../data/models/dashboard_summary_model.dart';

class CategoryPieChart extends StatefulWidget {
  final List<CategoryExpenseData> categoryBreakdown;

  const CategoryPieChart({super.key, required this.categoryBreakdown});

  @override
  State<CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<CategoryPieChart> {
  int? _touchedIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.categoryBreakdown.isEmpty) {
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
              child: Icon(Icons.pie_chart_outline_rounded, size: 32, color: AppColors.adaptiveTextMuted(context)),
            ),
            const SizedBox(height: 10),
            Text(
              'No Category Breakdown Yet',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: AppColors.adaptiveTextSecondary(context),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Category breakdown will appear once expenses are logged.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextMuted(context)),
            ),
          ],
        ),
      );
    }

    final sorted = List<CategoryExpenseData>.from(widget.categoryBreakdown)
      ..sort((a, b) => b.amount.compareTo(a.amount));
    final List<CategoryExpenseData> displayItems;
    if (sorted.length > 5) {
      final top4 = sorted.take(4).toList();
      final rest = sorted.skip(4);
      final restAmount = rest.fold<double>(0, (s, e) => s + e.amount);
      final restPct = rest.fold<double>(0, (s, e) => s + e.percentage);
      displayItems = [
        ...top4,
        CategoryExpenseData(
          categoryName: 'Other (${rest.length})',
          amount: restAmount,
          percentage: restPct,
          colorHex: 0xFF64748B,
        ),
      ];
    } else {
      displayItems = sorted;
    }

    final double total = displayItems.fold<double>(0, (s, e) => s + e.amount);
    final CategoryExpenseData? activeItem =
        (_touchedIndex != null && _touchedIndex! >= 0 && _touchedIndex! < displayItems.length)
            ? displayItems[_touchedIndex!]
            : null;

    return CustomCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Spending by Category',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.adaptiveTextPrimary(context),
                  letterSpacing: -0.2,
                ),
              ),
              Text(
                '${displayItems.length} groups',
                style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextMuted(context)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 132,
                height: 132,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        sectionsSpace: 2.5,
                        centerSpaceRadius: 38,
                        pieTouchData: PieTouchData(
                          touchCallback: (event, response) {
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  response == null ||
                                  response.touchedSection == null) {
                                _touchedIndex = null;
                              } else {
                                _touchedIndex = response.touchedSection!.touchedSectionIndex;
                              }
                            });
                          },
                        ),
                        sections: List.generate(displayItems.length, (index) {
                          final item = displayItems[index];
                          final isTouched = index == _touchedIndex;
                          final showLabel = item.percentage >= 12 || isTouched;
                          return PieChartSectionData(
                            color: Color(item.colorHex),
                            value: item.amount,
                            title: showLabel ? '${item.percentage.toStringAsFixed(0)}%' : '',
                            radius: isTouched ? 30 : 25,
                            titleStyle: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          );
                        }),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            activeItem != null ? activeItem.categoryName : 'Total',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.adaptiveTextMuted(context),
                            ),
                          ),
                          Text(
                            AppFormatters.compactCurrency(activeItem?.amount ?? total),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.adaptiveTextPrimary(context),
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(displayItems.length, (index) {
                    final item = displayItems[index];
                    final isTouched = index == _touchedIndex;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Color(item.colorHex),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.categoryName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isTouched ? FontWeight.w700 : FontWeight.w500,
                                color: AppColors.adaptiveTextPrimary(context),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            AppFormatters.currency(item.amount),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.adaptiveTextPrimary(context),
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
