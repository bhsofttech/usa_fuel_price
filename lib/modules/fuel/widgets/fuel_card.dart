import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/fuel_record_model.dart';

class FuelCard extends StatelessWidget {
  final FuelRecordModel record;
  final String vehicleName;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const FuelCard({
    super.key,
    required this.record,
    required this.vehicleName,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.adaptiveTintBg(context, AppColors.fuelLight, AppColors.fuel),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  record.fuelUnit == 'kWh' || record.fuelType == 'Electric'
                      ? Icons.ev_station_rounded
                      : Icons.local_gas_station_rounded,
                  size: 20,
                  color: AppColors.fuel,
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
                            AppFormatters.dateFromString(record.fuelDate),
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.adaptiveTextPrimary(context),
                            ),
                          ),
                        ),
                        Text(
                          AppFormatters.currency(record.totalCost),
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.adaptiveTextPrimary(context),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$vehicleName • ${AppFormatters.distance(record.odometer)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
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
              Flexible(
                child: Text(
                  '${AppFormatters.fuelQuantity(record.fuelQuantity, unit: AppFormatters.shortFuelUnit(record.fuelUnit))} @ ${AppFormatters.currency(record.pricePerUnit)}/unit',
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
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (record.fuelGrade != null && record.fuelGrade!.isNotEmpty) ...[
                    StatusPill(
                      label: record.fuelGrade!,
                      color: AppColors.fuel,
                      compact: true,
                    ),
                    const SizedBox(width: 6),
                  ],
                  StatusPill(
                    label: record.fuelUnit == 'kWh' || record.fuelType == 'Electric'
                        ? (record.isFullTank ? 'FULL CHARGE' : 'PARTIAL')
                        : (record.isFullTank ? 'FULL TANK' : 'PARTIAL'),
                    color: record.isFullTank ? AppColors.success : AppColors.warning,
                    compact: true,
                  ),
                  if (record.fuelEconomy != null) ...[
                    const SizedBox(width: 6),
                    StatusPill(
                      label: AppFormatters.formatFuelEconomy(
                        record.fuelEconomy,
                        recordFuelUnit: record.fuelUnit,
                      ),
                      color: AppColors.info,
                      compact: true,
                    ),
                  ],
                ],
              ),
            ],
          ),
          if (record.fuelStationName != null && record.fuelStationName!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.storefront_outlined,
                  size: 13.5,
                  color: AppColors.adaptiveTextMuted(context),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    record.fuelStationName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.adaptiveTextMuted(context),
                    ),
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
