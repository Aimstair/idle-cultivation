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

class DungeonDef {
  final String id, name, bg, island;
  final int n, region, unlockRealm;
  final List<Elem> elements;
  final List<String> pool; // wave monsters
  final String miniBoss, boss;
  final List<DungeonTier> tiers;
  final double stones; // Tier I base: ~15 min of T2 map income (360 kills/h × 5 stones)
  final List<String> ores; // Copper / Iron Ore 20-40
  final int oreMin, oreMax, crystalMin, crystalMax, refiningMin, refiningMax;
  final int gearTier;
  const DungeonDef({required this.id, required this.name, required this.bg, required this.island, required this.n, required this.region,
      required this.unlockRealm, required this.elements, required this.pool, required this.miniBoss, required this.boss, required this.tiers,
      required this.stones, required this.ores, required this.oreMin, required this.oreMax, required this.crystalMin, required this.crystalMax,
      required this.refiningMin, required this.refiningMax, required this.gearTier});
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

const dungeons = <DungeonDef>[d1];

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
  final String id, name, effect, bonus;
  final double atk, def, spd; // monster multipliers
  final int extraMonsters;
  final double materials, stones, cores; // reward bonuses
  final int bossRolls;
  const DungeonModifier(this.id, this.name, this.effect, this.bonus,
      {this.atk = 1, this.def = 1, this.spd = 1, this.extraMonsters = 0, this.materials = 1, this.stones = 1, this.cores = 1, this.bossRolls = 0});
}

const dungeonModifiers = <DungeonModifier>[
  DungeonModifier('surge', 'Elemental Surge', 'Monsters of that element +30% ATK', '+20% materials', atk: 1.3, materials: 1.2),
  DungeonModifier('iron_wall', 'Iron Wall', 'All monsters +50% DEF', '+20% stones', def: 1.5, stones: 1.2),
  DungeonModifier('swarm_tide', 'Swarm Tide', '+2 monsters per wave', '+25% Beast Cores', extraMonsters: 2, cores: 1.25),
  DungeonModifier('frenzy', 'Frenzy', 'Monsters +30% SPD', '+1 extra boss loot roll', spd: 1.3, bossRolls: 1),
  DungeonModifier('barren_qi', 'Barren Qi', 'Your Qi regen halved during the run', '+20% Manual Fragments / eggs'),
  DungeonModifier('calm', 'Calm', '—', '—'),
];
