// Monsters of maps 1-8 and D1, archetypes and boss mechanics
// (content/03-Combat-Maps Part B, content/04-Dungeons D1, 04-Content archetypes).
// `sprite` is the row id in art/character_manifest.csv; the asset pipeline writes it to
// assets/m1/chars/<sprite>.webp.
part of '../data.dart';

class Archetype {
  final double hp, atk, def, spd;
  const Archetype(this.hp, this.atk, this.def, this.spd);
}

/// Stat multipliers per archetype (04-Content; Boss and Mini-boss are the boss stat profiles).
const archetypes = <String, Archetype>{
  'Swift': Archetype(0.8, 0.9, 0.8, 1.3),
  'Brute': Archetype(1.3, 1.2, 1.0, 0.8),
  'Swarm': Archetype(1.1, 1.0, 0.9, 1.0),
  'Caster': Archetype(0.9, 1.3, 0.8, 0.95),
  'Tank': Archetype(1.7, 0.8, 1.6, 0.75),
  'Boss': Archetype(8, 1.1, 1.2, 1.1),
  'Mini-boss': Archetype(4, 1.05, 1.1, 1.0),
};

/// On-stage height in px at the 390-wide stage: half the 2x sprite height that
/// tool/build_assets.py uses per archetype (HEIGHT table).
/// The archetypes as shown on cards (MonsterDef.archetypeLabel).
const archetypeNames = TrMap('archetype', {'Swift': 'Swift', 'Brute': 'Brute', 'Swarm': 'Swarm', 'Caster': 'Caster', 'Tank': 'Tank', 'Boss': 'Boss', 'Mini-boss': 'Mini-boss'});

const archetypeHeight = <String, double>{
  'Swift': 95, 'Brute': 120, 'Swarm': 90, 'Caster': 100, 'Tank': 110, 'Boss': 190, 'Mini-boss': 150,
};

/// Boss mechanics (03-Combat-Maps Part B). Percent-of-Max-HP damage over time from bosses is kept
/// milder than the generic A6 values (as M0 did for the Viper King's poison), so a boss is beatable
/// at its intended realm; the per-boss `atkScale` sets the ~60% win rate (A12).
class BossMech {
  final int poisonEveryHits; // Viper King: Poison on every 3rd hit
  final double dotPct, dotSeconds; // the boss's Poison/Burn: % of your Max HP per second per stack
  final int dotMaxStacks;
  final double specialEvery, specialMult; // timed special attack (s, × ATK)
  final String? specialNameEn, specialStatus; // status: slow | stun | bleed
  final bool openingArmorBreak; // Zhao: Armor Break on the opening strike
  final double dodge; // Thunder Hawk: 30% Dodge
  final double p2ShieldPct, p2SpdMult, p2DefMult;
  final bool p2Enrage, p2BurnOnHit, p2Submerge, p2LifeDrain;
  final double p2StormPct, p2StormSeconds; // Thunder Hawk Lightning Storm (% Max HP per s)
  final double channelSeconds, channelMult, channelEvery; // Frost Qilin Absolute Zero
  final String? p2Adds; // Zhao: calls Bandit Guards
  final int p2AddsCount;
  final double addsDr; // damage reduction while the adds stand
  final String? summon; // Fallen Elder: Skeleton Disciples
  final int summonCount;
  final double summonEvery;
  final double auraEvery; // Toad: Poison aura stacks every 2 s
  final int chillFreezeAt; // Frost Qilin: Chill stacks, Freeze at 3
  final double burstAt; // Toad: bursts at 25% HP for big Poison
  final int burstStacks;
  final double shieldStartPct; // Overseer Golem: Shield 20% HP
  final double shieldPierce; // Crystal Vein Wyrm: Armor Pierce bonus vs its shield
  final double atkScale; // calibrated ATK factor (60% win at the intended realm)
  // ---- M2 bosses (maps 9-17, D2, D3; content/maps_m2.dart, monsters_m2.dart)
  final double burrowEvery, burrowSeconds; // Sand Wyrm: burrows (untargetable) every 15 s for 3 s
  final String? emergeStatus; // what surfacing applies (null = Freeze, the Lake Serpent's)
  final double p2Dodge; // Sand Wyrm's sandstorm: +Dodge vs you in phase 2
  final double reviveAt; // Corpse King: revives once at this share of Max HP
  final bool summonP2Only; // summons start in phase 2 (Corpse King, Ape Sovereign)
  final double startAddsPct; // Kraken: tentacles standing from the start, each this share of Max HP
  final int startAddsCount;
  final double addsDrEach; // damage reduction per add still standing (Kraken: 25% each)
  final double p2FlySeconds; // Golden Roc: in phase 2 only combat arts can hit it for 5 s
  final double shieldEvery, shieldEveryPct; // Salamander Lord: Molten Shell every 20 s
  final String auraStatus; // the aura's stacks: poison (Toad) | burn (Salamander Lord)
  final double stackEvery, stackAtk; // Ape Sovereign: Chest Beat, +ATK per stack
  final int stackMax;
  final bool stacksClearOnSummonsDown; // killing the summons removes the stacks
  final double defScale; // Void Golem: very high DEF
  final double p2SplitHp; // Void Golem: splits; the second golem is this share of Max HP and strikes too
  final double specialHeal; // Leviathan: Devour heals this share of Max HP
  final double pulseEvery, pulseMult; // Leviathan Starfall / the Shade's Sword Domain: a periodic hit
  final String? pulseStatus;
  final bool pulseP2Only;
  final double p2PetSwallow; // Leviathan: swallows your pet for 6 s
  final double healCut; // Demon General's Demonic Aura: −20% your healing
  final double p2AtkGrowEvery, p2AtkGrowPct; // Demon General's Blood Pact
  final double summonAtkEach; // Beast Mother's Maternal Fury (phase 2): +ATK per summon alive
  final double copyArtAt; // Sword Saint's Shade: copies your highest-damage art once, at this second
  // ---- D4 Herb King, D5 Void Weaver (04-Dungeons)
  final double flowerEvery, flowerHp, flowerHeal; // Herb King: a flower every 10 s (this share of Max HP); heals 3%/s while one lives
  final int flowerMax;
  final int p2PoisonStacks; // Herb King's Spore Cloud (phase 2): Poison ×3, topped up every [p2PoisonEvery] s, −[p2HealCut] your healing
  final double p2PoisonEvery, p2HealCut;
  final bool teleport; // Void Weaver: the burrow fields are a blink (untargetable, no status on landing)
  final double swapBuffsAt; // Void Weaver: swaps your buffs for debuffs once, at this second
  final int p2Images; // Void Weaver (phase 2): splits into images; only the real one takes damage
  final double imageSeek; // ...until auto-targeting finds it, this long after each split or blink
  const BossMech({
    this.poisonEveryHits = 0, this.dotPct = 0, this.dotSeconds = 0, this.dotMaxStacks = 0,
    this.specialEvery = 0, this.specialMult = 0, String? specialName, this.specialStatus,
    this.openingArmorBreak = false, this.dodge = 0,
    this.p2ShieldPct = 0, this.p2SpdMult = 1, this.p2DefMult = 1,
    this.p2Enrage = false, this.p2BurnOnHit = false, this.p2Submerge = false, this.p2LifeDrain = false,
    this.p2StormPct = 0, this.p2StormSeconds = 0,
    this.channelSeconds = 0, this.channelMult = 0, this.channelEvery = 0,
    this.p2Adds, this.p2AddsCount = 0, this.addsDr = 0,
    this.summon, this.summonCount = 0, this.summonEvery = 0,
    this.auraEvery = 0, this.chillFreezeAt = 0, this.burstAt = 0, this.burstStacks = 0,
    this.shieldStartPct = 0, this.shieldPierce = 0, this.atkScale = 1,
    this.burrowEvery = 0, this.burrowSeconds = 0, this.emergeStatus, this.p2Dodge = 0, this.reviveAt = 0, this.summonP2Only = false,
    this.startAddsPct = 0, this.startAddsCount = 0, this.addsDrEach = 0, this.p2FlySeconds = 0, this.shieldEvery = 0,
    this.shieldEveryPct = 0, this.auraStatus = 'poison', this.stackEvery = 0, this.stackAtk = 0, this.stackMax = 0,
    this.stacksClearOnSummonsDown = false, this.defScale = 1, this.p2SplitHp = 0, this.specialHeal = 0, this.pulseEvery = 0,
    this.pulseMult = 0, this.pulseStatus, this.pulseP2Only = false, this.p2PetSwallow = 0, this.healCut = 0, this.p2AtkGrowEvery = 0,
    this.p2AtkGrowPct = 0, this.summonAtkEach = 0, this.copyArtAt = 0,
    this.flowerEvery = 0, this.flowerHp = 0, this.flowerHeal = 0, this.flowerMax = 0, this.p2PoisonStacks = 0, this.p2PoisonEvery = 0,
    this.p2HealCut = 0, this.teleport = false, this.swapBuffsAt = 0, this.p2Images = 0, this.imageSeek = 0,
  }) : specialNameEn = specialName;
  /// The timed special's name as shown (bosses have no mech id; the English name is the key).
  String? get specialName => specialNameEn == null ? null : ContentText.t('mech.$specialNameEn', specialNameEn!);
}

class MonsterDef {
  final String id, nameEn, sprite, archetype; // archetype = the type shown on cards (Swift, Brute...); English, read by logic
  final Elem element;
  final String rank; // normal | miniboss | boss
  final BossMech? mech;
  final bool standIn; // M0 only: art not generated yet
  const MonsterDef(this.id, this.nameEn, this.sprite, this.archetype, this.element, {this.rank = 'normal', this.mech, this.standIn = false});
  String get name => ContentText.t('monster.$id.name', nameEn);
  /// The archetype as shown on cards (Swift, Brute...).
  String get archetypeLabel => archetypeNames[archetype] ?? archetype;
  bool get isBoss => rank == 'boss';
  /// The stat profile: bosses use Boss, mini-bosses Mini-boss, others their archetype.
  String get statArchetype => rank == 'boss' ? 'Boss' : rank == 'miniboss' ? 'Mini-boss' : archetype;
  double get height => archetypeHeight[statArchetype] ?? 100;
}

const monsters = <String, MonsterDef>{
  // 1 Misty Bamboo Grove
  'bamboo_snake': MonsterDef('bamboo_snake', 'Green Bamboo Snake', 'B1', 'Swift', Elem.wood),
  'wild_boar': MonsterDef('wild_boar', 'Wild Boar', 'm01_boar', 'Brute', Elem.earth),
  'bamboo_rats': MonsterDef('bamboo_rats', 'Bamboo Rat Swarm', 'm01_rats', 'Swarm', Elem.wood),
  'mist_fox': MonsterDef('mist_fox', 'Mist Fox', 'm01_mistfox', 'Swift', Elem.water),
  'venom_viper': MonsterDef('venom_viper', 'Venom Viper', 'm01_venomviper', 'Caster', Elem.wood),
  'shell_tortoise': MonsterDef('shell_tortoise', 'Stone-Shell Tortoise', 'm01_tortoise', 'Tank', Elem.earth),
  'viper_king': MonsterDef('viper_king', 'Bamboo Viper King', 'B4', 'Swift', Elem.wood, rank: 'boss',
      mech: BossMech(poisonEveryHits: 3, dotPct: 0.006, dotSeconds: 6, dotMaxStacks: 3, p2ShieldPct: 0.15, p2SpdMult: 1.3, atkScale: 0.558)),
  // 2 Bandit Pass
  'bandit_thug': MonsterDef('bandit_thug', 'Bandit Thug', 'm02_thug', 'Brute', Elem.metal),
  'rogue_archer': MonsterDef('rogue_archer', 'Rogue Archer', 'm02_archer', 'Swift', Elem.metal),
  'bandit_swordsman': MonsterDef('bandit_swordsman', 'Bandit Swordsman', 'm02_swordsman', 'Brute', Elem.metal),
  'hedge_cultivator': MonsterDef('hedge_cultivator', 'Hedge Cultivator', 'm02_hedge', 'Caster', Elem.fire),
  'bandit_guard': MonsterDef('bandit_guard', 'Bandit Guard', 'm02_guard', 'Tank', Elem.metal),
  'bandit_rabble': MonsterDef('bandit_rabble', 'Bandit Rabble', 'm02_rabble', 'Swarm', Elem.metal),
  'chief_zhao': MonsterDef('chief_zhao', 'Bandit Chief Zhao', 'm02_zhao', 'Brute', Elem.metal, rank: 'boss',
      mech: BossMech(openingArmorBreak: true, p2Adds: 'bandit_guard', p2AddsCount: 2, addsDr: 0.5, atkScale: 1.194)),
  // 3 Moonlit Lake
  'lake_frog': MonsterDef('lake_frog', 'Lake Frog', 'm03_frogs', 'Swarm', Elem.water),
  'silver_heron': MonsterDef('silver_heron', 'Silver Heron', 'm03_heron', 'Swift', Elem.metal),
  'water_wraith': MonsterDef('water_wraith', 'Water Wraith', 'm03_wraith', 'Caster', Elem.water),
  'shell_crab': MonsterDef('shell_crab', 'Shell Crab', 'B3', 'Tank', Elem.water),
  'fang_eel': MonsterDef('fang_eel', 'Fang Eel', 'm03_eel', 'Swift', Elem.water),
  'drowned_cultivator': MonsterDef('drowned_cultivator', 'Drowned Cultivator', 'm03_drowned', 'Caster', Elem.water),
  'lake_serpent': MonsterDef('lake_serpent', 'Lake Serpent', 'm03_serpent', 'Caster', Elem.water, rank: 'boss',
      mech: BossMech(specialEvery: 10, specialMult: 2.0, specialName: 'Tidal Wave', specialStatus: 'slow', p2Submerge: true, atkScale: 1.144)),
  // 4 Ember Hills
  'ember_wolf': MonsterDef('ember_wolf', 'Ember Wolf', 'B2', 'Swift', Elem.fire),
  'charcoal_golem': MonsterDef('charcoal_golem', 'Charcoal Golem', 'm04_charcoal', 'Tank', Elem.earth),
  'fire_imps': MonsterDef('fire_imps', 'Fire Imp Swarm', 'm04_imps', 'Swarm', Elem.fire),
  'flame_shaman': MonsterDef('flame_shaman', 'Flame Shaman', 'm04_shaman', 'Caster', Elem.fire),
  'red_ape': MonsterDef('red_ape', 'Red Ape', 'm04_redape', 'Brute', Elem.fire),
  'magma_toad': MonsterDef('magma_toad', 'Magma Toad', 'm04_magmatoad', 'Tank', Elem.fire),
  'flame_ape': MonsterDef('flame_ape', 'Flame Ape', 'm04_flameape', 'Brute', Elem.fire, rank: 'boss',
      mech: BossMech(specialEvery: 12, specialMult: 2.5, specialName: 'Ground Slam', specialStatus: 'stun', p2Enrage: true, p2BurnOnHit: true,
          dotPct: 0.005, dotSeconds: 4, dotMaxStacks: 3, atkScale: 0.607)),
  // 5 Old Sect Ruins
  'stone_guardian': MonsterDef('stone_guardian', 'Stone Guardian', 'm05_guardian', 'Tank', Elem.earth),
  'ruin_crow': MonsterDef('ruin_crow', 'Ruin Crow', 'm05_crow', 'Swift', Elem.metal),
  'ink_spirit': MonsterDef('ink_spirit', 'Ink Spirit', 'm05_ink', 'Caster', Elem.water),
  'skeleton_disciple': MonsterDef('skeleton_disciple', 'Skeleton Disciple', 'm05_skeletons', 'Swarm', Elem.earth),
  'puppet_sentinel': MonsterDef('puppet_sentinel', 'Puppet Sentinel', 'm05_puppet', 'Tank', Elem.metal),
  'grave_cultivator': MonsterDef('grave_cultivator', 'Grave Cultivator', 'm05_grave', 'Caster', Elem.earth),
  'fallen_elder': MonsterDef('fallen_elder', 'Fallen Elder', 'm05_elder', 'Caster', Elem.earth, rank: 'boss',
      mech: BossMech(summon: 'skeleton_disciple', summonCount: 3, summonEvery: 15, p2LifeDrain: true, atkScale: 0.773)),
  // 6 Thunder Peak
  'thunder_goat': MonsterDef('thunder_goat', 'Thunder Goat', 'm06_goat', 'Brute', Elem.metal),
  'static_wisp': MonsterDef('static_wisp', 'Static Wisp', 'm06_wisp', 'Caster', Elem.metal),
  'hawk_fledglings': MonsterDef('hawk_fledglings', 'Hawk Fledgling Flock', 'm06_fledglings', 'Swarm', Elem.metal),
  'storm_mantis': MonsterDef('storm_mantis', 'Storm Mantis', 'm06_mantis', 'Swift', Elem.metal),
  'iron_thunderbird': MonsterDef('iron_thunderbird', 'Iron Thunderbird', 'm06_thunderbird', 'Swift', Elem.metal),
  'bronze_sentinel': MonsterDef('bronze_sentinel', 'Bronze Sentinel', 'm06_bronze', 'Tank', Elem.metal),
  'thunder_hawk': MonsterDef('thunder_hawk', 'Thunder Hawk', 'm06_hawk', 'Swift', Elem.metal, rank: 'boss',
      mech: BossMech(dodge: 0.30, specialEvery: 8, specialMult: 1.8, specialName: 'Dive', specialStatus: 'bleed', p2StormPct: 0.05, p2StormSeconds: 6, atkScale: 0.616)),
  // 7 Poison Marsh
  'swamp_leeches': MonsterDef('swamp_leeches', 'Swamp Leech Swarm', 'm07_leeches', 'Swarm', Elem.wood),
  'bog_lizard': MonsterDef('bog_lizard', 'Bog Lizard', 'm07_lizard', 'Swift', Elem.water),
  'spore_shaman': MonsterDef('spore_shaman', 'Spore Shaman', 'm07_spore', 'Caster', Elem.wood),
  'mud_golem': MonsterDef('mud_golem', 'Mud Golem', 'm07_mud', 'Tank', Elem.earth),
  'venom_frog': MonsterDef('venom_frog', 'Venom Frog', 'm07_venomfrog', 'Caster', Elem.wood),
  'marsh_troll': MonsterDef('marsh_troll', 'Marsh Troll', 'm07_troll', 'Brute', Elem.wood),
  'thousand_year_toad': MonsterDef('thousand_year_toad', 'Thousand-Year Toad', 'm07_toad', 'Tank', Elem.wood, rank: 'boss',
      mech: BossMech(auraEvery: 2, dotPct: 0.003, dotSeconds: 6, dotMaxStacks: 5, specialEvery: 10, specialMult: 1.2, specialName: 'Tongue Lash',
          specialStatus: 'stun', p2DefMult: 1.5, burstAt: 0.25, burstStacks: 5, atkScale: 0.731)),
  // 8 Frozen Abyss
  'frost_wolf': MonsterDef('frost_wolf', 'Frost Wolf', 'm08_frostwolf', 'Swift', Elem.water),
  'ice_golem': MonsterDef('ice_golem', 'Ice Golem', 'm08_icegolem', 'Tank', Elem.water),
  'snow_wraith': MonsterDef('snow_wraith', 'Snow Wraith', 'm08_snowwraith', 'Caster', Elem.water),
  'icicle_bats': MonsterDef('icicle_bats', 'Icicle Bats', 'm08_bats', 'Swarm', Elem.water),
  'glacier_bear': MonsterDef('glacier_bear', 'Glacier Bear', 'm08_bear', 'Brute', Elem.water),
  'frost_witch': MonsterDef('frost_witch', 'Frost Witch', 'm08_witch', 'Caster', Elem.water),
  'frost_qilin': MonsterDef('frost_qilin', 'Frost Qilin', 'm08_qilin', 'Caster', Elem.water, rank: 'boss',
      mech: BossMech(chillFreezeAt: 3, channelSeconds: 5, channelMult: 4.0, channelEvery: 20, atkScale: 0.567)),
  // D1 Spirit Vein Cave
  'ore_sprite': MonsterDef('ore_sprite', 'Ore Sprite', 'd1_oresprites', 'Swarm', Elem.earth),
  'crystal_bat': MonsterDef('crystal_bat', 'Crystal Bat', 'd1_crystalbat', 'Swift', Elem.metal),
  'vein_golem': MonsterDef('vein_golem', 'Vein Golem', 'd1_veingolem', 'Tank', Elem.earth),
  'miners_ghost': MonsterDef('miners_ghost', "Miner's Ghost", 'd1_minerghost', 'Caster', Elem.water),
  'overseer_golem': MonsterDef('overseer_golem', 'Overseer Golem', 'd1_overseer', 'Tank', Elem.earth, rank: 'miniboss',
      mech: BossMech(shieldStartPct: 0.20)),
  'crystal_vein_wyrm': MonsterDef('crystal_vein_wyrm', 'Crystal Vein Wyrm', 'd1_wyrm', 'Brute', Elem.earth, rank: 'boss',
      mech: BossMech(specialEvery: 8, specialMult: 2.0, specialName: 'Crystal Spikes', specialStatus: 'bleed', p2ShieldPct: 0.30, shieldPierce: 0.5, atkScale: 0.8)),
  ...monstersM2, // maps 9-17, D2, D3 (content/monsters_m2.dart)
};

/// Boss moves the sim names itself (sim/combat.dart `bossSkill` / `bossChannel` events), besides the
/// mechs' own special names; the app shows them through [bossSkillLabel].
const fixedBossSkills = ['Revive', 'Stacks broken', 'Summon', 'Emerge', 'Absolute Zero', 'Burrow', 'Molten Shell', 'Chest Beat',
  'Blood Pact', 'Mirrored Art', 'Burst', 'Sword Domain', 'Starfall', 'Bloom', 'Spore Cloud', 'Teleport', 'Void Swap', 'Mirror Images'];

/// A boss move's name as shown (key `mech.<English>`).
String bossSkillLabel(String en) => ContentText.t('mech.$en', en);
