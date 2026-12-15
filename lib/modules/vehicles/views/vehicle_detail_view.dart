import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/routes/app_routes.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/vehicle_context_helper.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../core/widgets/stat_card.dart';
import '../controllers/vehicle_controller.dart';

class VehicleDetailView extends StatefulWidget {
  final String vehicleId;

  const VehicleDetailView({super.key, required this.vehicleId});

  @override
  State<VehicleDetailView> createState() => _VehicleDetailViewState();
}

class _VehicleDetailViewState extends State<VehicleDetailView> {
  int _toolsCategory = 0; // 0 = Care, 1 = Docs & Finance, 2 = Trips & Analytics
  int _historyTab = 0; // 0 = Fuel History, 1 = General Expenses

  @override
  void initState() {
    super.initState();
    final controller = Get.find<VehicleController>();
    controller.loadVehicleDetails(widget.vehicleId);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<VehicleController>();

    return Obx(() {
      if (controller.isDetailLoading.value && controller.selectedVehicle.value == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Vehicle Details')),
          body: const Center(child: CircularProgressIndicator()),
        );
      }

      final vehicle = controller.selectedVehicle.value;
      if (vehicle == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Vehicle Details')),
          body: EmptyStateWidget(
            icon: Icons.directions_car_outlined,
            title: 'Vehicle Not Found',
            message: 'This vehicle record is no longer available.',
            actionText: 'Go Back',
            onAction: () => Get.back(),
          ),
        );
      }

      final totalExp = controller.vehicleTotalFuel.value + controller.vehicleTotalGeneral.value;
      final hasPhoto = vehicle.photoPath != null && File(vehicle.photoPath!).existsSync();

      return Scaffold(
        appBar: AppBar(
          title: Text(vehicle.name),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit Vehicle',
              onPressed: () async {
                await Get.toNamed(AppRoutes.editVehicle, arguments: vehicle);
                controller.loadVehicleDetails(widget.vehicleId);
              },
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (val) async {
                if (val == 'default') {
                  await controller.setDefaultVehicle(vehicle.id);
                  controller.loadVehicleDetails(widget.vehicleId);
                } else if (val == 'archive') {
                  ConfirmationDialog.show(
                    title: 'Archive Vehicle',
                    message: 'Archive "${vehicle.name}"? It can be restored anytime.',
                    onConfirm: () async {
                      await controller.archiveVehicle(vehicle.id);
                      Get.back();
                    },
                  );
                } else if (val == 'restore') {
                  await controller.restoreVehicle(vehicle.id);
                  controller.loadVehicleDetails(widget.vehicleId);
                } else if (val == 'delete') {
                  ConfirmationDialog.show(
                    title: 'Delete Vehicle',
                    message: 'Permanently delete "${vehicle.name}" and all associated records?',
                    isDestructive: true,
                    onConfirm: () async {
                      await controller.deleteVehicle(vehicle.id);
                      Get.back();
                    },
                  );
                }
              },
              itemBuilder: (ctx) => [
                if (!vehicle.isDefault && vehicle.status == 'Active')
                  const PopupMenuItem(
                    value: 'default',
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_outline_rounded, size: 18),
                        SizedBox(width: 10),
                        Text('Set as Default'),
                      ],
                    ),
                  ),
                if (vehicle.status == 'Active')
                  const PopupMenuItem(
                    value: 'archive',
                    child: Row(
                      children: [
                        Icon(Icons.archive_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Archive Vehicle'),
                      ],
                    ),
                  )
                else
                  const PopupMenuItem(
                    value: 'restore',
                    child: Row(
                      children: [
                        Icon(Icons.unarchive_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Restore Vehicle'),
                      ],
                    ),
                  ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                      SizedBox(width: 10),
                      Text('Delete Vehicle', style: TextStyle(color: AppColors.error)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(6, 10, 6, 36),
          children: [
            // Vehicle Hero Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient(context),
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppColors.elevatedShadow(context),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                      ),
                      child: hasPhoto
                          ? Image.file(File(vehicle.photoPath!), fit: BoxFit.cover)
                          : const Icon(
                              Icons.directions_car_filled_rounded,
                              size: 38,
                              color: Colors.white,
                            ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                vehicle.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                            if (vehicle.isDefault) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.success.withValues(alpha: 0.55),
                                  ),
                                ),
                                child: const Text(
                                  'DEFAULT',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF6EE7B7),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${vehicle.year} ${vehicle.make} ${vehicle.model} ${vehicle.trim ?? ""}'.trim(),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                              ),
                              child: Text(
                                vehicle.formattedPlate,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                vehicle.vehicleType,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Expense Summary Cards
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Total Spent',
                    value: AppFormatters.currency(totalExp),
                    icon: Icons.account_balance_wallet_outlined,
                    iconColor: AppColors.accent,
                    iconBgColor: AppColors.adaptiveTintBg(
                      context,
                      AppColors.infoLight,
                      AppColors.accent,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    title: 'Fuel',
                    value: AppFormatters.currency(controller.vehicleTotalFuel.value),
                    icon: Icons.local_gas_station_outlined,
                    iconColor: AppColors.fuel,
                    iconBgColor: AppColors.adaptiveTintBg(
                      context,
                      AppColors.fuelLight,
                      AppColors.fuel,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    title: 'Other',
                    value: AppFormatters.currency(controller.vehicleTotalGeneral.value),
                    icon: Icons.build_outlined,
                    iconColor: AppColors.maintenance,
                    iconBgColor: AppColors.adaptiveTintBg(
                      context,
                      AppColors.maintenanceLight,
                      AppColors.maintenance,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Quick Log Buttons
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await Get.toNamed(AppRoutes.addFuel, arguments: {'vehicleId': vehicle.id});
                        controller.loadVehicleDetails(widget.vehicleId);
                      },
                      icon: const Icon(Icons.local_gas_station_rounded, size: 18),
                      label: const Text('Add Fuel'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.fuel,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await Get.toNamed(AppRoutes.addExpense, arguments: {'vehicleId': vehicle.id});
                        controller.loadVehicleDetails(widget.vehicleId);
                      },
                      icon: const Icon(Icons.receipt_long_rounded, size: 18),
                      label: const Text('Add Expense'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            AppColors.isDark(context) ? AppColors.accentBright : AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Specifications Card
            DetailSectionCard(
              title: 'Vehicle Specifications',
              icon: Icons.tune_rounded,
              children: [
                DetailKeyValueRow(
                  label: 'Current Odometer',
                  value: AppFormatters.distance(vehicle.currentOdometer),
                  boldValue: true,
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Fuel Type',
                  value: vehicle.fuelType,
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Transmission',
                  value: vehicle.transmission ?? 'Not specified',
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Ownership Type',
                  value: vehicle.titleStatus != null && vehicle.titleStatus!.isNotEmpty
                      ? '${vehicle.ownershipType} (${vehicle.titleStatus})'
                      : vehicle.ownershipType,
                  showDivider: vehicle.engineCapacity != null ||
                      vehicle.color != null ||
                      vehicle.vin != null ||
                      vehicle.purchaseDate != null ||
                      vehicle.purchasePrice != null,
                ),
                if (vehicle.engineCapacity != null)
                  DetailKeyValueRow(
                    label: 'Engine / Motor',
                    value: vehicle.engineCapacity!,
                    showDivider: vehicle.color != null ||
                        vehicle.vin != null ||
                        vehicle.purchaseDate != null ||
                        vehicle.purchasePrice != null,
                  ),
                if (vehicle.color != null)
                  DetailKeyValueRow(
                    label: 'Color',
                    value: vehicle.color!,
                    showDivider:
                        vehicle.vin != null || vehicle.purchaseDate != null || vehicle.purchasePrice != null,
                  ),
                if (vehicle.vin != null) ...[
                  DetailKeyValueRow(
                    label: 'VIN',
                    value: vehicle.vin!,
                    showDivider: false,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: vehicle.vin!));
                        AppFeedback.showInfo(
                          'VIN copied! Check recalls at nhtsa.gov/recalls',
                          title: 'NHTSA Recall Lookup',
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      label: const Text('Copy VIN for NHTSA Recall Check', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  if (vehicle.purchaseDate != null || vehicle.purchasePrice != null)
                    Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                ],
                if (vehicle.purchaseDate != null)
                  DetailKeyValueRow(
                    label: 'Purchase Date',
                    value: AppFormatters.dateFromString(vehicle.purchaseDate),
                    showDivider: vehicle.purchasePrice != null,
                  ),
                if (vehicle.purchasePrice != null)
                  DetailKeyValueRow(
                    label: 'Purchase Price',
                    value: AppFormatters.currency(vehicle.purchasePrice),
                    boldValue: true,
                  ),
                if (vehicle.notes != null && vehicle.notes!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                  const SizedBox(height: 10),
                  Text(
                    'Notes',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.adaptiveTextSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    vehicle.notes!,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.adaptiveTextPrimary(context),
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),

            // Manage This Vehicle
            CustomCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Manage This Vehicle',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.adaptiveTextPrimary(context),
                          letterSpacing: -0.2,
                        ),
                      ),
                      InkWell(
                        onTap: () => openRouteWithVehicleContext(
                          AppRoutes.activityTimeline,
                          vehicleId: widget.vehicleId,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.adaptiveAccent(context).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Timeline',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.adaptiveAccent(context),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.adaptiveSurfaceVariant(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _buildSegmentBtn(context, 'Care', 0, _toolsCategory == 0,
                            () => setState(() => _toolsCategory = 0)),
                        _buildSegmentBtn(context, 'Docs & Safety', 1, _toolsCategory == 1,
                            () => setState(() => _toolsCategory = 1)),
                        _buildSegmentBtn(context, 'Trips & Insights', 2, _toolsCategory == 2,
                            () => setState(() => _toolsCategory = 2)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _buildToolChipsForSegment(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Segmented History Switcher
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.adaptiveSurfaceVariant(context),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _buildSegmentBtn(
                    context,
                    'Fuel (${controller.vehicleFuelHistory.length})',
                    0,
                    _historyTab == 0,
                    () => setState(() => _historyTab = 0),
                  ),
                  _buildSegmentBtn(
                    context,
                    'Expenses (${controller.vehicleExpenseHistory.length})',
                    1,
                    _historyTab == 1,
                    () => setState(() => _historyTab = 1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (_historyTab == 0) ...[
              if (controller.vehicleFuelHistory.isEmpty)
                CustomCard(
                  padding: const EdgeInsets.all(22),
                  child: Center(
                    child: Text(
                      'No fuel records for this vehicle yet.',
                      style: TextStyle(fontSize: 13, color: AppColors.adaptiveTextSecondary(context)),
                    ),
                  ),
                )
              else
                ...controller.vehicleFuelHistory.map(
                  (record) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: CustomCard(
                      onTap: () async {
                        await Get.toNamed(AppRoutes.fuelDetail, arguments: record.id);
                        controller.loadVehicleDetails(widget.vehicleId);
                      },
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: AppColors.adaptiveTintBg(
                                context,
                                AppColors.fuelLight,
                                AppColors.fuel,
                              ),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(
                              Icons.local_gas_station_rounded,
                              size: 18,
                              color: AppColors.fuel,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppFormatters.dateFromString(record.fuelDate),
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.adaptiveTextPrimary(context),
                                  ),
                                ),
                                Text(
                                  '${AppFormatters.fuelQuantity(record.fuelQuantity, unit: AppFormatters.shortFuelUnit(record.fuelUnit))} @ ${AppFormatters.currency(record.pricePerUnit)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.adaptiveTextSecondary(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                AppFormatters.currency(record.totalCost),
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.adaptiveTextPrimary(context),
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                              Text(
                                AppFormatters.distance(record.odometer),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.adaptiveTextMuted(context),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ] else ...[
              if (controller.vehicleExpenseHistory.isEmpty)
                CustomCard(
                  padding: const EdgeInsets.all(22),
                  child: Center(
                    child: Text(
                      'No general expenses for this vehicle yet.',
                      style: TextStyle(fontSize: 13, color: AppColors.adaptiveTextSecondary(context)),
                    ),
                  ),
                )
              else
                ...controller.vehicleExpenseHistory.map(
                  (exp) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: CustomCard(
                      onTap: () async {
                        await Get.toNamed(AppRoutes.expenseDetail, arguments: exp.id);
                        controller.loadVehicleDetails(widget.vehicleId);
                      },
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: AppColors.adaptiveTintBg(
                                context,
                                AppColors.maintenanceLight,
                                AppColors.maintenance,
                              ),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(
                              Icons.receipt_long_rounded,
                              size: 18,
                              color: AppColors.maintenance,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  exp.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.adaptiveTextPrimary(context),
                                  ),
                                ),
                                Text(
                                  '${exp.categoryName} • ${AppFormatters.dateFromString(exp.expenseDate)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.adaptiveTextSecondary(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            AppFormatters.currency(exp.amount),
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.adaptiveTextPrimary(context),
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      );
    });
  }

  Future<void> _openToolRoute(String route) async {
    await openRouteWithVehicleContext(route, vehicleId: widget.vehicleId);
    if (mounted) {
      Get.find<VehicleController>().loadVehicleDetails(widget.vehicleId);
    }
  }

  List<Widget> _buildToolChipsForSegment(BuildContext context) {
    if (_toolsCategory == 0) {
      return [
        _buildCareChip('Services', Icons.build_circle_rounded, AppColors.maintenance,
            () => _openToolRoute(AppRoutes.maintenanceList)),
        _buildCareChip('Reminders', Icons.notifications_active_rounded, AppColors.warning,
            () => _openToolRoute(AppRoutes.reminderList)),
        _buildCareChip('Repairs', Icons.handyman_rounded, AppColors.danger,
            () => _openToolRoute(AppRoutes.repairList)),
        _buildCareChip('Tires', Icons.tire_repair_rounded, AppColors.fuel,
            () => _openToolRoute(AppRoutes.tireList)),
        _buildCareChip('Battery', Icons.battery_charging_full_rounded, const Color(0xFFEAB308),
            () => _openToolRoute(AppRoutes.batteryList)),
        _buildCareChip('Checklists', Icons.fact_check_rounded, AppColors.success,
            () => _openToolRoute(AppRoutes.checklistList)),
        _buildCareChip('Notes', Icons.note_alt_rounded, AppColors.insurance,
            () => _openToolRoute(AppRoutes.noteList)),
      ];
    }
    if (_toolsCategory == 1) {
      return [
        _buildCareChip('Insurance', Icons.verified_user_rounded, AppColors.insurance,
            () => _openToolRoute(AppRoutes.insuranceList)),
        _buildCareChip('Reg & Docs', Icons.folder_copy_rounded, AppColors.info,
            () => _openToolRoute(AppRoutes.regDocList)),
        _buildCareChip('Loan & Lease', Icons.account_balance_rounded, AppColors.tax,
            () => _openToolRoute(AppRoutes.loanLeaseList)),
        _buildCareChip('Warranties', Icons.gpp_good_rounded, AppColors.success,
            () => _openToolRoute(AppRoutes.warrantyList)),
        _buildCareChip('Inspections', Icons.verified_rounded, AppColors.warning,
            () => _openToolRoute(AppRoutes.officialInspectionList)),
        _buildCareChip('Parts', Icons.settings_input_component_rounded, AppColors.accent,
            () => _openToolRoute(AppRoutes.partList)),
        _buildCareChip('Emergency', Icons.emergency_rounded, AppColors.error,
            () => _openToolRoute(AppRoutes.emergencyHub)),
      ];
    }
    return [
      _buildCareChip('Trips', Icons.route_rounded, AppColors.info,
          () => _openToolRoute(AppRoutes.tripList)),
      _buildCareChip('Parking', Icons.local_parking_rounded, AppColors.accent,
          () => _openToolRoute(AppRoutes.parkingList)),
      _buildCareChip('Analytics', Icons.analytics_rounded, AppColors.fuel,
          () => _openToolRoute(AppRoutes.analyticsHub)),
      _buildCareChip('Valuation', Icons.trending_up_rounded, AppColors.success,
          () => _openToolRoute(AppRoutes.valuationResale)),
      _buildCareChip('Budgets', Icons.pie_chart_rounded, AppColors.warning,
          () => _openToolRoute(AppRoutes.budgetList)),
      _buildCareChip('Financials', Icons.assessment_rounded, AppColors.accent,
          () => _openToolRoute(AppRoutes.financialAnalytics)),
    ];
  }

  Widget _buildSegmentBtn(
    BuildContext context,
    String label,
    int index,
    bool active,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: active ? AppColors.adaptiveSurface(context) : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: active ? AppColors.cardShadow(context) : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active
                  ? AppColors.adaptiveTextPrimary(context)
                  : AppColors.adaptiveTextSecondary(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCareChip(String label, IconData icon, Color color, VoidCallback onTap) {
    return ActionChip(
      avatar: Icon(icon, size: 15, color: color),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.adaptiveTextPrimary(context),
        ),
      ),
      backgroundColor: color.withValues(alpha: AppColors.isDark(context) ? 0.16 : 0.1),
      side: BorderSide(color: color.withValues(alpha: 0.3), width: 0.9),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onPressed: onTap,
    );
  }
}
