import 'package:flutter/material.dart';

/// Crocky dark palette: black canvas, light red and orange accents.
abstract final class AppColors {
  static const Color background = Color(0xFF070707);
  static const Color surface = Color(0xFF121212);
  static const Color surfaceAlt = Color(0xFF1A1A1A);
  static const Color surfaceHigh = Color(0xFF232323);
  static const Color border = Color(0xFF2B2B2B);

  static const Color textPrimary = Color(0xFFF7F7F7);
  static const Color textSecondary = Color(0xFFA8A8A8);
  static const Color textMuted = Color(0xFF6F6F6F);

  /// Accents.
  static const Color red = Color(0xFFFF6B6B);
  static const Color orange = Color(0xFFFFA94D);

  static const Color success = Color(0xFF4ADE80);
  static const Color warning = Color(0xFFFBBF24);
  static const Color info = Color(0xFF60A5FA);
  static const Color danger = Color(0xFFFF5252);

  /// Placeholder block for products, categories and banners.
  static const Color imagePlaceholder = Color(0xFF2E2E2E);

  static const List<Color> accentGradient = <Color>[orange, red];
  static const List<Color> bannerGradient = <Color>[
    Color(0xFF3A1414),
    Color(0xFF1A1A1A),
  ];
}
