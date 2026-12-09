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
import '../controllers/maintenance_controller.dart';

class MaintenanceDetailView extends StatefulWidget {
  final String? recordId;

  const MaintenanceDetailView({super.key, this.recordId});

  @override
  State<MaintenanceDetailView> createState() => _MaintenanceDetailViewState();
}

class _MaintenanceDetailViewState extends State<MaintenanceDetailView> {
  late String _id;
  bool _loadedOnce = false;

  @override
  void initState() {
    super.initState();
    _id = widget.recordId ?? (Get.arguments is String ? Get.arguments as String : '');
    _load();
  }

  Future<void> _load() async {
    final controller = Get.find<MaintenanceController>();
    if (_id.isNotEmpty) {
      await controller.loadRecordDetails(_id);
    }
    if (mounted) setState(() => _loadedOnce = true);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MaintenanceController>();

    return Obx(() {
      final rec = controller.selectedRecord.value;
      if (!_loadedOnce && rec == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Service Details')),
          body: const Center(child: CircularProgressIndicator()),
        );
      }

      if (rec == null || (_id.isNotEmpty && rec.id != _id)) {
        return Scaffold(
          appBar: AppBar(title: const Text('Service Details')),
          body: EmptyStateWidget(
            icon: Icons.build_circle_outlined,
            title: 'Service Record Not Found',
            message: 'This service record may have been deleted.',
            actionText: 'Go Back',
            onAction: () => Get.back(),
          ),
        );
      }

      final vehicleName = controller.getVehicleName(rec.vehicleId);

      return Scaffold(
        appBar: AppBar(
          title: const Text('Service Details'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit Record',
              onPressed: () async {
                await Get.toNamed(AppRoutes.editMaintenance, arguments: rec);
                controller.loadRecordDetails(_id);
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
              tooltip: 'Delete Record',
              onPressed: () {
                ConfirmationDialog.show(
                  title: 'Delete Service Record',
                  message:
                      'Are you sure you want to delete "${rec.title}" (${AppFormatters.currency(rec.totalCost)})?',
                  isDestructive: true,
                  onConfirm: () async {
                    await controller.deleteRecord(rec.id);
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
              title: rec.title,
              subtitle: '$vehicleName • ${AppFormatters.dateFromString(rec.serviceDate)}',
              primaryLabel: 'Total Service Cost',
              primaryValue: AppFormatters.currency(rec.totalCost),
              icon: Icons.build_rounded,
              gradientColors: const [Color(0xFF0F172A), Color(0xFF172554), Color(0xFF1E3A8A)],
              badges: [
                StatusPill(
                  label: rec.categoryName.toUpperCase(),
                  color: const Color(0xFF60A5FA),
                  compact: true,
                ),
                StatusPill(
                  label: rec.serviceStatus.toUpperCase(),
                  color: const Color(0xFF34D399),
                  compact: true,
                ),
              ],
              stats: [
                SummaryStatItem(label: 'Labor Cost', value: AppFormatters.currency(rec.laborCost)),
                SummaryStatItem(label: 'Parts Cost', value: AppFormatters.currency(rec.partsCost)),
                SummaryStatItem(
                  label: 'Additional',
                  value: AppFormatters.currency(rec.additionalCost),
                ),
              ],
            ),
            const SizedBox(height: 16),

            DetailSectionCard(
              title: 'Service Information',
              icon: Icons.info_outline_rounded,
              iconColor: AppColors.maintenance,
              children: [
                DetailKeyValueRow(label: 'Vehicle', value: vehicleName, showDivider: true),
                DetailKeyValueRow(
                  label: 'Service Date',
                  value: AppFormatters.dateFromString(rec.serviceDate),
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Odometer',
                  value: AppFormatters.distance(rec.odometer),
                  showDivider: true,
                ),
                if (rec.providerName.isNotEmpty)
                  DetailKeyValueRow(label: 'Provider', value: rec.providerName, showDivider: true),
                if (rec.garageName != null)
                  DetailKeyValueRow(label: 'Shop / Garage', value: rec.garageName!, showDivider: true),
                if (rec.location != null)
                  DetailKeyValueRow(label: 'Location', value: rec.location!, showDivider: true),
                DetailKeyValueRow(
                  label: 'Payment Method',
                  value: rec.paymentMethodName ?? 'Not specified',
                ),
                if (rec.partsReplaced != null && rec.partsReplaced!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                  const SizedBox(height: 10),
                  Text(
                    'Parts Replaced',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.adaptiveTextSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    rec.partsReplaced!,
                    style: TextStyle(fontSize: 13, color: AppColors.adaptiveTextPrimary(context)),
                  ),
                ],
                if (rec.description.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                  const SizedBox(height: 10),
                  Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.adaptiveTextSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    rec.description,
                    style: TextStyle(fontSize: 13, color: AppColors.adaptiveTextPrimary(context)),
                  ),
                ],
                if (rec.notes != null && rec.notes!.isNotEmpty) ...[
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
                    rec.notes!,
                    style: TextStyle(fontSize: 13, color: AppColors.adaptiveTextPrimary(context)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),

            if (rec.receiptPath != null && File(rec.receiptPath!).existsSync())
              CustomCard(
                padding: const EdgeInsets.all(16),
                child: AttachmentPreviewTile(
                  title: 'Attached Receipt / Invoice',
                  filePath: rec.receiptPath,
                ),
              ),
          ],
        ),
      );
    });
  }
}
