// Game state: everything that is saved. Pure Dart, JSON round-trip, versioned.

import 'data.dart';

/// Small seeded RNG (xorshift32) whose state is saved, so loot rolls are reproducible.
class Rng {
  int s;
  Rng(int seed) : s = (seed == 0 ? 0x9E3779B9 : seed) & 0xFFFFFFFF;
  int nextInt() {
    var x = s;
    x ^= (x << 13) & 0xFFFFFFFF;
    x ^= x >> 17;
    x ^= (x << 5) & 0xFFFFFFFF;
    s = x & 0xFFFFFFFF;
    return s;
  }

  double next() => nextInt() / 4294967296.0;
  double range(double a, double b) => a + (b - a) * next();
  bool chance(double p) => next() < p;
  T pick<T>(List<T> xs) => xs[nextInt() % xs.length];
  int weighted(List<double> w) {
    final total = w.fold<double>(0, (a, b) => a + b);
    var r = next() * total;
    for (var i = 0; i < w.length; i++) {
      r -= w[i];
      if (r < 0) return i;
    }
    return w.length - 1;
  }
}

enum Activity { battle, meditate, train }

enum InjuryType { qiDeviation, internalInjury }

class Injury {
  final InjuryType type;
  double remaining;
  Injury(this.type, this.remaining);
  Map<String, dynamic> toJson() => {'t': type.index, 'r': remaining};
  factory Injury.fromJson(Map<String, dynamic> j) => Injury(InjuryType.values[j['t']], (j['r'] as num).toDouble());
}

class Item {
  final int uid;
  final String defId;
  final Rarity rarity;
  int count;
  final Map<String, double> stats;
  Item(this.uid, this.defId, {this.rarity = Rarity.mortal, this.count = 1, Map<String, double>? stats}) : stats = stats ?? {};
  ItemDef get def => items[defId]!;
  bool get isGear => gearSlots.contains(def.kind);
  Map<String, dynamic> toJson() => {'u': uid, 'd': defId, 'r': rarity.index, 'c': count, 's': stats};
  factory Item.fromJson(Map<String, dynamic> j) => Item(j['u'], j['d'],
      rarity: Rarity.values[j['r']], count: j['c'], stats: (j['s'] as Map).map((k, v) => MapEntry(k as String, (v as num).toDouble())));
}

/// A live enemy in the current fight (not saved: a reload starts a fresh fight).
class Enemy {
  final MonsterDef def;
  final bool boss;
  double hp, hpMax, atk, def_, spd, gauge = 0;
  int hits = 0;
  bool phase2 = false;
  double shield = 0, rootTime = 0;
  Enemy(this.def, this.boss, this.hpMax, this.atk, this.def_, this.spd) : hp = hpMax;
}

class GameState {
  static const version = 1;

  // identity
  String name = 'Lin Yue';
  bool female = false;

  // Qi track
  int realm = 0;
  int level = 1;
  double qi = 0;
  double qiMax = qiStartMax(0);
  int insight = 0;

  // body track (stage -1 = Mortal Body, before QC 1)
  int bodyStage = -1;
  int bodyLayer = 1;
  double hp = mortalBodyHp;
  double hpMax = mortalBodyHp;

  // activity
  Activity activity = Activity.meditate;
  bool autoRoutine = true; // default routine: Battle -> Train when HP is low -> back to Battle at the resume point
  bool routineReturnToBattle = false;
  double retreatPct = retreatDefault, resumePct = resumeDefault, qiFloor = 0.0;
  double focusTime = 0, focusCd = 0;
  String meditateGround = 'humble_hut';
  String trainGround = 'village_courtyard';
  List<String> unlockedGrounds = ['humble_hut', 'village_courtyard'];

  List<Injury> injuries = [];

  // map 1
  int zone = 0; // 0..2, or 3 = boss
  List<int> zoneWins = [0, 0, 0];
  bool bossCleared = false;
  double bossRespawn = 0;
  int consecutiveLosses = 0;
  Map<String, int> pity = {};

  // economy & inventory
  double stones = 0;
  int jade = 0;
  int nextUid = 1;
  List<Item> bag = [];
  Map<String, int> equipped = {}; // gear slot name -> item uid
  List<String> knownArts = [];
  List<String?> artSlots = [null, null, null];
  Map<String, double> artCd = {};
  bool giftedFoundationPill = false;

  // stats
  int kills = 0;
  double playSeconds = 0;
  int lastSaveMs = 0;
  Rng rng = Rng(20261019);

  int get realmIndexForAtk => realm * 8 + (level - 1);

  Map<String, dynamic> toJson() => {
        'v': version, 'name': name, 'female': female,
        'realm': realm, 'level': level, 'qi': qi, 'qiMax': qiMax, 'insight': insight,
        'bodyStage': bodyStage, 'bodyLayer': bodyLayer, 'hp': hp, 'hpMax': hpMax,
        'activity': activity.index, 'autoRoutine': autoRoutine, 'rtb': routineReturnToBattle,
        'retreat': retreatPct, 'resume': resumePct, 'qiFloor': qiFloor, 'focusTime': focusTime, 'focusCd': focusCd,
        'medGround': meditateGround, 'trainGround': trainGround, 'grounds': unlockedGrounds,
        'injuries': injuries.map((e) => e.toJson()).toList(),
        'zone': zone, 'zoneWins': zoneWins, 'bossCleared': bossCleared, 'bossRespawn': bossRespawn,
        'losses': consecutiveLosses, 'pity': pity,
        'stones': stones, 'jade': jade, 'nextUid': nextUid, 'bag': bag.map((e) => e.toJson()).toList(),
        'equipped': equipped, 'knownArts': knownArts, 'artSlots': artSlots, 'artCd': artCd, 'gifted': giftedFoundationPill,
        'kills': kills, 'playSeconds': playSeconds, 'lastSaveMs': lastSaveMs, 'rng': rng.s,
      };

  static GameState fromJson(Map<String, dynamic> j) {
    final s = GameState();
    double d(String k, double def) => (j[k] as num?)?.toDouble() ?? def;
    s.name = j['name'] ?? s.name;
    s.female = j['female'] ?? false;
    s.realm = j['realm'] ?? 0;
    s.level = j['level'] ?? 1;
    s.qi = d('qi', 0);
    s.qiMax = d('qiMax', qiStartMax(0));
    s.insight = j['insight'] ?? 0;
    s.bodyStage = j['bodyStage'] ?? -1;
    s.bodyLayer = j['bodyLayer'] ?? 1;
    s.hp = d('hp', mortalBodyHp);
    s.hpMax = d('hpMax', mortalBodyHp);
    s.activity = Activity.values[j['activity'] ?? 1];
    s.autoRoutine = j['autoRoutine'] ?? true;
    s.routineReturnToBattle = j['rtb'] ?? false;
    s.retreatPct = d('retreat', retreatDefault);
    s.resumePct = d('resume', resumeDefault);
    s.qiFloor = d('qiFloor', 0);
    s.focusTime = d('focusTime', 0);
    s.focusCd = d('focusCd', 0);
    s.meditateGround = j['medGround'] ?? 'humble_hut';
    s.trainGround = j['trainGround'] ?? 'village_courtyard';
    s.unlockedGrounds = List<String>.from(j['grounds'] ?? s.unlockedGrounds);
    s.injuries = (j['injuries'] as List? ?? []).map((e) => Injury.fromJson(Map<String, dynamic>.from(e))).toList();
    s.zone = j['zone'] ?? 0;
    s.zoneWins = List<int>.from(j['zoneWins'] ?? [0, 0, 0]);
    s.bossCleared = j['bossCleared'] ?? false;
    s.bossRespawn = d('bossRespawn', 0);
    s.consecutiveLosses = j['losses'] ?? 0;
    s.pity = Map<String, int>.from(j['pity'] ?? {});
    s.stones = d('stones', 0);
    s.jade = j['jade'] ?? 0;
    s.nextUid = j['nextUid'] ?? 1;
    s.bag = (j['bag'] as List? ?? []).map((e) => Item.fromJson(Map<String, dynamic>.from(e))).toList();
    s.equipped = Map<String, int>.from(j['equipped'] ?? {});
    s.knownArts = List<String>.from(j['knownArts'] ?? []);
    s.artSlots = List<String?>.from(j['artSlots'] ?? [null, null, null]);
    s.artCd = (j['artCd'] as Map? ?? {}).map((k, v) => MapEntry(k as String, (v as num).toDouble()));
    s.giftedFoundationPill = j['gifted'] ?? false;
    s.kills = j['kills'] ?? 0;
    s.playSeconds = d('playSeconds', 0);
    s.lastSaveMs = j['lastSaveMs'] ?? 0;
    s.rng = Rng(j['rng'] ?? 20261019);
    return s;
  }
}
