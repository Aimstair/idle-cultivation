// Spirit Fields + Farming (content/10-Spirit-Fields, 02-Systems §8, 00-Registry §1/§5; board F44):
// nine plots in a 3×3 grid, soil quality, the herb/seed table, cross-pollination, tending,
// fertilizer, speed-ups and the mastery perks. Fields don't use a worker slot. Rules: sim/fields.dart.
part of '../data.dart';

/// Plots 1-9 (10-Spirit-Fields "Plots"): the Farming level and Spirit Stone price (plots 1-2 free at GC 1).
class PlotDef {
  final int level;
  final double price;
  const PlotDef(this.level, this.price);
}

const fieldPlots = <PlotDef>[
  PlotDef(0, 0), PlotDef(0, 0), PlotDef(5, 150000), PlotDef(15, 600000), PlotDef(25, 2e6), // plots 3-4 raised 2026-10-22
  PlotDef(40, 6e6), PlotDef(55, 20e6), PlotDef(70, 60e6), PlotDef(85, 200e6),
];
const fieldGridSize = 3;

/// Soil quality (10-Spirit-Fields "Soil Quality").
class SoilDef {
  final String id, nameEn;
  final int level;
  final double stones;
  final Map<String, int> items;
  final double yield, grow, cross;
  const SoilDef(this.id, this.nameEn, this.level, this.stones, this.items, this.yield, this.grow, this.cross);
  String get name => ContentText.t('soil.$id.name', nameEn);
}

const soils = <SoilDef>[
  SoilDef('common', 'Common', 0, 0, {}, 1.0, 1.0, .03),
  SoilDef('fertile', 'Fertile', 20, 500000, {'beast_core_t4': 10}, 1.2, 1.0, .04),
  SoilDef('spirit', 'Spirit', 45, 15e6, {'beast_core_t5': 20, 'spirit_crystal': 50}, 1.4, .9, .05),
  SoilDef('immortal', 'Immortal', 80, 1e9, {'beast_core_t7': 30, 'dragon_vein_jade': 20}, 1.75, .8, .07),
];

/// One herb and its seed (10-Spirit-Fields "Seeds & Herbs"; tiers from 00-Registry §5).
class HerbDef {
  final String id; // the herb item
  final int level, tier;
  final double seconds;
  final int minYield, maxYield;
  final double plantXp, harvestXp;
  /// Nine-Leaf Immortal Grass: 1, with a 25% chance of 2.
  final double extraChance;
  final bool starter; // Starter ×5 seeds
  const HerbDef(this.id, this.level, this.tier, this.seconds, this.minYield, this.maxYield, this.plantXp, this.harvestXp,
      {this.extraChance = 0, this.starter = false});
  String get seed => 'seed_$id';
}

const _h = 3600.0;

const herbs = <HerbDef>[
  HerbDef('spirit_grass', 1, 1, .5 * _h, 4, 6, 5, 20, starter: true),
  HerbDef('spirit_rice', 5, 1, 1 * _h, 6, 8, 8, 35, starter: true),
  HerbDef('fire_lotus', 15, 2, 2 * _h, 2, 3, 20, 90),
  HerbDef('purple_cloud_grass', 30, 3, 3 * _h, 2, 3, 45, 200),
  HerbDef('snow_lotus', 45, 4, 4 * _h, 2, 2, 90, 400),
  HerbDef('soul_lotus', 55, 4, 6 * _h, 1, 2, 150, 700),
  HerbDef('blood_ginseng', 60, 5, 8 * _h, 1, 2, 220, 1000),
  HerbDef('star_orchid', 75, 6, 10 * _h, 1, 1, 450, 2000),
  HerbDef('nine_leaf_grass', 90, 7, 12 * _h, 1, 1, 1000, 5000, extraChance: .25),
];

HerbDef? herbDef(String id) {
  for (final h in herbs) {
    if (h.id == id || h.seed == id) return h;
  }
  return null;
}

const starterSeeds = 5;
/// Every harvest returns 1 seed, plus a 20% chance of a 2nd.
const seedReturnExtra = 0.20;
/// Tend: −10% remaining grow time, once per growth cycle, online only.
const tendCut = 0.10;
/// Fertilizer: a Beast Core of tier ≥ the herb's gives +25% yield; Pill Residue +15% yield and −10% grow time.
const fertCoreYield = 0.25, fertResidueYield = 0.15, fertResidueGrow = 0.10;
/// Mastery perks (10-Spirit-Fields "Mastery Perks").
const farmExtraLevel = 25, farmExtraChance = 0.10; // 10% chance of +1 yield
const farmAutoLevel = 50; // auto-harvest & replant (same seed, if in stock), even offline
const farmFastLevel = 75, farmFastCut = 0.15; // −15% grow time
const farmMasterLevel = 99; // Herb King: cross-pollination ×2
/// Speed-ups (05-Monetization): rewarded ad or 10 Jade, −30 min per use on one timer (shares the ad cap).
const fieldSpeedupSeconds = 1800.0;

/// Field items: seeds, the higher herbs (Farming 55+) and Pill Residue (07-Alchemy failures).
const _fm = 'items/materials/';
const fieldItems = <String, ItemDef>{
  'soul_lotus': ItemDef('soul_lotus', 'Soul Lotus', '${_fm}herb_soul_lotus', ItemKind.material),
  'blood_ginseng': ItemDef('blood_ginseng', 'Blood Ginseng', '${_fm}herb_blood_ginseng', ItemKind.material),
  'star_orchid': ItemDef('star_orchid', 'Star Orchid', '${_fm}herb_star_orchid', ItemKind.material),
  'nine_leaf_grass': ItemDef('nine_leaf_grass', 'Nine-Leaf Immortal Grass', '${_fm}herb_star_orchid', ItemKind.material),
  'seed_spirit_grass': ItemDef('seed_spirit_grass', 'Spirit Grass Seed', '${_fm}herb_spirit_grass', ItemKind.material, desc: 'Plant in a Spirit Field'),
  'seed_spirit_rice': ItemDef('seed_spirit_rice', 'Spirit Rice Seed', '${_fm}herb_spirit_rice', ItemKind.material, desc: 'Plant in a Spirit Field'),
  'seed_fire_lotus': ItemDef('seed_fire_lotus', 'Fire Lotus Seed', '${_fm}herb_fire_lotus', ItemKind.material, desc: 'Plant in a Spirit Field'),
  'seed_purple_cloud_grass': ItemDef('seed_purple_cloud_grass', 'Purple Cloud Grass Seed', '${_fm}herb_purple_cloud_grass', ItemKind.material,
      desc: 'Plant in a Spirit Field'),
  'seed_snow_lotus': ItemDef('seed_snow_lotus', 'Snow Lotus Seed', '${_fm}herb_snow_lotus', ItemKind.material, desc: 'Plant in a Spirit Field'),
  'seed_soul_lotus': ItemDef('seed_soul_lotus', 'Soul Lotus Seed', '${_fm}herb_soul_lotus', ItemKind.material, desc: 'Plant in a Spirit Field'),
  'seed_blood_ginseng': ItemDef('seed_blood_ginseng', 'Blood Ginseng Seed', '${_fm}herb_blood_ginseng', ItemKind.material, desc: 'Plant in a Spirit Field'),
  'seed_star_orchid': ItemDef('seed_star_orchid', 'Star Orchid Seed', '${_fm}herb_star_orchid', ItemKind.material, desc: 'Plant in a Spirit Field'),
  'seed_nine_leaf_grass': ItemDef('seed_nine_leaf_grass', 'Nine-Leaf Immortal Grass Seed', '${_fm}herb_star_orchid', ItemKind.material,
      desc: 'Plant in a Spirit Field'),
  'pill_residue': ItemDef('pill_residue', 'Pill Residue', '${_fm}seed_pouch', ItemKind.material,
      desc: 'Spirit Field fertilizer: +15% yield, −10% grow time'),
};
