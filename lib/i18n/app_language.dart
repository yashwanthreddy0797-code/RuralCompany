import 'package:flutter/widgets.dart';

/// Supported UI languages. English is the default.
///
/// The architecture is designed to scale to more languages (Kannada, Tamil,
/// Malayalam, Marathi, Bengali, ...) by adding an enum value + a translation
/// map — no component changes required.
enum AppLanguage {
  en(code: 'en', label: 'English', nativeLabel: 'English', locale: Locale('en')),
  te(code: 'te', label: 'Telugu', nativeLabel: 'తెలుగు', locale: Locale('te')),
  hi(code: 'hi', label: 'Hindi', nativeLabel: 'हिन्दी', locale: Locale('hi'));

  const AppLanguage({
    required this.code,
    required this.label,
    required this.nativeLabel,
    required this.locale,
  });

  final String code;
  final String label;
  final String nativeLabel;
  final Locale locale;

  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (l) => l.code == code,
      orElse: () => AppLanguage.en,
    );
  }
}
