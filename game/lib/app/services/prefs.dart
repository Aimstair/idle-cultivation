// App-side preferences and onboarding flags that the pure core has no fields for yet (F63 creation,
// F64 tutorial, contextual tips, F67 Settings). Stored as one JSON string in shared_preferences, so they
// survive app restarts but not a reinstall; they move into the save's `eternal` block (M1-PLAN §2.4:
// `dyes`, `tutorial`) once the core grows the fields. Board demos use the defaults and never write.

import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPrefs extends ChangeNotifier {
  static final i = AppPrefs();
  static const _key = 'idle_cultivation_prefs_v1';

  bool _demo = false;

  // ---- identity (F63)
  String dye = 'moon_white';
  /// The brush name picked or matched at creation ("林月"); empty for a typed name without hanzi.
  String nameHanzi = '';
  /// Short player id shown in the Menu and Settings ("7F3K-92QA"); made once per install.
  String playerId = '';

  // ---- onboarding (F64 steps 0..6, 6 = done; tips shown once)
  int tutorialStep = 0;
  bool tutorialSkipped = false;
  final Set<String> seen = {};

  // ---- settings (F67)
  double music = .7, effects = .85, ambience = .5;
  bool reduceMotion = false;
  bool holdAutoTap = false;
  bool notifyOfflineCap = true, notifyRoutine = true;
  int quietFrom = 22, quietTo = 8;

  bool get tutorialDone => tutorialSkipped || tutorialStep >= 6;

  Future<void> load({bool demo = false}) async {
    _demo = demo;
    if (demo) tutorialSkipped = true; // board demos show no tutorial (the F64 fixture turns it on)
    if (!demo) {
      try {
        final raw = (await SharedPreferences.getInstance()).getString(_key);
        if (raw != null) _fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {}
    }
    if (playerId.isEmpty) {
      playerId = demo ? '7F3K-92QA' : _newId();
      _persist();
    }
  }

  static String _newId() {
    const a = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
    final r = math.Random.secure();
    String part(int n) => List.generate(n, (_) => a[r.nextInt(a.length)]).join();
    return '${part(4)}-${part(4)}';
  }

  /// Changes something and saves.
  void update(void Function(AppPrefs p) f) {
    f(this);
    _persist();
    notifyListeners();
  }

  bool once(String flag) {
    if (seen.contains(flag)) return false;
    update((p) => p.seen.add(flag));
    return true;
  }

  void _persist() {
    if (_demo) return;
    final raw = jsonEncode(_toJson());
    SharedPreferences.getInstance().then((p) => p.setString(_key, raw)).catchError((_) => false);
  }

  Map<String, dynamic> _toJson() => {
        'dye': dye, 'hz': nameHanzi, 'id': playerId, 'tut': tutorialStep, 'tutSkip': tutorialSkipped, 'seen': seen.toList(),
        'music': music, 'fx': effects, 'amb': ambience, 'rm': reduceMotion, 'hold': holdAutoTap,
        'nCap': notifyOfflineCap, 'nRoutine': notifyRoutine, 'qFrom': quietFrom, 'qTo': quietTo,
      };

  void _fromJson(Map<String, dynamic> j) {
    double d(String k, double def) => (j[k] as num?)?.toDouble() ?? def;
    dye = j['dye'] as String? ?? dye;
    nameHanzi = j['hz'] as String? ?? nameHanzi;
    playerId = j['id'] as String? ?? playerId;
    tutorialStep = j['tut'] as int? ?? 0;
    tutorialSkipped = j['tutSkip'] as bool? ?? false;
    seen
      ..clear()
      ..addAll((j['seen'] as List? ?? const []).cast<String>());
    music = d('music', music);
    effects = d('fx', effects);
    ambience = d('amb', ambience);
    reduceMotion = j['rm'] as bool? ?? false;
    holdAutoTap = j['hold'] as bool? ?? false;
    notifyOfflineCap = j['nCap'] as bool? ?? true;
    notifyRoutine = j['nRoutine'] as bool? ?? true;
    quietFrom = j['qFrom'] as int? ?? 22;
    quietTo = j['qTo'] as int? ?? 8;
  }

  /// Forget everything (debug "Reset save" starts a fresh install).
  void reset() {
    final id = playerId;
    _fromJson(const {});
    dye = 'moon_white';
    nameHanzi = '';
    playerId = id;
    _persist();
    notifyListeners();
  }
}
