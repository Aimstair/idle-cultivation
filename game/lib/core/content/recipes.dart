// Alchemy recipes, furnaces, fuel and pill quality (content/07-Alchemy), and Forge recipes
// (content/08-Life-Skills "Forging", 05-Equipment). Boards F42 (furnace) and F45 (Forge · Craft).
// M1 recipes are every pill the M1 item table holds (up to the GC -> NS gate).
part of '../data.dart';

// ---------------------------------------------------------------- Alchemy
/// gate | chance | buff | combat | restore | body
class AlchemyRecipe {
  final String id; // = the item id it makes
  final String kind;
  final int level; // Alchemy level needed
  final double seconds; // craft time before the furnace
  final double success; // base success
  final double xp;
  final Map<String, int> inputs;
  const AlchemyRecipe(this.id, this.kind, this.level, this.seconds, this.success, this.xp, this.inputs);

  /// Recipe tier for fuel (Clay / Bronze / Spirit furnace bands: Alchemy 1-14 T1, 15-34 T2, 35+ T3).
  int get tier => level < 15 ? 1 : level < 35 ? 2 : 3;
  String get name => items[id]!.name;
}

const _m = 60.0;

const alchemyRecipes = <String, AlchemyRecipe>{
  // Realm gate pills
  'foundation_pill': AlchemyRecipe('foundation_pill', 'gate', 5, 5 * _m, 0.70, 60, {'spirit_grass': 10, 'copper_ore': 5, 'viper_fang': 2}),
  'golden_core_pill': AlchemyRecipe('golden_core_pill', 'gate', 20, 20 * _m, 0.60, 400,
      {'spirit_grass': 20, 'fire_lotus': 5, 'spirit_crystal': 3, 'serpent_scale': 1}),
  'nascent_pill': AlchemyRecipe('nascent_pill', 'gate', 35, 40 * _m, 0.55, 1500, {'purple_cloud_grass': 10, 'thunder_crystal': 3, 'frost_qilin_horn': 1}),
  // Breakthrough & tribulation pills
  'clear_mind_pill': AlchemyRecipe('clear_mind_pill', 'chance', 12, 3 * _m, 0.75, 120, {'spirit_grass': 5, 'serpent_scale': 1}),
  'heart_calming_pill': AlchemyRecipe('heart_calming_pill', 'chance', 28, 10 * _m, 0.65, 700, {'purple_cloud_grass': 3, 'spirit_crystal': 2}),
  'insight_pill': AlchemyRecipe('insight_pill', 'chance', 40, 15 * _m, 0.60, 2000, {'ice_jade': 1, 'purple_cloud_grass': 3}),
  'lightning_ward_pill': AlchemyRecipe('lightning_ward_pill', 'chance', 38, 20 * _m, 0.60, 1800, {'thunder_crystal': 2, 'snow_lotus': 2}),
  // Qi buff pills
  'qi_gathering_pill': AlchemyRecipe('qi_gathering_pill', 'buff', 1, 30, 0.90, 15, {'spirit_grass': 3}),
  'greater_qi_gathering_pill': AlchemyRecipe('greater_qi_gathering_pill', 'buff', 22, 5 * _m, 0.75, 450, {'spirit_grass': 5, 'fire_lotus': 2}),
  // Combat pills
  'healing_pill': AlchemyRecipe('healing_pill', 'combat', 5, 1 * _m, 0.85, 30, {'spirit_grass': 2}),
  'strength_pill': AlchemyRecipe('strength_pill', 'combat', 15, 4 * _m, 0.75, 250, {'fire_lotus': 2, 'iron_ore': 2}),
  'iron_skin_pill': AlchemyRecipe('iron_skin_pill', 'combat', 18, 4 * _m, 0.75, 300, {'iron_ore': 3, 'spirit_rice': 3}),
  'swift_wind_pill': AlchemyRecipe('swift_wind_pill', 'combat', 20, 5 * _m, 0.70, 380, {'serpent_scale': 1, 'spirit_grass': 4}),
  'qi_recovery_pill': AlchemyRecipe('qi_recovery_pill', 'combat', 30, 8 * _m, 0.65, 900, {'spirit_crystal': 1, 'purple_cloud_grass': 2}),
  'greater_healing_pill': AlchemyRecipe('greater_healing_pill', 'combat', 42, 10 * _m, 0.65, 2400, {'snow_lotus': 1, 'purple_cloud_grass': 2}),
  // Restoration & injury pills
  'minor_qi_recovery_pill': AlchemyRecipe('minor_qi_recovery_pill', 'restore', 3, 45, 0.90, 20, {'spirit_grass': 2, 'copper_ore': 1}),
  // Breakthrough-run pills (F09): faster runs, same cost
  'swift_breath_pill': AlchemyRecipe('swift_breath_pill', 'restore', 6, 1 * _m, 0.85, 40, {'spirit_grass': 3, 'copper_ore': 1}),
  'surging_qi_pill': AlchemyRecipe('surging_qi_pill', 'restore', 14, 3 * _m, 0.80, 180, {'spirit_grass': 4, 'fire_lotus': 1}),
  'dragon_pulse_pill': AlchemyRecipe('dragon_pulse_pill', 'restore', 28, 8 * _m, 0.70, 700, {'spirit_crystal': 1, 'fire_lotus': 2}),
  'mending_pill': AlchemyRecipe('mending_pill', 'restore', 12, 3 * _m, 0.80, 150, {'spirit_grass': 4, 'spirit_rice': 2}),
  // Body cultivation pills & baths
  'medicinal_bath': AlchemyRecipe('medicinal_bath', 'body', 8, 2 * _m, 0.85, 80, {'spirit_grass': 5, 'fire_lotus': 1}),
  'purple_cloud_bath': AlchemyRecipe('purple_cloud_bath', 'body', 26, 8 * _m, 0.75, 650, {'purple_cloud_grass': 5, 'spirit_crystal': 1}),
  'marrow_pill': AlchemyRecipe('marrow_pill', 'body', 25, 10 * _m, 0.70, 600, {'spirit_crystal': 2, 'purple_cloud_grass': 3}),
  ...ascentRecipes, // realms 6-8 (content/ascent.dart)
};

/// Success cap 95%; 100% once the Alchemy level is 30+ over the recipe (07-Alchemy "Success rate").
const alchemySuccessCap = 0.95, alchemyFullCapLevels = 30;
const alchemyLevelStep = 0.01; // +1% success per level over the recipe
const alchemyFailXp = 0.5; // a failure grants 50% XP

/// Quality: base odds Low 30 · Mid 50 · High 17 · Perfect 3; effect ×0.8 / 1.0 / 1.2 / 1.5.
const pillGradeOdds = [0.30, 0.50, 0.17, 0.03];
const pillGradeEffect = [0.8, 1.0, 1.2, 1.5];
/// Each point of quality shift moves 1% from Low (then Mid) toward High and Perfect, 2 : 1 (board F42:
/// a 3-point shift gives Low 27 · Mid 50 · High 19 · Perfect 4). Perfect is capped at 20% (+3% Pill Sage).
const qualityShiftToPerfect = 1 / 3, perfectCap = 0.20;
const alchemyLevelShift = 0.01; // per level over the recipe

class FurnaceDef {
  final String id, nameEn;
  final int level; // Alchemy level to build it
  final double stones;
  final Map<String, int> materials;
  final double success, shift, timeMult;
  final int batch;
  const FurnaceDef(this.id, this.nameEn, this.level, this.stones, this.materials, this.success, this.shift, this.timeMult, this.batch);
  String get name => ContentText.t('furnace.$id.name', nameEn);
}

/// M1 furnaces; the Earth-Fire Furnace (Alchemy 55, Starsilver) and the Heavenly Cauldron are v1.0+.
const furnaces = <FurnaceDef>[
  FurnaceDef('clay', 'Clay Furnace', 1, 0, {}, 0, 0, 1.0, 1),
  FurnaceDef('bronze', 'Bronze Furnace', 15, 10000, {'copper_ore': 50, 'iron_ore': 20}, 0.05, 0.02, 0.9, 1),
  FurnaceDef('spirit', 'Spirit Furnace', 35, 750000, {'spirit_crystal': 30, 'thunder_crystal': 10}, 0.08, 0.04, 0.8, 2),
];

/// Fuel (optional): 3 wood a craft; +2% success and +1% quality shift per wood tier, up to the recipe's tier.
const fuelWood = <String, int>{'spirit_wood': 1, 'ironwood': 2, 'phoenix_parasol_wood': 3};
const fuelPerCraft = 3, fuelSuccessStep = 0.02, fuelShiftStep = 0.01;

/// Alchemy perks by skill level (07-Alchemy "Mastery perks").
const alchemyQualityLevel = 25, alchemyQualityBonus = 0.05;
const alchemyExtraLevel = 50, alchemyExtraChance = 0.10;
const alchemyFastLevel = 75, alchemyFastMult = 0.8;
const alchemySageLevel = 99, alchemySagePerfect = 0.03;

// ---------------------------------------------------------------- Forging
/// Per-tier materials (08-Life-Skills "Gear recipes"); T3 weapons use Thunder Crystal.
const forgeOre = ['copper_ore', 'iron_ore', 'spirit_crystal', 'ice_jade', 'starsilver', 'void_stone'];
const forgeWeaponOre = ['copper_ore', 'iron_ore', 'thunder_crystal', 'ice_jade', 'starsilver', 'void_stone'];
const forgeWood = ['spirit_wood', 'ironwood', 'phoenix_parasol_wood', 'moon_cassia_wood', 'thunderstruck_peach_wood', 'void_willow'];
const forgeCore = ['beast_core_t1', 'beast_core_t2', 'beast_core_t3', 'beast_core_t4', 'beast_core_t5', 'beast_core_t6'];
/// The Greatsword's boss material per tier (T1 Viper Fang ×2 · T2 Flame Ape Blood · T3 Thunder Hawk Blood ·
/// T4 Wyrm Blood · T5 Salamander Heart · T6 Void Core).
const forgeGreatBoss = [MapEntry('viper_fang', 2), MapEntry('flame_ape_blood', 1), MapEntry('thunder_hawk_blood', 1), MapEntry('wyrm_blood', 1),
  MapEntry('salamander_heart', 1), MapEntry('void_core', 1)];
const forgeLevel = [1, 15, 30, 45, 55, 65];
const forgeSeconds = <double>[30.0, 60, 120];
const forgeXp = <double>[20.0, 60, 180];
/// Spirit Stones per craft: 300 at T1 (a Spirit sword's Pavilion price before 2026-10-22: forging
/// guarantees at least Spirit), ×7 per tier. Board F45's sample "a T2 Jian costs 700" predates the retune.
const forgeStonesT1 = 300.0;
/// Spirit Stones to forge a pickaxe (a permanent tool, kept through Rebirth): 1,500 at T1, ×7 per tier
/// (Iron 10.5K, Spirit Crystal 73.5K, Ice Jade 514.5K).
const toolStonesT1 = 1500.0;
/// Quantities at T1 scale ×1.5 per tier, rounded up (board F45: T2 Jian = 15 ore, 6 wood, 5 cores).
const forgeQtyGrowth = 1.5;

/// Slot shapes at T1: ore, wood, beast cores, pearls (accessories; Spirit Stones in their place in M1).
class ForgeShape {
  final int ore, wood, core, pearl;
  final bool bossMat; // Greatsword: the tier's boss material
  final bool sigDrop; // Robe: one boss signature drop of that tier (any)
  const ForgeShape(this.ore, this.wood, this.core, {this.pearl = 0, this.bossMat = false, this.sigDrop = false});
}

const forgeShapes = <String, ForgeShape>{
  'jian': ForgeShape(10, 4, 3),
  'saber': ForgeShape(12, 2, 3),
  'great': ForgeShape(16, 4, 4, bossMat: true),
  'robe': ForgeShape(2, 0, 6, sigDrop: true),
  'bracers': ForgeShape(6, 0, 3),
  'boots': ForgeShape(4, 4, 3),
  'talisman': ForgeShape(2, 6, 0, pearl: 1),
  'ring': ForgeShape(6, 0, 0, pearl: 1),
  'pendant': ForgeShape(3, 0, 2, pearl: 1),
};

/// T1-T2 accessories pay Spirit Stones instead of the pearl (08-Life-Skills: "until Fishing unlocks"; Fishing
/// opens at GC, after the T1-T2 band, so they keep the stones): one more recipe's worth of stones per pearl
/// (assumption). From T3 the recipe takes the tier's pearl from Fishing (Moon Pearl T3-T4).
const forgePearlStonesMult = 1.0;
const forgeAccessoryMaxTierM1 = 2;

/// The pearl of an accessory recipe (08-Life-Skills: Spirit Pearl T1-T2, Moon T3-T4, Star T5-T6, Dragon T7+).
String forgePearlOfTier(int t) => t <= 2 ? 'spirit_pearl' : t <= 4 ? 'moon_pearl' : t <= 6 ? 'star_pearl' : 'dragon_pearl';

/// Crafted rarity odds (base + per Forging level above the recipe). Immortal never crafts.
const forgeRarityBase = [0.50, 0.35, 0.13, 0.02];
const forgeRarityStep = [-0.01, 0.005, 0.0035, 0.0015];
/// Crafted gear is item level 3 within its tier (assumption: the docs say "item level = tier").
const forgeItemLevel = 3;

/// Forging perks and XP (08-Life-Skills "Forging"): enhance 10 × tier, reforge 50 × tier, salvage 2 × tier.
const forgeUpgradeLevel = 25, forgeUpgradeChance = 0.05;
const forgeSalvageLevel = 50, forgeSalvageBonus = 0.25;
const forgeEnhanceLevel = 75; // −20% enhancement Spirit Stones (Forging 75 is beyond M1 play; not applied)
const forgeSmithLevel = 99, forgeSmithAffixChance = 0.10;
const forgeXpEnhance = 10.0, forgeXpReforge = 50.0, forgeXpSalvage = 2.0;

/// Reforge I (05-Equipment "Reforging"): 1 Dao Pattern Stone + the +5 enhance stone cost at the tier.
/// Reforge I: 1 Dao Pattern Stone + Spirit Stones = half the item's last enhancement strike at its tier,
/// at least the +5 strike (index 4), so reforging grows with the item's level (05-Equipment "Reforging").
const reforgeDao = 1, reforgeEnhanceIndex = 4, reforgeLastStrikeShare = 0.5;

/// A Forge recipe: gear (swords Jian/Saber/Greatsword, armour, accessories) or a pickaxe.
class ForgeRecipe {
  final String id; // gear item id, or a pickaxe id (content/mining.dart)
  final String slot; // jian | saber | great | robe | bracers | boots | talisman | ring | pendant | tool
  final int tier;
  final Map<String, int> inputs;
  /// Robe: one signature drop of any boss of that tier (any one of these).
  final List<String> anyOf;
  final double stones;
  final bool m2;
  const ForgeRecipe(this.id, this.slot, this.tier, this.inputs, this.stones, {this.anyOf = const [], this.m2 = false});
  int get level => slot == 'tool' ? toolById(id)!.forging : forgeLevel[tier - 1];
  double get seconds => forgeSeconds[math.min(tier, 3) - 1];
  double get xp => forgeXp[math.min(tier, 3) - 1];
  bool get isTool => slot == 'tool';
  /// Swords · Armor · Accessories · Tools (board F45 tabs).
  String get tab => slot == 'tool' ? 'tools' : const {'jian', 'saber', 'great'}.contains(slot) ? 'swords'
      : const {'talisman', 'ring', 'pendant'}.contains(slot) ? 'accessories' : 'armor';
}

int _q(int base, int tier) => (base * math.pow(forgeQtyGrowth, tier - 1) - 1e-9).ceil();

/// Boss signature drops of a tier's maps (the Robe's "1 boss signature drop of that tier").
List<String> bossSigOfTier(int tier) => [for (final m in maps) if (m.bossTier == tier) ...m.bossSig.keys];

final List<ForgeRecipe> forgeRecipes = () {
  final out = <ForgeRecipe>[];
  for (var t = 1; t <= maxGearTier; t++) {
    final stones = forgeStonesT1 * math.pow(7, t - 1);
    for (final e in {'jian': jianByTier, 'saber': saberByTier, 'great': greatswordByTier}.entries) {
      final sh = forgeShapes[e.key]!;
      out.add(ForgeRecipe(e.value[t - 1], e.key, t, {
        forgeWeaponOre[t - 1]: _q(sh.ore, t), forgeWood[t - 1]: _q(sh.wood, t), forgeCore[t - 1]: _q(sh.core, t),
        if (sh.bossMat) forgeGreatBoss[t - 1].key: forgeGreatBoss[t - 1].value,
      }, stones));
    }
    for (final k in [ItemKind.robe, ItemKind.bracers, ItemKind.boots, ItemKind.talisman, ItemKind.ring, ItemKind.pendant]) {
      final slot = k.name;
      final sh = forgeShapes[slot]!;
      final acc = sh.pearl > 0;
      final pearl = acc && t > forgeAccessoryMaxTierM1; // the pearl itself (Fishing), else its worth in stones
      out.add(ForgeRecipe(armorByTier[k]![t - 1], slot, t, {
        if (sh.ore > 0) forgeOre[t - 1]: _q(sh.ore, t),
        if (sh.wood > 0) forgeWood[t - 1]: _q(sh.wood, t),
        if (sh.core > 0) forgeCore[t - 1]: _q(sh.core, t),
        if (pearl) forgePearlOfTier(t): sh.pearl,
      }, stones * (acc && !pearl ? 1 + forgePearlStonesMult * sh.pearl : 1),
          anyOf: sh.sigDrop ? bossSigOfTier(t) : const []));
    }
  }
  for (final p in [...pickaxes.skip(1), ...axes.skip(1), ...rods.skip(1)]) {
    out.add(ForgeRecipe(p.id, 'tool', p.itemTier, p.materials, toolStonesT1 * math.pow(7, p.itemTier - 1), m2: p.m2));
  }
  return out;
}();

ForgeRecipe? forgeRecipe(String id) => forgeRecipes.where((r) => r.id == id).firstOrNull;

// ---------------------------------------------------------------- pill buffs (07-Alchemy "Pill rules")
/// Timed pill buffs: one Qi buff pill at a time (a stronger one replaces a weaker one, the same one
/// extends it); combat pills each run on their own. The effect is scaled by the pill's grade.
class PillBuff {
  final String id; // pill item id
  final String stat; // qi | atk | def | spd
  final double value; // +50% = 0.5
  final double seconds;
  const PillBuff(this.id, this.stat, this.value, this.seconds);
}

const pillBuffs = <String, PillBuff>{
  'qi_gathering_pill': PillBuff('qi_gathering_pill', 'qi', 0.50, 30 * _m),
  'greater_qi_gathering_pill': PillBuff('greater_qi_gathering_pill', 'qi', 0.75, 60 * _m),
  'strength_pill': PillBuff('strength_pill', 'atk', 0.15, 60 * _m),
  'iron_skin_pill': PillBuff('iron_skin_pill', 'def', 0.15, 60 * _m),
  'swift_wind_pill': PillBuff('swift_wind_pill', 'spd', 0.10, 60 * _m),
  'profound_qi_pill': PillBuff('profound_qi_pill', 'qi', 1.00, 60 * _m),
};
