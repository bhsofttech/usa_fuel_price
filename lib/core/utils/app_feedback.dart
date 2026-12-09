import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';

class AppFeedback {
  AppFeedback._();

  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void showSuccess(String message, {String title = 'Success'}) {
    _show(
      title: title,
      message: message,
      icon: Icons.check_circle_rounded,
      accent: AppColors.success,
    );
  }

  static void showError(String message, {String title = 'Error'}) {
    _show(
      title: title,
      message: message,
      icon: Icons.error_outline_rounded,
      accent: AppColors.error,
    );
  }

  static void showWarning(String message, {String title = 'Notice'}) {
    _show(
      title: title,
      message: message,
      icon: Icons.warning_amber_rounded,
      accent: AppColors.warning,
    );
  }

  static void showInfo(String message, {String title = 'Info'}) {
    _show(
      title: title,
      message: message,
      icon: Icons.info_outline_rounded,
      accent: AppColors.accentBright,
    );
  }

  static void _show({
    required String title,
    required String message,
    required IconData icon,
    required Color accent,
  }) {
    if (Get.testMode) return;
    try {
      final messenger = messengerKey.currentState;
      if (messenger == null) return;

      final isDark = Get.isDarkMode;
      final bgColor = isDark ? AppColors.darkSurfaceElevated : AppColors.primaryDark;

      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            backgroundColor: bgColor,
            elevation: 8,
            duration: const Duration(seconds: 3),
            dismissDirection: DismissDirection.horizontal,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: accent.withValues(alpha: 0.4), width: 1),
            ),
            content: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: accent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        message,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
    } catch (_) {
      // Ignore if messenger is not attached (e.g., during unit tests)
    }
  }
}
