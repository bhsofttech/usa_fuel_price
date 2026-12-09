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
import '../controllers/battery_controller.dart';

class BatteryDetailView extends StatefulWidget {
  const BatteryDetailView({super.key});

  @override
  State<BatteryDetailView> createState() => _BatteryDetailViewState();
}

class _BatteryDetailViewState extends State<BatteryDetailView> {
  final BatteryController _controller = Get.find<BatteryController>();
  late String _batteryId;
  bool _loadedOnce = false;

  @override
  void initState() {
    super.initState();
    _batteryId = Get.arguments is String ? Get.arguments as String : '';
    _load();
  }

  Future<void> _load() async {
    if (_batteryId.isNotEmpty) {
      await _controller.loadBatteryDetails(_batteryId);
    }
    if (mounted) setState(() => _loadedOnce = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Battery Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Battery',
            onPressed: () {
              final b = _controller.selectedRecord.value;
              if (b != null) {
                Get.toNamed(AppRoutes.addBattery, arguments: b)?.then((_) {
                  _controller.loadBatteryDetails(_batteryId);
                });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
            tooltip: 'Delete Battery',
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: Obx(() {
        final b = _controller.selectedRecord.value;
        if (!_loadedOnce && b == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (b == null || (_batteryId.isNotEmpty && b.id != _batteryId)) {
          return EmptyStateWidget(
            icon: Icons.battery_charging_full_outlined,
            title: 'Battery Record Not Found',
            message: 'This battery record may have been deleted.',
            actionText: 'Go Back',
            onAction: () => Get.back(),
          );
        }

        final vehicleName = _controller.getVehicleName(b.vehicleId);
        final age = _controller.getBatteryAge(b);
        final warranty = _controller.getWarrantyStatus(b);
        final statusColor = switch (b.status) {
          'Installed' => const Color(0xFF34D399),
          'Stored' => const Color(0xFF38BDF8),
          'Testing Required' => const Color(0xFFFBBF24),
          _ => AppColors.textMuted,
        };

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
          children: [
            HeroBannerCard(
              title: '${b.brand} ${b.model}',
              subtitle: '$vehicleName • ${b.batteryType}',
              primaryLabel: 'Total Investment',
              primaryValue: Formatters.currency(b.totalCost),
              icon: Icons.battery_charging_full_rounded,
              badges: [
                StatusPill(label: b.status.toUpperCase(), color: statusColor, compact: true),
                StatusPill(
                  label: warranty,
                  color: warranty == 'Expired' ? AppColors.error : const Color(0xFF34D399),
                  compact: true,
                ),
              ],
              stats: [
                SummaryStatItem(label: 'Time in Service', value: age),
                SummaryStatItem(label: 'Warranty', value: warranty),
              ],
            ),
            const SizedBox(height: 16),

            DetailSectionCard(
              title: 'Battery Health & Warranty',
              icon: Icons.health_and_safety_outlined,
              iconColor: AppColors.warning,
              children: [
                DetailKeyValueRow(label: 'Time in Service', value: age, boldValue: true, showDivider: true),
                DetailKeyValueRow(
                  label: 'Warranty Status',
                  value: warranty,
                  valueColor: warranty == 'Expired' ? AppColors.danger : AppColors.success,
                  boldValue: true,
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Installed On',
                  value:
                      '${Formatters.dateString(b.installationDate)} at ${Formatters.distance(b.installationOdometer)}',
                  showDivider: b.warrantyExpiryDate != null,
                ),
                if (b.warrantyExpiryDate != null)
                  DetailKeyValueRow(
                    label: 'Warranty Expiry',
                    value: Formatters.dateString(b.warrantyExpiryDate!),
                  ),
              ],
            ),
            const SizedBox(height: 14),

            DetailSectionCard(
              title: 'Technical Specs & Purchase',
              icon: Icons.bolt_rounded,
              children: [
                if (b.specification != null && b.specification!.isNotEmpty)
                  DetailKeyValueRow(label: 'Specifications', value: b.specification!, showDivider: true),
                if (b.serialNumber != null && b.serialNumber!.isNotEmpty)
                  DetailKeyValueRow(label: 'Serial Number', value: b.serialNumber!, showDivider: true),
                DetailKeyValueRow(
                  label: 'Battery Price',
                  value: Formatters.currency(b.purchasePrice),
                  boldValue: true,
                  showDivider:
                      b.installationCost > 0 || b.vendor != null || (b.notes?.isNotEmpty ?? false),
                ),
                if (b.installationCost > 0)
                  DetailKeyValueRow(
                    label: 'Installation Cost',
                    value: Formatters.currency(b.installationCost),
                    showDivider: b.vendor != null || (b.notes?.isNotEmpty ?? false),
                  ),
                if (b.vendor != null)
                  DetailKeyValueRow(
                    label: 'Vendor / Store',
                    value: b.vendor!,
                    showDivider: b.notes?.isNotEmpty ?? false,
                  ),
                if (b.notes != null && b.notes!.isNotEmpty)
                  DetailKeyValueRow(label: 'Notes', value: b.notes!),
              ],
            ),
            const SizedBox(height: 14),

            if (b.receiptPath != null &&
                b.receiptPath!.isNotEmpty &&
                File(b.receiptPath!).existsSync()) ...[
              CustomCard(
                padding: const EdgeInsets.all(16),
                child: AttachmentPreviewTile(
                  title: 'Receipt Attachment',
                  filePath: b.receiptPath,
                ),
              ),
              const SizedBox(height: 14),
            ],

            CustomCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Update Battery Status',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.adaptiveTextPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildStatusOptionButton(
                        'Installed',
                        b.status,
                        () => _changeStatus(b.id, 'Installed'),
                      ),
                      const SizedBox(width: 8),
                      _buildStatusOptionButton(
                        'Replaced',
                        b.status,
                        () => _changeStatus(b.id, 'Replaced'),
                      ),
                      const SizedBox(width: 8),
                      _buildStatusOptionButton(
                        'Stored',
                        b.status,
                        () => _changeStatus(b.id, 'Stored'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStatusOptionButton(String targetStatus, String currentStatus, VoidCallback onTap) {
    final isSel = targetStatus == currentStatus;
    return Expanded(
      child: Builder(
        builder: (context) {
          final active = AppColors.adaptiveAccent(context);
          return InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSel
                    ? active.withValues(alpha: 0.14)
                    : AppColors.adaptiveSurfaceVariant(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSel ? active : AppColors.adaptiveBorder(context),
                  width: isSel ? 1.5 : 1,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                targetStatus,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                  color: isSel ? active : AppColors.adaptiveTextSecondary(context),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _changeStatus(String id, String newStatus) async {
    await _controller.updateStatus(id, newStatus);
    _controller.loadBatteryDetails(id);
  }

  void _confirmDelete(BuildContext context) {
    ConfirmationDialog.show(
      title: 'Delete Battery Record',
      message: 'Are you sure you want to delete this battery record?',
      confirmLabel: 'Delete',
      isDestructive: true,
      onConfirm: () async {
        await _controller.deleteRecord(_batteryId);
        Get.back();
      },
    );
  }
}
