import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/google_ads_controller.dart';
import 'package:usa_gas_price/modules/financial_analytics/views/financial_analytics_view.dart';
import 'package:usa_gas_price/modules/vehicles/views/add_edit_vehicle_view.dart';
import 'package:usa_gas_price/routes/app_routes.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/stat_card.dart';
import '../../main_nav/controllers/main_nav_controller.dart';
import '../../maintenance/controllers/reminder_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/category_pie_chart.dart';
import '../widgets/expense_chart_widget.dart';
import '../widgets/quick_actions_widget.dart';
import '../widgets/recent_records_widget.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DashboardController());

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: AppColors.accentGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.directions_car_filled_rounded,
                color: Colors.white,
                size: 17,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Dashboard'),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              color: AppColors.adaptiveSurface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
            ),
            child: IconButton(
              icon: const Icon(Icons.refresh_rounded, size: 20),
              tooltip: 'Refresh Dashboard',
              onPressed: controller.loadDashboardData,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.summary.value == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final summary = controller.summary.value;
        if (summary == null) {
          return EmptyStateWidget(
            icon: Icons.cloud_off_outlined,
            title: 'Could Not Load Dashboard',
            message: 'Tap below to reload your local vehicle summary.',
            actionText: 'Retry',
            onAction: controller.loadDashboardData,
          );
        }

        if (controller.activeVehicles.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.directions_car_outlined,
            title: 'Welcome to Car Expense Tracker',
            message: 'Add your first vehicle to start tracking fuel, maintenance, and ownership expenses.',
            actionText: 'Add Your First Vehicle',
            onAction: () => Get.find<GoogleAdsController>().navigateWithAd(nextPage: AddEditVehicleView())
            
           // Get.toNamed(AppRoutes.addVehicle),
          );
        }

        final mom = summary.monthOverMonthChangePercentage;
        final momUp = mom >= 0;
        final double totalFleetSpend = summary.vehicleSummaries.fold<double>(
          0,
          (sum, v) => sum + v.totalExpense,
        );

        return RefreshIndicator(
          onRefresh: controller.loadDashboardData,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 36),
            children: [
              // Unified Vehicle Scope + Active Vehicle Header Card
              CustomCard(
                onTap:
                    summary.activeVehicle != null &&
                        summary.activeVehicle!.id.isNotEmpty
                    ? () => Get.toNamed(
                        AppRoutes.vehicleDetail,
                        arguments: summary.activeVehicle!.id,
                      )
                    : null,
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    if (controller.activeVehicles.length > 1) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.filter_list_rounded,
                                size: 15,
                                color: AppColors.adaptiveAccent(context),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Fleet Scope',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.adaptiveTextSecondary(
                                    context,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.adaptiveSurfaceVariant(context),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.adaptiveBorder(context),
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: controller.selectedVehicleId.value,
                                isDense: true,
                                borderRadius: BorderRadius.circular(14),
                                dropdownColor: AppColors.adaptiveSurface(
                                  context,
                                ),
                                icon: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 18,
                                  color: AppColors.adaptiveTextSecondary(
                                    context,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.adaptiveTextPrimary(context),
                                ),
                                items: [
                                  const DropdownMenuItem(
                                    value: 'all',
                                    child: Text('All Vehicles'),
                                  ),
                                  ...controller.activeVehicles.map(
                                    (v) => DropdownMenuItem(
                                      value: v.id,
                                      child: Text(v.name),
                                    ),
                                  ),
                                ],
                                onChanged: (val) {
                                  if (val != null)
                                    controller.onVehicleChanged(val);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Divider(
                        height: 1,
                        color: AppColors.adaptiveBorderSoft(context),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (summary.activeVehicle != null &&
                        summary.activeVehicle!.id.isNotEmpty)
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: AppColors.adaptiveAccent(context)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(
                              Icons.directions_car_filled_rounded,
                              size: 22,
                              color: AppColors.adaptiveAccent(context),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  controller.selectedVehicleId.value == 'all' &&
                                          controller.activeVehicles.length > 1
                                      ? 'Primary: ${summary.activeVehicle!.name}'
                                      : summary.activeVehicle!.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.adaptiveTextPrimary(
                                      context,
                                    ),
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${summary.activeVehicle!.year} ${summary.activeVehicle!.make} ${summary.activeVehicle!.model} • ${summary.activeVehicle!.licensePlate}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.adaptiveTextSecondary(
                                      context,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.adaptiveSurfaceVariant(context),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'ODOMETER',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.adaptiveTextMuted(context),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  AppFormatters.distance(
                                    summary.currentOdometer,
                                  ),
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.adaptiveTextPrimary(
                                      context,
                                    ),
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Actionable Alerts
              Builder(
                builder: (_) {
                  if (!Get.isRegistered<ReminderController>())
                    return const SizedBox.shrink();
                  final remCtrl = Get.find<ReminderController>();
                  final dueCount = remCtrl.reminders
                      .where(
                        (r) => r.status == 'Overdue' || r.status == 'Due Soon',
                      )
                      .length;
                  if (dueCount == 0) return const SizedBox.shrink();
                  return _buildAlertBanner(
                    context,
                    icon: Icons.alarm_on_rounded,
                    color: AppColors.warning,
                    message:
                        '$dueCount maintenance reminder${dueCount == 1 ? '' : 's'} due soon or overdue',
                    onTap: () => Get.toNamed(AppRoutes.reminderList),
                  );
                },
              ),
              if (controller.expiringSoonCount.value > 0)
                _buildAlertBanner(
                  context,
                  icon: Icons.event_busy_rounded,
                  color: AppColors.error,
                  message:
                      '${controller.expiringSoonCount.value} policy, registration, or warranty expiring within 30 days',
                  onTap: () => Get.toNamed(AppRoutes.regDocList),
                ),

              // Hero Gradient Monthly Spending Card
              GestureDetector(
                onTap: () => Get.find<GoogleAdsController>().navigateWithAd(
                  nextPage: FinancialAnalyticsView(),
                ),
                //  Get.toNamed(AppRoutes.financialAnalytics),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppColors.heroGradient(context),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: AppColors.elevatedShadow(context),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        right: -18,
                        top: -18,
                        child: IgnorePointer(
                          child: Container(
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.05),
                            ),
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'THIS MONTH SPEND',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white.withValues(alpha: 0.7),
                                  letterSpacing: 0.9,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      (momUp
                                              ? AppColors.warning
                                              : AppColors.success)
                                          .withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color:
                                        (momUp
                                                ? AppColors.warning
                                                : AppColors.success)
                                            .withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      momUp
                                          ? Icons.trending_up_rounded
                                          : Icons.trending_down_rounded,
                                      size: 13,
                                      color: momUp
                                          ? const Color(0xFFFCD34D)
                                          : const Color(0xFF6EE7B7),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${momUp ? '+' : ''}${mom.toStringAsFixed(0)}% vs last mo',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: momUp
                                            ? const Color(0xFFFDE68A)
                                            : const Color(0xFFA7F3D0),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppFormatters.currency(
                              summary.currentMonthExpenses,
                            ),
                            style: const TextStyle(
                              fontSize: 31,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.9,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.1),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Year to Date',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.white.withValues(
                                            alpha: 0.68,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        AppFormatters.currency(
                                          summary.currentYearExpenses,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 28,
                                  color: Colors.white.withValues(alpha: 0.16),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 14),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Lifetime Spend',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.white
                                                      .withValues(alpha: 0.68),
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                AppFormatters.currency(
                                                  summary.totalExpenses,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white,
                                                  fontFeatures: [
                                                    FontFeature.tabularFigures(),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(
                                          Icons.arrow_forward_ios_rounded,
                                          size: 13,
                                          color: Colors.white.withValues(
                                            alpha: 0.7,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Quick Log
              const QuickActionsWidget(),
              const SizedBox(height: 14),

              // 2x2 Summary KPI Grid
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Lifetime Total',
                      value: AppFormatters.currency(summary.totalExpenses),
                      icon: Icons.account_balance_wallet_outlined,
                      iconColor: AppColors.accent,
                      iconBgColor: AppColors.adaptiveTintBg(
                        context,
                        AppColors.infoLight,
                        AppColors.accent,
                      ),
                      onTap: () => Get.toNamed(AppRoutes.financialAnalytics),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: 'Fuel Total',
                      value: AppFormatters.currency(summary.totalFuelExpenses),
                      icon: Icons.local_gas_station_outlined,
                      iconColor: AppColors.fuel,
                      iconBgColor: AppColors.adaptiveTintBg(
                        context,
                        AppColors.fuelLight,
                        AppColors.fuel,
                      ),
                      onTap: () {
                        if (Get.isRegistered<MainNavController>()) {
                          Get.find<MainNavController>().changeTab(2);
                        } else {
                          Get.toNamed(AppRoutes.fuelList);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Service & Other',
                      value: AppFormatters.currency(
                        summary.totalGeneralExpenses,
                      ),
                      icon: Icons.build_outlined,
                      iconColor: AppColors.maintenance,
                      iconBgColor: AppColors.adaptiveTintBg(
                        context,
                        AppColors.maintenanceLight,
                        AppColors.maintenance,
                      ),
                      onTap: () {
                        if (Get.isRegistered<MainNavController>()) {
                          Get.find<MainNavController>().changeTab(3);
                        } else {
                          Get.toNamed(AppRoutes.expenseList);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: 'Cost / Distance',
                      value: summary.avgCostPerDistance != null
                          ? '${AppFormatters.currency(summary.avgCostPerDistance)}/${AppFormatters.distanceUnit}'
                          : 'N/A',
                      subtitle: summary.totalDistanceTracked > 0
                          ? '${AppFormatters.distance(summary.totalDistanceTracked)} tracked'
                          : 'Needs 2+ fuel logs',
                      icon: Icons.speed_outlined,
                      iconColor: AppColors.adaptivePrimaryIcon(context),
                      iconBgColor: AppColors.adaptiveSurfaceVariant(context),
                      onTap: () => Get.toNamed(AppRoutes.analyticsHub),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Monthly Expenses Chart
              ExpenseChartWidget(monthlyData: summary.monthlyExpenses),
              const SizedBox(height: 14),

              // Expense Category Breakdown
              CategoryPieChart(categoryBreakdown: summary.categoryBreakdown),
              const SizedBox(height: 16),

              // Vehicle Expense Summaries (if multiple vehicles)
              if (summary.vehicleSummaries.length > 1) ...[
                SectionHeader(
                  title: 'Spending by Vehicle',
                  actionText: 'All Vehicles',
                  onAction: () {
                    if (Get.isRegistered<MainNavController>()) {
                      Get.find<MainNavController>().changeTab(1);
                    }
                  },
                ),
                const SizedBox(height: 8),
                ...summary.vehicleSummaries.map((vs) {
                  final share = totalFleetSpend > 0
                      ? (vs.totalExpense / totalFleetSpend).clamp(0.0, 1.0)
                      : 0.0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: CustomCard(
                      onTap: () => Get.toNamed(
                        AppRoutes.vehicleDetail,
                        arguments: vs.vehicle.id,
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: AppColors.adaptiveAccent(context)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Icon(
                                  Icons.directions_car_rounded,
                                  size: 18,
                                  color: AppColors.adaptiveAccent(context),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      vs.vehicle.name,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.adaptiveTextPrimary(
                                          context,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Fuel: ${AppFormatters.currency(vs.totalFuelExpense)} • Other: ${AppFormatters.currency(vs.totalGeneralExpense)}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.adaptiveTextSecondary(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    AppFormatters.currency(vs.totalExpense),
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.adaptiveTextPrimary(
                                        context,
                                      ),
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  StatusPill(
                                    label:
                                        '${(share * 100).toStringAsFixed(0)}%',
                                    color: AppColors.adaptiveAccent(context),
                                    compact: true,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: share,
                              minHeight: 5,
                              backgroundColor: AppColors.adaptiveSurfaceVariant(
                                context,
                              ),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.adaptiveAccent(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 10),
              ],

              // Recent Fuel & General Expenses
              RecentRecordsWidget(
                recentFuel: summary.recentFuelRecords,
                recentExpenses: summary.recentExpenses,
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildAlertBanner(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String message,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: color.withValues(alpha: AppColors.isDark(context) ? 0.16 : 0.1),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              border: Border.all(color: color.withValues(alpha: 0.35)),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 17),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.adaptiveTextPrimary(context),
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.adaptiveTextSecondary(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
