// Monsters, archetypes and map 1 (03-Combat-Maps, content/03-Combat-Maps).
part of '../data.dart';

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
