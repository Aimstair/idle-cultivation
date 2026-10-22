// Save format v2 (M1-PLAN §2.4): { v, meta: {savedAt, deviceId, sha}, eternal: {...}, life: {...} }.
// `eternal` survives Rebirth (identity, Jade, settings-like choices); `life` is reset by it.
// The checksum is sha256 of the JSON body (eternal + life); a mismatch means the file is corrupt.
// Pure Dart (crypto is pure Dart too), so saves can be checked in tests and isolates.

import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../model.dart';

class SaveCorrupt implements Exception {
  final String why;
  SaveCorrupt(this.why);
  @override
  String toString() => 'SaveCorrupt: $why';
}

class SaveCodec {
  static const version = 2;

  /// GameState keys kept across lives (12-Rebirth "Your soul keeps": Jade, Routines, retreat points).
  /// Checked against 12-Rebirth "Your soul keeps" / "Left behind" in test/core/rebirth_test.dart.
  static const eternalKeys = {'name', 'female', 'jade', 'autoRoutine', 'retreat', 'resume', 'qiFloor',
    // M1 progression: methods and exercise mastery are kept (06-Techniques, 02-Body), Auto-Breakthrough
    // is a permanent Jade-shop toggle (05-Monetization), titles and first clears are one-time.
    'method', 'methods', 'mastery', 'masteryXp', 'autoBtOwned', 'autoBtOn', 'titles', 'tribCleared', 'unlocksSeen',
    // M1 world/gear (12-Rebirth: gear and inventory, techniques and comprehension are kept; first-kill
    // rewards don't repeat; bag expansions, combat settings and the daily caps carry over)
    'bag', 'equipped', 'nextUid', 'knownArts', 'artSlots', 'artModes', 'techLv', 'compre', 'firstClears',
    'bagBuys', 'salvaged', 'autoSalvage', 'healPill', 'daily',
    // 02-Systems §2c: legendary sword pity counters are kept ("the soul remembers"); lifetime stats
    // (kills, play time, deepest realm) and the one-time Elder's gift don't repeat.
    'pity', 'kills', 'playSeconds', 'gifted', 'best',
    // S3 (12-Rebirth "Your soul keeps"): rebirth multipliers, life skills, recipes and worker slots
    // (jobs, furnace, pickaxe), saved Routines, IAP perks, first-buy flags, granted transactions.
    'rebirths', 'rbQi', 'rbBody', 'skillLv', 'skillXp', 'workers', 'furnace', 'pickaxe', 'autoFuel', 'firstFP', 'wrng',
    'routine', 'removeAds', 'cave', 'starter', 'monthlyUntil', 'monthlyDay', 'installDay', 'firstBuy', 'grantedTx', 'jadeLog',
    // identity and onboarding (F63 brush name and robe dye, player id, F64 tutorial progress, tips seen):
    // carried by cloud saves and kept through Rebirth (no second tutorial)
    'hz', 'dye', 'pid', 'tut', 'tutSkip', 'tips',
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
    'qst'};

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
    final verify = v >= 2;
    while (v < version) {
      doc = migrations[v]!(doc);
      v++;
    }
    final meta = Map<String, dynamic>.from(doc['meta'] as Map? ?? const {});
    final eternal = Map<String, dynamic>.from(doc['eternal'] as Map? ?? const {});
    final life = Map<String, dynamic>.from(doc['life'] as Map? ?? const {});
    if (verify && meta['sha'] != _sha(eternal, life)) throw SaveCorrupt('checksum mismatch');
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
  };

  static String _sha(Map<String, dynamic> eternal, Map<String, dynamic> life) =>
      sha256.convert(utf8.encode(jsonEncode({'eternal': eternal, 'life': life}))).toString();
}
