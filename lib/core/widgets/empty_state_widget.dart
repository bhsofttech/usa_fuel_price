import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'custom_button.dart';

class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionText;
  final VoidCallback? onAction;
  final double iconSize;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionText,
    this.onAction,
    this.iconSize = 46,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = AppColors.adaptiveAccent(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    accentColor.withValues(alpha: 0.14),
                    accentColor.withValues(alpha: 0.03),
                  ],
                ),
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.16),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.adaptiveSurface(context),
                  shape: BoxShape.circle,
                  boxShadow: AppColors.cardShadow(context),
                ),
                child: Icon(
                  icon,
                  size: iconSize,
                  color: accentColor,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.adaptiveTextPrimary(context),
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w400,
                color: AppColors.adaptiveTextSecondary(context),
                height: 1.45,
              ),
            ),
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: 22),
              CustomButton(
                text: actionText!,
                onPressed: onAction,
                type: ButtonType.primary,
                icon: Icons.add_rounded,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
