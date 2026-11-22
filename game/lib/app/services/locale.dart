// The app language (F67 Settings › Language). The list is data-driven: every locale gen-l10n built from
// lib/l10n/app_*.arb (L10n.supportedLocales), each shown by its own name. AppPrefs.locale holds the
// player's pick as a language tag, '' = follow the device (resolved to the nearest supported one).

import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';
import '../../core/data.dart' show ContentText;
import '../../l10n/app_localizations.dart';
import '../env.dart';
import 'prefs.dart';

/// Each language in its own words (the picker never translates a language's name). Tags not listed
/// fall back to the tag itself.
const languageAutonyms = <String, String>{
  'en': 'English', 'de': 'Deutsch', 'es': 'Español', 'fr': 'Français', 'it': 'Italiano', 'pt': 'Português',
  'pt-BR': 'Português (Brasil)', 'nl': 'Nederlands', 'pl': 'Polski', 'tr': 'Türkçe', 'ru': 'Русский', 'uk': 'Українська',
  'id': 'Bahasa Indonesia', 'ms': 'Bahasa Melayu', 'vi': 'Tiếng Việt', 'th': 'ไทย', 'ja': '日本語', 'ko': '한국어',
  'zh': '简体中文', 'zh-Hans': '简体中文', 'zh-Hant': '繁體中文', 'zh-CN': '简体中文', 'zh-TW': '繁體中文', 'ar': 'العربية', 'hi': 'हिन्दी',
};

String languageName(Locale l) => languageAutonyms[l.toLanguageTag()] ?? languageAutonyms[l.languageCode] ?? l.toLanguageTag();

/// The locale the player picked, or null to follow the device (MaterialApp resolves it).
Locale? appLocale() {
  // dev builds: `&lang=zh` picks the language of a `?board=` state (captures; the board states never load prefs)
  final q = Env.current.debugTools ? Uri.base.queryParameters['lang'] : null;
  final tag = q ?? AppPrefs.i.locale;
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
  // the content strings of the new language load first, so the rebuild shows both in one language
  void sync() {
    final l = appLocale();
    final lang = (l ?? deviceLocale()).languageCode;
    if (lang == ContentText.lang) {
      appLocaleNotifier.value = l;
      return;
    }
    loadContentText(lang).then((_) {
      if (appLocale() == l) appLocaleNotifier.value = l;
    });
  }

  AppPrefs.i.addListener(sync);
  sync();
}

/// Loads the game-data strings of [lang] (`assets/l10n/content_<lang>.json`, made by tool/l10n.py) into
/// ContentText; English (or a language without the file) uses the English in the defs.
Future<void> loadContentText(String lang) async {
  if (lang == ContentText.lang) return;
  var table = const <String, String>{};
  if (lang != 'en') {
    try {
      table = Map<String, String>.from(jsonDecode(await rootBundle.loadString('assets/l10n/content_$lang.json')) as Map);
    } catch (_) {} // no content file yet: English names
  }
  ContentText.use(lang, table);
}

/// The content strings of the language in use now (the launch waits for them before the first screen).
Future<void> loadCurrentContentText() => loadContentText(currentLocale().languageCode);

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
