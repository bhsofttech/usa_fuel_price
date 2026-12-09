import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/routes/app_routes.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/expense_model.dart';
import '../../../data/models/fuel_record_model.dart';
import '../../main_nav/controllers/main_nav_controller.dart';

class RecentRecordsWidget extends StatelessWidget {
  final List<FuelRecordModel> recentFuel;
  final List<ExpenseModel> recentExpenses;

  const RecentRecordsWidget({
    super.key,
    required this.recentFuel,
    required this.recentExpenses,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Recent Fuel
        SectionHeader(
          title: 'Recent Fuel Records',
          actionText: recentFuel.isNotEmpty ? 'View All' : null,
          onAction: () {
            if (Get.isRegistered<MainNavController>()) {
              Get.find<MainNavController>().changeTab(2);
            } else {
              Get.toNamed(AppRoutes.fuelList);
            }
          },
        ),
        const SizedBox(height: 8),
        if (recentFuel.isEmpty)
          CustomCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppColors.adaptiveTintBg(context, AppColors.fuelLight, AppColors.fuel),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(Icons.local_gas_station_outlined, color: AppColors.fuel, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'No fuel records yet.',
                    style: TextStyle(fontSize: 13, color: AppColors.adaptiveTextSecondary(context)),
                  ),
                ),
                TextButton(
                  onPressed: () => Get.toNamed(AppRoutes.addFuel),
                  child: const Text('Add Fuel'),
                ),
              ],
            ),
          )
        else
          ...recentFuel.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CustomCard(
                onTap: () => Get.toNamed(AppRoutes.fuelDetail, arguments: r.id),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.adaptiveTintBg(context, AppColors.fuelLight, AppColors.fuel),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.local_gas_station_rounded, size: 18, color: AppColors.fuel),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppFormatters.dateFromString(r.fuelDate),
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.adaptiveTextPrimary(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${AppFormatters.fuelQuantity(r.fuelQuantity, unit: r.fuelUnit)} • ${AppFormatters.distance(r.odometer)}',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.adaptiveTextSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      AppFormatters.currency(r.totalCost),
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.adaptiveTextPrimary(context),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.adaptiveTextMuted(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 16),

        // Recent General Expenses
        SectionHeader(
          title: 'Recent General Expenses',
          actionText: recentExpenses.isNotEmpty ? 'View All' : null,
          onAction: () {
            if (Get.isRegistered<MainNavController>()) {
              Get.find<MainNavController>().changeTab(3);
            } else {
              Get.toNamed(AppRoutes.expenseList);
            }
          },
        ),
        const SizedBox(height: 8),
        if (recentExpenses.isEmpty)
          CustomCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppColors.adaptiveTintBg(context, AppColors.infoLight, AppColors.accent),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(Icons.receipt_long_outlined, color: AppColors.accent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'No general expenses recorded yet.',
                    style: TextStyle(fontSize: 13, color: AppColors.adaptiveTextSecondary(context)),
                  ),
                ),
                TextButton(
                  onPressed: () => Get.toNamed(AppRoutes.addExpense),
                  child: const Text('Add Expense'),
                ),
              ],
            ),
          )
        else
          ...recentExpenses.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CustomCard(
                onTap: () => Get.toNamed(AppRoutes.expenseDetail, arguments: e.id),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.adaptiveTintBg(context, AppColors.infoLight, AppColors.accent),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.receipt_long_rounded, size: 18, color: AppColors.accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.adaptiveTextPrimary(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${e.categoryName} • ${AppFormatters.dateFromString(e.expenseDate)}',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.adaptiveTextSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      AppFormatters.currency(e.amount),
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.adaptiveTextPrimary(context),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.adaptiveTextMuted(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
