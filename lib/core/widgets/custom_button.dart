import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

enum ButtonType { primary, secondary, outline, danger }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonType type;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final EdgeInsetsGeometry? padding;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.type = ButtonType.primary,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color fgColor;
    BorderSide? borderSide;
    final bool isDark = AppColors.isDark(context);

    switch (type) {
      case ButtonType.primary:
        bgColor = isDark ? AppColors.accentBright : AppColors.primary;
        fgColor = Colors.white;
        break;
      case ButtonType.secondary:
        bgColor = AppColors.adaptiveSurfaceVariant(context);
        fgColor = AppColors.adaptiveTextPrimary(context);
        break;
      case ButtonType.outline:
        bgColor = AppColors.adaptiveSurface(context);
        fgColor = AppColors.adaptiveTextPrimary(context);
        borderSide = BorderSide(color: AppColors.adaptiveBorder(context), width: 1);
        break;
      case ButtonType.danger:
        bgColor = AppColors.adaptiveTintBg(context, AppColors.errorLight, AppColors.error);
        fgColor = AppColors.error;
        borderSide = BorderSide(color: AppColors.error.withValues(alpha: 0.35), width: 1);
        break;
    }

    final bool isPrimaryEnabled =
        type == ButtonType.primary && onPressed != null && !isLoading;

    final Widget content = isLoading
        ? SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(fgColor),
            ),
          )
        : Row(
            mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fgColor),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: fgColor,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ],
          );

    return Container(
      width: isFullWidth ? double.infinity : null,
      height: 48,
      decoration: isPrimaryEnabled
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: (isDark ? AppColors.accentBright : AppColors.primary)
                      .withValues(alpha: isDark ? 0.25 : 0.16),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            )
          : null,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          elevation: 0,
          shadowColor: Colors.transparent,
          side: borderSide,
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: content,
      ),
    );
  }
}
