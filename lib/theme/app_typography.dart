import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography system built on Inter (bundled), with Noto Sans fallbacks so
/// Telugu and Hindi (Devanagari) glyphs always render correctly. Fonts are
/// bundled as assets (see pubspec.yaml) — no runtime network fetch, so text
/// always paints on the first frame.
class AppText {
  AppText._();

  /// Fallback families that cover Telugu + Devanagari scripts.
  static const List<String> _fallback = <String>[
    'NotoSansTelugu',
    'NotoSansDevanagari',
  ];

  static TextStyle _base({
    required double size,
    required FontWeight weight,
    double? height,
    Color color = AppColors.ink,
    double letterSpacing = -0.1,
  }) {
    return TextStyle(
      fontFamily: 'Inter',
      fontFamilyFallback: _fallback,
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle get display =>
      _base(size: 30, weight: FontWeight.w800, height: 1.15, letterSpacing: -0.6);
  static TextStyle get h1 =>
      _base(size: 24, weight: FontWeight.w700, height: 1.2, letterSpacing: -0.4);
  static TextStyle get h2 =>
      _base(size: 20, weight: FontWeight.w700, height: 1.25, letterSpacing: -0.3);
  static TextStyle get h3 =>
      _base(size: 17, weight: FontWeight.w700, height: 1.3, letterSpacing: -0.2);
  static TextStyle get title =>
      _base(size: 15, weight: FontWeight.w600, height: 1.35);
  static TextStyle get body =>
      _base(size: 15, weight: FontWeight.w500, height: 1.45, color: AppColors.inkSecondary);
  static TextStyle get bodyStrong =>
      _base(size: 15, weight: FontWeight.w600, height: 1.45);
  static TextStyle get supporting =>
      _base(size: 13, weight: FontWeight.w500, height: 1.4, color: AppColors.inkTertiary);
  static TextStyle get caption =>
      _base(size: 12, weight: FontWeight.w500, height: 1.35, color: AppColors.inkQuaternary);
  static TextStyle get button =>
      _base(size: 15, weight: FontWeight.w700, letterSpacing: 0, color: Colors.white);
  static TextStyle get label =>
      _base(size: 13, weight: FontWeight.w700, letterSpacing: 0.2);

  static TextTheme textTheme(TextTheme base) {
    return base.copyWith(
      displayLarge: display,
      headlineMedium: h1,
      titleLarge: h2,
      titleMedium: h3,
      bodyLarge: bodyStrong,
      bodyMedium: body,
      bodySmall: supporting,
      labelLarge: button,
      labelSmall: caption,
    );
  }
}
