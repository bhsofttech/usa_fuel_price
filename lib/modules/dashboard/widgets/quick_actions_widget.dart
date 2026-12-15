import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/routes/app_routes.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/vehicle_context_helper.dart';
import '../../../core/widgets/custom_card.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../main_nav/controllers/main_nav_controller.dart';

class QuickActionsWidget extends StatelessWidget {
  const QuickActionsWidget({super.key});

  String? get _activeDashboardVehicleId {
    if (!Get.isRegistered<DashboardController>()) return null;
    final id = Get.find<DashboardController>().selectedVehicleId.value;
    return id == 'all' ? null : id;
  }

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        label: 'Fuel',
        icon: Icons.local_gas_station_rounded,
        color: AppColors.fuel,
        bgColor: AppColors.fuelLight,
        onTap: () => openRouteWithVehicleContext(
          AppRoutes.addFuel,
          vehicleId: _activeDashboardVehicleId,
        ),
      ),
      (
        label: 'Expense',
        icon: Icons.receipt_long_rounded,
        color: AppColors.accent,
        bgColor: AppColors.infoLight,
        onTap: () => openRouteWithVehicleContext(
          AppRoutes.addExpense,
          vehicleId: _activeDashboardVehicleId,
        ),
      ),
      (
        label: 'Service',
        icon: Icons.build_circle_rounded,
        color: AppColors.maintenance,
        bgColor: AppColors.maintenanceLight,
        onTap: () => openRouteWithVehicleContext(
          AppRoutes.addMaintenance,
          vehicleId: _activeDashboardVehicleId,
        ),
      ),
      (
        label: 'All Tools',
        icon: Icons.grid_view_rounded,
        color: AppColors.adaptiveAccent(context),
        bgColor: AppColors.surfaceVariant,
        onTap: () => _showQuickToolsSheet(context),
      ),
    ];

    return CustomCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Quick Log',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.adaptiveTextPrimary(context),
                  letterSpacing: -0.2,
                ),
              ),
              InkWell(
                onTap: () => openRouteWithVehicleContext(
                  AppRoutes.activityTimeline,
                  vehicleId: _activeDashboardVehicleId,
                ),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.adaptiveAccent(context).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.timeline_rounded,
                        size: 13,
                        color: AppColors.adaptiveAccent(context),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Timeline',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.adaptiveAccent(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: actions.map((a) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Material(
                    color: AppColors.adaptiveSurfaceVariant(context).withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: a.onTap,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.adaptiveBorderSoft(context),
                            width: 0.9,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.adaptiveTintBg(context, a.bgColor, a.color),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(a.icon, size: 20, color: a.color),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              a.label,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.adaptiveTextPrimary(context),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _showQuickToolsSheet(BuildContext context) {
    final shortcuts = [
      (label: 'Repairs', icon: Icons.handyman_rounded, color: AppColors.danger, route: AppRoutes.repairList),
      (label: 'Reminders', icon: Icons.notifications_active_rounded, color: AppColors.warning, route: AppRoutes.reminderList),
      (label: 'Trips', icon: Icons.route_rounded, color: AppColors.info, route: AppRoutes.tripList),
      (label: 'Parking', icon: Icons.local_parking_rounded, color: AppColors.accent, route: AppRoutes.parkingList),
      (label: 'Tires', icon: Icons.tire_repair_rounded, color: AppColors.fuel, route: AppRoutes.tireList),
      (label: 'Documents', icon: Icons.folder_copy_rounded, color: AppColors.info, route: AppRoutes.regDocList),
      (label: 'Insurance', icon: Icons.verified_user_rounded, color: AppColors.insurance, route: AppRoutes.insuranceList),
      (label: 'Analytics', icon: Icons.analytics_rounded, color: AppColors.success, route: AppRoutes.analyticsHub),
      (label: 'Budgets', icon: Icons.pie_chart_rounded, color: AppColors.warning, route: AppRoutes.budgetList),
      (label: 'Checklists', icon: Icons.fact_check_rounded, color: AppColors.success, route: AppRoutes.checklistList),
      (label: 'Emergency', icon: Icons.emergency_rounded, color: AppColors.error, route: AppRoutes.emergencyHub),
      (label: 'All Modules', icon: Icons.apps_rounded, color: AppColors.adaptivePrimaryIcon(context), route: '__more__'),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.adaptiveSurface(context),
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 4, 6, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Vehicle Tools',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.adaptiveTextPrimary(ctx),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Jump straight to any logbook, coverage, or analytics module',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.adaptiveTextMuted(ctx),
                ),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: shortcuts.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.92,
                ),
                itemBuilder: (_, index) {
                  final s = shortcuts[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      Navigator.pop(ctx);
                      if (s.route == '__more__') {
                        if (Get.isRegistered<MainNavController>()) {
                          Get.find<MainNavController>().changeTab(4);
                        }
                      } else {
                        openRouteWithVehicleContext(
                          s.route,
                          vehicleId: _activeDashboardVehicleId,
                        );
                      }
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: s.color.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(s.icon, size: 22, color: s.color),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.adaptiveTextPrimary(ctx),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
