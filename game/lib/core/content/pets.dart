// Pets (Spirit Beasts): the 20-pet roster, slots, levels, bond, evolution, food, eggs and the
// incubator, boss capture with pity (content/09-Pets, 00-Registry §1, 03-Combat-Maps A10;
// boards F37 Pets, F38 Pet detail). Pets 1-15 are M2, 16-20 M3 (listed for the roster count and
// silhouettes, not obtainable in v1.0). Rules: sim/pets.dart.
part of '../data.dart';

/// What the active pet's assist does (09-Pets roster, "Active assist").
/// dmg: [pct] of assist power ×[hits] (+ [status]) · heal: [pct] of your Max HP · shield: [pct] of
/// your Max HP (A6 Shield, 8 s) · root / debuff / buff: a status · revive: once per fight at [pct].
class PetAssist {
  final String nameEn;
  final String kind; // dmg | heal | shield | root | buff | debuff | revive
  final double pct;
  final int hits;
  final double every; // seconds
  final String? status; // burn | poison | slow | freeze | root | atkUp | defDown
  final double statusChance;
  final double lifesteal; // share of the damage healed (Taotie Pup)
  final bool cleanse; // removes one debuff (Star Whale Calf)
  final bool all; // "to all": hits the target and its adds
  /// Assists have no id; the English name is the key.
  String get name => ContentText.t('assist.$nameEn', nameEn);
  const PetAssist(this.nameEn, this.kind, this.pct, this.every,
      {this.hits = 1, this.status, this.statusChance = 1, this.lifesteal = 0, this.cleanse = false, this.all = false});
}

class PetDef {
  final String id; // p01..p20 (art/character_manifest.csv)
  final int n;
  final List<String> names; // stage 1, 2, 3 (09-Pets "Evolutions")
  final String hanzi; // brush name of stage 1 (F37 name plate, F38 seal); '' when the boards give none
  final Elem element;
  final Rarity rarity;
  final int tier;
  /// egg | capture | d6
  final String source;
  /// Capture: the boss's name ("Sand Wyrm") and monster id when the map is in the game.
  final String? boss, bossId;
  final PetAssist assist;
  /// Passive bonus at Stage 1, level 0 of the stage: stat -> share (+5% Qi = {'qi': .05}).
  final Map<String, double> passive;
  /// Stage 3 signature material (09-Pets "Evolution") and its display name.
  final String sigItem, sigNameEn;
  final String milestone;
  /// Board art: the official pet sprite (p02_s1), or the stand-in the boards use until it is drawn.
  final String sprite;
  final bool drawn;
  const PetDef(this.id, this.n, this.names, this.element, this.rarity, this.tier, this.source, this.assist, this.passive, this.sigItem,
      this.sigNameEn, this.sprite, {this.hanzi = '', this.boss, this.bossId, this.milestone = 'M2', this.drawn = false});

  String name(int stage) {
    final i = (stage - 1).clamp(0, 2);
    return ContentText.t('pet.$id.name${i + 1}', names[i]);
  }

  String get sigName => ContentText.t('pet.$id.sig', sigNameEn);
  bool get m2 => milestone == 'M2';
  /// The silhouette line under an undiscovered pet (F37: "Flame Ape", "D3 egg · T6").
  String get sourceHint => source == 'capture'
      ? (bossId != null ? monsters[bossId]?.name ?? boss ?? '' : boss ?? '')
      : source == 'd6' ? ct('pet.sourceD6', 'D6 Dragon Palace') : ct('pet.sourceEgg', 'D3 egg · T{tier}', {'tier': tier});
}


/// The roster (09-Pets "Pet Roster (20)"). Order = the F37 grid's undiscovered order.
const pets = <PetDef>[
  PetDef('p01', 1, ['Spirit Fox', 'Twin-Tail Fox', 'Nine-Tailed Fox'], Elem.fire, Rarity.spirit, 1, 'egg',
      PetAssist('Fire Bite', 'dmg', .80, 6, status: 'burn'), {'qi': .05}, 'fire_lotus', 'Fire Lotus', 'p01_s1', drawn: true),
  PetDef('p02', 2, ['Jade Rabbit', 'Moon Rabbit', 'Lunar Jade Rabbit'], Elem.wood, Rarity.spirit, 1, 'egg',
      PetAssist('Heal', 'heal', .05, 8), {'farming': .10}, 'moon_pearl', 'Moon Pearl', 'p02_s1', hanzi: '玉兔', drawn: true),
  PetDef('p03', 3, ['Bamboo Viper', 'Green Python', 'Bamboo Dragon Serpent'], Elem.wood, Rarity.spirit, 1, 'capture',
      PetAssist('Venom Bite', 'debuff', 0, 6, status: 'poison'), {'temper': .05}, 'viper_fang', 'Viper Fang', 'p03_s1',
      boss: 'Bamboo Viper King', bossId: 'viper_king', drawn: true),
  PetDef('p04', 4, ['Lake Serpent Hatchling', 'Lake Serpent', 'Flood Dragon'], Elem.water, Rarity.spirit, 2, 'capture',
      PetAssist('Water Spit', 'dmg', 1.00, 7, status: 'slow'), {'fishing': .10}, 'serpent_scale', 'Serpent Scale', 'p04_s1',
      boss: 'Lake Serpent', bossId: 'lake_serpent', drawn: true),
  PetDef('p05', 5, ['Flame Ape Youngling', 'Flame Ape', 'Blazing Ape King'], Elem.fire, Rarity.spirit, 2, 'capture',
      PetAssist('Smash', 'dmg', 1.20, 6), {'atk': .06}, 'flame_ape_blood', 'Flame Ape Blood', 'm04_redape', boss: 'Flame Ape', bossId: 'flame_ape'),
  PetDef('p06', 6, ['Iron-Back Turtle', 'Mountain Turtle', 'Black Tortoise'], Elem.earth, Rarity.earth, 2, 'egg',
      PetAssist('Taunt + Shield', 'shield', .10, 12), {'def': .08}, 'spirit_crystal', 'Spirit Crystal', 'm01_tortoise'),
  PetDef('p07', 7, ['Thunder Sparrow', 'Thunder Swallow', 'Storm Crane'], Elem.metal, Rarity.earth, 3, 'egg',
      PetAssist('Chain Lightning', 'dmg', .60, 8, hits: 3), {'spd': .05}, 'thunder_crystal', 'Thunder Crystal', 'p07_s1', drawn: true),
  PetDef('p08', 8, ['Frost Qilin Cub', 'Frost Qilin', 'Ice Qilin Sovereign'], Elem.water, Rarity.heaven, 3, 'capture',
      PetAssist('Frost Breath', 'dmg', 1.20, 10, status: 'freeze', statusChance: .30, all: true), {'qi': .08, 'hp': .05},
      'frost_qilin_horn', 'Frost Qilin Horn', 'p08_s1', boss: 'Frost Qilin', bossId: 'frost_qilin', drawn: true),
  PetDef('p09', 9, ['Sand Wyrmling', 'Sand Wyrm', 'Desert Dragon'], Elem.earth, Rarity.earth, 4, 'capture',
      PetAssist('Burrow Strike', 'dmg', 1.50, 7), {'mining': .10}, 'wyrm_blood', 'Wyrm Blood', 'm07_lizard', boss: 'Sand Wyrm'),
  PetDef('p10', 10, ['Kraken Spawn', 'Kraken', 'Abyss Kraken'], Elem.water, Rarity.earth, 4, 'capture',
      PetAssist('Tentacle Bind', 'root', 0, 9, status: 'root'), {'maxQi': .10}, 'kraken_ink', 'Kraken Ink', 'B3', boss: 'Kraken Matriarch'),
  PetDef('p11', 11, ['Salamander Whelp', 'Lava Salamander', 'Salamander Lord'], Elem.fire, Rarity.earth, 5, 'capture',
      PetAssist('Lava Spit', 'dmg', 1.30, 7, status: 'burn'), {'alchemy': .10}, 'salamander_heart', 'Salamander Heart', 'm04_charcoal',
      boss: 'Lava Salamander Lord'),
  PetDef('p12', 12, ['Golden Roc Chick', 'Golden Roc', 'Kunpeng'], Elem.metal, Rarity.heaven, 5, 'capture',
      PetAssist('Dive', 'dmg', 2.00, 8), {'spd': .08, 'dodge': .03}, 'roc_feather', 'Roc Feather', 'm06_fledglings', boss: 'Golden Roc'),
  PetDef('p13', 13, ['Ape Sovereign Heir', 'Spirit Ape', 'Ape Sovereign'], Elem.wood, Rarity.heaven, 5, 'capture',
      PetAssist('War Roar', 'buff', .15, 12, status: 'atkUp'), {'hp': .10}, 'sovereign_blood', 'Sovereign Blood', 'm04_flameape',
      boss: 'Ancient Ape Sovereign'),
  PetDef('p14', 14, ['Void Moth', 'Void Silk Moth', 'Void Empress Moth'], Elem.earth, Rarity.heaven, 6, 'egg',
      PetAssist('Void Dust', 'debuff', .10, 10, status: 'defDown'), {'offline': .10}, 'void_stone', 'Void Stone', 'm06_wisp'),
  PetDef('p15', 15, ['Star Whale Calf', 'Star Whale', 'Star-Eater'], Elem.water, Rarity.heaven, 6, 'capture',
      PetAssist('Heal', 'heal', .08, 10, cleanse: true), {'qi': .15}, 'leviathan_blood', 'Leviathan Blood', 'm03_eel', boss: 'Star-Eater Leviathan'),
  PetDef('p16', 16, ['Sword Spirit', 'Sword Soul', 'Sword Saint Spirit'], Elem.metal, Rarity.heaven, 7, 'capture',
      PetAssist('Sword Rain', 'dmg', 1.00, 8, hits: 3), {'crit': .03, 'critDmg': .10}, 'sword_intent_shard', 'Sword Intent Shard', 'm05_ink',
      boss: 'Sword Wraith Emperor', milestone: 'M3'),
  PetDef('p17', 17, ['Azure Dragon Hatchling', 'Azure Dragon', 'Azure Dragon Sovereign'], Elem.water, Rarity.heaven, 7, 'd6',
      PetAssist('Water Breath', 'dmg', 1.50, 9, all: true), {'qi': .10, 'all': .05}, 'dragon_blood', 'Dragon Blood', 'm03_serpent', milestone: 'M3'),
  PetDef('p18', 18, ['Vermilion Phoenix Chick', 'Vermilion Phoenix', 'Vermilion Bird'], Elem.fire, Rarity.immortal, 8, 'capture',
      PetAssist('Rebirth Flame', 'revive', .20, 0), {'qi': .20}, 'phoenix_blood', 'Phoenix Blood', 'm06_thunderbird', boss: 'Vermilion Phoenix',
      milestone: 'M3'),
  PetDef('p19', 19, ['Thunder Kirin Foal', 'Thunder Kirin', 'Kirin Sovereign'], Elem.metal, Rarity.immortal, 8, 'capture',
      PetAssist('Heavenly Thunder', 'dmg', 3.00, 12, all: true), {'atk': .10, 'lightningRes': .15}, 'kirin_blood', 'Kirin Blood', 'm08_qilin',
      boss: 'Thunder Kirin', milestone: 'M3'),
  PetDef('p20', 20, ['Taotie Pup', 'Taotie', 'Primordial Taotie'], Elem.earth, Rarity.immortal, 9, 'capture',
      PetAssist('Devour', 'dmg', 2.50, 10, lifesteal: .50), {'stones': .10}, 'chaos_essence', 'Chaos Essence', 'm07_troll',
      boss: 'Taotie the Devourer', milestone: 'M3'),
];

PetDef? petDef(String id) {
  for (final p in pets) {
    if (p.id == id) return p;
  }
  return null;
}

/// The pet captured from a boss monster id (03-Combat-Maps: pet capture is boss-only).
PetDef? petOfBoss(String bossId) {
  for (final p in pets) {
    if (p.bossId == bossId) return p;
  }
  return null;
}

// ---------------------------------------------------------------- slots (09-Pets "Slots")
/// Active pet + passive slot 1 open at NS 1, passive slot 2 at SF 1, passive slot 3 at VB 1 (realm indices).
const petSlotRealm = [5, 5, 6, 7];
const petRosterSize = 20;

// ---------------------------------------------------------------- stages, levels, bond
/// Stage multipliers (assist and passive): ×1.0 · ×1.5 · ×2.25.
const petStageMult = [1.0, 1.5, 2.25];
/// Level caps per stage: 30 · 60 · 90.
const petStageCap = [30, 60, 90];
/// XP to the next level: 20 × 1.12^level.
double petXpToNext(int level) => 20 * math.pow(1.12, level).toDouble();
/// Passive bonuses grow +1% (relative) per pet level within a stage.
const petPassivePerLevel = 0.01;
/// Assist power = your ATK × (0.2 + 0.005 × pet level) × stage multiplier.
const petAssistBase = 0.2, petAssistPerLevel = 0.005;
/// The active pet's HP = 30% of yours (it returns next fight when knocked out).
const petHpShare = 0.30;
/// Enemies target the active pet (09-Pets: "The active pet can be targeted by enemies"; built in the balance
/// pass of 2026-11-23, before pets were never hit and Earth Wall's Taunt did nothing). Each enemy action
/// strikes the pet with this chance (assumption) while it stands, isn't swallowed and you aren't taunting;
/// a knocked-out pet sits out the rest of the fight (no assist) and returns at the next one. Pets are never in
/// tribulations or the Heart Demon duel.
const petTargetChance = 0.20;
/// Taunt (03-Combat-Maps A6: "Enemies must target the taunter", 4 s): the arts that taunt (Earth Wall) draw
/// every enemy action to you for that long, which protects your pet.
const tauntSeconds = 4.0;
const tauntArts = {'earth_wall'};
/// Element advantage: +10% damage against an element the pet counters.
const petElementBonus = 0.10;
/// Bond: +1 per duplicate (max 5), +10% passive per level; past Bond 5 a duplicate gives 10 Beast Cores of its tier.
const petBondMax = 5, petBondPassive = 0.10, petDuplicateCores = 10;
/// Status durations of the assists (03-Combat-Maps A6 "Typical duration").
const petStatusSeconds = {'burn': 4.0, 'poison': 6.0, 'slow': 3.0, 'freeze': 1.5, 'root': 3.0, 'shield': 8.0, 'atkUp': 5.0, 'defDown': 6.0};

// ---------------------------------------------------------------- evolution (09-Pets "Evolution")
const petEvolveCores = [20, 40]; // Beast Core (tier + 1) ×20, then (tier + 2) ×40
const petSigCount = 5;
const petMaxCoreTier = 9;
/// Stage 1 -> 2 Spirit Stones = the +5 enhance cost at the pet's tier (05-Equipment: 420 × 7^(tier-1) since 2026-10-22).
double petEvolveStones(int tier) => enhanceStones[4] * math.pow(tierCostGrowth, tier - 1).toDouble();

// ---------------------------------------------------------------- food (08-Life-Skills "Pet food", 07-Alchemy "Pet Pills")
class PetFood {
  final String id;
  final int tier; // 0 = no tier (pills)
  final double xp;
  const PetFood(this.id, this.tier, this.xp);
}

const petFoods = <PetFood>[
  PetFood('beast_chow', 1, 100),
  PetFood('spirit_beast_feast', 3, 1000),
  PetFood('star_beast_feast', 5, 8000),
  PetFood('dragon_beast_feast', 6, 20000),
  PetFood('beast_growth_pill', 0, 2000),
  PetFood('greater_beast_growth_pill', 0, 30000),
];
/// Food of a higher tier than the pet gives +50% XP; Beast Cores give 25% of the same-tier food.
const petFoodTierBonus = 0.5, petCoreShare = 0.25;

/// XP of the Pet Food of tier [t] or the nearest one below it (cores feed at 25% of it).
double petFoodXpOfTier(int t) {
  var xp = 0.0;
  for (final f in petFoods) {
    if (f.tier > 0 && f.tier <= t) xp = f.xp;
  }
  return xp == 0 ? petFoods.first.xp : xp;
}

// ---------------------------------------------------------------- eggs and the incubator
/// Hatching takes 1 h × egg tier; 1 incubator slot (+1 from the Karma perk tree, M2 perks).
const petHatchSecondsPerTier = 3600.0, incubatorSlots = 1;
/// Egg pool weights by rarity (09-Pets: "higher rarity is rarer"; relative weights taken from the gear
/// drop table of 05-Equipment: Spirit 28 · Earth 10 · Heaven 1.9 · Immortal 0.1).
const petEggRarityWeight = {Rarity.spirit: 28.0, Rarity.earth: 10.0, Rarity.heaven: 1.9, Rarity.immortal: 0.1};
String eggId(int tier) => 'beast_egg_t$tier';
int eggTierOf(String id) => int.tryParse(id.replaceFirst('beast_egg_t', '')) ?? 0;

// ---------------------------------------------------------------- capture (09-Pets "Capture")
class CaptureRule {
  final double chance;
  final int doubleAfter, guaranteedBy;
  const CaptureRule(this.chance, this.doubleAfter, this.guaranteedBy);
}

const captureRules = {
  Rarity.spirit: CaptureRule(.01, 50, 150),
  Rarity.earth: CaptureRule(.005, 100, 300),
  Rarity.heaven: CaptureRule(.002, 200, 600),
  Rarity.immortal: CaptureRule(.0005, 400, 1200),
};

// ---------------------------------------------------------------- items
const _pm = 'items/materials/', _pp = 'items/pills/';

/// Pet items: Spirit Beast Eggs T1-T9, pet food (Cooking) and pet pills (Alchemy). The food has no
/// icon of its own yet; F38 draws the feast with the Beast Growth Pill art and the pill with the Greater one.
const petItems = <String, ItemDef>{
  'beast_egg_t1': ItemDef('beast_egg_t1', 'Spirit Beast Egg (T1)', '${_pm}beast_egg', ItemKind.material, desc: 'Hatches in the Incubator (1 h)'),
  'beast_egg_t2': ItemDef('beast_egg_t2', 'Spirit Beast Egg (T2)', '${_pm}beast_egg', ItemKind.material, desc: 'Hatches in the Incubator (2 h)'),
  'beast_egg_t3': ItemDef('beast_egg_t3', 'Spirit Beast Egg (T3)', '${_pm}beast_egg', ItemKind.material, desc: 'Hatches in the Incubator (3 h)'),
  'beast_egg_t4': ItemDef('beast_egg_t4', 'Spirit Beast Egg (T4)', '${_pm}beast_egg', ItemKind.material, desc: 'Hatches in the Incubator (4 h)'),
  'beast_egg_t5': ItemDef('beast_egg_t5', 'Spirit Beast Egg (T5)', '${_pm}beast_egg', ItemKind.material, desc: 'Hatches in the Incubator (5 h)'),
  'beast_egg_t6': ItemDef('beast_egg_t6', 'Spirit Beast Egg (T6)', '${_pm}beast_egg', ItemKind.material, desc: 'Hatches in the Incubator (6 h)'),
  'beast_egg_t7': ItemDef('beast_egg_t7', 'Spirit Beast Egg (T7)', '${_pm}beast_egg', ItemKind.material, desc: 'Hatches in the Incubator (7 h)'),
  'beast_egg_t8': ItemDef('beast_egg_t8', 'Spirit Beast Egg (T8)', '${_pm}beast_egg', ItemKind.material, desc: 'Hatches in the Incubator (8 h)'),
  'beast_egg_t9': ItemDef('beast_egg_t9', 'Spirit Beast Egg (T9)', '${_pm}beast_egg', ItemKind.material, desc: 'Hatches in the Incubator (9 h)'),
  'beast_chow': ItemDef('beast_chow', 'Beast Chow', '${_pp}pill_beast_growth', ItemKind.material, desc: 'Pet food · +100 pet XP'),
  'spirit_beast_feast': ItemDef('spirit_beast_feast', 'Spirit Beast Feast', '${_pp}pill_beast_growth', ItemKind.material, desc: 'Pet food · +1,000 pet XP'),
  'star_beast_feast': ItemDef('star_beast_feast', 'Star-Grade Beast Feast', '${_pp}pill_beast_growth', ItemKind.material, desc: 'Pet food · +8,000 pet XP'),
  'dragon_beast_feast': ItemDef('dragon_beast_feast', 'Dragon-Grade Beast Feast', '${_pp}pill_beast_growth', ItemKind.material,
      desc: 'Pet food · +20,000 pet XP'),
  'beast_growth_pill': ItemDef('beast_growth_pill', 'Beast Growth Pill', '${_pp}pill_greater_beast_growth', ItemKind.pill, desc: '+2,000 pet XP'),
  'greater_beast_growth_pill': ItemDef('greater_beast_growth_pill', 'Greater Beast Growth Pill', '${_pp}pill_greater_beast_growth', ItemKind.pill,
      desc: '+30,000 pet XP'),
};

/// Display names of materials the pet rules mention that have no item yet in this build (higher
/// Beast Cores, later boss drops, pearls): the evolution card still names them.
String petMaterialName(String id) {
  final d = items[id];
  if (d != null) return d.name;
  if (id.startsWith('beast_core_t')) return 'Beast Core (T${id.substring(12)})';
  for (final p in pets) {
    if (p.sigItem == id) return p.sigName;
  }
  return id;
}
