// Game data for the M0 prototype. Every number here comes from the design docs
// (03-Economy, content/01-Realms, 02-Body, 03-Combat-Maps, 05-Equipment, 06-Techniques)
// and is kept in one place so tuning never touches the simulation code.
// Pure Dart: no Flutter imports.

import 'dart:math' as math;

// ------------------------------------------------------------------ realms (Qi track)
class RealmDef {
  final String id, name, hanzi;
  final double base; // BASE[R]: Qi work of level 1
  final double rate; // REALM_RATE[R]
  final double atkMult; // cumulative ATK multiplier on entering the realm
  final double? gateChance; // success roll to break INTO this realm (null = no roll)
  final String? gatePill; // item id needed to break INTO this realm
  const RealmDef(this.id, this.name, this.hanzi, this.base, this.rate, this.atkMult, {this.gateChance, this.gatePill});
}

const realms = <RealmDef>[
  RealmDef('MO', 'Meridian Opening', '开脉', 15, 0.6, 1.0),
  RealmDef('QC', 'Qi Condensation', '凝气', 50, 1, 1.35),
  RealmDef('QS', 'Qi Sea', '气海', 250, 2, 1.85),
  RealmDef('FE', 'Foundation Establishment', '筑基', 12000, 5, 2.5, gateChance: 0.80, gatePill: 'foundation_pill'),
  RealmDef('GC', 'Golden Core', '金丹', 400000, 25, 6.25, gateChance: 0.65, gatePill: 'golden_core_pill'),
];

/// Highest realm index playable in M0 (FE). Breaking into GC needs the M1 tribulation.
const m0MaxRealm = 3;

double qiWork(int r, int level) {
  final b = realms[r].base;
  if (level >= 9) return 3 * b * math.pow(1.15, 7);
  return b * math.pow(1.15, level - 1);
}

double qiCap(int r, int level) {
  if (level >= 9) return 1.6 * qiCap(r, 8);
  return 0.76 * qiWork(r, level);
}

double qiStartMax(int r) => qiCap(r, 1) / 1.15;

double qiRate(int r, int level) => realms[r].rate * math.pow(1.10, level - 1);

String stageName(int level) => level <= 3 ? 'Early' : level <= 6 ? 'Middle' : level <= 8 ? 'Late' : 'Peak';

// ------------------------------------------------------------------ body (HP track)
class BodyStageDef {
  final String id, name;
  final double base; // BODY_BASE (Tempering work of layer 1)
  final double defMult; // applied when the stage is COMPLETED
  final Map<String, int> materials; // to break out of this stage into the next
  const BodyStageDef(this.id, this.name, this.base, this.defMult, this.materials);
}

const bodyStages = <BodyStageDef>[
  BodyStageDef('copper', 'Copper Skin', 400, 1.4, {'copper_ore': 20, 'viper_blood': 3}),
  BodyStageDef('iron', 'Iron Bone', 12500, 1.4, {'iron_ore': 40, 'flame_ape_blood': 3}),
];

const mortalBodyHp = 100.0;
const mortalTemper = 1.0;
const baseDef = 2.0;

double hpWork(int s, int layer) {
  final b = bodyStages[s].base;
  if (layer >= 9) return 3 * b * math.pow(1.15, 7);
  return b * math.pow(1.15, layer - 1);
}

double hpCap(int s, int layer) {
  if (layer >= 9) return 1.6 * hpCap(s, 8);
  return 0.76 * hpWork(s, layer);
}

double hpStartMax(int s) => hpCap(s, 1) / 1.15;

double temperRate(int s, int layer) => 1.0 * math.pow(4, s) * math.pow(1.10, layer - 1);

// ------------------------------------------------------------------ vessel & injuries
// Vessel Model v2 (design/screens/VESSEL-V2.md): Max has no cap; qiCap/hpCap are only the cost scale.
const levelSpend = 0.8; // levels 1->8 cost 80% of the cost scale
const growthEfficiency = 0.25; // at a full pool, 4 points of rate -> +1 max
const baseRegen = 0.10; // other activities refill at 10% of the rate
const injuryStackSeconds = 300.0;
const insightBonus = 0.05;
/// Tap to cultivate (Vessel v2): one tap = one second of the current rate, at most one tap per 0.1 s.
const tapSeconds = 1.0, tapMinInterval = 0.1;

// ------------------------------------------------------------------ cultivation grounds
class GroundDef {
  final String id, name, kind; // kind: meditate | train
  final double mult;
  final int minRealm;
  final String? image;
  const GroundDef(this.id, this.name, this.kind, this.mult, this.minRealm, this.image);
}

const grounds = <GroundDef>[
  GroundDef('humble_hut', 'Humble Hut', 'meditate', 1.0, 0, 'ground_humble_hut'),
  GroundDef('village_courtyard', 'Village Courtyard', 'train', 1.0, 1, 'ground_village_courtyard'),
  GroundDef('bamboo_hermitage', 'Bamboo Grove Hermitage', 'meditate', 1.10, 0, 'ground_bamboo_hermitage'),
];

GroundDef groundById(String id) => grounds.firstWhere((g) => g.id == id);

// ------------------------------------------------------------------ elements (Wu Xing)
enum Elem { none, metal, wood, water, fire, earth }

/// Overcoming cycle: Wood > Earth > Water > Fire > Metal > Wood.
double elementMod(Elem attacker, Elem target) {
  if (attacker == Elem.none || target == Elem.none) return 1.0;
  const beats = {
    Elem.wood: Elem.earth, Elem.earth: Elem.water, Elem.water: Elem.fire,
    Elem.fire: Elem.metal, Elem.metal: Elem.wood,
  };
  if (beats[attacker] == target) return 1.25;
  if (beats[target] == attacker) return 0.80;
  return 1.0;
}

// ------------------------------------------------------------------ monsters & map 1
class Archetype {
  final double hp, atk, def, spd;
  const Archetype(this.hp, this.atk, this.def, this.spd);
}

const archetypes = <String, Archetype>{
  'Swift': Archetype(0.8, 0.9, 0.8, 1.3),
  'Brute': Archetype(1.3, 1.2, 1.0, 0.8),
  'Swarm': Archetype(1.1, 1.0, 0.9, 1.0),
  'Caster': Archetype(0.9, 1.3, 0.8, 0.95),
  'Tank': Archetype(1.7, 0.8, 1.6, 0.75),
  'Boss': Archetype(8, 1.1, 1.2, 1.1),
};

class MonsterDef {
  final String id, name, sprite, archetype;
  final Elem element;
  final double height; // on-stage height (px at 390-wide stage)
  final bool standIn; // art not generated yet
  const MonsterDef(this.id, this.name, this.sprite, this.archetype, this.element, this.height, {this.standIn = false});
}

const monsters = <String, MonsterDef>{
  'bamboo_snake': MonsterDef('bamboo_snake', 'Green Bamboo Snake', 'mon_bamboo_snake', 'Swift', Elem.wood, 95),
  'wild_boar': MonsterDef('wild_boar', 'Wild Boar', 'mon_wild_boar', 'Brute', Elem.earth, 120),
  'bamboo_rats': MonsterDef('bamboo_rats', 'Bamboo Rat Swarm', 'mon_bamboo_rats', 'Swarm', Elem.wood, 90),
  'mist_fox': MonsterDef('mist_fox', 'Mist Fox', 'mon_mist_fox', 'Swift', Elem.water, 95),
  'venom_viper': MonsterDef('venom_viper', 'Venom Viper', 'mon_bamboo_snake', 'Caster', Elem.wood, 100, standIn: true),
  'shell_tortoise': MonsterDef('shell_tortoise', 'Stone-Shell Tortoise', 'mon_standin_tank', 'Tank', Elem.earth, 110, standIn: true),
  'viper_king': MonsterDef('viper_king', 'Bamboo Viper King', 'mon_viper_king', 'Boss', Elem.wood, 190),
};

class ZoneDef {
  final String name, glyph;
  final List<String> roster;
  final double mult; // stat multiplier over the map's T1 base
  final double stones; // stones multiplier
  const ZoneDef(this.name, this.glyph, this.roster, this.mult, this.stones);
}

class MapDef {
  final String id, name, bg;
  final Elem element;
  final double baseHp, baseAtk, baseDef, baseSpd;
  final double stonesPerKill;
  final List<ZoneDef> zones;
  final String boss;
  final Map<String, double> materials; // material item -> weight
  final Map<String, double> bossSig; // signature drop -> chance
  final String unlockGround;
  const MapDef({required this.id, required this.name, required this.bg, required this.element, required this.baseHp,
      required this.baseAtk, required this.baseDef, required this.baseSpd, required this.stonesPerKill, required this.zones,
      required this.boss, required this.materials, required this.bossSig, required this.unlockGround});
}

// Tuned so a player at the intended realm clears a zone fight in ~3-5 s (03-Combat-Maps A11):
// zone 1 ~MO 5, zone 2 ~QC 1, zone 3 ~QC 5, boss ~QC 8 with a Copper Skin body.
const map1 = MapDef(
  id: 'map01', name: 'Misty Bamboo Grove', bg: 'bg_map01', element: Elem.wood,
  baseHp: 40, baseAtk: 4.5, baseDef: 4, baseSpd: 100, stonesPerKill: 0.5,
  zones: [
    ZoneDef('Bamboo Edge', '一', ['bamboo_snake', 'wild_boar'], 1.0, 1.0),
    ZoneDef('Deep Thicket', '二', ['bamboo_rats', 'mist_fox'], 2.2, 1.25),
    ZoneDef('Viper Hollow', '三', ['venom_viper', 'shell_tortoise'], 4.0, 1.5),
  ],
  boss: 'viper_king',
  materials: {'spirit_grass': 1, 'spirit_wood': 1, 'copper_ore': 1.2},
  bossSig: {'viper_fang': 0.6, 'viper_blood': 0.3},
  unlockGround: 'bamboo_hermitage',
);

const winsToClear = 20;
/// Viper King poison (every 3rd hit): milder than the generic A6 Poison so the boss stays ~60-70% at QC 8-9.
const bossPoisonPct = 0.006, bossPoisonMaxStacks = 3, bossPoisonSeconds = 6.0;
const bossRespawnSeconds = 600.0;
const bossEnrageSeconds = 60.0, bossTimeoutSeconds = 120.0;
const respawnDelay = 1.0;
const combatTick = 0.1;
const gaugeFull = 1000.0;

// ------------------------------------------------------------------ items
enum ItemKind { sword, robe, bracers, boots, material, pill }

enum Rarity { mortal, spirit, earth, heaven, immortal }

const rarityNames = ['Mortal', 'Spirit', 'Earth', 'Heaven', 'Immortal'];

class ItemDef {
  final String id, name, icon;
  final ItemKind kind;
  final String? swordType; // jian | saber
  const ItemDef(this.id, this.name, this.icon, this.kind, {this.swordType});
}

const items = <String, ItemDef>{
  'iron_jian': ItemDef('iron_jian', 'Iron Jian', 'item_jian_t1', ItemKind.sword, swordType: 'jian'),
  'bamboo_saber': ItemDef('bamboo_saber', 'Bamboo-Cutter Saber', 'item_saber_t1', ItemKind.sword, swordType: 'saber'),
  'hemp_robe': ItemDef('hemp_robe', 'Hemp Robe', 'item_robe_t1', ItemKind.robe),
  'leather_bracers': ItemDef('leather_bracers', 'Leather Bracers', 'item_bracers_t1', ItemKind.bracers),
  'cloth_boots': ItemDef('cloth_boots', 'Cloth Boots', 'item_boots_t1', ItemKind.boots),
  'beast_core_t1': ItemDef('beast_core_t1', 'Beast Core (T1)', 'item_beast_core', ItemKind.material),
  'spirit_grass': ItemDef('spirit_grass', 'Spirit Grass', 'item_spirit_grass', ItemKind.material),
  'spirit_wood': ItemDef('spirit_wood', 'Spirit Wood', 'item_spirit_wood', ItemKind.material),
  'copper_ore': ItemDef('copper_ore', 'Copper Ore', 'item_copper_ore', ItemKind.material),
  'viper_fang': ItemDef('viper_fang', 'Viper Fang', 'item_viper_fang', ItemKind.material),
  'viper_blood': ItemDef('viper_blood', 'Viper Blood', 'item_viper_blood', ItemKind.material),
  'iron_ore': ItemDef('iron_ore', 'Iron Ore', 'item_copper_ore', ItemKind.material),
  'flame_ape_blood': ItemDef('flame_ape_blood', 'Flame Ape Blood', 'item_viper_blood', ItemKind.material),
  'foundation_pill': ItemDef('foundation_pill', 'Foundation Pill', 'item_foundation_pill', ItemKind.pill),
  'mending_pill': ItemDef('mending_pill', 'Meridian Mending Pill', 'item_mending_pill', ItemKind.pill),
};

const gearSlots = [ItemKind.sword, ItemKind.robe, ItemKind.bracers, ItemKind.boots];
const gearKindNames = {ItemKind.sword: 'Sword', ItemKind.robe: 'Robe', ItemKind.bracers: 'Bracers', ItemKind.boots: 'Boots'};

/// Main-stat ranges per rarity for T1 gear (05-Equipment; armour values tuned for T1 here).
const swordDamage = [[1.05, 1.15], [1.15, 1.30], [1.30, 1.50], [1.50, 1.80], [1.80, 2.50]];
const robeHp = [[20.0, 30.0], [30.0, 45.0], [45.0, 65.0], [65.0, 90.0], [90.0, 130.0]];
const robeDef = [[1.0, 2.0], [2.0, 3.0], [3.0, 4.5], [4.5, 6.0], [6.0, 8.0]];
const bracerAtk = [[2.0, 4.0], [4.0, 6.0], [6.0, 9.0], [9.0, 13.0], [13.0, 18.0]];
const bracerCrit = [[0.01, 0.02], [0.02, 0.03], [0.03, 0.04], [0.04, 0.05], [0.05, 0.06]];
const bootSpd = [[3.0, 6.0], [6.0, 10.0], [10.0, 15.0], [15.0, 20.0], [20.0, 26.0]];
const bootDodge = [[0.01, 0.01], [0.01, 0.02], [0.02, 0.03], [0.03, 0.04], [0.04, 0.05]];

/// Gear rarity weights for normal map drops (T1) and for bosses.
const dropRarityWeights = [70.0, 25.0, 5.0, 0.0, 0.0];
const bossRarityWeights = [20.0, 50.0, 25.0, 5.0, 0.0];
const salvageStones = [2.0, 5.0, 12.0, 30.0, 80.0];

const dropBeastCore = 0.20, dropGear = 0.05, dropMaterial = 0.15;
const offlineCombatEfficiency = 0.8;
const offlineCapSeconds = 8 * 3600.0;
const bagSize = 100;

// ------------------------------------------------------------------ combat arts
class ArtDef {
  final String id, name, icon;
  final Elem element;
  final double mult, qiCost, cooldown;
  final double rootChance;
  const ArtDef(this.id, this.name, this.icon, this.element, this.mult, this.qiCost, this.cooldown, {this.rootChance = 0});
}

const arts = <String, ArtDef>{
  'vine_bind': ArtDef('vine_bind', 'Vine Bind', 'art_vine_bind', Elem.wood, 1.0, 0.03, 6, rootChance: 0.25),
  'flying_sword': ArtDef('flying_sword', 'Flying Sword', 'art_flying_sword', Elem.metal, 1.5, 0.03, 4),
};

/// Combat-art slots open at: slot 1 from the start, slot 2 at FE 1, slot 3 at SF 1 (00-Registry).
const artSlotRealm = [0, 3, 6];

// ------------------------------------------------------------------ player base stats
const playerBaseAtk = 10.0;
const playerBaseSpd = 100.0;
const playerBaseCrit = 0.05, playerCritDmg = 1.5;
const retreatDefault = 0.30, resumeDefault = 1.0;
