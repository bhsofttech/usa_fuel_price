import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:usa_gas_price/controller/garage_controller.dart';
import 'package:usa_gas_price/model/garage_models.dart';
import 'package:usa_gas_price/pages/garage/modals/add_edit_charging_modal.dart';
import 'package:usa_gas_price/pages/garage/modals/add_edit_fill_up_modal.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

/// Fuel & Energy Log Tab: records fill-ups and EV charging sessions with true full-tank MPG.
class FuelLogTab extends StatefulWidget {
  const FuelLogTab({super.key});

  @override
  State<FuelLogTab> createState() => _FuelLogTabState();
}

class _FuelLogTabState extends State<FuelLogTab> {
  final GarageController controller = Get.find<GarageController>();

  bool _isEvMode = false;
  final NumberFormat _currencyFormat =
      NumberFormat.simpleCurrency(decimalDigits: 2, locale: 'en_US');
  final NumberFormat _numFormat = NumberFormat('#,##0.0', 'en_US');
  final DateFormat _dateFormat = DateFormat('MMM dd, yyyy · hh:mm a');

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final vehicles = controller.vehicles;
      final fillUps = controller.filteredFillUps;
      final chargingLogs = controller.filteredChargingLogs;
      final selectedVehicleId = controller.filterVehicleId.value;

      final hasEvVehicles = vehicles.any((v) => v.isElectric || v.isHybrid);

      return Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'record_fuel_fab',
          onPressed: () {
            if (_isEvMode) {
              AddEditChargingModal.show(context, vehicleId: selectedVehicleId);
            } else {
              AddEditFillUpModal.show(context, vehicleId: selectedVehicleId);
            }
          },
          backgroundColor: _isEvMode ? AppColors.sage : AppColors.ink,
          foregroundColor: Colors.white,
          icon: Icon(_isEvMode ? Icons.electric_bolt_rounded : Icons.local_gas_station_rounded, size: 20),
          label: Text(
            _isEvMode ? 'Record Charging' : 'Record Fill-Up',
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
            // Vehicle Filter Chips Row
            _buildVehicleFilterRow(vehicles, selectedVehicleId),
            const SizedBox(height: 12),

            // Mode switcher: Gas/Diesel vs EV Charging
            if (hasEvVehicles || chargingLogs.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildSubTab(
                        label: 'Gasoline / Diesel Fill-Ups (${fillUps.length})',
                        icon: Icons.local_gas_station_rounded,
                        isSelected: !_isEvMode,
                        onTap: () => setState(() => _isEvMode = false),
                      ),
                    ),
                    Expanded(
                      child: _buildSubTab(
                        label: 'EV Charging (${chargingLogs.length})',
                        icon: Icons.electric_bolt_rounded,
                        isSelected: _isEvMode,
                        onTap: () => setState(() => _isEvMode = true),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Content List
            if (!_isEvMode) ...[
              if (fillUps.isEmpty) ...[
                _buildEmptyState(
                  title: 'No Fill-Ups Recorded Yet',
                  subtitle:
                      'Tap the button below to record your first fill-up. Enter gallons and total paid; pump price and actual full-tank MPG are calculated automatically.',
                  buttonLabel: 'Record First Fill-Up',
                  onTap: () => AddEditFillUpModal.show(context, vehicleId: selectedVehicleId),
                  icon: Icons.local_gas_station_rounded,
                ),
              ] else ...[
                ...fillUps.map((fill) => _buildFillUpCard(fill)),
                const SizedBox(height: 70),
              ],
            ] else ...[
              if (chargingLogs.isEmpty) ...[
                _buildEmptyState(
                  title: 'No EV Charging Sessions Yet',
                  subtitle:
                      'Log electricity added in kWh and total charging cost to track charging rates and vehicle efficiency.',
                  buttonLabel: 'Record First Charging Session',
                  onTap: () => AddEditChargingModal.show(context, vehicleId: selectedVehicleId),
                  icon: Icons.electric_bolt_rounded,
                ),
              ] else ...[
                ...chargingLogs.map((log) => _buildChargingCard(log)),
                const SizedBox(height: 70),
              ],
            ],
          ],
        ),
      );
    });
  }

  Widget _buildSubTab({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? AppColors.gold : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: AppTextStyles.body(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.textMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleFilterRow(List<VehicleProfile> vehicles, String? selectedId) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('All Vehicles'),
            selected: selectedId == null,
            selectedColor: AppColors.ink,
            backgroundColor: AppColors.card,
            labelStyle: TextStyle(
              fontSize: 12,
              fontWeight: selectedId == null ? FontWeight.w700 : FontWeight.w500,
              color: selectedId == null ? Colors.white : AppColors.ink,
            ),
            onSelected: (val) {
              if (val) controller.filterVehicleId.value = null;
            },
          ),
          ...vehicles.map((v) {
            final isSelected = selectedId == v.id;
            return Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ChoiceChip(
                label: Text(v.nickname),
                selected: isSelected,
                selectedColor: AppColors.ink,
                backgroundColor: AppColors.card,
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.ink,
                ),
                onSelected: (val) {
                  controller.filterVehicleId.value = val ? v.id : null;
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required String title,
    required String subtitle,
    required String buttonLabel,
    required VoidCallback onTap,
    required IconData icon,
  }) {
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
            child: Icon(icon, size: 40, color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: AppTextStyles.display(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption(fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(
              buttonLabel,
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

  Widget _buildFillUpCard(FuelFillUpModel fill) {
    final vehicle = controller.vehicleMap[fill.vehicleId];
    final vehicleName = vehicle?.nickname ?? 'Unknown Vehicle';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.brick.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.local_gas_station_rounded,
                          size: 16, color: AppColors.brick),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _dateFormat.format(fill.dateTime),
                          style: AppTextStyles.body(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        Text(
                          vehicleName,
                          style: AppTextStyles.caption(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 18, color: AppColors.textMuted),
                  onSelected: (val) {
                    if (val == 'edit') {
                      AddEditFillUpModal.show(context, fillUp: fill);
                    } else if (val == 'delete') {
                      _confirmDeleteFillUp(fill);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 16),
                          SizedBox(width: 8),
                          Text('Edit Record'),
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
          ),
          const SizedBox(height: 8),

          // Primary metrics row: Odometer, Gallons, Total Cost, Derived $/gal
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildFillUpMetric(
                  label: 'Odometer',
                  value: '${_numFormat.format(fill.odometer)} mi',
                  secondary: fill.distanceSincePrevious != null && fill.distanceSincePrevious! > 0
                      ? '+${_numFormat.format(fill.distanceSincePrevious!)} mi'
                      : null,
                ),
                _buildFillUpMetric(
                  label: 'Gallons',
                  value: '${fill.gallons.toStringAsFixed(3)} gal',
                  secondary: fill.isFullTank ? 'Full Tank' : 'Partial',
                ),
                _buildFillUpMetric(
                  label: 'Pump Price',
                  value: '${_currencyFormat.format(fill.pricePerGallon)}/gal',
                  secondary: 'Calculated',
                ),
                _buildFillUpMetric(
                  label: 'Total Paid',
                  value: _currencyFormat.format(fill.totalCost),
                  secondary: fill.costPerMile != null
                      ? '${_currencyFormat.format(fill.costPerMile)}/mi'
                      : null,
                  isBold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // MPG Badge / Economy banner
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: _buildMpgBadge(fill),
          ),

          if (fill.stationName != null && fill.stationName!.isNotEmpty ||
              fill.notes != null && fill.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  if (fill.stationName != null && fill.stationName!.isNotEmpty) ...[
                    const Icon(Icons.storefront_outlined, size: 12, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      fill.stationName!,
                      style: AppTextStyles.caption(fontSize: 10, color: AppColors.textMuted),
                    ),
                    const SizedBox(width: 12),
                  ],
                  if (fill.notes != null && fill.notes!.isNotEmpty)
                    Expanded(
                      child: Text(
                        fill.notes!,
                        style: AppTextStyles.caption(fontSize: 10, color: AppColors.inkSoft),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildMpgBadge(FuelFillUpModel fill) {
    if (fill.calculatedMpg != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.correctBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.sage.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle_outline_rounded,
                    size: 14, color: AppColors.positiveGreen),
                const SizedBox(width: 6),
                Text(
                  'Full-Tank Real MPG:',
                  style: AppTextStyles.caption(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            Text(
              '${fill.calculatedMpg!.toStringAsFixed(1)} MPG',
              style: AppTextStyles.tabularPrice(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.positiveGreen,
              ),
            ),
          ],
        ),
      );
    } else if (!fill.isFullTank) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.goldTint.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline, size: 13, color: AppColors.gold),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Partial fill-up: ${fill.gallons.toStringAsFixed(2)} gal accumulated toward next full tank.',
                style: AppTextStyles.caption(fontSize: 10, color: AppColors.ink),
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            const Icon(Icons.flag_outlined, size: 13, color: AppColors.textMuted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Baseline full tank established. Fuel economy calculates on next full fill-up.',
                style: AppTextStyles.caption(fontSize: 10, color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildChargingCard(EvChargingLogModel log) {
    final vehicle = controller.vehicleMap[log.vehicleId];
    final vehicleName = vehicle?.nickname ?? 'Unknown Vehicle';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.sage.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.electric_bolt_rounded,
                          size: 16, color: AppColors.sage),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _dateFormat.format(log.dateTime),
                          style: AppTextStyles.body(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        Text(
                          vehicleName,
                          style: AppTextStyles.caption(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 18, color: AppColors.textMuted),
                  onSelected: (val) {
                    if (val == 'edit') {
                      AddEditChargingModal.show(context, log: log);
                    } else if (val == 'delete') {
                      controller.deleteChargingLog(log.id);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit Record'),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete', style: TextStyle(color: AppColors.negativeRed)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildFillUpMetric(
                  label: 'Odometer',
                  value: '${_numFormat.format(log.odometer)} mi',
                  secondary: log.distanceSincePrevious != null && log.distanceSincePrevious! > 0
                      ? '+${_numFormat.format(log.distanceSincePrevious!)} mi'
                      : null,
                ),
                _buildFillUpMetric(
                  label: 'Energy Added',
                  value: '${log.kwhAdded.toStringAsFixed(1)} kWh',
                  secondary: log.chargingType.displayName,
                ),
                _buildFillUpMetric(
                  label: 'Energy Rate',
                  value: '${_currencyFormat.format(log.pricePerKwh)}/kWh',
                  secondary: 'Calculated',
                ),
                _buildFillUpMetric(
                  label: 'Total Cost',
                  value: _currencyFormat.format(log.totalCost),
                  secondary: log.costPerMile != null
                      ? '${_currencyFormat.format(log.costPerMile)}/mi'
                      : null,
                  isBold: true,
                ),
              ],
            ),
          ),
          if (log.kwhPer100Miles != null) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.sage.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Calculated Efficiency: ${log.kwhPer100Miles!.toStringAsFixed(1)} kWh/100mi',
                  style: AppTextStyles.caption(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.sage,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildFillUpMetric({
    required String label,
    required String value,
    String? secondary,
    bool isBold = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption(fontSize: 10, color: AppColors.textMuted)),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.tabularPrice(
            fontSize: 12,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        if (secondary != null) ...[
          const SizedBox(height: 1),
          Text(
            secondary,
            style: AppTextStyles.caption(fontSize: 9, color: AppColors.textMuted),
          ),
        ],
      ],
    );
  }

  void _confirmDeleteFillUp(FuelFillUpModel fill) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
        title: Text(
          'Delete Fill-Up Record?',
          style: AppTextStyles.display(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
        content: Text(
          'Are you sure you want to delete this fill-up? Subsequent MPG records for this vehicle will be recalculated automatically.',
          style: AppTextStyles.body(fontSize: 13, color: AppColors.inkSoft),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              await controller.deleteFillUp(fill.id);
              if (context.mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.negativeRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
