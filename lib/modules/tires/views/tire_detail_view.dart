import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../routes/app_routes.dart';
import '../controllers/tire_controller.dart';

class TireDetailView extends StatefulWidget {
  const TireDetailView({super.key});

  @override
  State<TireDetailView> createState() => _TireDetailViewState();
}

class _TireDetailViewState extends State<TireDetailView> {
  final TireController _controller = Get.find<TireController>();
  late String _tireSetId;
  bool _loadedOnce = false;

  @override
  void initState() {
    super.initState();
    _tireSetId = Get.arguments is String ? Get.arguments as String : '';
    _load();
  }

  Future<void> _load() async {
    if (_tireSetId.isNotEmpty) {
      await _controller.loadTireSetDetails(_tireSetId);
    }
    if (mounted) setState(() => _loadedOnce = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tire Set Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Tire Set',
            onPressed: () {
              final set = _controller.selectedTireSet.value;
              if (set != null) {
                Get.toNamed(AppRoutes.addTireSet, arguments: set)?.then((_) {
                  _controller.loadTireSetDetails(_tireSetId);
                });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
            tooltip: 'Delete Tire Set',
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: Obx(() {
        final set = _controller.selectedTireSet.value;
        if (!_loadedOnce && set == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (set == null || (_tireSetId.isNotEmpty && set.id != _tireSetId)) {
          return EmptyStateWidget(
            icon: Icons.tire_repair_outlined,
            title: 'Tire Set Not Found',
            message: 'This tire set may have been deleted.',
            actionText: 'Go Back',
            onAction: () => Get.back(),
          );
        }

        final vehicleName = _controller.getVehicleName(set.vehicleId);
        final mileage = _controller.getTireMileage(set);
        final sinceRot = _controller.getDistanceSinceLastRotation(set);
        final lastRot = _controller.getLastRotation(set.id);
        final statusColor = switch (set.status) {
          'Installed' => const Color(0xFF34D399),
          'Stored' => const Color(0xFF38BDF8),
          _ => AppColors.textMuted,
        };

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
          children: [
            HeroBannerCard(
              title: '${set.brand} ${set.model}',
              subtitle: '$vehicleName • ${set.tireType}',
              primaryLabel: 'Tire Size',
              primaryValue: set.tireSize,
              icon: Icons.tire_repair_rounded,
              badges: [
                StatusPill(label: set.status.toUpperCase(), color: statusColor, compact: true),
                StatusPill(
                  label: '${set.quantity} Tires • ${set.positionConfiguration}',
                  color: const Color(0xFFFCD34D),
                  compact: true,
                ),
              ],
              stats: [
                SummaryStatItem(label: 'Total Driven', value: Formatters.distance(mileage)),
                SummaryStatItem(
                  label: 'Since Rotation',
                  value: Formatters.distance(sinceRot),
                ),
              ],
            ),
            const SizedBox(height: 16),

            DetailSectionCard(
              title: 'Mileage & Wear Tracking',
              icon: Icons.speed_rounded,
              iconColor: AppColors.fuel,
              children: [
                DetailKeyValueRow(
                  label: 'Total Driven',
                  value: Formatters.distance(mileage),
                  boldValue: true,
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Since Rotation',
                  value: Formatters.distance(sinceRot),
                  valueColor: sinceRot > 10000 ? AppColors.warning : null,
                  boldValue: true,
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Installed On',
                  value:
                      '${Formatters.dateString(set.installationDate)} at ${Formatters.distance(set.installationOdometer)}',
                  showDivider: lastRot != null,
                ),
                if (lastRot != null)
                  DetailKeyValueRow(
                    label: 'Last Rotated',
                    value:
                        '${Formatters.dateString(lastRot.rotationDate)} at ${Formatters.distance(lastRot.odometer)} (${lastRot.rotationType})',
                  ),
              ],
            ),
            const SizedBox(height: 14),

            DetailSectionCard(
              title: 'Specifications & Purchase',
              icon: Icons.info_outline_rounded,
              children: [
                DetailKeyValueRow(
                  label: 'Configuration',
                  value: set.positionConfiguration,
                  showDivider: true,
                ),
                DetailKeyValueRow(
                  label: 'Quantity',
                  value: '${set.quantity} tires',
                  showDivider: (set.purchasePrice != null && set.purchasePrice! > 0) ||
                      set.vendor != null ||
                      set.warrantyDuration != null ||
                      (set.notes?.isNotEmpty ?? false),
                ),
                if (set.purchasePrice != null && set.purchasePrice! > 0)
                  DetailKeyValueRow(
                    label: 'Purchase Price',
                    value: Formatters.currency(set.purchasePrice!),
                    boldValue: true,
                    showDivider: set.vendor != null ||
                        set.warrantyDuration != null ||
                        (set.notes?.isNotEmpty ?? false),
                  ),
                if (set.vendor != null)
                  DetailKeyValueRow(
                    label: 'Vendor',
                    value: set.vendor!,
                    showDivider:
                        set.warrantyDuration != null || (set.notes?.isNotEmpty ?? false),
                  ),
                if (set.warrantyDuration != null)
                  DetailKeyValueRow(
                    label: 'Warranty',
                    value: set.warrantyDuration!,
                    showDivider: set.dotCode != null ||
                        set.treadDepth32nds != null ||
                        (set.notes?.isNotEmpty ?? false),
                  ),
                if (set.dotCode != null && set.dotCode!.isNotEmpty)
                  DetailKeyValueRow(
                    label: 'DOT Date Code',
                    value: set.dotCode!,
                    showDivider: set.treadDepth32nds != null || (set.notes?.isNotEmpty ?? false),
                  ),
                if (set.treadDepth32nds != null)
                  DetailKeyValueRow(
                    label: 'Tread Depth',
                    value: '${set.treadDepth32nds}/32"${set.treadDepth32nds! <= 2 ? ' (Legal Min Reached)' : (set.treadDepth32nds! <= 4 ? ' (Replace Soon)' : '')}',
                    valueColor: set.treadDepth32nds! <= 2
                        ? AppColors.error
                        : (set.treadDepth32nds! <= 4 ? AppColors.warning : AppColors.success),
                    boldValue: set.treadDepth32nds! <= 4,
                    showDivider: set.notes?.isNotEmpty ?? false,
                  ),
                if (set.notes != null && set.notes!.isNotEmpty)
                  DetailKeyValueRow(label: 'Notes', value: set.notes!),
              ],
            ),
            const SizedBox(height: 14),

            CustomCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Set Status',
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
                        set.status,
                        () => _changeStatus(set.id, 'Installed'),
                      ),
                      const SizedBox(width: 8),
                      _buildStatusOptionButton(
                        'Stored',
                        set.status,
                        () => _changeStatus(set.id, 'Stored'),
                      ),
                      const SizedBox(width: 8),
                      _buildStatusOptionButton(
                        'Retired',
                        set.status,
                        () => _changeStatus(set.id, 'Retired'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            CustomButton(
              text: 'Log Tire Rotation',
              icon: Icons.sync_rounded,
              isFullWidth: true,
              onPressed: () {
                Get.toNamed(AppRoutes.addTireRotation, arguments: set)?.then((_) {
                  _controller.loadTireSetDetails(_tireSetId);
                });
              },
            ),
            const SizedBox(height: 10),
            CustomButton(
              text: 'Replace This Tire Set',
              type: ButtonType.outline,
              icon: Icons.swap_horiz_rounded,
              isFullWidth: true,
              onPressed: () {
                Get.toNamed(AppRoutes.addTireReplacement, arguments: set)?.then((_) {
                  _controller.loadTireSetDetails(_tireSetId);
                });
              },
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
    await _controller.updateSetStatus(id, newStatus);
    _controller.loadTireSetDetails(id);
  }

  void _confirmDelete(BuildContext context) {
    ConfirmationDialog.show(
      title: 'Delete Tire Set',
      message: 'Are you sure you want to delete this tire set?',
      confirmLabel: 'Delete',
      isDestructive: true,
      onConfirm: () async {
        await _controller.deleteTireSet(_tireSetId);
        Get.back();
      },
    );
  }
}
