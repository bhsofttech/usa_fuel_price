import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/repair_record_model.dart';

class RepairCard extends StatelessWidget {
  final RepairRecordModel record;
  final String vehicleName;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const RepairCard({
    super.key,
    required this.record,
    required this.vehicleName,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (record.repairStatus) {
      'Completed' => AppColors.success,
      'In Progress' => AppColors.accent,
      'Pending Parts' => AppColors.warning,
      _ => AppColors.adaptiveTextMuted(context),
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
                  color: AppColors.adaptiveTintBg(context, AppColors.errorLight, AppColors.repair),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.handyman_rounded, color: AppColors.repair, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.title,
                      style: TextStyle(
                        fontSize: 14.5,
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
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '•',
                          style: TextStyle(color: AppColors.adaptiveTextMuted(context), fontSize: 12),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          Formatters.dateString(record.repairDate),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Formatters.currency(record.totalCost),
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.danger,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 4),
                  StatusPill(
                    label: record.repairStatus,
                    color: statusColor,
                    compact: true,
                  ),
                ],
              ),
              if (onEdit != null || onDelete != null)
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.more_vert_rounded,
                    size: 18,
                    color: AppColors.adaptiveTextMuted(context),
                  ),
                  onSelected: (val) {
                    if (val == 'edit') onEdit?.call();
                    if (val == 'delete') onDelete?.call();
                  },
                  itemBuilder: (_) => [
                    if (onEdit != null)
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                    if (onDelete != null)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: AppColors.error)),
                          ],
                        ),
                      ),
                  ],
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
                      Icons.storefront_outlined,
                      size: 14,
                      color: AppColors.adaptiveTextMuted(context),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        record.repairShop,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.adaptiveTextSecondary(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Icon(
                    Icons.speed_rounded,
                    size: 14,
                    color: AppColors.adaptiveTextMuted(context),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    Formatters.distance(record.odometer),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.adaptiveTextSecondary(context),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (record.partsReplaced != null && record.partsReplaced!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.settings_outlined,
                  size: 13.5,
                  color: AppColors.adaptiveTextMuted(context),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    'Parts: ${record.partsReplaced!}',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.adaptiveTextMuted(context),
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
