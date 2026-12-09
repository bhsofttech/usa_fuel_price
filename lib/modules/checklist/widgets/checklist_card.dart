import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/vehicle_checklist_model.dart';

class ChecklistCard extends StatelessWidget {
  final VehicleChecklistModel checklist;
  final String vehicleName;
  final VoidCallback onTap;

  const ChecklistCard({
    super.key,
    required this.checklist,
    required this.vehicleName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final conditionColor = switch (checklist.overallCondition) {
      'Excellent' => AppColors.success,
      'Good' => AppColors.conditionGood,
      'Fair' => AppColors.accent,
      'Needs Attention' => AppColors.warning,
      'Critical' => AppColors.danger,
      _ => AppColors.textTertiary,
    };

    return CustomCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.fact_check_rounded, color: AppColors.success, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      checklist.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.adaptiveTextPrimary(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            vehicleName,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.adaptiveTextSecondary(context),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '•',
                          style: TextStyle(
                            color: AppColors.adaptiveTextMuted(context),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          Formatters.dateString(checklist.inspectionDate),
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.adaptiveTextSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(
                label: checklist.overallCondition,
                color: conditionColor,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.speed_rounded,
                      size: 14,
                      color: AppColors.adaptiveTextMuted(context),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        Formatters.distance(checklist.odometer),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.adaptiveTextSecondary(context),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  if (checklist.criticalCount > 0) ...[
                    StatusPill(
                      label: '${checklist.criticalCount} Critical',
                      color: AppColors.danger,
                      compact: true,
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (checklist.attentionCount > 0) ...[
                    StatusPill(
                      label: '${checklist.attentionCount} Attention',
                      color: AppColors.warning,
                      compact: true,
                    ),
                    const SizedBox(width: 6),
                  ],
                  StatusPill(
                    label: '${checklist.goodCount} Passed',
                    color: AppColors.success,
                    compact: true,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
