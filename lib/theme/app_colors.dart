import 'package:flutter/material.dart';

/// Centralized color palette for RuralCompany.
///
/// A restrained, premium palette: neutral surfaces, charcoal text, a single
/// confident indigo brand color, and semantic colors used sparingly.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF2E4BE0);
  static const Color primaryDark = Color(0xFF1E33A8);
  static const Color primaryHover = Color(0xFF2740C4);
  static const Color primarySoft = Color(0xFFEDF1FF);
  static const Color primarySofter = Color(0xFFF6F8FF);

  // Neutrals
  static const Color ink = Color(0xFF101828); // primary text
  static const Color inkSecondary = Color(0xFF475467); // body
  static const Color inkTertiary = Color(0xFF667085); // supporting
  static const Color inkQuaternary = Color(0xFF98A2B3); // captions/placeholder

  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF9FAFB);
  static const Color surfaceSunken = Color(0xFFF2F4F7);
  static const Color background = Color(0xFFF7F8FA);

  static const Color border = Color(0xFFE4E7EC);
  static const Color borderStrong = Color(0xFFD0D5DD);
  static const Color divider = Color(0xFFEAECF0);

  // Semantic
  static const Color success = Color(0xFF15803D);
  static const Color successSoft = Color(0xFFE7F6EC);
  static const Color warning = Color(0xFFB54708);
  static const Color warningSoft = Color(0xFFFEF0E6);
  static const Color error = Color(0xFFD92D20);
  static const Color errorSoft = Color(0xFFFEE4E2);
  static const Color info = Color(0xFF175CD3);
  static const Color infoSoft = Color(0xFFE6F0FD);

  // Accents used for trust / rating
  static const Color star = Color(0xFFF79009);
  static const Color verified = Color(0xFF2E4BE0);

  static const Color scrim = Color(0x66101828);
}
