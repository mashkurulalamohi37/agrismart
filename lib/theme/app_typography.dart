import 'package:flutter/material.dart';
import 'app_colors.dart';

/// AgriSmart-BD Typography Scale
/// Calibrated for English and Bangla scripts to eliminate diacritic clipping.
class AppTypography {
  AppTypography._();

  static const String fontFamilyEn = 'Inter';
  static const String fontFamilyBn = 'Hind Siliguri';

  static TextStyle displayLarge = const TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.28,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  static TextStyle displayMedium = const TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.27,
    color: AppColors.textPrimary,
    letterSpacing: -0.3,
  );

  static TextStyle headlineSmall = const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.33,
    color: AppColors.textPrimary,
  );

  static TextStyle titleMedium = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.37,
    color: AppColors.textPrimary,
  );

  static TextStyle bodyLarge = const TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.46,
    color: AppColors.textSecondary,
  );

  static TextStyle bodyMedium = const TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.38,
    color: AppColors.textSecondary,
  );

  static TextStyle labelSmall = const TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.27,
    color: AppColors.textMuted,
    letterSpacing: 0.2,
  );
}
