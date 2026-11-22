// Localized display text of the game data (game/L10N.md). Content defs keep their English in `...En`
// fields; their display getters (`name`, `desc`, ...) look the line up here by a stable key and fall
// back to the English. Lines the core writes itself (notices, reasons, labels) go through [ct].
// The app loads assets/l10n/content_<lang>.json into [ContentText.use] (services/content_l10n.dart);
// tool/l10n.py rebuilds content_en.json from [contentStringsEn] and the ct() calls in lib/.
part of '../data.dart';

/// The loaded translation table of the content strings (empty = English).
abstract final class ContentText {
  static Map<String, String> _table = const {};
  static String _lang = 'en';

  /// The language whose table is loaded ('en' = none).
  static String get lang => _lang;

  /// Uses [table] (key -> translated line) for [lang]; an empty table shows the English.
  static void use(String lang, Map<String, String> table) {
    _lang = lang;
    _table = table;
  }

  /// The line for [key], or [en] when it has no translation.
  static String t(String key, String en) => _table[key] ?? en;
}

/// A line the core writes: [en] is its English template with `{name}` placeholders filled from [args]
/// (translators may move or drop them). The key and the English must be plain literals: tool/l10n.py
/// reads them from the source.
String ct(String key, String en, [Map<String, Object?> args = const {}]) {
  var s = ContentText.t(key, en);
  if (args.isEmpty) return s;
  args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
  return s;
}

/// A title the save keeps in English (tribulation and life-skill titles, s.titles): its display line.
String titleText(String? en) => en == null || en.isEmpty ? '' : ContentText.t('title.$en', en);

/// A const list of English names read through [ContentText] (key `<ns>.<index>`).
class TrList {
  final String ns;
  final List<String> en;
  const TrList(this.ns, this.en);
  String operator [](int i) => ContentText.t('$ns.$i', en[i]);
  int get length => en.length;
  /// key -> English, for the string registry.
  Map<String, String> get entries => {for (var i = 0; i < en.length; i++) '$ns.$i': en[i]};
}

/// A const map of English names read through [ContentText] (key `<ns>.<enum name or key>`).
class TrMap<K> {
  final String ns;
  final Map<K, String> en;
  const TrMap(this.ns, this.en);
  static String _k(Object? k) => k is Enum ? k.name : '$k';
  String? operator [](Object? k) {
    final v = en[k];
    return v == null ? null : ContentText.t('$ns.${_k(k)}', v);
  }

  Iterable<K> get keys => en.keys;
  /// key -> English, for the string registry.
  Map<String, String> get entries => {for (final e in en.entries) '$ns.${_k(e.key)}': e.value};
}
