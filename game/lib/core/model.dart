// Game state: everything that is saved. Pure Dart, JSON round-trip, versioned.

import 'data.dart';
import 'state/systems_state.dart';
export 'state/systems_state.dart';
import 'state/pets_fields_state.dart';
export 'state/pets_fields_state.dart';
import 'state/cosmetics_state.dart';
export 'state/cosmetics_state.dart';
import 'state/karma_state.dart';
export 'state/karma_state.dart';
import 'state/quests_state.dart';
export 'state/quests_state.dart';
import 'state/loadouts_state.dart';
export 'state/loadouts_state.dart';

/// The F30 Prioritise choices, in chip order (GameState.gearPriority, Sim.autoEquipBest).
const gearPriorities = ['qi', 'body', 'damage', 'stones'];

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
  /// Main and secondary stats (gear), or the 1-3 rolled stats (accessories). Pills: 'grade'.
  final Map<String, double> stats;
  /// Gear affixes (05-Equipment "Affixes"), e.g. {'atkPct': 0.03, 'elemPct.fire': 0.05}.
  final Map<String, double> affixes;
  int ilvl; // item level within its tier: zone 1 -> 1 ... boss/dungeon -> 4
  int enh; // enhancement +0..+15
  int fails; // consecutive enhancement failures (pity)
  int refSpent; // Refining Stones spent enhancing (salvage refunds 50%)
  bool locked, isNew;
  String src; // where it dropped ("Thunder Peak · Zone 2")
  Item(this.uid, this.defId, {this.rarity = Rarity.mortal, this.count = 1, Map<String, double>? stats, Map<String, double>? affixes,
      this.ilvl = 1, this.enh = 0, this.fails = 0, this.refSpent = 0, this.locked = false, this.isNew = false, this.src = ''})
      : stats = stats ?? {}, affixes = affixes ?? {};
  ItemDef get def => items[defId]!;
  bool get isGear => gearSlots.contains(def.kind);
  Map<String, dynamic> toJson() => {
        'u': uid, 'd': defId, 'r': rarity.index, 'c': count, 's': stats,
        if (affixes.isNotEmpty) 'a': affixes, if (ilvl != 1) 'l': ilvl, if (enh != 0) 'e': enh, if (fails != 0) 'f': fails,
        if (refSpent != 0) 'rs': refSpent, if (locked) 'lk': true, if (isNew) 'n': true, if (src.isNotEmpty) 'src': src,
      };
  static Map<String, double> _dm(Object? m) => (m as Map? ?? const {}).map((k, v) => MapEntry(k as String, (v as num).toDouble()));
  factory Item.fromJson(Map<String, dynamic> j) => Item(j['u'], j['d'],
      rarity: Rarity.values[j['r']], count: j['c'], stats: _dm(j['s']), affixes: _dm(j['a']), ilvl: j['l'] ?? 1, enh: j['e'] ?? 0,
      fails: j['f'] ?? 0, refSpent: j['rs'] ?? 0, locked: j['lk'] ?? false, isNew: j['n'] ?? false, src: j['src'] ?? '');
}

/// A live enemy in the current fight (not saved: a reload starts a fresh fight).
class Enemy {
  final MonsterDef def;
  final bool boss;
  double hp, hpMax, atk, def_, spd, gauge = 0;
  int hits = 0;
  bool phase2 = false;
  double shield = 0, rootTime = 0;
  /// Status timers on the enemy (stun, freeze, root, burn, poison, stunImmune...) and boss counters
  /// (special, summon, channel, adds...), used by sim/combat.dart.
  final Map<String, double> st = {};
  final Map<String, double> v = {};
  bool elite = false;
  /// Multiplier on this enemy's hits after DEF (field monsters, content/maps.dart fieldHitScale).
  double hitScale = 1;
  /// Refill-boost compensation (content/maps.dart regenCompPerSecond): HP per second of Battle that its
  /// next landed hit adds, and the seconds owed so far (they accrue while the hero's HP is below Max).
  double regenComp = 0, compOwed = 0;
  Enemy(this.def, this.boss, this.hpMax, this.atk, this.def_, this.spd) : hp = hpMax;
}

class GameState {
  static const version = 1;

  // identity
  String name = ''; // the hero's name, chosen at creation (F63; a random brush name is offered); empty before it
  bool female = false;
  // identity and onboarding set by the app (F63 creation, F64 tutorial, tips): eternal, so cloud saves
  // carry them (SaveCodec.eternalKeys 'hz', 'dye', 'pid', 'tut', 'tutSkip', 'tips')
  String nameHanzi = ''; // brush name picked or matched at creation ("林月"); empty for a name without hanzi
  /// Renames after creation (F56 name sheet, sim/naming.dart): the first is free, then each uses one Name
  /// Talisman (Jade shop). Saved as optional keys 'rnFree' / 'nameTal' (older saves: free rename unused, none owned).
  bool freeRenameUsed = false;
  int nameTalismans = 0;
  String dye = 'moon_white'; // robe dye (F63)
  String playerId = ''; // short player id ("7F3K-92QA"), made once by the app
  int tutorialStep = 0; // F64 steps 0..6 (6 = done)
  bool tutorialSkipped = false;
  List<String> tipsSeen = []; // one-time tips and hints already shown
  bool get tutorialDone => tutorialSkipped || tutorialStep >= 6;
  /// Not saved: the loaded save predates the onboarding keys (the app migrates them once).
  bool legacyOnboarding = false;

  // Qi track
  int realm = 0;
  int level = 1;
  double qi = 0;
  double qiMax = qiStartMax(0);
  /// The Max Qi % bonus already applied to [qiMax] (Endless Sea, the Talisman's Max Qi %, the Kraken pet,
  /// Brimming Vessel; sim.dart _syncQiMaxBonus): Max Qi stays one stored number, rescaled when the bonus
  /// changes, so every reader of qiMax sees the bonus.
  double qiMaxMult = 1.0;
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
  double retreatPct = retreatDefault, resumePct = resumeDefault, qiFloor = qiFloorDefault;
  double lastTapAt = -1; // playSeconds of the last accepted tap (not saved)
  String meditateGround = 'humble_hut';
  String trainGround = 'village_courtyard';
  List<String> unlockedGrounds = ['humble_hut', 'village_courtyard'];

  List<Injury> injuries = [];

  // M1 progression (sim/breakthrough, tribulation, body, grounds, progression). Life keys unless
  // listed in SaveCodec.eternalKeys.
  List<String?> chancePills = [null, null]; // F03: breakthrough-chance pill slots (up to 2 per attempt)
  String? tribPending; // tribulation id: the roll succeeded, "Breakthrough pending" until it is cleared
  double tribCooldown = 0; // seconds until a lost tribulation may be retried
  int refillPlan = 0; // Postpone & refill: 1 = Train to full, 2 = Meditate to full, 0 = off
  String exercise = 'stone_lifting';
  String? bath; // active bath id (one at a time)
  double bathLeft = 0; // real-time seconds left on it
  String equippedMethod = 'basic_breathing';
  String? method2; // the second cultivation-method slot (VB 1, 50% effect; 06-Techniques)
  // eternal (kept through Rebirth)
  List<String> knownMethods = ['basic_breathing'];
  Map<String, int> mastery = {}; // exercise id -> mastery level (0-99)
  Map<String, double> masteryXp = {}; // XP into the current level
  bool autoBtOwned = false, autoBtOn = true; // Auto-Breakthrough (Jade shop, 05-Monetization)
  List<String> titles = [];
  List<String> tribCleared = []; // tribulations cleared at least once (first-clear rewards)
  List<String> unlocksSeen = []; // unlock ids already announced (F69 cards)

  // world: combat maps 1-8 (content/maps.dart, sim/zones.dart, sim/combat.dart)
  int mapIdx = 0; // current combat map (index into maps)
  int zone = 0; // 0..2, or 3 = boss
  Map<String, List<int>> mapWins = {}; // map id -> wins per zone (20 clears a zone)
  List<String> bossesCleared = []; // map ids whose boss has fallen this life (unlocks the next map)
  Map<String, double> bossTimers = {}; // map id -> seconds until the boss respawns
  Map<String, int> bossKills = {}; // map id -> boss kills this life
  List<String> firstClears = []; // eternal: first-clear rewards claimed (one-time, not repeated after Rebirth)
  bool farmMode = false; // A9: Farm stays in the chosen zone; off = Auto-Advance
  int consecutiveLosses = 0;
  Map<String, int> pity = {}; // signature/legendary drop counters (bad-luck protection)
  double healPillPct = 0.40; // F11: Healing Pill auto-use below this HP share (every map)
  bool labyrinthManual = false; // F11: choose the Void Labyrinth's paths yourself (else the run picks them)
  // gear (content/items.dart, affixes.dart, sim/gear.dart)
  int bagBuys = 0; // Jade bag expansions (+10 each)
  int manualSalvages = 0; // "Hoarder's Regret": 200 manual salvages unlock auto-salvage
  Map<String, dynamic> autoSalvage = {'on': false, 'maxRarity': 1, 'belowTier': true, 'keepAffix': <String>[], 'keepBetter': true};
  // techniques (content/arts.dart)
  Map<String, int> techLevels = {}; // technique id -> Comprehension level (1-10)
  Map<String, int> comprehension = {}; // technique id -> unspent Comprehension
  List<int> artModes = [0, 0, 0]; // per slot: 0 Auto, 1 Hold for Boss, 2 Off
  // dungeons and shops (content/dungeons.dart, shop.dart)
  Map<String, List<int>> dungeonStars = {}; // dungeon id -> best stars per tier (0 = not cleared)
  Map<String, dynamic> daily = {}; // eternal: {'day': n, counters...} reset at the daily reset
  List<Item> pavStock = []; // Sword Pavilion: always-in-stock (3) then rotating (3) items
  List<bool> pavSold = [];
  int pavPeriod = -1, pavTier = 0;

  String get curMapId => maps[mapIdx.clamp(0, maps.length - 1)].id;
  List<int> winsOf(String mapId) => mapWins.putIfAbsent(mapId, () => [0, 0, 0]);
  /// The current map's zone wins (M0 name).
  List<int> get zoneWins => winsOf(curMapId);
  set zoneWins(List<int> w) => mapWins[curMapId] = List<int>.from(w);
  bool get bossCleared => bossesCleared.contains(curMapId);
  set bossCleared(bool v) {
    bossesCleared.remove(curMapId);
    if (v) bossesCleared.add(curMapId);
  }
  double get bossRespawn => bossTimers[curMapId] ?? 0;
  set bossRespawn(double v) => bossTimers[curMapId] = v;

  // economy & inventory
  double stones = 0;
  int jade = 0;
  int nextUid = 1;
  List<Item> bag = [];
  Map<String, int> equipped = {}; // gear slot name -> item uid
  /// F30 Prioritise (qi | body | damage | stones): what Auto-equip best optimises. Eternal (a preference).
  String gearPriority = 'qi';
  List<String> knownArts = [];
  List<String?> artSlots = [null, null, null];
  Map<String, double> artCd = {};
  bool giftedFoundationPill = false;

  // stats
  int kills = 0;
  double playSeconds = 0;
  int lastSaveMs = 0;
  Rng rng = Rng(20261019);

  // S3: life skills, workers, routines, rebirth, economy (sim/workers, routines, rebirth, economy.dart).
  // Eternal unless noted (SaveCodec.eternalKeys).
  int rebirths = 0;
  double rebirthQiMult = 1, rebirthBodyMult = 1; // 1 + Σ gains of past lives (03-Economy "Rebirth")
  int bestLadder = 0; // deepest ladderPos ever reached (lifetime stat; keeps life skills and slots unlocked)
  Map<String, int> skillLv = {}; // life skill -> level (1-99)
  Map<String, double> skillXp = {}; // XP into the current level
  List<WorkerSlot> workers = [];
  int furnace = 0, pickaxe = 0; // furnace index (content/recipes.dart), pickaxe tier (content/mining.dart)
  int axe = 0, rod = 0; // M2 axe and rod tiers (content/life_skills.dart), kept through Rebirth like the pickaxe
  bool autoFuel = false;
  bool firstFoundationCrafted = false; // the first Foundation Pill craft always succeeds (Mid)
  Rng wrng = Rng(424242); // worker rolls, separate from combat so offline jobs replay exactly
  RoutineDef? routine;
  bool removeAds = false, immortalCave = false, starterBought = false;
  int monthlyUntilMs = 0, monthlyClaimDay = -1, installDay = -1;
  Map<String, bool> firstBuy = {}; // Jade pack id -> bought once (first buy ×2 used)
  List<String> grantedTx = []; // store transaction ids already granted
  List<Map<String, dynamic>> jadeLog = []; // recent Jade grants/spends {t, n, why}
  // life keys
  bool routineOn = false, routineFought = false, routineWait = false;
  int routineStep = 0, routineLoops = 0;
  double routineT = 0; // seconds in the current step
  Map<String, double> routineLoop0 = {}, routineLast = {}; // F60 "Last loop · 2h 40m +12.1K Max Qi ..."
  Map<String, double> buffs = {}; // pill buff / Qi Surge id -> seconds left
  Map<String, double> buffPow = {}; // its effect (+0.5 = +50%)
  int lifeStartMs = 0; // wall clock at the start of this life (0 = unknown: first life of an older save)
  double lifePlay0 = 0; // playSeconds at the start of this life
  /// Not saved: the last reforge rolls per item uid (F46 "Last rolls").
  final Map<int, List<double>> reforgeLog = {};
  // M2 Pets and Spirit Fields (state/pets_fields_state.dart, sim/pets.dart, sim/fields.dart): eternal
  PetsState pets = PetsState();
  FieldsState fields = FieldsState();
  Rng frng = Rng(777001); // field and pet rolls, separate from combat so offline growth replays exactly
  // M2 cosmetics and the running event (state/cosmetics_state.dart, sim/cosmetics.dart): eternal
  CosmeticsState cosm = CosmeticsState();
  EventState ev = EventState();
  // M2 Karma + perks, the Trial Tower and the Memory Fragments journal (state/karma_state.dart,
  // sim/karma.dart, sim/tower.dart): 'km' and 'tw' eternal, 'twF' (this life's floor this week) life
  KarmaState km = KarmaState();
  TowerState tw = TowerState();
  int towerFloor = 0;
  // M2 quests, achievements, titles and mail (state/quests_state.dart, sim/quests.dart, honours.dart, mail.dart): eternal
  QuestState qst = QuestState();
  // M2 Loadouts: 3 one-tap gear sets (state/loadouts_state.dart, sim/loadouts.dart): eternal, like the gear
  LoadoutsState lo = LoadoutsState();

  int get realmIndexForAtk => realm * 8 + (level - 1);

  Map<String, dynamic> toJson() => {
        'v': version, 'name': name, 'female': female,
        'realm': realm, 'level': level, 'qi': qi, 'qiMax': qiMax, 'qmm': qiMaxMult, 'insight': insight,
        'bodyStage': bodyStage, 'bodyLayer': bodyLayer, 'hp': hp, 'hpMax': hpMax,
        'activity': activity.index, 'autoRoutine': autoRoutine, 'rtb': routineReturnToBattle,
        'retreat': retreatPct, 'resume': resumePct, 'qiFloor': qiFloor,
        'medGround': meditateGround, 'trainGround': trainGround, 'grounds': unlockedGrounds,
        'injuries': injuries.map((e) => e.toJson()).toList(),
        'map': mapIdx, 'zone': zone, 'mapWins': mapWins, 'bosses': bossesCleared, 'bossTimers': bossTimers, 'bossKills': bossKills,
        'firstClears': firstClears, 'farm': farmMode, 'losses': consecutiveLosses, 'pity': pity, 'healPill': healPillPct, 'labyManual': labyrinthManual,
        'bagBuys': bagBuys, 'salvaged': manualSalvages, 'autoSalvage': autoSalvage, 'techLv': techLevels, 'compre': comprehension,
        'artModes': artModes, 'dunStars': dungeonStars, 'daily': daily, 'pavStock': pavStock.map((e) => e.toJson()).toList(),
        'pavSold': pavSold, 'pavPeriod': pavPeriod, 'pavTier': pavTier,
        'stones': stones, 'jade': jade, 'nextUid': nextUid, 'bag': bag.map((e) => e.toJson()).toList(),
        'equipped': equipped, 'gearPrio': gearPriority, 'knownArts': knownArts, 'artSlots': artSlots, 'artCd': artCd, 'gifted': giftedFoundationPill,
        'kills': kills, 'playSeconds': playSeconds, 'lastSaveMs': lastSaveMs, 'rng': rng.s,
        'chancePills': chancePills, 'tribPending': tribPending, 'tribCd': tribCooldown, 'refill': refillPlan,
        'exercise': exercise, 'bath': bath, 'bathLeft': bathLeft, 'method': equippedMethod, 'method2': method2, 'methods': knownMethods,
        'mastery': mastery, 'masteryXp': masteryXp, 'autoBtOwned': autoBtOwned, 'autoBtOn': autoBtOn,
        'titles': titles, 'tribCleared': tribCleared, 'unlocksSeen': unlocksSeen,
        'rebirths': rebirths, 'rbQi': rebirthQiMult, 'rbBody': rebirthBodyMult, 'best': bestLadder,
        'skillLv': skillLv, 'skillXp': skillXp, 'workers': [for (final w in workers) w.toJson()],
        'furnace': furnace, 'pickaxe': pickaxe, 'autoFuel': autoFuel, 'firstFP': firstFoundationCrafted, 'wrng': wrng.s,
        'axe': axe, 'rod': rod,
        'routine': routine?.toJson(), 'removeAds': removeAds, 'cave': immortalCave, 'starter': starterBought,
        'monthlyUntil': monthlyUntilMs, 'monthlyDay': monthlyClaimDay, 'installDay': installDay, 'firstBuy': firstBuy,
        'grantedTx': grantedTx, 'jadeLog': jadeLog,
        'rtOn': routineOn, 'rtFought': routineFought, 'rtWait': routineWait, 'rtStep': routineStep, 'rtLoops': routineLoops,
        'rtT': routineT, 'rtLoop0': routineLoop0, 'rtLast': routineLast, 'buffs': buffs, 'buffPow': buffPow,
        'lifeStart': lifeStartMs, 'lifePlay0': lifePlay0,
        'hz': nameHanzi, 'rnFree': freeRenameUsed, 'nameTal': nameTalismans, 'dye': dye, 'pid': playerId, 'tut': tutorialStep, 'tutSkip': tutorialSkipped, 'tips': tipsSeen,
        'pets': pets.toJson(), 'fields': fields.toJson(), 'frng': frng.s,
        'cosm': cosm.toJson(), 'ev': ev.toJson(),
        'km': km.toJson(), 'tw': tw.toJson(), 'twF': towerFloor,
        'qst': qst.toJson(),
        'lo': lo.toJson(),
      };

  static GameState fromJson(Map<String, dynamic> j) => GameState()..loadJson(j);

  /// Loads every saved field from [j] in place (missing keys take their defaults). Rebirth uses it to
  /// reset the life keys of the live state object.
  void loadJson(Map<String, dynamic> j) {
    final s = this;
    double d(String k, double def) => (j[k] as num?)?.toDouble() ?? def;
    s.name = j['name'] ?? s.name;
    s.female = j['female'] ?? false;
    s.realm = j['realm'] ?? 0;
    s.level = j['level'] ?? 1;
    s.qi = d('qi', 0);
    s.qiMax = d('qiMax', qiStartMax(0));
    s.qiMaxMult = d('qmm', 1.0);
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
    s.qiFloor = d('qiFloor', qiFloorDefault);
    s.meditateGround = j['medGround'] ?? 'humble_hut';
    s.trainGround = j['trainGround'] ?? 'village_courtyard';
    s.unlockedGrounds = List<String>.from(j['grounds'] ?? s.unlockedGrounds);
    s.injuries = (j['injuries'] as List? ?? []).map((e) => Injury.fromJson(Map<String, dynamic>.from(e))).toList();
    s.mapIdx = ((j['map'] ?? 0) as int).clamp(0, maps.length - 1);
    s.zone = j['zone'] ?? 0;
    s.mapWins = (j['mapWins'] as Map? ?? {}).map((k, v) => MapEntry(k as String, List<int>.from(v as List)));
    s.bossesCleared = List<String>.from(j['bosses'] ?? []);
    s.bossTimers = (j['bossTimers'] as Map? ?? {}).map((k, v) => MapEntry(k as String, (v as num).toDouble()));
    if (j.containsKey('zoneWins')) {
      // M0 (v1) saves: one map, flat keys
      s.mapWins['map01'] = List<int>.from(j['zoneWins']);
      if (j['bossCleared'] == true) s.bossesCleared.add('map01');
      s.bossTimers['map01'] = d('bossRespawn', 0);
    }
    s.bossKills = Map<String, int>.from(j['bossKills'] ?? {});
    s.firstClears = List<String>.from(j['firstClears'] ?? (j['bossCleared'] == true ? ['map01'] : []));
    s.farmMode = j['farm'] ?? false;
    s.consecutiveLosses = j['losses'] ?? 0;
    s.pity = Map<String, int>.from(j['pity'] ?? {});
    s.healPillPct = d('healPill', 0.40);
    s.labyrinthManual = j['labyManual'] == true;
    s.bagBuys = j['bagBuys'] ?? 0;
    s.manualSalvages = j['salvaged'] ?? 0;
    if (j['autoSalvage'] is Map) s.autoSalvage = {...s.autoSalvage, ...Map<String, dynamic>.from(j['autoSalvage'])};
    s.techLevels = Map<String, int>.from(j['techLv'] ?? {});
    s.comprehension = Map<String, int>.from(j['compre'] ?? {});
    s.artModes = List<int>.from(j['artModes'] ?? [0, 0, 0]);
    s.dungeonStars = (j['dunStars'] as Map? ?? {}).map((k, v) => MapEntry(k as String, List<int>.from(v as List)));
    s.daily = Map<String, dynamic>.from(j['daily'] ?? {});
    s.pavStock = (j['pavStock'] as List? ?? []).map((e) => Item.fromJson(Map<String, dynamic>.from(e))).toList();
    s.pavSold = List<bool>.from(j['pavSold'] ?? []);
    s.pavPeriod = j['pavPeriod'] ?? -1;
    s.pavTier = j['pavTier'] ?? 0;
    s.stones = d('stones', 0);
    s.jade = j['jade'] ?? 0;
    s.nextUid = j['nextUid'] ?? 1;
    s.bag = (j['bag'] as List? ?? []).map((e) => Item.fromJson(Map<String, dynamic>.from(e))).toList();
    s.equipped = Map<String, int>.from(j['equipped'] ?? {});
    s.gearPriority = gearPriorities.contains(j['gearPrio']) ? j['gearPrio'] as String : 'qi';
    s.knownArts = List<String>.from(j['knownArts'] ?? []);
    s.artSlots = List<String?>.from(j['artSlots'] ?? [null, null, null]);
    s.artCd = (j['artCd'] as Map? ?? {}).map((k, v) => MapEntry(k as String, (v as num).toDouble()));
    s.giftedFoundationPill = j['gifted'] ?? false;
    s.kills = j['kills'] ?? 0;
    s.playSeconds = d('playSeconds', 0);
    s.lastSaveMs = j['lastSaveMs'] ?? 0;
    s.rng = Rng(j['rng'] ?? 20261019);
    s.chancePills = List<String?>.from(j['chancePills'] ?? [null, null]);
    s.tribPending = j['tribPending'];
    s.tribCooldown = d('tribCd', 0);
    s.refillPlan = j['refill'] ?? 0;
    s.exercise = j['exercise'] ?? 'stone_lifting';
    s.bath = j['bath'];
    s.bathLeft = d('bathLeft', 0);
    s.equippedMethod = j['method'] ?? 'basic_breathing';
    s.method2 = j['method2'] as String?;
    s.knownMethods = List<String>.from(j['methods'] ?? s.knownMethods);
    s.mastery = Map<String, int>.from(j['mastery'] ?? {});
    s.masteryXp = (j['masteryXp'] as Map? ?? {}).map((k, v) => MapEntry(k as String, (v as num).toDouble()));
    s.autoBtOwned = j['autoBtOwned'] ?? false;
    s.autoBtOn = j['autoBtOn'] ?? true;
    s.titles = List<String>.from(j['titles'] ?? []);
    s.tribCleared = List<String>.from(j['tribCleared'] ?? []);
    s.unlocksSeen = List<String>.from(j['unlocksSeen'] ?? []);
    Map<String, double> dm(Object? m) => (m as Map? ?? const {}).map((k, v) => MapEntry(k as String, (v as num).toDouble()));
    s.rebirths = j['rebirths'] ?? 0;
    s.rebirthQiMult = d('rbQi', 1);
    s.rebirthBodyMult = d('rbBody', 1);
    s.bestLadder = (j['best'] as int? ?? 0) > ladderPos(s.realm, s.level) ? j['best'] as int : ladderPos(s.realm, s.level);
    s.skillLv = Map<String, int>.from(j['skillLv'] ?? {});
    s.skillXp = dm(j['skillXp']);
    s.workers = [for (final e in (j['workers'] as List? ?? const [])) WorkerSlot.fromJson(Map<String, dynamic>.from(e as Map))];
    s.furnace = j['furnace'] ?? 0;
    s.pickaxe = j['pickaxe'] ?? 0;
    s.axe = j['axe'] ?? 0;
    s.rod = j['rod'] ?? 0;
    s.autoFuel = j['autoFuel'] ?? false;
    s.firstFoundationCrafted = j['firstFP'] ?? false;
    s.wrng = Rng(j['wrng'] ?? 424242);
    s.routine = j['routine'] is Map ? RoutineDef.fromJson(Map<String, dynamic>.from(j['routine'] as Map)) : null;
    s.removeAds = j['removeAds'] ?? false;
    s.immortalCave = j['cave'] ?? false;
    s.starterBought = j['starter'] ?? false;
    s.monthlyUntilMs = j['monthlyUntil'] ?? 0;
    s.monthlyClaimDay = j['monthlyDay'] ?? -1;
    s.installDay = j['installDay'] ?? -1;
    s.firstBuy = Map<String, bool>.from(j['firstBuy'] ?? {});
    s.grantedTx = List<String>.from(j['grantedTx'] ?? []);
    s.jadeLog = [for (final e in (j['jadeLog'] as List? ?? const [])) Map<String, dynamic>.from(e as Map)];
    s.routineOn = j['rtOn'] ?? false;
    s.routineFought = j['rtFought'] ?? false;
    s.routineWait = j['rtWait'] ?? false;
    s.routineStep = j['rtStep'] ?? 0;
    s.routineLoops = j['rtLoops'] ?? 0;
    s.routineT = d('rtT', 0);
    s.routineLoop0 = dm(j['rtLoop0']);
    s.routineLast = dm(j['rtLast']);
    s.buffs = dm(j['buffs']);
    s.buffPow = dm(j['buffPow']);
    s.lifeStartMs = j['lifeStart'] ?? 0;
    s.lifePlay0 = d('lifePlay0', 0);
    s.nameHanzi = j['hz'] ?? '';
    s.freeRenameUsed = j['rnFree'] ?? false;
    s.nameTalismans = j['nameTal'] ?? 0;
    s.dye = j['dye'] ?? 'moon_white';
    s.playerId = j['pid'] ?? '';
    s.tutorialStep = j['tut'] ?? 0;
    s.tutorialSkipped = j['tutSkip'] ?? false;
    s.tipsSeen = List<String>.from(j['tips'] ?? []);
    s.legacyOnboarding = !j.containsKey('tut');
    s.reforgeLog.clear();
    s.pets = j['pets'] is Map ? PetsState.fromJson(Map<String, dynamic>.from(j['pets'] as Map)) : PetsState();
    s.fields = j['fields'] is Map ? FieldsState.fromJson(Map<String, dynamic>.from(j['fields'] as Map)) : FieldsState();
    s.frng = Rng(j['frng'] ?? 777001);
    s.cosm = j['cosm'] is Map ? CosmeticsState.fromJson(Map<String, dynamic>.from(j['cosm'] as Map)) : CosmeticsState();
    s.ev = j['ev'] is Map ? EventState.fromJson(Map<String, dynamic>.from(j['ev'] as Map)) : EventState();
    s.km = j['km'] is Map ? KarmaState.fromJson(Map<String, dynamic>.from(j['km'] as Map)) : KarmaState();
    s.tw = j['tw'] is Map ? TowerState.fromJson(Map<String, dynamic>.from(j['tw'] as Map)) : TowerState();
    s.towerFloor = (j['twF'] as num?)?.toInt() ?? 0;
    s.qst = j['qst'] is Map ? QuestState.fromJson(Map<String, dynamic>.from(j['qst'] as Map)) : QuestState();
    s.lo = j['lo'] is Map ? LoadoutsState.fromJson(Map<String, dynamic>.from(j['lo'] as Map)) : LoadoutsState();
  }
}
