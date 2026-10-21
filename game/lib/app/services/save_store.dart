// Where the save lives (M1-PLAN §2.4). Phones: a file in the app documents dir, written atomically
// (save.tmp -> save.json) with two rotating backups. Web (dev screenshots): shared_preferences.
// The M0 save (shared_preferences key) is read once as a fallback and removed after the first write.

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class SaveStore {
  /// Saved texts, newest first (main file, then backups). The caller decodes the first that parses.
  Future<List<String>> candidates();
  Future<void> write(String data);
  Future<void> clear();

  static Future<SaveStore> open() async => kIsWeb ? PrefsSaveStore() : FileSaveStore(await getApplicationDocumentsDirectory());
}

const _legacyKey = 'idle_cultivation_save_v1';

class FileSaveStore implements SaveStore {
  final Directory dir;
  FileSaveStore(this.dir);

  File _f(String name) => File('${dir.path}${Platform.pathSeparator}$name');
  File get _main => _f('save.json');

  @override
  Future<List<String>> candidates() async {
    final out = <String>[];
    for (final f in [_main, _f('save.bak1'), _f('save.bak2')]) {
      try {
        if (await f.exists()) out.add(await f.readAsString());
      } catch (_) {}
    }
    if (out.isEmpty) {
      final legacy = (await SharedPreferences.getInstance()).getString(_legacyKey);
      if (legacy != null) out.add(legacy);
    }
    return out;
  }

  @override
  Future<void> write(String data) async {
    final tmp = _f('save.tmp');
    await tmp.writeAsString(data, flush: true);
    if (await _main.exists()) {
      final b1 = _f('save.bak1'), b2 = _f('save.bak2');
      if (await b1.exists()) await b1.rename(b2.path);
      await _main.rename(b1.path);
    }
    await tmp.rename(_main.path);
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(_legacyKey)) await prefs.remove(_legacyKey);
  }

  @override
  Future<void> clear() async {
    for (final n in ['save.json', 'save.tmp', 'save.bak1', 'save.bak2']) {
      final f = _f(n);
      if (await f.exists()) await f.delete();
    }
    await (await SharedPreferences.getInstance()).remove(_legacyKey);
  }
}

class PrefsSaveStore implements SaveStore {
  static const _key = 'idle_cultivation_save_v2';

  @override
  Future<List<String>> candidates() async {
    final p = await SharedPreferences.getInstance();
    return [for (final k in [_key, '$_key.bak1', _legacyKey]) if (p.getString(k) != null) p.getString(k)!];
  }

  @override
  Future<void> write(String data) async {
    final p = await SharedPreferences.getInstance();
    final prev = p.getString(_key);
    if (prev != null) await p.setString('$_key.bak1', prev);
    await p.setString(_key, data);
    if (p.containsKey(_legacyKey)) await p.remove(_legacyKey);
  }

  @override
  Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    for (final k in [_key, '$_key.bak1', _legacyKey]) {
      await p.remove(k);
    }
  }
}
