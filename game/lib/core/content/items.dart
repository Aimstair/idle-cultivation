// Items, rarities and gear stat ranges (content/05-Equipment).
part of '../data.dart';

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
