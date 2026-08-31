import 'app_language.dart';
import 'translations_en.dart';
import 'translations_hi.dart';
import 'translations_te.dart';

/// Central registry of translation maps, keyed by language.
///
/// Adding a new language is a two-step change: add a value to [AppLanguage]
/// and register its map here.
const Map<AppLanguage, Map<String, String>> kTranslations = {
  AppLanguage.en: en,
  AppLanguage.te: te,
  AppLanguage.hi: hi,
};

/// Resolves [key] for [language], falling back to English and finally the raw
/// key so missing strings are obvious but never crash the UI.
String translate(AppLanguage language, String key) {
  final map = kTranslations[language];
  final value = map?[key] ?? en[key];
  return value ?? key;
}
