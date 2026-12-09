import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/routes/app_routes.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../controllers/fuel_controller.dart';

class FuelDetailView extends StatefulWidget {
  final String recordId;

  const FuelDetailView({super.key, required this.recordId});

  @override
  State<FuelDetailView> createState() => _FuelDetailViewState();
}

class _FuelDetailViewState extends State<FuelDetailView> {
  @override
  void initState() {
    super.initState();
    final controller = Get.find<FuelController>();
    controller.loadRecordDetails(widget.recordId);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FuelController>();

    return Obx(() {
      if (controller.isDetailLoading.value && controller.selectedRecord.value == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Fuel Details')),
          body: const Center(child: CircularProgressIndicator()),
        );
      }

      final record = controller.selectedRecord.value;
      if (record == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Fuel Details')),
          body: EmptyStateWidget(
            icon: Icons.local_gas_station_outlined,
            title: 'Fuel Record Not Found',
            message: 'This fuel log may have been deleted.',
            actionText: 'Go Back',
            onAction: () => Get.back(),
          ),
        );
      }

      final vehicleName = controller.getVehicleName(record.vehicleId);

      return Scaffold(
        appBar: AppBar(
          title: const Text('Fuel Details'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit Record',
              onPressed: () async {
                await Get.toNamed(AppRoutes.editFuel, arguments: record);
                controller.loadRecordDetails(widget.recordId);
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
              tooltip: 'Delete Record',
              onPressed: () {
                ConfirmationDialog.show(
                  title: 'Delete Record',
                  message: 'Are you sure you want to delete this fuel record?',
                  isDestructive: true,
                  onConfirm: () async {
                    await controller.deleteFuelRecord(record.id);
                    Get.back();
                  },
                );
              },
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
          children: [
            HeroBannerCard(
              title: vehicleName,
              subtitle: AppFormatters.dateFromString(record.fuelDate),
              primaryLabel: 'Total Refuel Cost',
              primaryValue: AppFormatters.currency(record.totalCost),
              icon: Icons.local_gas_station_rounded,
              gradientColors: const [Color(0xFF0F172A), Color(0xFF2E1E16), Color(0xFF6B2D12)],
              badges: [
                StatusPill(
                  label: record.isFullTank ? 'FULL TANK' : 'PARTIAL TANK',
                  color: record.isFullTank ? const Color(0xFF34D399) : const Color(0xFFFBBF24),
                  compact: true,
                ),
                if (record.fuelEconomy != null)
                  StatusPill(
                    label: AppFormatters.formatFuelEconomy(
                      record.fuelEconomy,
                      recordFuelUnit: record.fuelUnit,
                    ),
                    color: const Color(0xFF38BDF8),
                    compact: true,
                  ),
              ],
              stats: [
                SummaryStatItem(
                  label: 'Quantity',
                  value: AppFormatters.fuelQuantity(
                    record.fuelQuantity,
                    unit: AppFormatters.shortFuelUnit(record.fuelUnit),
                  ),
                ),
                SummaryStatItem(
                  label: 'Price / Unit',
                  value: AppFormatters.currency(record.pricePerUnit),
                ),
                SummaryStatItem(
                  label: 'Odometer',
                  value: AppFormatters.distance(record.odometer),
                ),
              ],
            ),
            const SizedBox(height: 16),

            DetailSectionCard(
              title: 'Refueling Details',
              icon: Icons.receipt_long_rounded,
              iconColor: AppColors.fuel,
              children: [
                DetailKeyValueRow(label: 'Vehicle', value: vehicleName, showDivider: true),
                DetailKeyValueRow(
                  label: 'Fuel Type',
                  value: record.fuelGrade != null && record.fuelGrade!.isNotEmpty
                      ? '${record.fuelType} (${record.fuelGrade})'
                      : record.fuelType,
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Payment Method',
                  value: record.paymentMethodName ?? 'Not specified',
                  showDivider: record.fuelStationName != null ||
                      record.fuelStationLocation != null ||
                      record.distanceTraveled != null ||
                      record.fuelEconomy != null,
                ),
                if (record.fuelStationName != null)
                  DetailKeyValueRow(
                    label: 'Station Name',
                    value: record.fuelStationName!,
                    showDivider: record.fuelStationLocation != null ||
                        record.distanceTraveled != null ||
                        record.fuelEconomy != null,
                  ),
                if (record.fuelStationLocation != null)
                  DetailKeyValueRow(
                    label: 'Station Location',
                    value: record.fuelStationLocation!,
                    showDivider: record.distanceTraveled != null || record.fuelEconomy != null,
                  ),
                if (record.distanceTraveled != null)
                  DetailKeyValueRow(
                    label: 'Trip Distance',
                    value: AppFormatters.distance(record.distanceTraveled),
                    showDivider: record.fuelEconomy != null,
                  ),
                if (record.fuelEconomy != null)
                  DetailKeyValueRow(
                    label: 'Fuel Economy',
                    value: AppFormatters.formatFuelEconomy(
                      record.fuelEconomy,
                      recordFuelUnit: record.fuelUnit,
                    ),
                    valueColor: AppColors.success,
                    boldValue: true,
                  ),
                if (record.notes != null && record.notes!.isNotEmpty) ...[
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
                    record.notes!,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.adaptiveTextPrimary(context),
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),

            if (record.receiptPath != null && File(record.receiptPath!).existsSync())
              CustomCard(
                padding: const EdgeInsets.all(16),
                child: AttachmentPreviewTile(
                  title: 'Attached Receipt',
                  filePath: record.receiptPath,
                ),
              ),
          ],
        ),
      );
    });
  }
}
