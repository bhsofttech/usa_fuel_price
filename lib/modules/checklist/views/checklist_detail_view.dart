import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/checklist_item_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/checklist_controller.dart';

class ChecklistDetailView extends StatefulWidget {
  const ChecklistDetailView({super.key});

  @override
  State<ChecklistDetailView> createState() => _ChecklistDetailViewState();
}

class _ChecklistDetailViewState extends State<ChecklistDetailView> {
  final ChecklistController _controller = Get.find<ChecklistController>();
  late String _checklistId;

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    _checklistId = arg is String ? arg : '';
    if (_checklistId.isNotEmpty) {
      _controller.loadChecklistDetails(_checklistId);
    } else {
      _controller.selectedChecklist.value = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inspection Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Inspection',
            onPressed: () {
              final chk = _controller.selectedChecklist.value;
              if (chk != null) {
                Get.toNamed(AppRoutes.addChecklist, arguments: chk)?.then((_) {
                  _controller.loadChecklistDetails(_checklistId);
                });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
            tooltip: 'Delete Inspection',
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: Obx(() {
        if (_controller.isDetailLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final chk = _controller.selectedChecklist.value;
        if (chk == null) {
          return EmptyStateWidget(
            icon: Icons.fact_check_outlined,
            title: 'Inspection Not Found',
            message: 'This inspection checklist could not be loaded or may have been deleted.',
            actionText: 'Go Back',
            onAction: () => Get.back(),
          );
        }

        final vehicleName = _controller.getVehicleName(chk.vehicleId);
        final sections = <String, List<ChecklistItemModel>>{};
        for (final item in chk.items) {
          sections.putIfAbsent(item.sectionName, () => []).add(item);
        }
        final conditionColor = switch (chk.overallCondition) {
          'Excellent' => const Color(0xFF34D399),
          'Good' => const Color(0xFF2DD4BF),
          'Fair' => const Color(0xFF38BDF8),
          'Needs Attention' => const Color(0xFFFBBF24),
          'Critical' => AppColors.danger,
          _ => AppColors.textTertiary,
        };

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
          children: [
            HeroBannerCard(
              title: chk.title,
              subtitle: '$vehicleName • ${Formatters.dateString(chk.inspectionDate)}',
              primaryLabel: 'Overall Condition',
              primaryValue: chk.overallCondition,
              icon: Icons.fact_check_rounded,
              badges: [
                StatusPill(label: chk.inspectionType, color: const Color(0xFF38BDF8), compact: true),
                StatusPill(label: chk.overallCondition, color: conditionColor, compact: true),
              ],
              stats: [
                SummaryStatItem(label: 'Passed', value: '${chk.goodCount} items'),
                SummaryStatItem(label: 'Attention', value: '${chk.attentionCount} items'),
                SummaryStatItem(label: 'Critical', value: '${chk.criticalCount} items'),
              ],
            ),
            const SizedBox(height: 16),

            // Score Summary Strip
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${chk.goodCount}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.success,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          'Passed',
                          style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextSecondary(context)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${chk.attentionCount}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.warning,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          'Attention',
                          style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextSecondary(context)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${chk.criticalCount}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.danger,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          'Critical',
                          style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextSecondary(context)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Sections & Items
            ...sections.entries.map((entry) {
              final sectionName = entry.key;
              final items = entry.value;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DetailSectionCard(
                  title: sectionName,
                  icon: Icons.checklist_rounded,
                  iconColor: AppColors.success,
                  children: [
                    ...items.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildStatusIcon(item.status),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.itemName,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (item.notes != null && item.notes!.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      item.notes!,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontStyle: FontStyle.italic,
                                        color: item.status == 'Critical'
                                            ? AppColors.danger
                                            : AppColors.warning,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            StatusPill(
                              label: item.status,
                              color: _getStatusColor(item.status),
                              compact: true,
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              );
            }),

            if (chk.overallNotes != null && chk.overallNotes!.isNotEmpty)
              DetailSectionCard(
                title: 'Inspection Notes & Observations',
                icon: Icons.notes_rounded,
                children: [
                  Text(
                    chk.overallNotes!,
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

  Widget _buildStatusIcon(String status) {
    IconData icon;
    Color color;
    switch (status) {
      case 'Good':
        icon = Icons.check_circle_rounded;
        color = AppColors.success;
        break;
      case 'Needs Attention':
        icon = Icons.warning_rounded;
        color = AppColors.warning;
        break;
      case 'Critical':
        icon = Icons.cancel_rounded;
        color = AppColors.danger;
        break;
      default:
        icon = Icons.remove_circle_outline_rounded;
        color = AppColors.textTertiary;
    }
    return Icon(icon, size: 19, color: color);
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Good':
        return AppColors.success;
      case 'Needs Attention':
        return AppColors.warning;
      case 'Critical':
        return AppColors.danger;
      default:
        return AppColors.textTertiary;
    }
  }

  void _confirmDelete(BuildContext context) {
    if (_checklistId.isEmpty) return;
    ConfirmationDialog.show(
      title: 'Delete Inspection Checklist',
      message: 'Are you sure you want to delete this inspection checklist?',
      confirmText: 'Delete',
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
      onConfirm: () async {
        await _controller.deleteChecklist(_checklistId);
        if (mounted) Get.back();
      },
    );
  }
}
