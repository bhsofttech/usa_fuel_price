import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/battery_record_model.dart';

class BatteryCard extends StatelessWidget {
  final BatteryRecordModel battery;
  final String vehicleName;
  final String ageString;
  final String warrantyStatus;
  final VoidCallback onTap;

  const BatteryCard({
    super.key,
    required this.battery,
    required this.vehicleName,
    required this.ageString,
    required this.warrantyStatus,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (battery.status) {
      'Installed' => AppColors.success,
      'Stored' => AppColors.accent,
      'Testing Required' => AppColors.warning,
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
                  color: AppColors.warning.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.battery_charging_full_rounded,
                  color: AppColors.warning,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${battery.brand} ${battery.model}',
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
                        Text(
                          battery.batteryType,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: AppColors.adaptiveAccent(context),
                          ),
                        ),
                        if (battery.specification != null &&
                            battery.specification!.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Text(
                            '•',
                            style: TextStyle(
                              color: AppColors.adaptiveTextMuted(context),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              battery.specification!,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.adaptiveTextSecondary(context),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(
                label: battery.status,
                color: statusColor,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vehicle',
                      style: TextStyle(fontSize: 11, color: AppColors.adaptiveTextMuted(context)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      vehicleName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'In Service',
                      style: TextStyle(fontSize: 11, color: AppColors.adaptiveTextMuted(context)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ageString,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.adaptiveTextPrimary(context),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Warranty',
                      style: TextStyle(fontSize: 11, color: AppColors.adaptiveTextMuted(context)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      warrantyStatus,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: warrantyStatus == 'Expired' ? AppColors.danger : AppColors.success,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
