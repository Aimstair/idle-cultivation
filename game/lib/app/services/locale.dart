// The app language (F67 Settings › Language). The list is data-driven: every locale gen-l10n built from
// lib/l10n/app_*.arb (L10n.supportedLocales), each shown by its own name. AppPrefs.locale holds the
// player's pick as a language tag, '' = follow the device (resolved to the nearest supported one).

import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/widgets.dart';
import '../../l10n/app_localizations.dart';
import 'prefs.dart';

/// Each language in its own words (the picker never translates a language's name). Tags not listed
/// fall back to the tag itself.
const languageAutonyms = <String, String>{
  'en': 'English', 'de': 'Deutsch', 'es': 'Español', 'fr': 'Français', 'it': 'Italiano', 'pt': 'Português',
  'pt-BR': 'Português (Brasil)', 'nl': 'Nederlands', 'pl': 'Polski', 'tr': 'Türkçe', 'ru': 'Русский', 'uk': 'Українська',
  'id': 'Bahasa Indonesia', 'ms': 'Bahasa Melayu', 'vi': 'Tiếng Việt', 'th': 'ไทย', 'ja': '日本語', 'ko': '한국어',
  'zh': '中文', 'zh-Hans': '简体中文', 'zh-Hant': '繁體中文', 'zh-CN': '简体中文', 'zh-TW': '繁體中文', 'ar': 'العربية', 'hi': 'हिन्दी',
};

String languageName(Locale l) => languageAutonyms[l.toLanguageTag()] ?? languageAutonyms[l.languageCode] ?? l.toLanguageTag();

/// The locale the player picked, or null to follow the device (MaterialApp resolves it).
Locale? appLocale() {
  final tag = AppPrefs.i.locale;
  if (tag.isEmpty) return null;
  for (final l in L10n.supportedLocales) {
    if (l.toLanguageTag() == tag) return l;
  }
  return null;
}

/// The picked locale as a listenable that changes only when the language does (main.dart rebuilds the
/// app on it; AppPrefs itself also changes with every volume slider tick).
final appLocaleNotifier = ValueNotifier<Locale?>(null);

void watchAppLocale() {
  void sync() => appLocaleNotifier.value = appLocale();
  AppPrefs.i.addListener(sync);
  sync();
}

/// The supported locale in use right now, for text made outside the widget tree (notifications).
Locale currentLocale() => appLocale() ?? deviceLocale();

/// The supported locale nearest to the device's languages (what '' follows).
Locale deviceLocale() {
  final device = PlatformDispatcher.instance.locales;
  for (final d in device) {
    for (final l in L10n.supportedLocales) {
      if (l.languageCode == d.languageCode && (l.countryCode == null || l.countryCode == d.countryCode)) return l;
    }
  }
  return L10n.supportedLocales.firstWhere((l) => l.languageCode == 'en', orElse: () => L10n.supportedLocales.first);
}

/// Strings in the current language, outside the widget tree.
L10n l10nNow() => lookupL10n(currentLocale());
