import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/tire_set_model.dart';

class TireSetCard extends StatelessWidget {
  final TireSetModel tireSet;
  final String vehicleName;
  final double currentMileage;
  final double distanceSinceRotation;
  final VoidCallback onTap;

  const TireSetCard({
    super.key,
    required this.tireSet,
    required this.vehicleName,
    required this.currentMileage,
    required this.distanceSinceRotation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (tireSet.status) {
      'Installed' => AppColors.success,
      'Stored' => AppColors.accent,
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
                  color: AppColors.adaptiveTintBg(context, AppColors.fuelLight, AppColors.fuel),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.tire_repair_rounded, color: AppColors.fuel, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${tireSet.brand} ${tireSet.model}',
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
                          tireSet.tireSize,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: AppColors.adaptiveAccent(context),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '•',
                          style: TextStyle(color: AppColors.adaptiveTextMuted(context), fontSize: 12),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            tireSet.tireType,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.adaptiveTextSecondary(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(
                label: tireSet.status,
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
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.adaptiveTextMuted(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      vehicleName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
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
                      'Tire Life',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.adaptiveTextMuted(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Formatters.distance(currentMileage),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.adaptiveTextPrimary(context),
                        fontFeatures: const [FontFeature.tabularFigures()],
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
                      'Since Rotation',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.adaptiveTextMuted(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Formatters.distance(distanceSinceRotation),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: distanceSinceRotation > 10000
                            ? AppColors.warning
                            : AppColors.adaptiveTextPrimary(context),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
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
