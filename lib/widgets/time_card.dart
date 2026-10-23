import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:usa_gas_price/model/time_info.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

class TimeCard extends StatelessWidget {
  final Timeinfo item;
  final bool isFav;
  final VoidCallback onFavTap;

  const TimeCard({
    super.key,
    required this.item,
    required this.isFav,
    required this.onFavTap,
  });

  @override
  Widget build(BuildContext context) {
    // Format Display Time
    String displayTime = item.time;
    String amPm = "";

    if (item.timerCurrentTime != null) {
      displayTime = DateFormat('h:mm').format(item.timerCurrentTime!);
      amPm = DateFormat('a').format(item.timerCurrentTime!);
    } else {
      final parts = item.time.trim().split(" ");
      if (parts.isNotEmpty) {
        displayTime = parts.last;
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        border: Border.all(
          color: AppColors.line,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Get.to(
            //   () => TimeDetailScreen(timeInfo: item),
            //   transition: Transition.cupertino,
            // );
          },
          borderRadius: BorderRadius.circular(AppRadius.cardLarge),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                // City and Country
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.city,
                        style: AppTextStyles.display(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.country.toUpperCase(),
                        style: AppTextStyles.eyebrow(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // Time
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      displayTime,
                      style: AppTextStyles.tabularPrice(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    if (amPm.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 4.0),
                        child: Text(
                          amPm,
                          style: AppTextStyles.eyebrow(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(width: 8),

                // Action - min 48x48dp touch target with WCAG compliant contrast
                Semantics(
                  button: true,
                  label: isFav ? 'Remove from favorites' : 'Add to favorites',
                  child: InkWell(
                    onTap: onFavTap,
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                      alignment: Alignment.center,
                      child: Icon(
                        isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: isFav
                            ? AppColors.brick
                            : AppColors.iconMuted,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
