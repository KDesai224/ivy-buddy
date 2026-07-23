import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_metrics.dart';

/// Font pairing (design.md §3.2):
/// - Baloo 2: headlines + eyebrow labels — rounded, bold, toy-like, does the
///   "screen-type badge" job the spec calls for.
/// - Nunito: body copy — rounded sans with generous line-height, tuned for
///   an 8-year-old's reading level rather than a dense UI face.
class AppTypography {
  AppTypography._();

  static TextStyle headline({Color color = AppColors.ink}) => GoogleFonts.baloo2(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 1.15,
        color: color,
      );

  static TextStyle title({Color color = AppColors.ink}) => GoogleFonts.baloo2(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: color,
      );

  static TextStyle eyebrow({Color color = AppColors.primaryGreen}) => GoogleFonts.baloo2(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        height: 1.2,
        color: color,
      );

  static TextStyle body({Color color = AppColors.inkMuted}) => GoogleFonts.nunito(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: color,
      );

  static TextStyle bodyStrong({Color color = AppColors.ink}) => GoogleFonts.nunito(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        height: 1.4,
        color: color,
      );

  static TextStyle bubble({Color color = AppColors.ink}) => GoogleFonts.nunito(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.4,
        color: color,
      );

  static TextStyle statNumber({Color color = AppColors.ink}) => GoogleFonts.nunito(
        fontSize: 18,
        fontWeight: FontWeight.w900,
        height: 1.1,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle statLabel({Color color = AppColors.inkMuted}) => GoogleFonts.nunito(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: color,
      );

  static TextStyle button({Color color = AppColors.surface}) => GoogleFonts.baloo2(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        height: 1,
        color: color,
      );
}

ThemeData buildAppTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.primaryGreen,
    brightness: Brightness.light,
    primary: AppColors.primaryGreen,
    onPrimary: AppColors.surface,
    secondary: AppColors.skyBlue,
    error: AppColors.coral,
    surface: AppColors.surface,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.warmBg,
    fontFamily: GoogleFonts.nunito().fontFamily,
    textTheme: TextTheme(
      headlineMedium: AppTypography.headline(),
      titleLarge: AppTypography.title(),
      bodyMedium: AppTypography.body(),
      labelLarge: AppTypography.button(),
    ),
    splashFactory: InkRipple.splashFactory,
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: const BorderSide(color: AppColors.border),
      ),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: AppColors.surface,
        minimumSize: const Size.fromHeight(AppSpacing.ctaHeight),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
        textStyle: AppTypography.button(),
        elevation: 0,
      ),
    ),
    splashColor: AppColors.primaryGreen.withValues(alpha: 0.12),
    highlightColor: Colors.transparent,
  );
}
