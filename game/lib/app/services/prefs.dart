// Device-only settings (F67: volumes, Reduce Motion, Hold to auto-tap, notifications, quiet hours, language),
// stored as one JSON string in shared_preferences. They stay on this phone and are not part of the save.
// Identity and onboarding (brush name, robe dye, player id, tutorial progress, tips seen) live in the
// save's `eternal` block (GameState, SaveCodec.eternalKeys) so cloud saves carry them; older installs
// kept them here, and [migrateInto] moves them into the save once.

import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/model.dart';

class AppPrefs extends ChangeNotifier {
  static final i = AppPrefs();
  static const _key = 'idle_cultivation_prefs_v1';

  bool _demo = false;
  /// Identity/onboarding values an older build stored here (empty once migrated).
  Map<String, dynamic> _legacy = const {};

  // ---- settings (F67)
  double music = .7, effects = .85, ambience = .5;
  bool reduceMotion = false;
  bool holdAutoTap = false;
  bool notifyOfflineCap = true, notifyRoutine = true, notifyDungeon = true;
  int quietFrom = 22, quietTo = 8;
  /// The system notification permission was asked once (services/notifications.dart); never asked
  /// again on its own, only from a Settings toggle.
  bool notifyAsked = false;
  /// Settings › Language: a language code of L10n.supportedLocales, or '' for the device's language.
  String locale = '';
  /// The player tapped through the launch's "Tap to enter" once on this device (F00: the first launch
  /// after install shows it; returning phone players skip it).
  bool launchedBefore = false;

  static const _identityKeys = {'dye', 'hz', 'id', 'tut', 'tutSkip', 'seen'};

  Future<void> load({bool demo = false}) async {
    _demo = demo;
    if (demo) return;
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw != null) {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        _legacy = {for (final e in j.entries) if (_identityKeys.contains(e.key)) e.key: e.value};
        _fromJson(j);
      }
    } catch (_) {}
    notifyListeners(); // the app's locale (main.dart) follows the stored language
  }

  /// A new short player id ("7F3K-92QA").
  static String newPlayerId() {
    const a = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
    final r = math.Random.secure();
    String part(int n) => List.generate(n, (_) => a[r.nextInt(a.length)]).join();
    return '${part(4)}-${part(4)}';
  }

  /// One-time move of the identity/onboarding values an older build kept here into the save [s]
  /// (only for a save that predates those keys, `s.legacyOnboarding`). A pre-tutorial save with no
  /// stored progress is treated as past the tutorial. Returns true when [s] changed.
  bool migrateInto(GameState s) {
    if (!s.legacyOnboarding) return false;
    final j = _legacy;
    if (j['dye'] is String) s.dye = j['dye'] as String;
    if (j['hz'] is String) s.nameHanzi = j['hz'] as String;
    if (j['id'] is String && s.playerId.isEmpty) s.playerId = j['id'] as String;
    if (j.containsKey('tut') || j.containsKey('tutSkip')) {
      s.tutorialStep = (j['tut'] as num?)?.toInt() ?? 0;
      s.tutorialSkipped = j['tutSkip'] as bool? ?? false;
    } else if (s.realm > 0 || s.level > 2 || s.playSeconds > 600) {
      s.tutorialSkipped = true; // saves from before the tutorial existed: nothing to teach
    }
    for (final f in (j['seen'] as List? ?? const [])) {
      if (!s.tipsSeen.contains(f)) s.tipsSeen.add('$f');
    }
    s.legacyOnboarding = false;
    _legacy = const {};
    _persist(); // rewrites the stored map without the identity keys
    return true;
  }

  /// Changes a setting and saves.
  void update(void Function(AppPrefs p) f) {
    f(this);
    _persist();
    notifyListeners();
  }

  void _persist() {
    if (_demo) return;
    final raw = jsonEncode(_toJson());
    SharedPreferences.getInstance().then((p) => p.setString(_key, raw)).catchError((_) => false);
  }

  Map<String, dynamic> _toJson() => {
        ..._legacy, // kept until migrated into a save
        'music': music, 'fx': effects, 'amb': ambience, 'rm': reduceMotion, 'hold': holdAutoTap,
        'nCap': notifyOfflineCap, 'nRoutine': notifyRoutine, 'nDun': notifyDungeon, 'nAsked': notifyAsked, 'qFrom': quietFrom, 'qTo': quietTo,
        'in': launchedBefore, 'loc': locale,
      };

  void _fromJson(Map<String, dynamic> j) {
    double d(String k, double def) => (j[k] as num?)?.toDouble() ?? def;
    music = d('music', .7);
    effects = d('fx', .85);
    ambience = d('amb', .5);
    reduceMotion = j['rm'] as bool? ?? false;
    holdAutoTap = j['hold'] as bool? ?? false;
    notifyOfflineCap = j['nCap'] as bool? ?? true;
    notifyRoutine = j['nRoutine'] as bool? ?? true;
    notifyDungeon = j['nDun'] as bool? ?? true;
    notifyAsked = j['nAsked'] as bool? ?? false;
    locale = j['loc'] as String? ?? '';
    quietFrom = j['qFrom'] as int? ?? 22;
    quietTo = j['qTo'] as int? ?? 8;
    launchedBefore = j['in'] as bool? ?? false;
  }
}
