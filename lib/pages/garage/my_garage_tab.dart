import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:usa_gas_price/controller/garage_controller.dart';
import 'package:usa_gas_price/model/garage_models.dart';
import 'package:usa_gas_price/pages/garage/modals/add_edit_vehicle_modal.dart';
import 'package:usa_gas_price/services/fuel_and_mileage_calculator_service.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

/// My Garage Tab: manage fleet vehicles, active vehicle indicator, archive/unarchive, delete.
/// Zero dummy data, generic categories only.
class MyGarageTab extends StatefulWidget {
  const MyGarageTab({super.key});

  @override
  State<MyGarageTab> createState() => _MyGarageTabState();
}

class _MyGarageTabState extends State<MyGarageTab> {
  final GarageController controller = Get.find<GarageController>();
  bool _showArchived = false;

  final NumberFormat _numFormat = NumberFormat('#,##0', 'en_US');

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final allVehicles = controller.vehicles;
      final displayVehicles = allVehicles
          .where((v) => _showArchived ? v.isArchived : !v.isArchived)
          .toList();

      final archivedCount = allVehicles.where((v) => v.isArchived).length;

      return Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'add_vehicle_fab',
          onPressed: () => AddEditVehicleModal.show(context),
          backgroundColor: AppColors.ink,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded, size: 20),
          label: Text(
            'Add Vehicle',
            style: AppTextStyles.body(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
          children: [
            // Header row with active/archived toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _showArchived
                      ? 'Archived Vehicles ($archivedCount)'
                      : 'Garage Fleet (${controller.activeVehicles.length})',
                  style: AppTextStyles.body(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                if (archivedCount > 0 || _showArchived)
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _showArchived = !_showArchived),
                    icon: Icon(
                      _showArchived
                          ? Icons.unarchive_outlined
                          : Icons.archive_outlined,
                      size: 16,
                      color: AppColors.inkSoft,
                    ),
                    label: Text(
                      _showArchived ? 'View Active' : 'View Archived ($archivedCount)',
                      style: AppTextStyles.caption(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),

            if (displayVehicles.isEmpty) ...[
              _buildEmptyState(),
            ] else ...[
              ...displayVehicles.map((v) => _buildVehicleCard(v)),
              const SizedBox(height: 70), // Padding for FAB
            ],
          ],
        ),
      );
    });
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(28),
      margin: const EdgeInsets.only(top: 20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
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
              Icons.garage_rounded,
              size: 42,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _showArchived ? 'No Archived Vehicles' : 'Your Garage is Empty',
            style: AppTextStyles.display(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _showArchived
                ? 'Vehicles you archive in the future will be stored here.'
                : 'Add your household or business vehicles to start logging real-world fill-ups, tracking actual MPG, and recording tax-deductible mileage.',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption(fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 18),
          if (!_showArchived)
            ElevatedButton.icon(
              onPressed: () => AddEditVehicleModal.show(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(
                'Add First Vehicle',
                style: AppTextStyles.body(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildVehicleCard(VehicleProfile v) {
    final isActive = controller.activeVehicleId.value == v.id;

    // Calculate vehicle specific statistics
    final vFillUps = controller.fillUps.where((f) => f.vehicleId == v.id).toList();
    final vStats = FuelAndMileageCalculatorService.calculateFuelStats(vFillUps);
    final vTrips = controller.businessTrips.where((t) => t.vehicleId == v.id).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: isActive ? AppColors.gold : AppColors.line,
          width: isActive ? 2.0 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: v.isElectric
                            ? AppColors.sage.withValues(alpha: 0.15)
                            : (v.fuelType == VehicleFuelTypeConfig.diesel
                                ? AppColors.gold.withValues(alpha: 0.15)
                                : AppColors.ink.withValues(alpha: 0.08)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        v.isElectric
                            ? Icons.electric_bolt_rounded
                            : Icons.directions_car_filled_rounded,
                        color: v.isElectric
                            ? AppColors.sage
                            : (v.fuelType == VehicleFuelTypeConfig.diesel
                                ? AppColors.gold
                                : AppColors.ink),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  v.nickname,
                                  style: AppTextStyles.body(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isActive && !v.isArchived) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.goldTint,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'ACTIVE',
                                    style: AppTextStyles.caption(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${v.year != null ? "${v.year} " : ""}${v.category.displayName} • ${v.fuelType.displayName}',
                            style: AppTextStyles.caption(
                                fontSize: 11, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, size: 18, color: AppColors.textMuted),
                      onSelected: (val) {
                        if (val == 'edit') {
                          AddEditVehicleModal.show(context, vehicle: v);
                        } else if (val == 'active') {
                          controller.setActiveVehicle(v.id);
                        } else if (val == 'archive') {
                          controller.toggleArchiveVehicle(v.id);
                        } else if (val == 'delete') {
                          _confirmDeleteVehicle(v);
                        }
                      },
                      itemBuilder: (context) => [
                        if (!isActive && !v.isArchived)
                          const PopupMenuItem(
                            value: 'active',
                            child: Row(
                              children: [
                                Icon(Icons.check_circle_outline, size: 16),
                                SizedBox(width: 8),
                                Text('Set as Active Vehicle'),
                              ],
                            ),
                          ),
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 16),
                              SizedBox(width: 8),
                              Text('Edit Profile'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'archive',
                          child: Row(
                            children: [
                              Icon(
                                  v.isArchived
                                      ? Icons.unarchive_outlined
                                      : Icons.archive_outlined,
                                  size: 16),
                              const SizedBox(width: 8),
                              Text(v.isArchived ? 'Restore to Garage' : 'Archive Vehicle'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline,
                                  size: 16, color: AppColors.negativeRed),
                              SizedBox(width: 8),
                              Text('Delete',
                                  style: TextStyle(color: AppColors.negativeRed)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (v.customDescription != null &&
                    v.customDescription!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    v.customDescription!,
                    style: AppTextStyles.caption(fontSize: 11, color: AppColors.inkSoft),
                  ),
                ],
                const SizedBox(height: 12),

                // Metrics row
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.cream.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMiniStat(
                        label: 'Odometer',
                        value: '${_numFormat.format(v.currentOdometer)} mi',
                      ),
                      Container(width: 1, height: 26, color: AppColors.line),
                      _buildMiniStat(
                        label: 'Fill-Ups',
                        value: '${vFillUps.length}',
                      ),
                      Container(width: 1, height: 26, color: AppColors.line),
                      _buildMiniStat(
                        label: 'Avg Economy',
                        value: vStats.averageMpg != null
                            ? '${vStats.averageMpg!.toStringAsFixed(1)} MPG'
                            : (v.baselineMpg != null
                                ? '${v.baselineMpg!.toStringAsFixed(1)} MPG*'
                                : '--'),
                      ),
                      Container(width: 1, height: 26, color: AppColors.line),
                      _buildMiniStat(
                        label: 'Tax Trips',
                        value: '${vTrips.length}',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat({required String label, required String value}) {
    return Column(
      children: [
        Text(label, style: AppTextStyles.caption(fontSize: 9, color: AppColors.textMuted)),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.tabularPrice(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }

  void _confirmDeleteVehicle(VehicleProfile v) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
        title: Text(
          'Delete "${v.nickname}"?',
          style: AppTextStyles.display(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
        content: Text(
          'Are you sure you want to delete this vehicle from your garage? Existing fill-ups and business trips associated with this vehicle will be preserved.',
          style: AppTextStyles.body(fontSize: 13, color: AppColors.inkSoft),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              await controller.deleteVehicle(v.id);
              if (context.mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.negativeRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete Vehicle'),
          ),
        ],
      ),
    );
  }
}
