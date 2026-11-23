// Save format v3 (M1-PLAN §2.4): { v, meta: {savedAt, deviceId, sha}, eternal: {...}, life: {...} }.
// v3 (2026-10-25): Qi, Tempering and HP amounts are in game units (x Balance.unit = 100).
// `eternal` survives Rebirth (identity, Jade, settings-like choices); `life` is reset by it.
// The checksum is sha256 of the JSON body (eternal + life); a mismatch means the file is corrupt.
// Pure Dart (crypto is pure Dart too), so saves can be checked in tests and isolates.

import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../data.dart' show Balance, qiFloorDefault, qiUnit;
import '../model.dart';

class SaveCorrupt implements Exception {
  final String why;
  SaveCorrupt(this.why);
  @override
  String toString() => 'SaveCorrupt: $why';
}

class SaveCodec {
  static const version = 3;

  /// GameState keys kept across lives (12-Rebirth "Your soul keeps": Jade, Routines, retreat points).
  /// Checked against 12-Rebirth "Your soul keeps" / "Left behind" in test/core/rebirth_test.dart.
  static const eternalKeys = {'name', 'female', 'jade', 'autoRoutine', 'retreat', 'resume', 'qiFloor',
    // M1 progression: methods and exercise mastery are kept (06-Techniques, 02-Body), Auto-Breakthrough
    // is a permanent Jade-shop toggle (05-Monetization), titles and first clears are one-time.
    'method', 'method2', 'methods', 'mastery', 'masteryXp', 'autoBtOwned', 'autoBtOn', 'titles', 'tribCleared', 'unlocksSeen',
    // M1 world/gear (12-Rebirth: gear and inventory, techniques and comprehension are kept; first-kill
    // rewards don't repeat; bag expansions, combat settings and the daily caps carry over)
    'bag', 'equipped', 'nextUid', 'knownArts', 'artSlots', 'artModes', 'techLv', 'compre', 'firstClears',
    'bagBuys', 'salvaged', 'autoSalvage', 'healPill', 'daily', 'gearPrio',
    // 02-Systems §2c: legendary sword pity counters are kept ("the soul remembers"); lifetime stats
    // (kills, play time, deepest realm) and the one-time Elder's gift don't repeat.
    'pity', 'kills', 'playSeconds', 'gifted', 'best',
    // S3 (12-Rebirth "Your soul keeps"): rebirth multipliers, life skills, recipes and worker slots
    // (jobs, furnace, pickaxe), saved Routines, IAP perks, first-buy flags, granted transactions.
    'rebirths', 'rbQi', 'rbBody', 'skillLv', 'skillXp', 'workers', 'furnace', 'pickaxe', 'autoFuel', 'firstFP', 'wrng',
    'routine', 'removeAds', 'cave', 'starter', 'monthlyUntil', 'monthlyDay', 'installDay', 'firstBuy', 'grantedTx', 'jadeLog',
    // M2 axes and rods (tools are kept through Rebirth, 08-Life-Skills "Tools")
    'axe', 'rod',
    // identity and onboarding (F63 brush name and robe dye, player id, F64 tutorial progress, tips seen):
    // carried by cloud saves and kept through Rebirth (no second tutorial)
    'hz', 'dye', 'pid', 'tut', 'tutSkip', 'tips',
    // the free rename and Name Talismans (F56, sim/naming.dart) belong to the player, not the life
    'rnFree', 'nameTal',
    // M2 pets (roster, slots, incubator, capture pity) and Spirit Fields (plots and crops) are kept
    // (12-Rebirth "Your soul keeps: techniques, pets, fields"; 09-Pets: pity kept through Rebirth)
    'pets', 'fields', 'frng',
    // M2 cosmetics (Jade cosmetics are kept in every life) and the running event (a calendar event)
    'cosm', 'ev',
    // M2 Karma and perks, the Trial Tower's weekly record (12-Rebirth: Karma and perks are kept; the
    // floor of this life, 'twF', is left behind)
    'km', 'tw',
    // M2 quests, achievements, titles and mail: dailies follow the clock, the Path, achievements, titles and
    // letters are kept in every life (11-Quests §3-5, 12-Rebirth "achievements, titles")
    'qst',
    // M2 Loadouts (3 gear sets; the gear itself is kept, 12-Rebirth)
    'lo'};

  /// Fields that existed in older versions and are gone now.
  static const _dropped = {'v', 'focusTime', 'focusCd', 'lastSaveMs'};

  static String encode(GameState s, {required int savedAt, String deviceId = ''}) {
    final flat = s.toJson();
    final eternal = <String, dynamic>{}, life = <String, dynamic>{};
    flat.forEach((k, v) {
      if (_dropped.contains(k)) return;
      (eternalKeys.contains(k) ? eternal : life)[k] = v;
    });
    return jsonEncode({
      'v': version,
      'meta': {'savedAt': savedAt, 'deviceId': deviceId, 'sha': _sha(eternal, life)},
      'eternal': eternal,
      'life': life,
    });
  }

  /// Parses any known version (migrating older ones). Throws [SaveCorrupt] on bad JSON or checksum.
  static GameState decode(String raw) {
    Map<String, dynamic> doc;
    try {
      doc = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (e) {
      throw SaveCorrupt('not JSON');
    }
    var v = (doc['v'] as num?)?.toInt() ?? 1;
    if (v > version) throw SaveCorrupt('save v$v is newer than this build (v$version)');
    // The checksum covers the document as it was written (v2+), so it is checked before migrating.
    if (v >= 2) {
      final meta = Map<String, dynamic>.from(doc['meta'] as Map? ?? const {});
      final eternal = Map<String, dynamic>.from(doc['eternal'] as Map? ?? const {});
      final life = Map<String, dynamic>.from(doc['life'] as Map? ?? const {});
      if (meta['sha'] != _sha(eternal, life)) throw SaveCorrupt('checksum mismatch');
    }
    while (v < version) {
      doc = migrations[v]!(doc);
      v++;
    }
    final meta = Map<String, dynamic>.from(doc['meta'] as Map? ?? const {});
    final eternal = Map<String, dynamic>.from(doc['eternal'] as Map? ?? const {});
    final life = Map<String, dynamic>.from(doc['life'] as Map? ?? const {});
    try {
      final s = GameState.fromJson({...life, ...eternal});
      s.lastSaveMs = (meta['savedAt'] as num?)?.toInt() ?? 0;
      return s;
    } catch (e) {
      throw SaveCorrupt('bad fields: $e');
    }
  }

  /// One step per version: migrations[n] turns a vN document into v(n+1).
  static final Map<int, Map<String, dynamic> Function(Map<String, dynamic>)> migrations = {
    // v1 (M0): one flat map. Focus fields are gone (Vessel v2 tap); Max Qi/HP are kept (no cap now).
    1: (flat) {
      final eternal = <String, dynamic>{}, life = <String, dynamic>{};
      flat.forEach((k, v) {
        if (_dropped.contains(k)) return;
        (eternalKeys.contains(k) ? eternal : life)[k] = v;
      });
      return {
        'v': 2,
        'meta': {'savedAt': flat['lastSaveMs'] ?? 0, 'deviceId': '', 'sha': null},
        'eternal': eternal,
        'life': life,
      };
    },
    // v2 -> v3 (2026-10-25, big numbers): every Qi, Tempering and HP amount is x Balance.unit (100); Qi in
    // Meridian Opening uses its level's ramped unit (content/realms.dart qiUnit: 5 at MO 1 ... 100 at MO 9).
    // Scales the pools, the Routine's loop readouts, the flat HP/DEF/ATK of gear (bag and Pavilion stock) and
    // the Ranks "today" baseline of combat power; the old Qi floor default 0 becomes 25%. Rates, costs and
    // enemy stats are derived, so pacing is unchanged.
    2: (doc) {
      final eternal = Map<String, dynamic>.from(doc['eternal'] as Map? ?? const {});
      final life = Map<String, dynamic>.from(doc['life'] as Map? ?? const {});
      int at(String k, int def) => ((life[k] ?? eternal[k]) as num?)?.toInt() ?? def;
      final qiF = qiUnit(at('realm', 0), at('level', 1));
      for (final m in [eternal, life]) {
        _scaleKeys(m, const ['qi', 'qiMax'], qiF);
        _scaleKeys(m, const ['hp', 'hpMax']);
        for (final k in const ['rtLoop0', 'rtLast']) {
          if (m[k] is Map) m[k] = _scaleKeys(_scaleKeys(Map<String, dynamic>.from(m[k] as Map), const ['qiMax'], qiF), const ['hpMax']);
        }
        if (m['qiFloor'] is num && (m['qiFloor'] as num) == 0) m['qiFloor'] = qiFloorDefault;
        for (final k in const ['bag', 'pavStock']) {
          if (m[k] is! List) continue;
          m[k] = [
            for (final e in m[k] as List)
              if (e is Map && e['s'] is Map)
                {...Map<String, dynamic>.from(e), 's': _scaleKeys(Map<String, dynamic>.from(e['s'] as Map), const ['hp', 'def', 'atk'])}
              else
                e,
          ];
        }
        if (m['qst'] is Map && (m['qst'] as Map)['r0'] is Map) {
          final q = Map<String, dynamic>.from(m['qst'] as Map);
          q['r0'] = _scaleKeys(Map<String, dynamic>.from(q['r0'] as Map), const ['power']);
          m['qst'] = q;
        }
      }
      return {...doc, 'v': 3, 'eternal': eternal, 'life': life};
    },
  };

  /// Multiplies the numeric [keys] of [m] by [f] (default Balance.unit) in place (v2 -> v3) and returns [m].
  static Map<String, dynamic> _scaleKeys(Map<String, dynamic> m, List<String> keys, [double f = Balance.unit]) {
    for (final k in keys) {
      final v = m[k];
      if (v is num) m[k] = v * f;
    }
    return m;
  }

  static String _sha(Map<String, dynamic> eternal, Map<String, dynamic> life) =>
      sha256.convert(utf8.encode(jsonEncode({'eternal': eternal, 'life': life}))).toString();
}
