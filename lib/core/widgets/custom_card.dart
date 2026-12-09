import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class CustomCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? color;
  final Border? border;
  final double borderRadius;
  final Gradient? gradient;
  final List<BoxShadow>? boxShadow;
  final bool elevated;

  const CustomCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.color,
    this.border,
    this.borderRadius = 16.0,
    this.gradient,
    this.boxShadow,
    this.elevated = true,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final isGradient = gradient != null;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: isGradient ? null : (color ?? AppColors.adaptiveSurface(context)),
        gradient: gradient,
        borderRadius: radius,
        border: isGradient
            ? border
            : (border ?? Border.all(color: AppColors.adaptiveBorderSoft(context), width: 1.0)),
        boxShadow: boxShadow ?? (elevated ? AppColors.cardShadow(context) : null),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: padding ?? const EdgeInsets.all(16.0),
            child: child,
          ),
        ),
      ),
    );
  }
}
