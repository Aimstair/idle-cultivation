// Dungeons (Secret Realms): D1 Spirit Vein Cave for M1 (content/04-Dungeons "Shared Rules" + D1,
// content/00-Registry §4, 05-Monetization caps).
part of '../data.dart';

class DungeonTier {
  final String roman;
  final int realm, level; // unlocks at this realm/level (and after clearing the previous tier)
  final double power; // monsters follow the reference cultivator at this power point ("Recommended" column)
  final double rewardMult;
  final int firstClearJade;
  const DungeonTier(this.roman, this.realm, this.level, this.power, this.rewardMult, this.firstClearJade);
}

/// One line of an M2 dungeon's reward table (04-Dungeons D2/D3): [min]-[max] of [id] (× the tier's reward
/// multiplier when [scaled]) with [chance] per clear ([chanceV] at Tier V). [pool]: one of these ids.
class DungeonDrop {
  final String id;
  final List<String> pool;
  final int min, max;
  final double chance, chanceV;
  final bool scaled;
  const DungeonDrop(this.id, this.min, this.max, {this.pool = const [], this.chance = 1, double? chanceV, this.scaled = true})
      : chanceV = chanceV ?? chance;
}

class DungeonDef {
  final String id, nameEn, bg, island;
  final int n, region, unlockRealm;
  final List<Elem> elements;
  final List<String> pool; // wave monsters
  final String miniBoss, boss;
  final List<DungeonTier> tiers;
  final double stones; // Tier I base: ~15 min of the band's map income (360 kills/h × stones/kill)
  // D1's table (Spirit Vein Cave): ores, Spirit Crystal, Refining Stones and one gear roll
  final List<String> ores; // Copper / Iron Ore 20-40
  final int oreMin, oreMax, crystalMin, crystalMax, refiningMin, refiningMax;
  final int gearTier;
  // ---- M2 dungeons (D2, D3)
  /// The tier of an earlier dungeon that gates this one (04-Dungeons "Unlock & Milestone": D2 needs D1 Tier II).
  final String? gateDungeon;
  final int gateTier;
  /// The reward table; empty = D1's table above.
  final List<DungeonDrop> drops;
  /// D2: the guaranteed sword's tier by dungeon tier I-V, and the share of Flying Swords.
  final List<int> swordTiers;
  final double flyingShare;
  /// The rare item a tier's first clear guarantees: 'spirit_pearl' (D1), '@flying' (D2: the tier's
  /// Flying Sword), '@egg' (D3: a Spirit Beast Egg of the tier, one tier up at Tier V).
  final String firstClearItem;
  /// Tier V first clear: a combat art manual (D2: Thousand Blades).
  final String? tierVArt;
  /// The dungeon legendary (D2: Sword Saint's Last Intent, 0.5% per clear, pity 150).
  final bool legendary;
  /// Random manuals a clear can teach (D2: Metal-weighted), [manualChance] per clear ([manualChanceV] at Tier V).
  final List<String> manuals;
  final double manualChance, manualChanceV;
  const DungeonDef({required this.id, required String name, required this.bg, required this.island, required this.n, required this.region,
      required this.unlockRealm, required this.elements, required this.pool, required this.miniBoss, required this.boss, required this.tiers,
      required this.stones, this.ores = const [], this.oreMin = 0, this.oreMax = 0, this.crystalMin = 0, this.crystalMax = 0,
      this.refiningMin = 0, this.refiningMax = 0, this.gearTier = 0, this.gateDungeon, this.gateTier = 1, this.drops = const [],
      this.swordTiers = const [], this.flyingShare = 0, this.firstClearItem = 'spirit_pearl', this.tierVArt, this.legendary = false,
      this.manuals = const [], this.manualChance = 0, this.manualChanceV = 0}) : nameEn = name;
  String get name => ContentText.t('dungeon.$id.name', nameEn);

  /// D1 keeps its own table; D2 and D3 read [drops].
  bool get tabled => drops.isNotEmpty;
}

const d1 = DungeonDef(
  id: 'd1', name: 'Spirit Vein Cave', bg: 'dun01', island: 'island_dun01', n: 1, region: 2, unlockRealm: 3,
  elements: [Elem.earth, Elem.metal],
  pool: ['ore_sprite', 'crystal_bat', 'vein_golem', 'miners_ghost'],
  miniBoss: 'overseer_golem', boss: 'crystal_vein_wyrm',
  tiers: [
    DungeonTier('I', 3, 1, 27, 1.0, 20),
    DungeonTier('II', 3, 3, 29, 1.6, 30),
    DungeonTier('III', 3, 5, 31, 2.5, 50),
    DungeonTier('IV', 3, 7, 33, 4.0, 80),
    DungeonTier('V', 3, 9, 35, 6.0, 120),
  ],
  stones: 450, ores: ['copper_ore', 'iron_ore'], oreMin: 20, oreMax: 40, crystalMin: 3, crystalMax: 6,
  refiningMin: 3, refiningMax: 5, gearTier: 2,
);

/// D2 Ancient Tomb of Sword Saints · GC 1 · Metal (04-Dungeons D2). Tiers at GC 1/3/5/7/9 (the
/// "Recommended" column) on the M1 reference; stones ~15 min of T3 income (360 × 40 × 0.25).
const d2 = DungeonDef(
  id: 'd2', name: 'Ancient Tomb of Sword Saints', bg: 'dun02', island: 'island_dun02', n: 2, region: 3, unlockRealm: 4,
  elements: [Elem.metal],
  pool: ['sword_puppet', 'sword_spirit', 'tomb_guardian', 'sword_ghost'],
  miniBoss: 'first_blade_guardian', boss: 'sword_saints_shade',
  tiers: [
    DungeonTier('I', 4, 1, 36, 1.0, 20),
    DungeonTier('II', 4, 3, 38, 1.6, 30),
    DungeonTier('III', 4, 5, 40, 2.5, 50),
    DungeonTier('IV', 4, 7, 42, 4.0, 80),
    DungeonTier('V', 4, 9, 44, 6.0, 120),
  ],
  stones: 3600, gateDungeon: 'd1', gateTier: 1,
  drops: [DungeonDrop('manual_fragment', 3, 6)],
  // 05-Equipment: Flying Swords Sword Saint's (I-II, T3), Ghost-Light (III, T4), Starfall (IV, T5); Tier V's
  // Ascendant (T7) is M3, so V drops T6 swords and the Starfall (assumption)
  swordTiers: [3, 3, 4, 5, 6], flyingShare: 0.5, firstClearItem: '@flying', tierVArt: 'thousand_blades', legendary: true,
  manuals: ['flying_sword', 'golden_bell_guard', 'lightning_spear', 'thousand_blades', 'golden_bell', 'thunder_sovereign', 'mountain_fist'],
  manualChance: 0.05, manualChanceV: 0.15,
);

/// D3 Beast Valley · NS 1 · Wood/Earth (04-Dungeons D3). Tiers at NS 1/3/5/7/9 on the M2 ladder; stones
/// ~15 min of T4 income (360 × 280 × 0.25).
const d3 = DungeonDef(
  id: 'd3', name: 'Beast Valley', bg: 'dun03', island: 'island_dun03', n: 3, region: 4, unlockRealm: 5,
  elements: [Elem.wood, Elem.earth],
  pool: ['horned_wolf', 'rock_bear', 'spirit_monkey_troop', 'elder_owl', 'armored_boar'],
  miniBoss: 'alpha_tiger', boss: 'beast_mother',
  tiers: [
    DungeonTier('I', 5, 1, 45, 1.0, 20),
    DungeonTier('II', 5, 3, 47, 1.6, 30),
    DungeonTier('III', 5, 5, 49, 2.5, 50),
    DungeonTier('IV', 5, 7, 51, 4.0, 80),
    DungeonTier('V', 5, 9, 53, 6.0, 120),
  ],
  stones: 25200, gateDungeon: 'd2', gateTier: 1,
  drops: [
    DungeonDrop('@egg', 1, 1, chance: 0.30, chanceV: 0.60, scaled: false),
    DungeonDrop('beast_core_t4', 5, 10),
    DungeonDrop('@food', 5, 10, pool: ['silver_carp', 'spirit_rice']),
  ],
  firstClearItem: '@egg',
);

const dungeons = <DungeonDef>[d1, d2, d3];

/// Sword Saint's Last Intent: 0.5% per D2 clear, guaranteed by clear 150 (05-Equipment).
const dungeonLegendaryChance = 0.005, dungeonLegendaryPity = 150;
/// Sweep All (04-Dungeons "Stars & Sweep"): from Soul Formation, spends every entry left on the highest
/// cleared tiers at once.
const sweepAllRealm = 6;

DungeonDef dungeonById(String id) => dungeons.firstWhere((d) => d.id == id);

// ---- run rules (04-Dungeons "Run structure")
const dungeonWaves = 10; // waves 1-9 normal, 5 elite, 10 mini-boss, then the boss
const dungeonEliteWave = 5, dungeonEliteHp = 3.0;
const dungeonWaveMin = 3, dungeonWaveMax = 6;
const dungeonTimeLimit = 180.0; // 3 min total
const dungeonLossShare = 0.5; // a loss pays 50% of the waves cleared
const dungeonStar2Hp = 0.5, dungeonStar3Seconds = 90.0;
const dungeonFreeEntries = 3;
const dungeonWarnPools = 0.70; // the entry screen warns below 70% HP or Qi
/// Tuning so ~40 wave monsters, the elite, the mini-boss and the boss fit in 3 min at the tier's
/// recommended level (derived, not in the doc): wave monsters at 35% of map HP and damage, bosses at 60% HP.
const dungeonMonHp = 0.35, dungeonMonDmg = 0.35, dungeonBossHp = 0.6, dungeonBossDmg = 0.8;
const dungeonGapSeconds = 0.3, dungeonWaveGapSeconds = 1.0;
/// Exclusive table (Tier V): Thunder Crystal 1-2, Spirit Pearl 10%; first clears grant a Spirit Pearl.
const dungeonExclusive = {'thunder_crystal': [1, 2]};
const dungeonPearlChance = 0.10;
/// Dungeon gear: 1 roll at the dungeon tier, Earth+ ×2 weight, at least Spirit for final chests.
const dungeonRarityWeights = [0.0, 28.0, 20.0, 3.8, 0.2];

// ---- weekly modifiers (rotate Monday, all dungeons)
class DungeonModifier {
  final String id, nameEn, effectEn, bonusEn;
  final double atk, def, spd; // monster multipliers
  final int extraMonsters;
  final double materials, stones, cores; // reward bonuses
  final int bossRolls;
  const DungeonModifier(this.id, this.nameEn, this.effectEn, this.bonusEn,
      {this.atk = 1, this.def = 1, this.spd = 1, this.extraMonsters = 0, this.materials = 1, this.stones = 1, this.cores = 1, this.bossRolls = 0});
  String get name => ContentText.t('dmod.$id.name', nameEn);
  String get effect => ContentText.t('dmod.$id.effect', effectEn);
  String get bonus => ContentText.t('dmod.$id.bonus', bonusEn);
}

const dungeonModifiers = <DungeonModifier>[
  DungeonModifier('surge', 'Elemental Surge', 'Monsters of that element +30% ATK', '+20% materials', atk: 1.3, materials: 1.2),
  DungeonModifier('iron_wall', 'Iron Wall', 'All monsters +50% DEF', '+20% stones', def: 1.5, stones: 1.2),
  DungeonModifier('swarm_tide', 'Swarm Tide', '+2 monsters per wave', '+25% Beast Cores', extraMonsters: 2, cores: 1.25),
  DungeonModifier('frenzy', 'Frenzy', 'Monsters +30% SPD', '+1 extra boss loot roll', spd: 1.3, bossRolls: 1),
  DungeonModifier('barren_qi', 'Barren Qi', 'Your Qi regen halved during the run', '+20% Manual Fragments / eggs'),
  DungeonModifier('calm', 'Calm', '—', '—'),
];
