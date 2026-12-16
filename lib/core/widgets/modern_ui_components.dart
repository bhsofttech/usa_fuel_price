import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../routes/app_routes.dart';
import '../constants/app_colors.dart';
import '../utils/formatters.dart';
import 'custom_card.dart';

/// Semantic status/category badge pill used uniformly across cards and details.
class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final bool compact;

  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.11),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.35 : 0.25),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: compact ? 11.5 : 13, color: color),
            SizedBox(width: compact ? 4 : 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 10.5 : 11.5,
                fontWeight: FontWeight.w700,
                color: color,
                letterSpacing: -0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Unified search field + optional dropdown filter bar with matching heights.
class SearchFilterBar extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final String searchQuery;
  final VoidCallback? onClear;
  final Widget? trailingFilter;
  final EdgeInsetsGeometry padding;

  const SearchFilterBar({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.searchQuery,
    this.onClear,
    this.trailingFilter,
    this.padding = const EdgeInsets.fromLTRB(6, 12, 6, 8),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.adaptiveSurface(context),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
                boxShadow: AppColors.cardShadow(context),
              ),
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                textAlignVertical: TextAlignVertical.center,
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.adaptiveTextPrimary(context),
                ),
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: TextStyle(
                    fontSize: 13,
                    color: AppColors.adaptiveTextMuted(context),
                  ),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 19,
                    color: AppColors.adaptiveTextMuted(context),
                  ),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            size: 17,
                            color: AppColors.adaptiveTextMuted(context),
                          ),
                          onPressed: () {
                            controller.clear();
                            if (onClear != null) {
                              onClear!();
                            } else {
                              onChanged('');
                            }
                          },
                        )
                      : null,
                ),
              ),
            ),
          ),
          if (trailingFilter != null) ...[
            const SizedBox(width: 10),
            Expanded(flex: 2, child: trailingFilter!),
          ],
        ],
      ),
    );
  }
}

/// Matching height compact vehicle/scope dropdown pill paired with SearchFilterBar.
class CompactDropdownPill<T> extends StatelessWidget {
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final IconData prefixIcon;

  const CompactDropdownPill({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.prefixIcon = Icons.directions_car_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final hasBoundedWidth = constraints.hasBoundedWidth;
        final dropdown = DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: items.any((item) => item.value == value) ? value : null,
            isExpanded: hasBoundedWidth,
            borderRadius: BorderRadius.circular(14),
            dropdownColor: AppColors.adaptiveSurface(context),
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: AppColors.adaptiveTextSecondary(context),
            ),
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.adaptiveTextPrimary(context),
            ),
            items: items,
            onChanged: onChanged,
          ),
        );

        return Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.adaptiveSurface(context),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.adaptiveBorderSoft(context)),
            boxShadow: AppColors.cardShadow(context),
          ),
          child: Row(
            mainAxisSize: hasBoundedWidth ? MainAxisSize.max : MainAxisSize.min,
            children: [
              Icon(prefixIcon, size: 16, color: AppColors.adaptiveAccent(context)),
              const SizedBox(width: 6),
              if (hasBoundedWidth)
                Expanded(child: dropdown)
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 180),
                  child: dropdown,
                ),
            ],
          ),
        );
      },
    );
  }
}

class SummaryStatItem {
  final String label;
  final String value;
  final Color? valueColor;
  final IconData? icon;

  const SummaryStatItem({
    required this.label,
    required this.value,
    this.valueColor,
    this.icon,
  });
}

/// Clean KPI bar strip used on list headers and overview cards.
class SummaryStatStrip extends StatelessWidget {
  final List<SummaryStatItem> items;
  final EdgeInsetsGeometry margin;

  const SummaryStatStrip({
    super.key,
    required this.items,
    this.margin = const EdgeInsets.fromLTRB(6, 4, 6, 8),
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: margin,
      child: CustomCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        borderRadius: 16,
        child: IntrinsicHeight(
          child: Row(
            children: [
              for (int i = 0; i < items.length; i++) ...[
                if (i > 0)
                  Container(
                    width: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    color: AppColors.adaptiveBorderSoft(context),
                  ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (items[i].icon != null) ...[
                            Icon(
                              items[i].icon,
                              size: 12,
                              color: items[i].valueColor ?? AppColors.adaptiveTextMuted(context),
                            ),
                            const SizedBox(width: 4),
                          ],
                          Flexible(
                            child: Text(
                              items[i].label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.adaptiveTextMuted(context),
                                letterSpacing: 0.1,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        items[i].value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: items[i].valueColor ?? AppColors.adaptiveTextPrimary(context),
                          letterSpacing: -0.3,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Sleek modern filter pill widget for horizontal scrollable filter rows.
class ModernFilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? accentColor;
  final IconData? icon;

  const ModernFilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.accentColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = accentColor ?? AppColors.adaptiveAccent(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? activeColor : AppColors.adaptiveSurface(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? activeColor : AppColors.adaptiveBorder(context),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.24),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 13.5,
                color: selected ? Colors.white : activeColor,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected ? Colors.white : AppColors.adaptiveTextSecondary(context),
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sleek gradient hero card for detail screens, headers, and summary banners.
class HeroBannerCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String primaryValue;
  final String? primaryLabel;
  final IconData icon;
  final List<Widget> badges;
  final List<SummaryStatItem> stats;
  final List<Color>? gradientColors;

  const HeroBannerCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.primaryValue,
    this.primaryLabel,
    required this.icon,
    this.badges = const [],
    this.stats = const [],
    this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = gradientColors != null
        ? LinearGradient(
            colors: gradientColors!,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : AppColors.heroGradient(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.elevatedShadow(context),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -12,
            top: -12,
            child: IgnorePointer(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Icon(icon, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            subtitle!,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.74),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (badges.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 6, children: badges),
              ],
              const SizedBox(height: 18),
              if (primaryLabel != null)
                Text(
                  primaryLabel!.toUpperCase(),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              const SizedBox(height: 2),
              Text(
                primaryValue,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              if (stats.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  child: Row(
                    children: [
                      for (int i = 0; i < stats.length; i++) ...[
                        if (i > 0)
                          Container(
                            width: 1,
                            height: 24,
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            color: Colors.white.withValues(alpha: 0.16),
                          ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                stats[i].label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.68),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                stats[i].value,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Grouped section card used cleanly in Detail screens and Settings views.
class DetailSectionCard extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Color? iconColor;
  final Widget? trailing;
  final List<Widget> children;

  const DetailSectionCard({
    super.key,
    required this.title,
    this.icon,
    this.iconColor,
    this.trailing,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedColor = iconColor ?? AppColors.adaptiveAccent(context);
    return CustomCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: resolvedColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 16, color: resolvedColor),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.adaptiveTextPrimary(context),
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

/// Clean key-value row with optional icon and divider for DetailSectionCard.
class DetailKeyValueRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? valueColor;
  final bool boldValue;
  final bool showDivider;

  const DetailKeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.valueColor,
    this.boldValue = false,
    this.showDivider = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: AppColors.adaptiveTextMuted(context)),
                const SizedBox(width: 8),
              ],
              Expanded(
                flex: 4,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.adaptiveTextSecondary(context),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 5,
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: boldValue ? FontWeight.w700 : FontWeight.w600,
                    color: valueColor ?? AppColors.adaptiveTextPrimary(context),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            color: AppColors.adaptiveBorderSoft(context).withValues(alpha: 0.55),
          ),
      ],
    );
  }
}

/// Organized grouped form card for Add / Edit screens.
class FormSectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color? iconColor;
  final List<Widget> children;

  const FormSectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    this.iconColor,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final color = iconColor ?? AppColors.adaptiveAccent(context);
    return CustomCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.adaptiveTextPrimary(context),
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 1),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.adaptiveTextMuted(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

/// Shared warning banner when no active vehicle exists, with direct route to add one.
class EmptyVehicleBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onVehicleAdded;

  const EmptyVehicleBanner({
    super.key,
    this.message = 'No active vehicles found. Add one first.',
    this.onVehicleAdded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.adaptiveTintBg(
          context,
          AppColors.warningLight,
          AppColors.warning,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.warning.withValues(
            alpha: AppColors.isDark(context) ? 0.45 : 0.35,
          ),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.warning,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppColors.adaptiveTextPrimary(context),
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.toNamed(AppRoutes.addVehicle)?.then((_) {
                onVehicleAdded?.call();
              });
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Add Car'),
          ),
        ],
      ),
    );
  }
}

/// Option item for [QuickSuggestionChips].
class QuickChipOption {
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final IconData? icon;

  const QuickChipOption({
    required this.label,
    required this.onTap,
    this.selected = false,
    this.icon,
  });
}

/// Compact row/wrap of one-tap suggestion chips to speed up data entry.
class QuickSuggestionChips extends StatelessWidget {
  final List<QuickChipOption> options;
  final String? caption;
  final EdgeInsetsGeometry padding;

  const QuickSuggestionChips({
    super.key,
    required this.options,
    this.caption,
    this.padding = const EdgeInsets.only(top: 8),
  });

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();
    final accent = AppColors.adaptiveAccent(context);
    final isDark = AppColors.isDark(context);
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (caption != null) ...[
            Text(
              caption!,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.adaptiveTextMuted(context),
              ),
            ),
            const SizedBox(height: 5),
          ],
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: options.map((opt) {
              return InkWell(
                onTap: opt.onTap,
                borderRadius: BorderRadius.circular(16),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: opt.selected
                        ? accent.withValues(alpha: isDark ? 0.24 : 0.13)
                        : AppColors.adaptiveSurfaceVariant(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: opt.selected
                          ? accent
                          : AppColors.adaptiveBorderSoft(context),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (opt.icon != null) ...[
                        Icon(
                          opt.icon,
                          size: 13,
                          color: opt.selected
                              ? accent
                              : AppColors.adaptiveTextSecondary(context),
                        ),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        opt.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight:
                              opt.selected ? FontWeight.w700 : FontWeight.w600,
                          color: opt.selected
                              ? accent
                              : AppColors.adaptiveTextPrimary(context),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/// Consistent date input field showing formatted dates while optionally syncing an ISO `yyyy-MM-dd` controller.
class SmartDateField extends StatefulWidget {
  final String label;
  final String? hint;
  final DateTime? value;
  final ValueChanged<DateTime?>? onChanged;
  final TextEditingController? isoController;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool isRequired;
  final bool allowClear;
  final String? Function(String?)? validator;
  final List<({String label, DateTime date})> quickDates;

  const SmartDateField({
    super.key,
    required this.label,
    this.hint,
    this.value,
    this.onChanged,
    this.isoController,
    this.firstDate,
    this.lastDate,
    this.isRequired = false,
    this.allowClear = false,
    this.validator,
    this.quickDates = const [],
  });

  @override
  State<SmartDateField> createState() => _SmartDateFieldState();
}

class _SmartDateFieldState extends State<SmartDateField> {
  late final TextEditingController _displayController;

  @override
  void initState() {
    super.initState();
    _displayController = TextEditingController();
    widget.isoController?.addListener(_syncFromSource);
    _syncFromSource();
  }

  @override
  void didUpdateWidget(covariant SmartDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isoController != widget.isoController) {
      oldWidget.isoController?.removeListener(_syncFromSource);
      widget.isoController?.addListener(_syncFromSource);
    }
    if (oldWidget.value != widget.value ||
        oldWidget.isoController != widget.isoController) {
      _syncFromSource();
    }
  }

  @override
  void dispose() {
    widget.isoController?.removeListener(_syncFromSource);
    _displayController.dispose();
    super.dispose();
  }

  DateTime? get _resolvedDate {
    if (widget.isoController != null) {
      final raw = widget.isoController!.text.trim();
      if (raw.isEmpty) return null;
      return DateTime.tryParse(raw);
    }
    return widget.value;
  }

  void _syncFromSource() {
    final dt = _resolvedDate;
    final formatted = dt != null
        ? AppFormatters.date(dt)
        : (widget.isoController?.text.trim() ?? '');
    if (_displayController.text != formatted) {
      _displayController.text = formatted;
    }
  }

  void _applyDate(DateTime? dt) {
    if (widget.isoController != null) {
      widget.isoController!.text =
          dt != null ? AppFormatters.dateToIso(dt) : '';
    }
    widget.onChanged?.call(dt);
    _syncFromSource();
    setState(() {});
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final minDate = widget.firstDate ?? DateTime(1980);
    final maxDate = widget.lastDate ?? DateTime(2100);
    var initial = _resolvedDate ?? now;
    if (initial.isBefore(minDate)) initial = minDate;
    if (initial.isAfter(maxDate)) initial = maxDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: minDate,
      lastDate: maxDate,
    );
    if (picked != null) {
      _applyDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _resolvedDate;
    final hasValue = current != null ||
        (widget.isoController?.text.trim().isNotEmpty ?? false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.adaptiveTextSecondary(context),
                  letterSpacing: -0.1,
                ),
              ),
            ),
            if (widget.isRequired)
              const Text(
                ' *',
                style: TextStyle(
                  color: AppColors.error,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _displayController,
          readOnly: true,
          onTap: _pickDate,
          validator: (_) {
            final raw = widget.isoController != null
                ? widget.isoController!.text.trim()
                : (_resolvedDate != null
                    ? AppFormatters.dateToIso(_resolvedDate!)
                    : '');
            if (widget.validator != null) {
              return widget.validator!(raw);
            }
            if (widget.isRequired && raw.isEmpty) {
              return '${widget.label} is required';
            }
            return null;
          },
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.adaptiveTextPrimary(context),
          ),
          decoration: InputDecoration(
            hintText: widget.hint ?? 'Tap to select date',
            prefixIcon: const Icon(Icons.calendar_today_rounded, size: 18),
            suffixIcon: widget.allowClear && hasValue
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    tooltip: 'Clear date',
                    onPressed: () => _applyDate(null),
                  )
                : null,
          ),
        ),
        if (widget.quickDates.isNotEmpty)
          QuickSuggestionChips(
            options: widget.quickDates.map((qd) {
              final sameDay = current != null &&
                  current.year == qd.date.year &&
                  current.month == qd.date.month &&
                  current.day == qd.date.day;
              return QuickChipOption(
                label: qd.label,
                selected: sameDay,
                onTap: () => _applyDate(qd.date),
              );
            }).toList(),
          ),
      ],
    );
  }
}

/// Progressive disclosure wrapper for secondary/optional fields inside forms.
class OptionalFormSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color? iconColor;
  final bool initiallyExpanded;
  final List<Widget> children;

  const OptionalFormSection({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.tune_rounded,
    this.iconColor,
    this.initiallyExpanded = false,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final color = iconColor ?? AppColors.adaptiveTextSecondary(context);
    return CustomCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColors.adaptiveTextPrimary(context),
              letterSpacing: -0.2,
            ),
          ),
          subtitle: subtitle != null
              ? Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.adaptiveTextMuted(context),
                  ),
                )
              : null,
          children: children,
        ),
      ),
    );
  }
}
