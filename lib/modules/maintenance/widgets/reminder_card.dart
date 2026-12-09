import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/maintenance_reminder_model.dart';

class ReminderCard extends StatelessWidget {
  final MaintenanceReminderModel reminder;
  final String vehicleName;
  final VoidCallback onTap;
  final VoidCallback? onComplete;
  final VoidCallback? onSnooze;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ReminderCard({
    super.key,
    required this.reminder,
    required this.vehicleName,
    required this.onTap,
    this.onComplete,
    this.onSnooze,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    Color priorityColor;
    switch (reminder.priority) {
      case 'Critical':
        priorityColor = AppColors.priorityCritical;
        break;
      case 'High':
        priorityColor = AppColors.priorityHigh;
        break;
      case 'Medium':
        priorityColor = AppColors.priorityMedium;
        break;
      case 'Low':
      default:
        priorityColor = AppColors.priorityLow;
        break;
    }

    Color statusFgColor;
    switch (reminder.status) {
      case 'Overdue':
        statusFgColor = AppColors.error;
        break;
      case 'Due Soon':
        statusFgColor = AppColors.warning;
        break;
      case 'Completed':
        statusFgColor = AppColors.success;
        break;
      case 'Cancelled':
      case 'Snoozed':
        statusFgColor = AppColors.adaptiveTextMuted(context);
        break;
      case 'Upcoming':
      default:
        statusFgColor = AppColors.info;
        break;
    }

    final isActionable = !reminder.isCompleted && reminder.status != 'Cancelled';

    return CustomCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 4.5,
                height: 40,
                decoration: BoxDecoration(
                  color: priorityColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            reminder.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.adaptiveTextPrimary(context),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusPill(
                          label: reminder.status.toUpperCase(),
                          color: statusFgColor,
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$vehicleName • ${reminder.category}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.adaptiveTextSecondary(context),
                      ),
                    ),
                  ],
                ),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (reminder.dueDate != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.event_outlined,
                            size: 13.5,
                            color: AppColors.adaptiveTextMuted(context),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            AppFormatters.dateFromString(reminder.dueDate),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.adaptiveTextPrimary(context),
                            ),
                          ),
                        ],
                      ),
                    if (reminder.dueOdometer != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.speed_outlined,
                            size: 13.5,
                            color: AppColors.adaptiveTextMuted(context),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            AppFormatters.distance(reminder.dueOdometer),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.adaptiveTextPrimary(context),
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (isActionable) ...[
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onSnooze != null)
                      InkWell(
                        onTap: onSnooze,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.adaptiveSurfaceVariant(context),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            'Snooze',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.adaptiveTextSecondary(context),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(width: 6),
                    if (onComplete != null)
                      ElevatedButton(
                        onPressed: onComplete,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          minimumSize: const Size(0, 28),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Complete',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
