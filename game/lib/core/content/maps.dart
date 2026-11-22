// Combat maps 1-8 (M1), their zones, bosses, drops and first-clear rewards, the three regions of the
// world map, and the reference cultivator that sets monster stats.
// Sources: content/00-Registry §3/§3b, content/03-Combat-Maps (A7-A12, Part B), content/05-Equipment
// (twin and legendary swords), content/06-Techniques (boss manuals), content/15-Cultivation-Grounds.
part of '../data.dart';

class ZoneDef {
  final String nameEn, glyph;
  final List<String> roster;
  /// Intended power point as a global level index g = realm × 9 + (level − 1) (MO 1 = 0, GC 9 = 44).
  /// Fractions sit between levels; values past 44 extrapolate beyond the M1 ceiling (map 8).
  final double power;
  final int tier; // stones and gear tier of this zone (gear capped at T3 in M1)
  /// Stones multiplier of the zone (A12: zones 2 and 3 pay ×1.25 and ×1.5).
  final double stones;
  const ZoneDef(this.nameEn, this.glyph, this.roster, this.power, this.tier, this.stones);
  /// Zones have no id; the English name is the key (unique across the maps).
  String get name => ContentText.t('zone.$nameEn', nameEn);
}

class FirstClear {
  final int jade;
  final double stones;
  final Map<String, int> items;
  final String? gear; // item def id
  final Rarity gearRarity;
  final List<String> manuals; // technique ids learned
  final int fragmentsIfKnown; // map 6: Flying Sword if not owned, otherwise 5 Manual Fragments
  const FirstClear({this.jade = 0, this.stones = 0, this.items = const {}, this.gear, this.gearRarity = Rarity.mortal,
      this.manuals = const [], this.fragmentsIfKnown = 0});
}

class MapDef {
  final String id, nameEn;
  final int n; // 1-based map number
  final int region; // 1-based region
  final Elem element;
  final int tier; // map tier: Beast Core tier and the base gear tier
  final int minRealm, minLevel, maxRealm, maxLevel; // realm range (maxRealm 5 = NS, beyond the M1 ceiling)
  final List<ZoneDef> zones;
  final String boss;
  final double bossPower; // intended power point of the boss (same scale as ZoneDef.power)
  final int bossTier;
  final Map<String, double> materials; // 15% per kill, weighted
  final Map<String, double> rareMaterials; // own chance per kill (Spirit Pearl 1%)
  final double manualFragmentChance; // A12: 0.5% from map 5 on
  final Map<String, double> bossSig; // signature drop -> chance per boss kill
  final String? twinSword; // the boss's own Twin Swords (15% of its gear drops)
  final String? legendary; // legendary sword (0.3%, pity 400)
  final List<String> bossManuals; // any of these: 3% per repeat kill (06-Techniques Sources)
  final FirstClear firstClear;
  final String unlockGround;
  final double heavenWeight; // map 8: Heaven rarity ×2 weight
  const MapDef({required this.id, required String name, required this.n, required this.region, required this.element,
      required this.tier, required this.minRealm, required this.minLevel, required this.maxRealm, required this.maxLevel,
      required this.zones, required this.boss, required this.bossPower, required this.bossTier, required this.materials,
      this.rareMaterials = const {}, this.manualFragmentChance = 0, required this.bossSig, this.twinSword, this.legendary,
      this.bossManuals = const [], required this.firstClear, required this.unlockGround, this.heavenWeight = 1}) : nameEn = name;
  String get name => ContentText.t('map.$id.name', nameEn);

  /// Asset ids: `assets/m1/bg/battle/<bg>_{far,mid,near}.webp`, `bg/maps/stage/<stage>.webp`, `bg/maps/islands/<island>.webp`.
  String get bg => 'map${n.toString().padLeft(2, '0')}';
  String get stage => 'stage_map${n.toString().padLeft(2, '0')}';
  String get island => 'island_map${n.toString().padLeft(2, '0')}';
  /// Base stones per kill (zone 1) of the map's tier; kept for the M0 readouts.
  double get stonesPerKill => tierStones[zones[0].tier];
  String get rangeText => '${realmAbbr(minRealm)} $minLevel – ${realmAbbr(maxRealm)} $maxLevel';
}

/// Spirit Stones per normal kill by tier (A12; index = tier).
const tierStones = <double>[0, 0.5, 5, 40, 280, 2000, 14000];
const bossStonesMult = 20.0;
const winsToClear = 20; // A9: 20 wins clears a zone; clearing zone 3 opens the boss
const bossRespawnSeconds = 600.0; // A10
const bossEnrageSeconds = 60.0, bossTimeoutSeconds = 120.0; // A7
const bossAttemptCooldown = 10.0; // A8: unlimited boss attempts with a 10 s cooldown
const fallbackLosses = 3; // A8: 3 consecutive losses in a zone -> back one zone
const autoAdvanceWinRate = 0.9; // A9: 20 fights at >= 90% win rate -> next zone
const respawnDelay = 1.0; // A7
const combatTick = 0.1; // A1
const gaugeFull = 1000.0; // A1
/// Power Check (A8): simulated boss win rate. Green from 60% (the tuned rate at the intended realm), red below 30%.
const powerGreen = 0.60, powerRed = 0.30;
/// M0 constant kept for the app: the Viper King poison (now in its BossMech).
const bossPoisonPct = 0.006, bossPoisonMaxStacks = 3, bossPoisonSeconds = 6.0;

String realmAbbr(int r) => realmAbbrs[r];
/// MO, QC ... GA (translated: the short realm name).
const realmAbbrs = TrList('realmAbbr', ['MO', 'QC', 'QS', 'FE', 'GC', 'NS', 'SF', 'VB', 'MA', 'GA']);

/// Global level index of a realm/level (the scale of ZoneDef.power).
double powerIndex(int realm, int level) => realm * 9.0 + level - 1;

const _z = ['一', '二', '三'];

const maps = <MapDef>[
  MapDef(
    id: 'map01', name: 'Misty Bamboo Grove', n: 1, region: 1, element: Elem.wood, tier: 1,
    minRealm: 0, minLevel: 5, maxRealm: 1, maxLevel: 9,
    zones: [
      ZoneDef('Bamboo Edge', '一', ['bamboo_snake', 'wild_boar'], 4, 1, 1.0),
      ZoneDef('Deep Thicket', '二', ['bamboo_rats', 'mist_fox'], 8.33, 1, 1.25),
      ZoneDef('Viper Hollow', '三', ['venom_viper', 'shell_tortoise'], 12.67, 1, 1.5),
    ],
    boss: 'viper_king', bossPower: 15.05, bossTier: 1,
    materials: {'spirit_grass': 1, 'spirit_wood': 1, 'copper_ore': 1.2},
    bossSig: {'viper_fang': 0.6, 'viper_blood': 0.3}, twinSword: 'viper_twin_fangs',
    bossManuals: ['vine_bind', 'verdant_spring'],
    firstClear: FirstClear(jade: 50, stones: 100, gear: 'iron_jian', gearRarity: Rarity.spirit, manuals: ['vine_bind']),
    unlockGround: 'bamboo_hermitage',
  ),
  MapDef(
    id: 'map02', name: 'Bandit Pass', n: 2, region: 1, element: Elem.metal, tier: 1,
    minRealm: 1, minLevel: 7, maxRealm: 3, maxLevel: 3,
    zones: [
      ZoneDef('Toll Road', '一', ['bandit_thug', 'rogue_archer'], 15, 1, 1.0),
      ZoneDef('Hidden Camp', '二', ['bandit_swordsman', 'hedge_cultivator'], 19.67, 1, 1.25),
      ZoneDef("Chief's Fort", '三', ['bandit_guard', 'bandit_rabble'], 24.33, 2, 1.5),
    ],
    boss: 'chief_zhao', bossPower: 26.9, bossTier: 2,
    materials: {'spirit_grass': 1, 'spirit_rice': 1, 'copper_ore': 1.2},
    bossSig: {'bandit_treasure_map': 0.4}, twinSword: 'bandit_twin_hooks',
    bossManuals: ['flying_sword'],
    firstClear: FirstClear(jade: 50, stones: 300, items: {'qi_gathering_pill': 3}, manuals: ['flying_sword']),
    unlockGround: 'pass_fort_drill_yard',
  ),
  MapDef(
    id: 'map03', name: 'Moonlit Lake', n: 3, region: 2, element: Elem.water, tier: 2,
    minRealm: 3, minLevel: 1, maxRealm: 3, maxLevel: 5,
    zones: [
      ZoneDef('Reed Shore', '一', ['lake_frog', 'silver_heron'], 27, 2, 1.0),
      ZoneDef('Moon Pier', '二', ['water_wraith', 'shell_crab'], 28.33, 2, 1.25),
      ZoneDef('Serpent Depths', '三', ['fang_eel', 'drowned_cultivator'], 29.67, 2, 1.5),
    ],
    boss: 'lake_serpent', bossPower: 30.4, bossTier: 2,
    materials: {'spirit_grass': 1, 'iron_ore': 1.2}, rareMaterials: {'spirit_pearl': 0.01},
    bossSig: {'serpent_scale': 0.5}, twinSword: 'serpent_twin_blades',
    bossManuals: ['water_mirror_shield', 'azure_cloud'],
    firstClear: FirstClear(jade: 80, manuals: ['water_mirror_shield']),
    unlockGround: 'moonlit_lake_pavilion',
  ),
  MapDef(
    id: 'map04', name: 'Ember Hills', n: 4, region: 2, element: Elem.fire, tier: 2,
    minRealm: 3, minLevel: 4, maxRealm: 3, maxLevel: 9,
    zones: [
      ZoneDef('Ashen Slopes', '一', ['ember_wolf', 'charcoal_golem'], 30, 2, 1.0),
      ZoneDef('Lava Vents', '二', ['fire_imps', 'flame_shaman'], 31.67, 2, 1.25),
      ZoneDef('Ape Ridge', '三', ['red_ape', 'magma_toad'], 33.33, 2, 1.5),
    ],
    boss: 'flame_ape', bossPower: 34.25, bossTier: 2,
    materials: {'fire_lotus': 1, 'iron_ore': 1.2, 'ironwood': 1},
    bossSig: {'flame_ape_blood': 0.3},
    bossManuals: ['flame_palm', 'nine_suns'],
    firstClear: FirstClear(jade: 80, manuals: ['flame_palm']),
    unlockGround: 'ember_hot_springs',
  ),
  MapDef(
    id: 'map05', name: 'Old Sect Ruins', n: 5, region: 2, element: Elem.earth, tier: 2,
    minRealm: 3, minLevel: 8, maxRealm: 4, maxLevel: 3,
    zones: [
      ZoneDef('Broken Gate', '一', ['stone_guardian', 'ruin_crow'], 34, 2, 1.0),
      ZoneDef('Library Ash', '二', ['ink_spirit', 'skeleton_disciple'], 35.33, 2, 1.25),
      ZoneDef('Elder Hall', '三', ['puppet_sentinel', 'grave_cultivator'], 36.67, 3, 1.5),
    ],
    boss: 'fallen_elder', bossPower: 37.4, bossTier: 3,
    materials: {'purple_cloud_grass': 1, 'spirit_crystal': 1}, manualFragmentChance: 0.005,
    bossSig: {'elders_manual_fragment': 0.25},
    bossManuals: ['golden_bell_guard', 'mountain_fist', 'golden_bell'],
    firstClear: FirstClear(jade: 100, manuals: ['azure_cloud']),
    unlockGround: 'ruined_meditation_hall',
  ),
  MapDef(
    id: 'map06', name: 'Thunder Peak', n: 6, region: 3, element: Elem.metal, tier: 3,
    minRealm: 4, minLevel: 2, maxRealm: 4, maxLevel: 6,
    zones: [
      ZoneDef('Storm Steps', '一', ['thunder_goat', 'static_wisp'], 37, 3, 1.0),
      ZoneDef('Cloud Nest', '二', ['hawk_fledglings', 'storm_mantis'], 38.33, 3, 1.25),
      ZoneDef('Lightning Crown', '三', ['iron_thunderbird', 'bronze_sentinel'], 39.67, 3, 1.5),
    ],
    boss: 'thunder_hawk', bossPower: 40.4, bossTier: 3,
    materials: {'thunder_crystal': 1, 'spirit_crystal': 1}, manualFragmentChance: 0.005,
    bossSig: {'thunder_hawk_blood': 0.3}, legendary: 'thunder_hawks_talon',
    bossManuals: ['lightning_spear', 'thunder_sovereign'],
    firstClear: FirstClear(jade: 120, manuals: ['flying_sword'], fragmentsIfKnown: 5),
    unlockGround: 'thunderstruck_summit',
  ),
  MapDef(
    id: 'map07', name: 'Poison Marsh', n: 7, region: 3, element: Elem.wood, tier: 3,
    minRealm: 4, minLevel: 5, maxRealm: 4, maxLevel: 9,
    zones: [
      ZoneDef('Rotting Banks', '一', ['swamp_leeches', 'bog_lizard'], 40, 3, 1.0),
      ZoneDef('Miasma Fen', '二', ['spore_shaman', 'mud_golem'], 41.33, 3, 1.25),
      ZoneDef('Toad Throne', '三', ['venom_frog', 'marsh_troll'], 42.67, 3, 1.5),
    ],
    boss: 'thousand_year_toad', bossPower: 43.4, bossTier: 3,
    materials: {'purple_cloud_grass': 1, 'phoenix_parasol_wood': 1}, manualFragmentChance: 0.005,
    bossSig: {'toad_venom_sac': 0.4}, twinSword: 'toad_venom_twins',
    bossManuals: ['poison_mist'],
    firstClear: FirstClear(jade: 120, items: {'refining_stone': 10}, manuals: ['poison_mist']),
    unlockGround: 'venom_steeped_pools',
  ),
  MapDef(
    id: 'map08', name: 'Frozen Abyss', n: 8, region: 3, element: Elem.water, tier: 3,
    minRealm: 4, minLevel: 8, maxRealm: 5, maxLevel: 2,
    zones: [
      ZoneDef('Ice Shelf', '一', ['frost_wolf', 'ice_golem'], 43, 3, 1.0),
      ZoneDef('Blizzard Rift', '二', ['snow_wraith', 'icicle_bats'], 44, 3, 1.25),
      ZoneDef("Qilin's Rest", '三', ['glacier_bear', 'frost_witch'], 45, 4, 1.5),
    ],
    boss: 'frost_qilin', bossPower: 45.55, bossTier: 4,
    materials: {'snow_lotus': 1, 'ice_jade': 1}, manualFragmentChance: 0.005,
    bossSig: {'qilin_blood': 0.25, 'frost_qilin_horn': 0.2}, legendary: 'frost_qilin_horn_blade',
    bossManuals: ['frost_needle'],
    firstClear: FirstClear(jade: 150, gear: 'talisman_t3', gearRarity: Rarity.earth, manuals: ['frost_needle']),
    unlockGround: 'glacial_cave_of_stillness', heavenWeight: 2,
  ),
  ...mapsM2, // maps 9-17 (M2 · v1.0, content/maps_m2.dart)
];

/// M0 compatibility: the first map.
MapDef get map1 => maps[0];

int mapIndexById(String id) => maps.indexWhere((m) => m.id == id);

class RegionDef {
  final int n;
  final String nameEn, seal, bandEn;
  final int minRealm; // A region unlocks at its first realm or its first map's range, whichever comes first
  final List<int> mapIdx; // indexes into [maps]
  final String? dungeon;
  final String art; // assets/m1/bg/maps/<art>.webp
  const RegionDef(this.n, this.nameEn, this.seal, this.bandEn, this.minRealm, this.mapIdx, this.dungeon, this.art);
  String get name => ContentText.t('region.$n.name', nameEn);
  String get band => ContentText.t('region.$n.band', bandEn);
}

const regions = <RegionDef>[
  RegionDef(1, 'Mortal Valley', '开脉', 'MO–QS', 0, [0, 1], null, 'region1_mortal_valley'),
  RegionDef(2, 'Azure Lake Province', '筑基', 'FE', 3, [2, 3, 4], 'd1', 'region2_azure_lake'),
  RegionDef(3, 'Thunder Spine Mountains', '金丹', 'GC', 4, [5, 6, 7], 'd2', 'region3_thunder_spine'),
  // M2 (00-Registry §3b): D4 Herb King's Garden and D5 Void Labyrinth are not built yet
  RegionDef(4, 'Ghost Mist Wilds', '元婴', 'NS', 5, [8, 9, 10], 'd3', 'region4_ghost_mist'),
  RegionDef(5, 'Sky Bridge Heights', '化神', 'SF', 6, [11, 12, 13], null, 'region5_sky_bridge'),
  RegionDef(6, 'Shattered Void Expanse', '破虚', 'VB', 7, [14, 15, 16], null, 'region6_shattered_void'),
];

// ------------------------------------------------------------------ the reference cultivator
// Monster stats follow a reference player at the zone's power point (03-Economy "Combat difficulty":
// tuned so a player at the intended realm/level clears zone 1 at ~95% and the boss at ~60%).
// The reference has no gear, no arts and the body that trails the Qi realm by about one step
// (content/02-Body: Copper Skin done during FE, Iron Bone during GC).

/// Reference ATK: the player's base ATK formula (10 × 1.12 per level × the realm multiplier).
double refAtkAt(int g) {
  final gi = g.clamp(0, 44);
  final r = gi ~/ 9, l = gi % 9 + 1;
  final a = playerBaseAtk * math.pow(1.12, r * 8 + l - 1) * realms[r].atkMult;
  return g > 44 ? a * math.pow(1.12, g - 44) : a;
}

double _lerpLog(double g, int a, int b, double Function(int) f) {
  final fa = f(a), fb = f(b);
  final t = (g - a) / (b - a);
  return math.exp(math.log(fa) + (math.log(fb) - math.log(fa)) * t);
}

double refAtk(double g) => g == g.floorToDouble() ? refAtkAt(g.toInt()) : _lerpLog(g, g.floor(), g.floor() + 1, refAtkAt);

/// Reference Max HP: Mortal Body to MO 9, Copper Skin start at QC 1, Copper 9 at FE 5, Iron 9 at GC 9
/// (log-linear between the anchors), then ×1.15 per step past the ceiling.
double refHp(double g) {
  final anchors = <(double, double)>[
    (0, mortalBodyHp), (8, mortalBodyHp), (9, hpStartMax(0)), (31, hpCap(0, 9)), (44, hpCap(1, 9)),
  ];
  if (g >= 44) return hpCap(1, 9) * math.pow(1.15, g - 44);
  for (var i = 0; i < anchors.length - 1; i++) {
    final (a, fa) = anchors[i];
    final (b, fb) = anchors[i + 1];
    if (g <= b) return math.exp(math.log(fa) + (math.log(fb) - math.log(fa)) * ((g - a) / (b - a)).clamp(0.0, 1.0));
  }
  return hpCap(1, 9);
}

/// Reference body (stage, layer) for DEF: Copper 1 at QC 1 -> Copper 9 at FE 5 -> Iron 9 at GC 9.
(int, int) refBody(double g) {
  if (g < 9) return (-1, 1);
  if (g < 31) return (0, (1 + (g - 9) * 8 / 22).floor().clamp(1, 9));
  return (1, (1 + (g - 31) * 8 / 13).floor().clamp(1, 9));
}

double refDef(double g) {
  final (st, layer) = refBody(g);
  if (st < 0) return baseDef;
  var d = baseDef * math.pow(1.06, layer - 1);
  for (var i = 0; i < st; i++) {
    d *= bodyStages[i].defMult;
  }
  return d;
}

/// Reference Tempering rate at [g]: the trailing body's rate × the EXT_body budget (Balancing.xlsx), i.e.
/// how fast the reference refills HP while Training.
double refTemper(double g) {
  final (st, layer) = refBody(g);
  if (st < 0) return mortalTemper;
  return temperRate(st, layer) * Balance.extBody[st];
}

/// Monster stat tuning against the reference (calibrated in test/core/calibrate_test.dart):
/// HP = 3.3 reference hits (TTK ~4-5 s at SPD 100, A11: 3-8 s), DEF = 25% of the reference ATK
/// (mitigation 0.8), each enemy hit takes 1.5% of the reference Max HP (bosses: scaled per boss by
/// BossMech.atkScale for the ~60% win rate).
///
/// Field monsters (the zones of maps 1-8) keep that ATK, so DEF mitigates them exactly as before, but
/// their hits are scaled (MonStats.hitScale) to [monFieldK] × the reference Tempering rate per hit
/// (playthrough retune 2026-10-22): a Battle step from full HP to the 30% retreat point then lasts
/// about as long as the Train step that refills it, at every realm (A11 "Routine cycle", boards
/// F60/F61: hour-long Battle steps, Grind & Grow near the 40/30/30 split). At 1.5% of Max HP a fight
/// took 6-7% of the pool, a Battle step lasted ~1 min and battle was ~2% of a Grind & Grow day, which
/// starved stones, map materials and boss respawns. A body that trails the zone (less HP and Tempering
/// than the reference) still gets short Battle steps and long refills. (Since the x4 refill boost the
/// Train step is 4x shorter, and every enemy also charges the boosted regen back: [regenCompPerSecond].)
const monHpK = 3.3, monDefK = 0.25, monDmgK = 0.015, monFieldK = 0.75;

class MonStats {
  final double hp, atk, def, spd;
  /// Multiplier on each hit after DEF mitigation (field monsters; 1 for bosses, adds and dungeons).
  final double hitScale;
  const MonStats(this.hp, this.atk, this.def, this.spd, {this.hitScale = 1});
}

/// Hit scale of field monsters at [g]: [monFieldK] × reference Tempering over the boss-scale hit.
double fieldHitScale(double g) => monFieldK * refTemper(g) / (monDmgK * refHp(g));

/// Refill-boost compensation (2026-10-25, user: "raise enemy damage so battles stay as challenging as
/// before the boost"). Base regen in Battle runs at [refillBoost] x while HP is below Max, so in a fight
/// the hero heals ([refillBoost] - 1) x [baseRegen] x Tempering per second more than every enemy was
/// tuned against. Each enemy deals that back, per second of Battle while HP is below Max (the fight
/// and the respawn gap before it), as a flat add on its next landed hit (after DEF and the minimum
/// damage): HP per second at power point [g], from the reference body's Tempering ([refBodyTemper]: the
/// trailing body without EXT, the reference cultivator the bosses are calibrated with). For that
/// cultivator win rates, damage per fight and Battle steps are what they were before the boost, while
/// Train and Meditate keep the x4 refill after a retreat.
double regenCompPerSecond(double g) => (refillBoost - 1) * baseRegen * refBodyTemper(g);

/// Tempering rate of the reference body at [g] (no EXT_body): what the reference cultivator heals with.
double refBodyTemper(double g) {
  final (st, layer) = refBody(g);
  return st < 0 ? mortalTemper : temperRate(st, layer);
}

/// Stats of [m] at power point [g] (zone or boss), with optional HP/damage factors (dungeons).
/// [field]: a zone monster on a map (its hits scaled by [fieldHitScale]).
MonStats monsterStats(MonsterDef m, double g, {double hpF = 1, double dmgF = 1, bool field = false}) {
  final a = archetypes[m.statArchetype]!;
  final two = usesM2Ladder(m); // maps 9-17 and D3 follow the real ladder past GC 9 (content/maps_m2.dart)
  final atkRef = two ? refAtk2(g) : refAtk(g);
  final hp = monHpK * atkRef * a.hp * hpF * (two && field ? m2KitHp(g) : 1);
  final def = monDefK * atkRef * a.def * (m.mech?.defScale ?? 1);
  final d = monDmgK * (two ? refHp2(g) : refHp(g)) * a.atk * dmgF * (m.mech?.atkScale ?? 1);
  final dp = two ? refDef2(g) : refDef(g);
  final atk = (d + math.sqrt(d * d + 4 * d * dp)) / 2; // A2: dmg = ATK²/(ATK + DEF) solved for ATK
  return MonStats(hp, atk, def, playerBaseSpd * a.spd, hitScale: field ? (two ? fieldHitScale2(g) : fieldHitScale(g)) : 1);
}

/// [fieldHitScale] on the M2 ladder (maps 9-17): frozen at its Golden Core 9 value, so a field hit is the
/// same share of the reference Max HP as on Frozen Abyss (balance pass 2026-11-23). Past GC 9 the body
/// stages' Max HP grows far faster than their Tempering (02-Body: Silver Marrow, Jade Flesh and Golden Body
/// bases ×88, ×26, ×10 against ×4 a stage), so hits sized to the Tempering rate shrank to a sliver of the
/// pool: Battle steps of the reference ran from ~50 min on map 9 to ~80 h on map 17, and a geared player's
/// base regen covered every hit (no retreat, no Train step, a body falling behind its tribulations). Sized to
/// Max HP, the reference's Battle step stays about an hour on every M2 map and a body that lags its realm
/// feels it.
double fieldHitScale2(double g) => fieldHitScale(math.min(g, 44));

/// [regenCompPerSecond] for [m] at [g]: the M2 ladder's reference body past GC 9 for M2 monsters.
double regenCompFor(MonsterDef m, double g) =>
    usesM2Ladder(m) ? (refillBoost - 1) * baseRegen * refBodyTemper2(g) : regenCompPerSecond(g);

String zoneGlyph(int z) => z >= 3 ? '首' : _z[z];
