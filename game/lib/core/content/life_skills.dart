// The v1.0 life skills (content/08-Life-Skills "Woodcutting", "Fishing", "Cooking" and "Tools";
// 00-Registry §5; 14-UI-Tutorial: "Skill detail ... same layout for Woodcutting and Fishing"):
// trees, fishing spots, axes and rods, the cooking recipes (meals and pet food), the meal buffs,
// the perks, and the items these skills make (wood T4-T7, fish, pearls, meals).
// Farming is Spirit Fields (content/fields.dart); Mining is content/mining.dart.
part of '../data.dart';

/// A gathering node of Woodcutting (a tree) or Fishing (a spot).
class GatherNode {
  final String id, nameEn;
  final String skill; // woodcutting | fishing
  final int level; // skill level needed
  final double seconds; // action time before tools
  final double xp; // XP per action
  final String out; // item id of the main yield
  final int tier; // content tier of the yield (00-Registry §5)
  final String rareItem; // rare drop (a herb for trees, a pearl for spots)
  final int rareCount;
  final double rareChance;
  const GatherNode(this.id, this.nameEn, this.skill, this.level, this.seconds, this.xp, this.out, this.tier, this.rareItem, this.rareChance,
      {this.rareCount = 1});
  String get name => ContentText.t('gather.$id.name', nameEn);
}

/// Woodcutting trees (08-Life-Skills "Woodcutting").
const woodTrees = <GatherNode>[
  GatherNode('spirit_pine', 'Spirit Pine', 'woodcutting', 1, 10, 8, 'spirit_wood', 1, 'spirit_grass', 0.03, rareCount: 2),
  GatherNode('ironwood_tree', 'Ironwood Tree', 'woodcutting', 15, 15, 20, 'ironwood', 2, 'spirit_rice', 0.03, rareCount: 2),
  GatherNode('phoenix_parasol_tree', 'Phoenix Parasol Tree', 'woodcutting', 30, 22, 45, 'phoenix_parasol_wood', 3, 'fire_lotus', 0.02),
  GatherNode('moon_cassia_tree', 'Moon Cassia Tree', 'woodcutting', 45, 30, 100, 'moon_cassia_wood', 4, 'snow_lotus', 0.015),
  GatherNode('thunderstruck_peach_tree', 'Thunderstruck Peach Tree', 'woodcutting', 60, 45, 220, 'thunderstruck_peach_wood', 5, 'thunder_essence', 0.005),
  GatherNode('void_willow_tree', 'Void Willow', 'woodcutting', 75, 60, 420, 'void_willow', 6, 'star_orchid', 0.005),
  GatherNode('world_tree_sapling', 'World Tree Sapling', 'woodcutting', 90, 75, 750, 'world_tree_branch', 7, 'nine_leaf_grass', 0.002),
];

/// Fishing spots (08-Life-Skills "Fishing").
const fishSpots = <GatherNode>[
  GatherNode('village_pond', 'Village Pond', 'fishing', 1, 12, 10, 'silver_carp', 1, 'spirit_pearl', 0.01),
  GatherNode('misty_river', 'Misty River', 'fishing', 15, 18, 25, 'spirit_eel', 2, 'spirit_pearl', 0.02),
  GatherNode('jade_lake', 'Jade Lake', 'fishing', 30, 25, 55, 'jade_koi', 3, 'moon_pearl', 0.015),
  GatherNode('magma_pool', 'Magma Pool', 'fishing', 45, 32, 110, 'lava_crab', 4, 'moon_pearl', 0.025),
  GatherNode('starfall_bay', 'Starfall Bay', 'fishing', 60, 45, 230, 'star_shrimp', 5, 'star_pearl', 0.015),
  GatherNode('void_abyss_pool', 'Void Abyss Pool', 'fishing', 75, 60, 430, 'void_angler', 6, 'star_pearl', 0.025),
  GatherNode('dragon_gate_falls', 'Dragon Gate Falls', 'fishing', 90, 75, 760, 'dragon_carp', 7, 'dragon_pearl', 0.01),
];

/// The gathering nodes of [skill] (woodcutting | fishing), in level order.
List<GatherNode> gatherNodesOf(String skill) => skill == 'fishing' ? fishSpots : woodTrees;

GatherNode? gatherNode(String id) =>
    woodTrees.where((n) => n.id == id).firstOrNull ?? fishSpots.where((n) => n.id == id).firstOrNull;

/// Woodcutting perks (08-Life-Skills "Woodcutting" perk table).
const woodDoubleLevel = 25, woodDoubleChance = 0.10; // 10% chance of double logs
const woodSeasonedLevel = 50, woodSeasonedFuel = 0.01; // Seasoned Wood: +1% alchemy success when wood is burned as fuel
const woodFastLevel = 75, woodFastMult = 0.85; // −15% action time
const woodMasterLevel = 99; // Forest Sage: +1 log per action

/// Fishing perks (08-Life-Skills "Fishing" perk table).
const fishPearlLevel = 25, fishPearlMult = 1.5; // +50% pearl chance
const fishDoubleLevel = 50, fishDoubleChance = 0.10; // 10% chance of a double catch
const fishFastLevel = 75, fishFastMult = 0.85; // −15% action time
const fishMasterLevel = 99, fishMasterPearlMult = 2.0; // Dragon Gate Angler: pearl chance ×2

/// Axes and rods (08-Life-Skills "Tools": the same ladder and recipe as the pickaxes, −8% action time per
/// tier, 1,500 Spirit Stones × 7^(tier − 1)). Starsilver and up wait for their ores (Mining 60+).
const axes = <ToolDef>[
  ToolDef('copper_axe', 'Copper Axe', 0, 0, {}, 1, skill: 'woodcutting'),
  ToolDef('iron_axe', 'Iron Axe', 1, 15, {'iron_ore': 20, 'ironwood': 10}, 2, skill: 'woodcutting'),
  ToolDef('spirit_crystal_axe', 'Spirit Crystal Axe', 2, 30, {'spirit_crystal': 20, 'phoenix_parasol_wood': 10}, 3, skill: 'woodcutting'),
  ToolDef('ice_jade_axe', 'Ice Jade Axe', 3, 45, {'ice_jade': 20, 'moon_cassia_wood': 10}, 4, skill: 'woodcutting'),
];
const rods = <ToolDef>[
  ToolDef('copper_rod', 'Copper Rod', 0, 0, {}, 1, skill: 'fishing'),
  ToolDef('iron_rod', 'Iron Rod', 1, 15, {'iron_ore': 20, 'ironwood': 10}, 2, skill: 'fishing'),
  ToolDef('spirit_crystal_rod', 'Spirit Crystal Rod', 2, 30, {'spirit_crystal': 20, 'phoenix_parasol_wood': 10}, 3, skill: 'fishing'),
  ToolDef('ice_jade_rod', 'Ice Jade Rod', 3, 45, {'ice_jade': 20, 'moon_cassia_wood': 10}, 4, skill: 'fishing'),
];

/// The tool ladder of a gathering skill.
List<ToolDef> toolsOf(String skill) => switch (skill) { 'woodcutting' => axes, 'fishing' => rods, _ => pickaxes };

/// Any tool (pickaxe, axe or rod) by id.
ToolDef? toolById(String id) {
  for (final l in const [pickaxes, axes, rods]) {
    for (final t in l) {
      if (t.id == id) return t;
    }
  }
  return null;
}

/// Tool art by skill and tier (art/ui/items: pickaxes and axes in drops/, rods in pills/).
String toolIconOf(String skill, int tier) {
  const names = ['copper', 'iron', 'spirit_crystal', 'ice_jade'];
  final n = names[tier.clamp(0, names.length - 1)];
  return switch (skill) { 'woodcutting' => 'items/drops/axe_$n', 'fishing' => 'items/pills/rod_$n', _ => 'items/drops/pickaxe_$n' };
}

// ---------------------------------------------------------------- Cooking
/// A Cooking recipe: a meal (a timed buff, one at a time) or pet food (content/pets.dart items).
/// Meal buff keys: hp | qi | atk | def | spd | all (HP, ATK, DEF, SPD) | critDmg | gather (Mining,
/// Woodcutting and Fishing speed) | fire (+Fire damage).
class CookRecipe {
  final String id; // = the item id it makes
  final String kind; // meal | pet
  final int level;
  final Map<String, int> inputs;
  final double seconds, xp;
  final Map<String, double> buff;
  final double buffSeconds;
  const CookRecipe(this.id, this.kind, this.level, this.inputs, this.seconds, this.xp, {this.buff = const {}, this.buffSeconds = 0});
  bool get isMeal => kind == 'meal';
  String get name => items[id]?.name ?? id;
}

const _hr = 3600.0;

const cookRecipes = <String, CookRecipe>{
  // meals (08-Life-Skills "Meals"). XP doubled in the balance pass of 2026-11-23: at the first table one slot took
  // ~278 h of cook time to Cooking 99 against the 120-150 h of the other life skills (Cooking has no tool and
  // only the 75 perk speeds it up; each cook also eats 2-3 ingredients from Fishing and Farming); now ~139 h.
  'grilled_silver_carp': CookRecipe('grilled_silver_carp', 'meal', 1, {'silver_carp': 2}, 15, 24, buff: {'hp': .10}, buffSeconds: 1 * _hr),
  'spirit_rice_porridge': CookRecipe('spirit_rice_porridge', 'meal', 5, {'spirit_rice': 3}, 20, 36, buff: {'qi': .05}, buffSeconds: 2 * _hr),
  'eel_soup': CookRecipe('eel_soup', 'meal', 15, {'spirit_eel': 2, 'spirit_grass': 2}, 30, 70, buff: {'atk': .15}, buffSeconds: 1 * _hr),
  'fire_lotus_tea': CookRecipe('fire_lotus_tea', 'meal', 20, {'fire_lotus': 1, 'spirit_grass': 2}, 30, 90, buff: {'gather': .10}, buffSeconds: 2 * _hr),
  'steamed_jade_koi': CookRecipe('steamed_jade_koi', 'meal', 30, {'jade_koi': 2, 'spirit_rice': 2}, 45, 160, buff: {'def': .20}, buffSeconds: 2 * _hr),
  'lava_crab_hotpot': CookRecipe('lava_crab_hotpot', 'meal', 45, {'lava_crab': 2, 'fire_lotus': 2}, 60, 300,
      buff: {'atk': .20, 'fire': .10}, buffSeconds: 2 * _hr),
  'star_shrimp_dumplings': CookRecipe('star_shrimp_dumplings', 'meal', 60, {'star_shrimp': 3, 'spirit_rice': 3}, 90, 640,
      buff: {'all': .15}, buffSeconds: 2 * _hr),
  'void_angler_sashimi': CookRecipe('void_angler_sashimi', 'meal', 75, {'void_angler': 2, 'snow_lotus': 1}, 120, 1200,
      buff: {'critDmg': .25, 'spd': .10}, buffSeconds: 3 * _hr),
  'dragon_carp_feast': CookRecipe('dragon_carp_feast', 'meal', 90, {'dragon_carp': 1, 'blood_ginseng': 2, 'spirit_rice': 5}, 180, 2200,
      buff: {'all': .25, 'qi': .10}, buffSeconds: 4 * _hr),
  // pet food (08-Life-Skills "Pet food"; the items and their pet XP are in content/pets.dart)
  'beast_chow': CookRecipe('beast_chow', 'pet', 1, {'beast_core_t1': 2, 'silver_carp': 1}, 15, 20),
  'spirit_beast_feast': CookRecipe('spirit_beast_feast', 'pet', 30, {'beast_core_t3': 2, 'jade_koi': 1}, 45, 160),
  'star_beast_feast': CookRecipe('star_beast_feast', 'pet', 60, {'beast_core_t5': 2, 'star_shrimp': 1}, 90, 640),
  'dragon_beast_feast': CookRecipe('dragon_beast_feast', 'pet', 75, {'beast_core_t6': 2, 'void_angler': 1}, 120, 1200),
};

List<CookRecipe> get meals => [for (final r in cookRecipes.values) if (r.isMeal) r];

/// Burn chance: 20% at the recipe's level, −1% per level above it, 0% at +20; burnt food gives 50% XP.
const cookBurnBase = 0.20, cookBurnStep = 0.01, cookBurnXp = 0.5;

/// Cooking perks (08-Life-Skills "Cooking" perk table).
const cookTwoLevel = 25, cookTwoChance = 0.10; // 10% chance to cook 2
const cookLongLevel = 50, cookLongBonus = 0.25; // meal duration +25%
const cookFastLevel = 75, cookFastMult = 0.80; // −20% cook time
const cookChefLevel = 99, cookChefEffect = 0.10; // Imperial Chef: meals +10% effect

/// The fish a quest pays at content tier T# (dq_fish "5 fish": Silver Carp T1, Spirit Eel T2, Jade Koi T3).
const fishByTier = ['silver_carp', 'silver_carp', 'spirit_eel', 'jade_koi', 'lava_crab', 'star_shrimp', 'void_angler']; // T4-T6: v1.0 realms 6-8

/// Buff id prefix of the active meal in GameState.buffs ('meal:eel_soup').
const mealBuffPrefix = 'meal:';

// ---------------------------------------------------------------- items
/// Items these skills make: wood T4-T7, fish, pearls (Spirit Pearl is in content/items.dart), meals.
/// Art not drawn yet (stand-ins until it is): World Tree Branch (Void Willow), Dragon Carp (Silver
/// Carp), Dragon Pearl (Star Pearl), Void Angler Sashimi (Steamed Jade Koi), Dragon Carp Feast (Lava Crab Hotpot).
const _lm = 'items/materials/', _lt = 'items/techniques/';
const lifeItems = <String, ItemDef>{
  // wood (00-Registry §5 "Woodcutting")
  'moon_cassia_wood': ItemDef('moon_cassia_wood', 'Moon Cassia Wood', '${_lm}wood_moon_cassia', ItemKind.material),
  'thunderstruck_peach_wood': ItemDef('thunderstruck_peach_wood', 'Thunderstruck Peach Wood', '${_lm}wood_thunderstruck_peach', ItemKind.material),
  'void_willow': ItemDef('void_willow', 'Void Willow', '${_lm}wood_void_willow', ItemKind.material),
  'world_tree_branch': ItemDef('world_tree_branch', 'World Tree Branch', '${_lm}wood_void_willow', ItemKind.material),
  // fish (00-Registry §5 "Fishing")
  'silver_carp': ItemDef('silver_carp', 'Silver Carp', '${_lm}fish_silver_carp', ItemKind.material, desc: 'Cooking: Grilled Silver Carp, Beast Chow'),
  'spirit_eel': ItemDef('spirit_eel', 'Spirit Eel', '${_lm}fish_spirit_eel', ItemKind.material, desc: 'Cooking: Eel Soup'),
  'jade_koi': ItemDef('jade_koi', 'Jade Koi', '${_lm}fish_jade_koi', ItemKind.material, desc: 'Cooking: Steamed Jade Koi, Spirit Beast Feast'),
  'lava_crab': ItemDef('lava_crab', 'Lava Crab', '${_lm}fish_lava_crab', ItemKind.material, desc: 'Cooking: Lava Crab Hotpot'),
  'star_shrimp': ItemDef('star_shrimp', 'Star Shrimp', '${_lm}fish_star_shrimp', ItemKind.material, desc: 'Cooking: Star Shrimp Dumplings'),
  'void_angler': ItemDef('void_angler', 'Void Angler', '${_lm}fish_void_angler', ItemKind.material, desc: 'Cooking: Void Angler Sashimi'),
  'dragon_carp': ItemDef('dragon_carp', 'Dragon Carp', '${_lm}fish_silver_carp', ItemKind.material, desc: 'Cooking: Dragon Carp Feast'),
  // pearls (rare catches): accessories at the Forge, pet evolution, high pills
  'moon_pearl': ItemDef('moon_pearl', 'Moon Pearl', '${_lm}pearl_moon', ItemKind.material, desc: 'Forge accessories T3-T4 · Jade Rabbit evolution'),
  'star_pearl': ItemDef('star_pearl', 'Star Pearl', '${_lm}pearl_star', ItemKind.material, desc: 'Forge accessories T5-T6'),
  'dragon_pearl': ItemDef('dragon_pearl', 'Dragon Pearl', '${_lm}pearl_star', ItemKind.material, desc: 'Forge accessories T7+'),
  // meals (eat from the Cooking screen or the Bag; one meal at a time)
  'grilled_silver_carp': ItemDef('grilled_silver_carp', 'Grilled Silver Carp', '${_lt}meal_grilled_silver_carp', ItemKind.material,
      desc: 'Meal · +10% Max HP, 1 h'),
  'spirit_rice_porridge': ItemDef('spirit_rice_porridge', 'Spirit Rice Porridge', '${_lt}meal_spirit_rice_porridge', ItemKind.material,
      desc: 'Meal · +5% Qi rate, 2 h'),
  'eel_soup': ItemDef('eel_soup', 'Eel Soup', '${_lt}meal_eel_soup', ItemKind.material, desc: 'Meal · +15% ATK, 1 h'),
  'fire_lotus_tea': ItemDef('fire_lotus_tea', 'Fire Lotus Tea', '${_lt}meal_fire_lotus_tea', ItemKind.material, desc: 'Meal · +10% gathering speed, 2 h'),
  'steamed_jade_koi': ItemDef('steamed_jade_koi', 'Steamed Jade Koi', '${_lt}meal_steamed_jade_koi', ItemKind.material, desc: 'Meal · +20% DEF, 2 h'),
  'lava_crab_hotpot': ItemDef('lava_crab_hotpot', 'Lava Crab Hotpot', '${_lt}meal_lava_crab_hotpot', ItemKind.material,
      desc: 'Meal · +20% ATK, +10% Fire damage, 2 h'),
  'star_shrimp_dumplings': ItemDef('star_shrimp_dumplings', 'Star Shrimp Dumplings', '${_lt}meal_star_shrimp_dumplings', ItemKind.material,
      desc: 'Meal · +15% all stats, 2 h'),
  'void_angler_sashimi': ItemDef('void_angler_sashimi', 'Void Angler Sashimi', '${_lt}meal_steamed_jade_koi', ItemKind.material,
      desc: 'Meal · +25% Crit Dmg, +10% SPD, 3 h'),
  'dragon_carp_feast': ItemDef('dragon_carp_feast', 'Dragon Carp Feast', '${_lt}meal_lava_crab_hotpot', ItemKind.material,
      desc: 'Meal · +25% all stats, +10% Qi rate, 4 h'),
};

/// Pet food art (the pet items in content/pets.dart still draw the Beast Growth Pill; the Cooking
/// screen shows the drawn dishes). Dragon-Grade has no drawing yet: the Star-Grade one stands in.
const petFoodIcon = {
  'beast_chow': '${_lt}petfood_beast_chow',
  'spirit_beast_feast': '${_lt}petfood_spirit_beast_feast',
  'star_beast_feast': '${_lt}petfood_star_grade_feast',
  'dragon_beast_feast': '${_lt}petfood_star_grade_feast',
};
