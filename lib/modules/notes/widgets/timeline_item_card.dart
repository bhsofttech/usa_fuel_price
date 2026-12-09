import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/activity_timeline_item_model.dart';

class TimelineItemCard extends StatelessWidget {
  final ActivityTimelineItemModel item;
  final String vehicleName;
  final bool isLast;

  const TimelineItemCard({
    super.key,
    required this.item,
    required this.vehicleName,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline indicator with connecting vertical line
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: item.color, width: 2),
                  ),
                  child: Icon(item.icon, size: 14, color: item.color),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.adaptiveBorderSoft(context),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Event Card
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CustomCard(
                onTap: item.route != null
                    ? () {
                        if (item.routeArgs != null) {
                          Get.toNamed(item.route!, arguments: item.routeArgs);
                        } else {
                          Get.toNamed(item.route!);
                        }
                      }
                    : null,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StatusPill(
                          label: item.activityType,
                          color: item.color,
                          compact: true,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            Formatters.dateString(item.date),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.adaptiveTextSecondary(context),
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.cost != null && item.cost! > 0)
                          Text(
                            Formatters.currency(item.cost!),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                              color: AppColors.danger,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$vehicleName • ${item.subtitle}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.adaptiveTextSecondary(context),
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.odometer != null && item.odometer! > 0) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.speed_rounded, size: 13, color: AppColors.adaptiveTextMuted(context)),
                          const SizedBox(width: 4),
                          Text(
                            Formatters.distance(item.odometer!),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.adaptiveTextMuted(context),
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
