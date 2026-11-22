// Mining nodes, pickaxes and the Mining perks (content/08-Life-Skills "Mining" and "Tools",
// 00-Registry §5 "Mining"; boards F40, F41). Rows tagged m2 have outputs that only exist from v1.0
// (Starsilver, Void Stone, Dragon-Vein Jade); F41 shows them sealed behind their level.
part of '../data.dart';

class MiningNode {
  final String id, nameEn;
  final int level; // Mining level needed
  final double seconds; // action time before tools
  final double xp; // XP per action
  final String ore; // item id of the main yield (display name for m2 rows)
  final int tier; // ore tier (00-Registry §5)
  /// Rare drop: an item id, or null for Spirit Stones.
  final String? rareItem;
  final int rareCount;
  final double rareChance;
  final bool m2;
  const MiningNode(this.id, this.nameEn, this.level, this.seconds, this.xp, this.ore, this.tier,
      {this.rareItem, this.rareCount = 1, required this.rareChance, this.m2 = false});
  String get name => ContentText.t('mine.$id.name', nameEn);
  bool get rareIsStones => rareItem == null;
}

const miningNodes = <MiningNode>[
  MiningNode('copper_vein', 'Copper Vein', 1, 10, 8, 'copper_ore', 1, rareCount: 5, rareChance: 0.02),
  MiningNode('iron_vein', 'Iron Vein', 15, 15, 20, 'iron_ore', 2, rareCount: 20, rareChance: 0.02),
  MiningNode('spirit_crystal_vein', 'Spirit Crystal Vein', 25, 20, 35, 'spirit_crystal', 3, rareItem: 'refining_stone', rareChance: 0.01),
  MiningNode('thunder_rock', 'Thunder Rock', 40, 30, 75, 'thunder_crystal', 3, rareItem: 'refining_stone', rareChance: 0.015),
  MiningNode('glacial_vein', 'Glacial Vein', 50, 35, 120, 'ice_jade', 4, rareItem: 'refining_stone', rareChance: 0.02),
  // v1.0: Starsilver feeds the Jade Flesh -> Golden Body gate and the Void Pill (content/ascent.dart)
  MiningNode('starsilver_lode', 'Starsilver Lode', 60, 45, 220, 'starsilver', 5, rareItem: 'dao_pattern_stone', rareChance: 0.002),
  MiningNode('void_fissure', 'Void Fissure', 75, 60, 420, 'Void Stone', 6, rareItem: 'dao_pattern_stone', rareChance: 0.003, m2: true),
  MiningNode('dragon_vein', 'Dragon Vein', 90, 75, 750, 'Dragon-Vein Jade', 7, rareItem: 'dao_pattern_stone', rareChance: 0.005, m2: true),
];

MiningNode miningNode(String id) => miningNodes.firstWhere((n) => n.id == id);

/// Rare focus: ×2 rare-drop chance at −40% main yield (08-Life-Skills "Gathering focus").
const rareFocusChanceMult = 2.0, rareFocusYield = 0.6;

/// Mining perks by skill level (08-Life-Skills "Mining" perk table).
const miningDoubleLevel = 25, miningDoubleChance = 0.10;
const miningBonusLevel = 50, miningBonusChance = 0.01, miningBonusMult = 10.0;
const miningFastLevel = 75, miningFastMult = 0.85;
const miningMasterLevel = 99; // title Earth Vein Master, +1 ore per action

/// The bonus-stone perk pays 10× the node's Spirit Stone rare drop. Nodes whose rare drop is not
/// stones use the last stone-paying node's amount (Iron Vein, 20) — assumption, the doc is silent.
int miningBonusStones(MiningNode n) => (miningBonusMult * (n.rareIsStones ? n.rareCount : 20)).round();

/// Pickaxes (08-Life-Skills "Tools"): each tier −8% action time, cumulative along the ladder.
class ToolDef {
  final String id, nameEn;
  final int tier; // 0 = Copper (starter); the ladder step
  final int forging; // Forging level to forge it
  final Map<String, int> materials;
  final int itemTier; // gear tier of the recipe (stones, craft time, XP)
  final bool m2;
  final String skill; // mining | woodcutting | fishing (axes and rods: content/life_skills.dart)
  const ToolDef(this.id, this.nameEn, this.tier, this.forging, this.materials, this.itemTier, {this.m2 = false, this.skill = 'mining'});
  String get name => ContentText.t('tool.$id.name', nameEn);
}

const pickaxes = <ToolDef>[
  ToolDef('copper_pickaxe', 'Copper Pickaxe', 0, 0, {}, 1),
  ToolDef('iron_pickaxe', 'Iron Pickaxe', 1, 15, {'iron_ore': 20, 'ironwood': 10}, 2),
  ToolDef('spirit_crystal_pickaxe', 'Spirit Crystal Pickaxe', 2, 30, {'spirit_crystal': 20, 'phoenix_parasol_wood': 10}, 3),
  // Ice Jade (Forging 45): Moon Cassia Wood comes from Woodcutting (Moon Cassia Tree, level 45)
  ToolDef('ice_jade_pickaxe', 'Ice Jade Pickaxe', 3, 45, {'ice_jade': 20, 'moon_cassia_wood': 10}, 4),
];
const toolTimeStep = 0.08;
