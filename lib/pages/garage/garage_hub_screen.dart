import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/controller/garage_controller.dart';
import 'package:usa_gas_price/pages/garage/business_mileage_tab.dart';
import 'package:usa_gas_price/pages/garage/export_reports_tab.dart';
import 'package:usa_gas_price/pages/garage/fuel_log_tab.dart';
import 'package:usa_gas_price/pages/garage/garage_dashboard_tab.dart';
import 'package:usa_gas_price/pages/garage/modals/add_edit_vehicle_modal.dart';
import 'package:usa_gas_price/pages/garage/modals/configure_tax_rate_modal.dart';
import 'package:usa_gas_price/pages/garage/my_garage_tab.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

/// Main Hub Screen for Multi-Vehicle Garage, Fuel Economy Tracker, and IRS Business Mileage Tracker.
/// Clean, accessible, offline-first, zero dummy data.
class GarageHubScreen extends StatefulWidget {
  final int initialTabIndex;
  final bool showBackButton;

  const GarageHubScreen({
    super.key,
    this.initialTabIndex = 0,
    this.showBackButton = true,
  });

  @override
  State<GarageHubScreen> createState() => _GarageHubScreenState();
}

class _GarageHubScreenState extends State<GarageHubScreen>
    with SingleTickerProviderStateMixin {
  late final GarageController controller;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<GarageController>()
        ? Get.find<GarageController>()
        : Get.put(GarageController());

    _tabController = TabController(
      length: 5,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 4),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showQuickVehicleSwitcher() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Obx(() {
        final activeVehicles = controller.activeVehicles;
        final currentActiveId = controller.activeVehicleId.value;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: const BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Select Active Vehicle',
                    style: AppTextStyles.display(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      AddEditVehicleModal.show(context);
                    },
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('New Vehicle'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.ink,
                      textStyle: AppTextStyles.body(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'The active vehicle is used by default when logging new fill-ups and business trips.',
                style: AppTextStyles.body(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 14),
              if (activeVehicles.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'No vehicles in your garage yet.',
                      style: AppTextStyles.body(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                )
              else
                ...activeVehicles.map((v) {
                  final isSelected = v.id == currentActiveId;
                  return InkWell(
                    onTap: () async {
                      await controller.setActiveVehicle(v.id);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.ink.withValues(alpha: 0.06)
                            : AppColors.cream.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? AppColors.ink : AppColors.line,
                          width: isSelected ? 1.5 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            v.isElectric
                                ? Icons.electric_bolt_rounded
                                : Icons.directions_car_rounded,
                            size: 18,
                            color: isSelected ? AppColors.ink : AppColors.textMuted,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  v.displayName,
                                  style: AppTextStyles.body(
                                    fontSize: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: AppColors.ink,
                                  ),
                                ),
                                Text(
                                  '${v.fuelType.displayName} · ${v.currentOdometer.toStringAsFixed(0)} mi',
                                  style: AppTextStyles.eyebrow(
                                    fontSize: 10,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 20,
                              color: AppColors.ink,
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 10),
            ],
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: true,
        leading: (widget.showBackButton && Navigator.of(context).canPop())
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 20),
                tooltip: 'Back',
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        title: Column(
          children: [
            Text(
              'Garage & Mileage',
              style: AppTextStyles.display(
                color: Colors.white,
                fontSize: 18.0,
                fontWeight: FontWeight.w700,
              ),
            ),
            Obx(() {
              final active = controller.activeVehicle;
              return InkWell(
                onTap: _showQuickVehicleSwitcher,
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        active != null
                            ? 'Active: ${active.displayName}'
                            : 'No Active Vehicle',
                        style: const TextStyle(
                          color: AppColors.goldTint,
                          fontSize: 11.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.keyboard_arrow_down_rounded,
                          size: 14, color: AppColors.goldTint),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz_rounded,
                color: AppColors.appBarAction, size: 22),
            tooltip: 'Switch Active Vehicle',
            onPressed: _showQuickVehicleSwitcher,
          ),
          IconButton(
            icon: const Icon(Icons.tune_rounded,
                color: AppColors.appBarAction, size: 20),
            tooltip: 'Configure Tax Rates',
            onPressed: () {
              ConfigureTaxRateModal.show(context,
                  taxYear: controller.selectedTaxYear.value);
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: AppColors.navSelected,
          indicatorWeight: 3.0,
          labelColor: AppColors.navSelected,
          unselectedLabelColor: AppColors.textOnInkSecondary,
          labelStyle: AppTextStyles.body(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: AppTextStyles.body(
            fontSize: 12.0,
            fontWeight: FontWeight.w500,
          ),
          tabs: const [
            Tab(
              icon: Icon(Icons.dashboard_rounded, size: 18),
              text: 'Dashboard',
            ),
            Tab(
              icon: Icon(Icons.directions_car_rounded, size: 18),
              text: 'My Garage',
            ),
            Tab(
              icon: Icon(Icons.local_gas_station_rounded, size: 18),
              text: 'Fuel Log',
            ),
            Tab(
              icon: Icon(Icons.add_road_rounded, size: 18),
              text: 'Mileage',
            ),
            Tab(
              icon: Icon(Icons.file_download_outlined, size: 18),
              text: 'Exports',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          GarageDashboardTab(
            onSwitchTab: (idx) => _tabController.animateTo(idx),
          ),
          const MyGarageTab(),
          const FuelLogTab(),
          const BusinessMileageTab(),
          const ExportReportsTab(),
        ],
      ),
    );
  }
}
