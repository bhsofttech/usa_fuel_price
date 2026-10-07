import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

class DateTimeWidget extends StatelessWidget {
  final Color? titleColor;
  const DateTimeWidget({super.key, this.titleColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.goldTint.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppRadius.marker),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.schedule,
            color: AppColors.brick,
            size: 12,
          ),
          const SizedBox(width: 4),
          Text(
            DateFormat('MMM d, yyyy').format(DateTime.now().toUtc().toLocal()),
            style: AppTextStyles.body(
              color: titleColor ?? AppColors.brick,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
