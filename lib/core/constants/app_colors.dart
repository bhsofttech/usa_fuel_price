import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary brand colors - Deep automotive obsidian slate and electric azure
  static const Color primary = Color(0xFF0F172A); // Deep Slate Navy
  static const Color primaryLight = Color(0xFF28354D); // Elevated Slate
  static const Color primaryDark = Color(0xFF090E1A); // Midnight Obsidian
  static const Color accent = Color(0xFF0284C7); // Crisp Electric Azure
  static const Color accentHover = Color(0xFF0369A1);
  static const Color accentBright = Color(0xFF0EA5E9); // Bright Sky Highlight
  static const Color accentSoft = Color(0xFF38BDF8); // Dark-mode Sky Glow
  static const Color accentIndigo = Color(0xFF4F46E5); // Indigo Accent

  // Background and surfaces (Light Mode)
  static const Color background = Color(0xFFF3F6FA); // Crisp Cool Canvas
  static const Color surface = Colors.white;
  static const Color surfaceVariant = Color(0xFFEEF2F7); // Soft Surface Well
  static const Color border = Color(0xFFE2E8F0); // Hairline Border
  static const Color borderSubtle = Color(0xFFCBD5E1); // Stronger Border

  // Text colors (Light Mode)
  static const Color textPrimary = Color(0xFF0F172A); // Obsidian Text
  static const Color textSecondary = Color(0xFF475569); // Muted Slate
  static const Color textMuted = Color(0xFF94A3B8); // Placeholder / Caption
  static const Color textOnDark = Colors.white;

  // Status and Category accents
  static const Color success = Color(0xFF10B981); // Modern Emerald
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B); // Warm Amber
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444); // Vibrant Crimson
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF2563EB); // Sapphire Blue
  static const Color infoLight = Color(0xFFDBEAFE);

  // Automotive specific category badge colors
  static const Color fuel = Color(0xFFEA580C); // Energy Orange
  static const Color fuelLight = Color(0xFFFFEDD5);
  static const Color maintenance = Color(0xFF2563EB); // Precision Blue
  static const Color maintenanceLight = Color(0xFFDBEAFE);
  static const Color insurance = Color(0xFF7C3AED); // Shield Violet
  static const Color insuranceLight = Color(0xFFEDE9FE);
  static const Color repair = Color(0xFFDC2626); // Service Crimson
  static const Color repairLight = Color(0xFFFEE2E2);
  static const Color tax = Color(0xFF0D9488); // Fiscal Teal
  static const Color taxLight = Color(0xFFCCFBF1);

  // Phase 2 Priority and Condition Colors + aliases
  static const Color danger = error;
  static const Color textTertiary = textMuted;
  static const Color borderLight = border;
  static const Color cardLight = surface;
  static const Color card = surface;

  // Dark Theme Palette
  static const Color darkBackground = Color(0xFF090E1A); // Midnight Carbon
  static const Color darkSurface = Color(0xFF131B2E); // Deep Navy Card
  static const Color darkSurfaceVariant = Color(0xFF1D2840); // Elevated Well
  static const Color darkSurfaceElevated = Color(0xFF22304C);
  static const Color darkBorder = Color(0xFF25324D); // Subtle Night Hairline
  static const Color darkBorderSubtle = Color(0xFF334366);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextMuted = Color(0xFF8A99B5);

  // Theme-aware adaptive color helpers
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
  static Color adaptiveBackground(BuildContext context) =>
      isDark(context) ? darkBackground : background;
  static Color adaptiveSurface(BuildContext context) =>
      isDark(context) ? darkSurface : surface;
  static Color adaptiveSurfaceVariant(BuildContext context) =>
      isDark(context) ? darkSurfaceVariant : surfaceVariant;
  static Color adaptiveBorder(BuildContext context) =>
      isDark(context) ? darkBorder : border;
  static Color adaptiveBorderSoft(BuildContext context) => isDark(context)
      ? darkBorder.withValues(alpha: 0.75)
      : border.withValues(alpha: 0.8);
  static Color adaptiveBorderSubtle(BuildContext context) =>
      isDark(context) ? darkBorderSubtle : borderSubtle;
  static Color adaptiveTextPrimary(BuildContext context) =>
      isDark(context) ? darkTextPrimary : textPrimary;
  static Color adaptiveTextSecondary(BuildContext context) =>
      isDark(context) ? darkTextSecondary : textSecondary;
  static Color adaptiveTextMuted(BuildContext context) =>
      isDark(context) ? darkTextMuted : textMuted;
  static Color adaptivePrimaryIcon(BuildContext context) =>
      isDark(context) ? accentSoft : primary;
  static Color adaptiveAccent(BuildContext context) =>
      isDark(context) ? accentSoft : accent;
  static Color adaptiveTintBg(
    BuildContext context,
    Color lightBg,
    Color accentColor,
  ) =>
      isDark(context) ? accentColor.withValues(alpha: 0.18) : lightBg;

  // Modern gradient & elevation helpers
  static LinearGradient heroGradient(BuildContext context) {
    if (isDark(context)) {
      return const LinearGradient(
        colors: [Color(0xFF16223C), Color(0xFF1C2D4F), Color(0xFF0C2A4D)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    return const LinearGradient(
      colors: [Color(0xFF0F172A), Color(0xFF1A2942), Color(0xFF0E3A63)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFF0284C7), Color(0xFF2563EB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static List<BoxShadow> cardShadow(BuildContext context, {Color? tint}) {
    if (isDark(context)) {
      return [
        BoxShadow(
          color: (tint ?? Colors.black).withValues(alpha: 0.22),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];
    }
    return [
      BoxShadow(
        color: (tint ?? const Color(0xFF0F172A)).withValues(alpha: 0.045),
        blurRadius: 14,
        offset: const Offset(0, 4),
      ),
      BoxShadow(
        color: (tint ?? const Color(0xFF0F172A)).withValues(alpha: 0.02),
        blurRadius: 3,
        offset: const Offset(0, 1),
      ),
    ];
  }

  static List<BoxShadow> elevatedShadow(BuildContext context, {Color? tint}) {
    if (isDark(context)) {
      return [
        BoxShadow(
          color: (tint ?? Colors.black).withValues(alpha: 0.35),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];
    }
    return [
      BoxShadow(
        color: (tint ?? const Color(0xFF0F172A)).withValues(alpha: 0.12),
        blurRadius: 22,
        offset: const Offset(0, 10),
      ),
      BoxShadow(
        color: (tint ?? const Color(0xFF0F172A)).withValues(alpha: 0.04),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
    ];
  }

  static const Color priorityCritical = Color(0xFFEF4444);
  static const Color priorityHigh = Color(0xFFEA580C);
  static const Color priorityMedium = Color(0xFFF59E0B);
  static const Color priorityLow = Color(0xFF2563EB);

  static const Color conditionExcellent = Color(0xFF10B981);
  static const Color conditionGood = Color(0xFF0D9488);
  static const Color conditionFair = Color(0xFFF59E0B);
  static const Color conditionAttention = Color(0xFFEA580C);
  static const Color conditionCritical = Color(0xFFEF4444);
}
