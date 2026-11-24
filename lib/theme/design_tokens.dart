import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color ink = Color(0xFF16223B);
  static const Color inkSoft = Color(0xFF2B3B5C);
  static const Color brick = Color(0xFFA63A34);
  static const Color brickDark = Color(0xFF832C27);
  static const Color cream = Color(0xFFF6F1E4);
  static const Color card = Color(0xFFFFFFFF);
  static const Color gold = Color(0xFFB8912F);
  static const Color sage = Color(0xFF5B7657);
  static const Color line = Color(0xFFD4C8B5);
  static const Color textMuted = Color(0xFF6B6455);
  static const Color textOnInkSecondary = Color(0xFFC9C2AC);
  static const Color textOnInkMuted = Color(0xFF8D8975);
  static const Color goldTint = Color(0xFFF3DFA8);
  static const Color markerUnselected = Color(0xFFFBF8F0);
  static const Color correctBg = Color(0xFFEAF1E8);
  static const Color incorrectBg = Color(0xFFF7E7E5);
  static final Color selectedGlow = gold.withValues(alpha: 0.35);
  static const Color white = Color(0xFFFFFFFF);

  // Accessible semantic tokens (WCAG AA compliant)
  static const Color navSelected = Color(0xFFFFC53A); // Vibrant Warm Gold (10.15:1 on Ink, vivid selected state)
  static const Color navUnselected = Color(0xFF7E8F9F); // Muted Slate (4.8:1 on Ink, clearly distinguished unselected state)
  static const Color appBarAction = Color(0xFFF3DFA8); // 8.5:1 on Ink
  static const Color positiveGreen = Color(0xFF5B7657);
  static const Color negativeRed = Color(0xFFA63A34);
  static const Color warningGold = Color(0xFFB8912F);
  static const Color iconMuted = Color(0xFF6B6455);

  // Map state selection tokens
  static const Color mapSelected = Color(0xFF2563EB); // Vibrant eye-catching royal blue
  static const Color mapSelectedBorder = Color(0xFF0F172A); // High-contrast dark ink border
  static const Color mapSelectedGlow = Color(0x552563EB); // Soft selection glow
}

class AppSizes {
  // WCAG AAA / Android / iOS minimum touch target
  static const double minTouchTarget = 48.0;
  static const double minCaptionFontSize = 12.0;
  static const double minBodyFontSize = 14.0;
}

class AppTextStyles {
  static TextStyle display({
    double fontSize = 18,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppColors.ink,
    double? height,
    TextDecoration? decoration,
    TextOverflow? overflow,
    List<FontFeature>? fontFeatures,
  }) {
    return GoogleFonts.fraunces(
      fontSize: fontSize < AppSizes.minCaptionFontSize ? AppSizes.minCaptionFontSize : fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      decoration: decoration,
      fontFeatures: fontFeatures,
    );
  }

  static TextStyle body({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.ink,
    double? height,
    TextDecoration? decoration,
    TextOverflow? overflow,
    List<FontFeature>? fontFeatures,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize < AppSizes.minCaptionFontSize ? AppSizes.minCaptionFontSize : fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      decoration: decoration,
      fontFeatures: fontFeatures,
    );
  }

  static TextStyle eyebrow({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppColors.textMuted,
    double letterSpacing = 0.6,
    double? height,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize < AppSizes.minCaptionFontSize ? AppSizes.minCaptionFontSize : fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  static TextStyle caption({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w500,
    Color color = AppColors.textMuted,
    double? height,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize < AppSizes.minCaptionFontSize ? AppSizes.minCaptionFontSize : fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  /// Tabular figures for clocks, live counters, and financial prices
  static TextStyle tabularPrice({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppColors.ink,
    double? height,
    TextOverflow? overflow,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize < AppSizes.minCaptionFontSize ? AppSizes.minCaptionFontSize : fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Display Fraunces numbers with tabular figures
  static TextStyle displayTabular({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.ink,
    double? height,
  }) {
    return GoogleFonts.fraunces(
      fontSize: fontSize < AppSizes.minCaptionFontSize ? AppSizes.minCaptionFontSize : fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle navLabel({
    required bool isSelected,
  }) {
    return GoogleFonts.inter(
      fontSize: 11.5,
      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
      color: isSelected ? AppColors.navSelected : AppColors.navUnselected,
    );
  }

  /// Placeholder / hint text style for input fields
  /// Visibly lighter and softer weight (w400) than actual inputted data
  static TextStyle hint({
    double fontSize = 12.5,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double? height,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize < AppSizes.minCaptionFontSize ? AppSizes.minCaptionFontSize : fontSize,
      fontWeight: fontWeight,
      color: color ?? AppColors.textMuted.withValues(alpha: 0.50),
      height: height,
    );
  }
}

class AppSpacing {
  static const double screenHorizontal = 6.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 14.0;
  static const double lg = 18.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
}

class AppRadius {
  static const double card = 14.0;
  static const double cardLarge = 16.0;
  static const double pill = 20.0;
  static const double marker = 8.0;

  static final BorderRadius cardBorder = BorderRadius.circular(card);
  static final BorderRadius cardLargeBorder = BorderRadius.circular(cardLarge);
  static final BorderRadius pillBorder = BorderRadius.circular(pill);
  static final BorderRadius markerBorder = BorderRadius.circular(marker);
}

class AppBorders {
  static final BoxBorder card = Border.all(color: AppColors.line, width: 1.2);
  static final BoxBorder cardStrong = Border.all(color: AppColors.line, width: 2.0);
}

ThemeData buildAppTheme() {
  return ThemeData(
    scaffoldBackgroundColor: AppColors.cream,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.brick),
    textTheme: ThemeData.light().textTheme.apply(
      fontFamily: GoogleFonts.inter().fontFamily,
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.ink,
      foregroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: GoogleFonts.fraunces(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.ink,
      selectedItemColor: AppColors.navSelected,
      unselectedItemColor: AppColors.navUnselected,
      type: BottomNavigationBarType.fixed,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: GoogleFonts.inter(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        color: AppColors.textMuted.withValues(alpha: 0.50),
      ),
    ),
  );
}
