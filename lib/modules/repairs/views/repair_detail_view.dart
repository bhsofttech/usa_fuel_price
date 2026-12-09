import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../routes/app_routes.dart';
import '../controllers/repair_controller.dart';

class RepairDetailView extends StatefulWidget {
  const RepairDetailView({super.key});

  @override
  State<RepairDetailView> createState() => _RepairDetailViewState();
}

class _RepairDetailViewState extends State<RepairDetailView> {
  final RepairController _controller = Get.find<RepairController>();
  late String _recordId;
  bool _loadedOnce = false;

  @override
  void initState() {
    super.initState();
    _recordId = Get.arguments is String ? Get.arguments as String : '';
    _load();
  }

  Future<void> _load() async {
    if (_recordId.isNotEmpty) {
      await _controller.loadRepairDetails(_recordId);
    }
    if (mounted) setState(() => _loadedOnce = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Repair Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Repair',
            onPressed: () {
              final rec = _controller.selectedRecord.value;
              if (rec != null) {
                Get.toNamed(AppRoutes.editRepair, arguments: rec)?.then((_) {
                  _controller.loadRepairDetails(_recordId);
                });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
            tooltip: 'Delete Repair',
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: Obx(() {
        final rec = _controller.selectedRecord.value;
        if (!_loadedOnce && rec == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (rec == null || (_recordId.isNotEmpty && rec.id != _recordId)) {
          return EmptyStateWidget(
            icon: Icons.handyman_outlined,
            title: 'Repair Record Not Found',
            message: 'This repair log may have been deleted.',
            actionText: 'Go Back',
            onAction: () => Get.back(),
          );
        }

        final vehicleName = _controller.getVehicleName(rec.vehicleId);
        final statusColor = switch (rec.repairStatus) {
          'Completed' => const Color(0xFF34D399),
          'In Progress' => const Color(0xFF38BDF8),
          'Pending Parts' => const Color(0xFFFBBF24),
          _ => AppColors.textMuted,
        };

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
          children: [
            HeroBannerCard(
              title: rec.title,
              subtitle: '$vehicleName • ${Formatters.dateString(rec.repairDate)}',
              primaryLabel: 'Total Repair Cost',
              primaryValue: Formatters.currency(rec.totalCost),
              icon: Icons.handyman_rounded,
              gradientColors: const [Color(0xFF0F172A), Color(0xFF38131B), Color(0xFF7F1D1D)],
              badges: [
                StatusPill(label: rec.repairStatus.toUpperCase(), color: statusColor, compact: true),
                StatusPill(label: rec.categoryName, color: const Color(0xFFFCA5A5), compact: true),
              ],
              stats: [
                SummaryStatItem(label: 'Labor Cost', value: Formatters.currency(rec.laborCost)),
                SummaryStatItem(label: 'Parts Cost', value: Formatters.currency(rec.partsCost)),
                if (rec.additionalCost > 0)
                  SummaryStatItem(
                    label: 'Additional',
                    value: Formatters.currency(rec.additionalCost),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            DetailSectionCard(
              title: 'Problem & Diagnostic',
              icon: Icons.build_circle_outlined,
              iconColor: AppColors.repair,
              children: [
                DetailKeyValueRow(
                  label: 'Category',
                  value: rec.categoryName,
                  showDivider: rec.description.isNotEmpty ||
                      (rec.partsReplaced?.isNotEmpty ?? false) ||
                      (rec.warrantyDetails?.isNotEmpty ?? false),
                ),
                if (rec.description.isNotEmpty)
                  DetailKeyValueRow(
                    label: 'Problem Description',
                    value: rec.description,
                    showDivider: (rec.partsReplaced?.isNotEmpty ?? false) ||
                        (rec.warrantyDetails?.isNotEmpty ?? false),
                  ),
                if (rec.partsReplaced != null && rec.partsReplaced!.isNotEmpty)
                  DetailKeyValueRow(
                    label: 'Parts Replaced',
                    value: rec.partsReplaced!,
                    showDivider: rec.warrantyDetails?.isNotEmpty ?? false,
                  ),
                if (rec.warrantyDetails != null && rec.warrantyDetails!.isNotEmpty)
                  DetailKeyValueRow(label: 'Warranty Terms', value: rec.warrantyDetails!),
              ],
            ),
            const SizedBox(height: 14),

            DetailSectionCard(
              title: 'Service Facility',
              icon: Icons.storefront_outlined,
              children: [
                DetailKeyValueRow(label: 'Repair Shop', value: rec.repairShop, showDivider: true),
                if (rec.mechanicName != null && rec.mechanicName!.isNotEmpty)
                  DetailKeyValueRow(label: 'Mechanic', value: rec.mechanicName!, showDivider: true),
                DetailKeyValueRow(
                  label: 'Odometer at Repair',
                  value: Formatters.distance(rec.odometer),
                  showDivider: rec.paymentMethodName != null,
                ),
                if (rec.paymentMethodName != null)
                  DetailKeyValueRow(label: 'Payment Method', value: rec.paymentMethodName!),
              ],
            ),
            const SizedBox(height: 14),

            DetailSectionCard(
              title: 'Cost Breakdown',
              icon: Icons.receipt_long_outlined,
              iconColor: AppColors.danger,
              children: [
                DetailKeyValueRow(
                  label: 'Labor Cost',
                  value: Formatters.currency(rec.laborCost),
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Parts Cost',
                  value: Formatters.currency(rec.partsCost),
                  showDivider: true,
                ),
                if (rec.additionalCost > 0)
                  DetailKeyValueRow(
                    label: 'Additional Cost',
                    value: Formatters.currency(rec.additionalCost),
                    showDivider: true,
                  ),
                DetailKeyValueRow(
                  label: 'Total Repair Cost',
                  value: Formatters.currency(rec.totalCost),
                  valueColor: AppColors.danger,
                  boldValue: true,
                ),
              ],
            ),
            const SizedBox(height: 14),

            if (rec.receiptPath != null &&
                rec.receiptPath!.isNotEmpty &&
                File(rec.receiptPath!).existsSync()) ...[
              CustomCard(
                padding: const EdgeInsets.all(16),
                child: AttachmentPreviewTile(
                  title: 'Receipt Attachment',
                  filePath: rec.receiptPath,
                ),
              ),
              const SizedBox(height: 14),
            ],

            if (rec.notes != null && rec.notes!.isNotEmpty)
              DetailSectionCard(
                title: 'Notes',
                icon: Icons.notes_rounded,
                children: [
                  Text(
                    rec.notes!,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.adaptiveTextPrimary(context),
                      height: 1.45,
                    ),
                  ),
                ],
              ),
          ],
        );
      }),
    );
  }

  void _confirmDelete(BuildContext context) {
    ConfirmationDialog.show(
      title: 'Delete Repair Record',
      message:
          'Are you sure you want to delete this repair record? Any linked expense will also be removed.',
      confirmLabel: 'Delete',
      isDestructive: true,
      onConfirm: () async {
        await _controller.deleteRecord(_recordId);
        Get.back();
      },
    );
  }
}
