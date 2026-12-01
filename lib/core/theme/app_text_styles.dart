import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography scale for the Crocky dark theme.
abstract final class AppTextStyles {
  static const String family = 'Roboto';

  static TextStyle _s(
    double size,
    FontWeight weight, {
    double height = 1.4,
    double letterSpacing = 0,
    Color color = AppColors.textPrimary,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static final TextStyle display = _s(
    32,
    FontWeight.w700,
    height: 1.15,
    letterSpacing: -0.4,
  );

  static final TextStyle headline = _s(
    24,
    FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.2,
  );

  static final TextStyle sectionTitle = _s(18, FontWeight.w700, height: 1.25);

  static final TextStyle cardTitle = _s(15, FontWeight.w500, height: 1.3);

  static final TextStyle body = _s(14, FontWeight.w400, height: 1.5);

  static final TextStyle bodyMuted = _s(
    14,
    FontWeight.w400,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  static final TextStyle bodySmall = _s(12.5, FontWeight.w400, height: 1.4);

  static final TextStyle bodySmallMuted = _s(
    12.5,
    FontWeight.w400,
    height: 1.4,
    color: AppColors.textSecondary,
  );

  static final TextStyle caption = _s(
    11.5,
    FontWeight.w400,
    height: 1.35,
    color: AppColors.textMuted,
  );

  static final TextStyle label = _s(
    11,
    FontWeight.w700,
    height: 1.3,
    letterSpacing: 1.1,
    color: AppColors.textSecondary,
  );

  static final TextStyle button = _s(
    15,
    FontWeight.w700,
    height: 1.15,
    letterSpacing: 0.2,
  );

  static final TextStyle price = _s(
    16,
    FontWeight.w700,
    height: 1.2,
    letterSpacing: 0.1,
  );

  static final TextStyle priceLarge = _s(
    22,
    FontWeight.w700,
    height: 1.2,
    letterSpacing: 0.1,
  );
}
