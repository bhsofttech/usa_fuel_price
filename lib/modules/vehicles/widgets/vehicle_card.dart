import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/vehicle_model.dart';

class VehicleCard extends StatelessWidget {
  final VehicleModel vehicle;
  final VoidCallback onTap;
  final VoidCallback? onSetDefault;
  final VoidCallback? onEdit;
  final VoidCallback? onArchive;
  final VoidCallback? onRestore;
  final VoidCallback? onDelete;

  const VehicleCard({
    super.key,
    required this.vehicle,
    required this.onTap,
    this.onSetDefault,
    this.onEdit,
    this.onArchive,
    this.onRestore,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhoto = vehicle.photoPath != null && File(vehicle.photoPath!).existsSync();
    final accentColor = AppColors.adaptiveAccent(context);

    return CustomCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                gradient: hasPhoto
                    ? null
                    : LinearGradient(
                        colors: [
                          accentColor.withValues(alpha: 0.16),
                          accentColor.withValues(alpha: 0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                color: hasPhoto ? AppColors.adaptiveSurfaceVariant(context) : null,
              ),
              child: hasPhoto
                  ? Image.file(
                      File(vehicle.photoPath!),
                      fit: BoxFit.cover,
                    )
                  : Icon(
                      Icons.directions_car_filled_rounded,
                      size: 32,
                      color: accentColor,
                    ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        vehicle.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.adaptiveTextPrimary(context),
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    if (vehicle.isDefault) ...[
                      const SizedBox(width: 7),
                      const StatusPill(
                        label: 'DEFAULT',
                        color: AppColors.success,
                        compact: true,
                      ),
                    ],
                    if (vehicle.status != 'Active') ...[
                      const SizedBox(width: 7),
                      StatusPill(
                        label: vehicle.status.toUpperCase(),
                        color: vehicle.status == 'Archived'
                            ? AppColors.textMuted
                            : AppColors.warning,
                        compact: true,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  vehicle.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.adaptiveTextSecondary(context),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.adaptiveSurfaceVariant(context),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.adaptiveBorder(context)),
                      ),
                      child: Text(
                        vehicle.formattedPlate,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.adaptiveTextPrimary(context),
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(Icons.speed_rounded, size: 14, color: AppColors.adaptiveTextMuted(context)),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        AppFormatters.distance(vehicle.currentOdometer),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.adaptiveTextSecondary(context),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert_rounded, size: 20, color: AppColors.adaptiveTextSecondary(context)),
            onSelected: (val) {
              if (val == 'default') onSetDefault?.call();
              if (val == 'edit') onEdit?.call();
              if (val == 'archive') onArchive?.call();
              if (val == 'restore') onRestore?.call();
              if (val == 'delete') onDelete?.call();
            },
            itemBuilder: (ctx) => [
              if (!vehicle.isDefault && vehicle.status == 'Active')
                const PopupMenuItem(
                  value: 'default',
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline_rounded, size: 18),
                      SizedBox(width: 10),
                      Text('Set as Default'),
                    ],
                  ),
                ),
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 10),
                    Text('Edit Vehicle'),
                  ],
                ),
              ),
              if (vehicle.status == 'Active')
                const PopupMenuItem(
                  value: 'archive',
                  child: Row(
                    children: [
                      Icon(Icons.archive_outlined, size: 18),
                      SizedBox(width: 10),
                      Text('Archive Vehicle'),
                    ],
                  ),
                )
              else
                const PopupMenuItem(
                  value: 'restore',
                  child: Row(
                    children: [
                      Icon(Icons.unarchive_outlined, size: 18),
                      SizedBox(width: 10),
                      Text('Restore Vehicle'),
                    ],
                  ),
                ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                    SizedBox(width: 10),
                    Text('Delete Vehicle', style: TextStyle(color: AppColors.error)),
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
