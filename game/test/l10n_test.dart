// Localization checks (game/L10N.md):
//  - every player-visible content line (contentStringsEn) and every core ct('key', 'English') line has its
//    English in assets/l10n/content_en.json (fails: run `py tool/l10n.py extract`);
//  - translations keep their {placeholders} (fails);
//  - untranslated UI and content lines per language are only reported (English shows until translated).

import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';

Map<String, String> _json(String path) => Map<String, String>.from(jsonDecode(File(path).readAsStringSync()) as Map);

/// key -> English of every ct() call in lib/ (the same scan as tool/l10n.py).
Map<String, String> _ctLines() {
  final call = RegExp(r'''\bct\(\s*'([^'\\]+)'\s*,\s*('(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*")''');
  final out = <String, String>{};
  for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
    for (final m in call.allMatches(f.readAsStringSync())) {
      final lit = m.group(2)!;
      out[m.group(1)!] = lit.substring(1, lit.length - 1).replaceAll("\\'", "'").replaceAll(r'\"', '"');
    }
  }
  return out;
}

Set<String> _placeholders(String s) => {for (final m in RegExp(r'\{(\w+)\}').allMatches(s)) m.group(1)!};

void main() {
  final en = _json('assets/l10n/content_en.json');

  test('every content line has its English in content_en.json', () {
    final want = {...contentStringsEn(), ..._ctLines()};
    final missing = [for (final e in want.entries) if (en[e.key] != e.value) '${e.key}: ${e.value}'];
    expect(missing, isEmpty, reason: 'run `py tool/l10n.py extract` (assets/l10n/content_en.json is out of date):\n${missing.take(30).join('\n')}');
    final stale = [for (final k in en.keys) if (!want.containsKey(k)) k];
    expect(stale, isEmpty, reason: 'content_en.json has lines the game no longer has: run `py tool/l10n.py extract`');
  });

  test('translations keep their placeholders; untranslated lines are reported', () {
    final arbEn = Map<String, dynamic>.from(jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync()) as Map);
    final uiKeys = [for (final k in arbEn.keys) if (!k.startsWith('@')) k];
    final langs = {
      for (final f in Directory('lib/l10n').listSync().whereType<File>())
        if (RegExp(r'app_(\w+)\.arb$').firstMatch(f.path)?.group(1) case final l? when l != 'en') l,
      for (final f in Directory('assets/l10n').listSync().whereType<File>())
        if (RegExp(r'content_(\w+)\.json$').firstMatch(f.path)?.group(1) case final l? when l != 'en') l,
    };
    final broken = <String>[];
    for (final lang in langs.toList()..sort()) {
      final arb = File('lib/l10n/app_$lang.arb').existsSync()
          ? Map<String, dynamic>.from(jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map)
          : <String, dynamic>{};
      final content = File('assets/l10n/content_$lang.json').existsSync() ? _json('assets/l10n/content_$lang.json') : <String, String>{};
      final uiMissing = uiKeys.where((k) => !arb.containsKey(k)).length;
      final contentMissing = en.keys.where((k) => !content.containsKey(k)).length;
      // ignore: avoid_print
      print('l10n $lang: UI ${uiKeys.length - uiMissing}/${uiKeys.length}, content ${en.length - contentMissing}/${en.length} translated'
          '${uiMissing + contentMissing > 0 ? ' (py tool/l10n.py todo $lang)' : ''}');
      for (final e in content.entries) {
        final src = en[e.key];
        if (src != null && !_placeholders(e.value).containsAll(_placeholders(src))) broken.add('$lang content ${e.key}: ${e.value}');
      }
    }
    expect(broken, isEmpty, reason: broken.join('\n'));
  });
}
