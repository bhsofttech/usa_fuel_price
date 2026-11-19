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
      final trimmed = item.time.trim();
      final upper = trimmed.toUpperCase();
      if (upper.endsWith('AM') || upper.endsWith('PM')) {
        final parts = trimmed.split(RegExp(r'\s+'));
        if (parts.length >= 2) {
          displayTime = parts[0];
          amPm = parts[1].toUpperCase();
        } else {
          displayTime = trimmed;
        }
      } else if (trimmed.contains(':')) {
        try {
          final dt = DateFormat('HH:mm').parse(trimmed);
          displayTime = DateFormat('h:mm').format(dt);
          amPm = DateFormat('a').format(dt);
        } catch (_) {
          displayTime = trimmed;
        }
      } else {
        displayTime = trimmed;
      }
    }

    final isDay = item.isDayTime;
    final flagStr = item.flag ?? '🌐';
    final locationSubtitle = (item.state != null && item.state!.isNotEmpty)
        ? '${item.state}, ${item.country}'
        : item.country;

    // Build concise, clean metadata line (e.g. "Today • +3h • UTC-4")
    final metadataItems = <String>[
      item.relativeDay,
      if (item.timeDiff != null && item.timeDiff!.isNotEmpty) item.timeDiff!,
      if (item.utcOffset != null && item.utcOffset!.isNotEmpty) item.utcOffset!,
    ];
    final metadataText = metadataItems.join(' • ');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        border: Border.all(
          color: AppColors.line.withValues(alpha: 0.6),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.cardLarge),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Flag Avatar Badge
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.line.withValues(alpha: 0.5),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    flagStr,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),

                const SizedBox(width: 10),

                // City, Country/State, and Relative Time
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // City Name
                      Text(
                        item.city,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.display(
                          fontWeight: FontWeight.w700,
                          fontSize: 15.5,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),

                      // Location Subtitle
                      Text(
                        locationSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.eyebrow(
                          fontSize: 11.0,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                          letterSpacing: 0.2,
                        ),
                      ),

                      const SizedBox(height: 3),

                      // Metadata line: Relative Day • Time Difference • UTC Offset (Guaranteed zero overflow)
                      Text(
                        metadataText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: item.relativeDay != 'Today'
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: item.relativeDay != 'Today'
                              ? AppColors.brick
                              : AppColors.textMuted.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Day/Night Indicator & Digital Time
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          displayTime,
                          style: AppTextStyles.tabularPrice(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        if (amPm.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text(
                              amPm,
                              style: AppTextStyles.eyebrow(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDay
                            ? const Color(0xFFFEF3C7) // warm amber tint
                            : const Color(0xFFEEF2FF), // soft indigo tint
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isDay
                              ? const Color(0xFFFDE68A)
                              : const Color(0xFFC7D2FE),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isDay
                                ? Icons.wb_sunny_rounded
                                : Icons.nightlight_round,
                            size: 11.5,
                            color: isDay
                                ? const Color(0xFFD97706)
                                : const Color(0xFF4F46E5),
                          ),
                          const SizedBox(width: 3.5),
                          Text(
                            isDay ? 'Day' : 'Night',
                            style: TextStyle(
                              fontSize: 10.0,
                              fontWeight: FontWeight.w600,
                              color: isDay
                                  ? const Color(0xFFB45309)
                                  : const Color(0xFF3730A3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: 2),

                // Favorite Action Button - 42x42dp touch target
                Semantics(
                  button: true,
                  label: isFav ? 'Remove from favorites' : 'Add to favorites',
                  child: InkWell(
                    onTap: onFavTap,
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      constraints:
                          const BoxConstraints(minWidth: 42, minHeight: 42),
                      alignment: Alignment.center,
                      child: Icon(
                        isFav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFav ? AppColors.brick : AppColors.iconMuted,
                        size: 21,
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
