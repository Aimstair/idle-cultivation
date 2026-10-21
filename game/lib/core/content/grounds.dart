// Cultivation Grounds: Meditation Sites and Training Grounds (content/15-Cultivation-Grounds).
// M1 ships the two starting grounds and the 8 grounds of maps 1-8.
part of '../data.dart';

class GroundDef {
  final String id, name, kind; // kind: meditate | train
  final double mult; // x Qi rate (meditate) or x Tempering rate (train)
  final int minRealm, minLevel; // usable from this realm and level (where its combat map starts)
  /// Legacy M0 picture under assets/img (kept so the M0 screens never miss an image).
  final String? image;
  /// M1 background under assets/m1 (build_assets.py --m1).
  final String art;
  final Elem element; // Meditation Sites: +10% with a cultivation method of the same element
  final String? focus; // Training Grounds: exercise id with +50% mastery XP
  final int map; // combat map whose boss first clear unlocks it; 0 = starting ground
  final String? mapName, bossName; // for "Defeat Frost Qilin in Frozen Abyss" (00-Registry §3)
  final double upkeep; // Spirit Stones per hour (from SF; none in M1)
  const GroundDef({required this.id, required this.name, required this.kind, required this.mult, required this.minRealm,
      this.minLevel = 1, this.image, required this.art, this.element = Elem.none, this.focus, this.map = 0, this.mapName,
      this.bossName, this.upkeep = 0});

  bool get starting => map == 0;
  bool get meditate => kind == 'meditate';
}

/// +10% when a Meditation Site's element matches the equipped method (15-Cultivation-Grounds).
const groundElementBonus = 0.10;

const grounds = <GroundDef>[
  GroundDef(id: 'humble_hut', name: 'Humble Hut', kind: 'meditate', mult: 1.00, minRealm: 0,
      image: 'ground_humble_hut', art: 'bg/grounds/ground00a_humble_hut'),
  GroundDef(id: 'village_courtyard', name: 'Village Courtyard', kind: 'train', mult: 1.00, minRealm: 1,
      image: 'ground_village_courtyard', art: 'bg/grounds/ground00b_village_courtyard'),
  GroundDef(id: 'bamboo_hermitage', name: 'Bamboo Grove Hermitage', kind: 'meditate', mult: 1.10, minRealm: 0, minLevel: 5,
      image: 'ground_bamboo_hermitage', art: 'bg/grounds/ground01_bamboo_grove_hermitage', element: Elem.wood,
      map: 1, mapName: 'Misty Bamboo Grove', bossName: 'Bamboo Viper King'),
  GroundDef(id: 'pass_fort_drill_yard', name: 'Pass Fort Drill Yard', kind: 'train', mult: 1.10, minRealm: 1, minLevel: 7,
      image: 'ground_village_courtyard', art: 'bg/grounds/ground02_pass_fort_drill_yard', focus: 'stone_lifting',
      map: 2, mapName: 'Bandit Pass', bossName: 'Bandit Chief Zhao'),
  GroundDef(id: 'moonlit_lake_pavilion', name: 'Moonlit Lake Pavilion', kind: 'meditate', mult: 1.20, minRealm: 3,
      image: 'ground_humble_hut', art: 'bg/grounds/ground03_moonlit_lake_pavilion', element: Elem.water,
      map: 3, mapName: 'Moonlit Lake', bossName: 'Lake Serpent'),
  GroundDef(id: 'ember_hot_springs', name: 'Ember Hot Springs', kind: 'train', mult: 1.25, minRealm: 3, minLevel: 4,
      image: 'ground_village_courtyard', art: 'bg/grounds/ground04_ember_hot_springs', focus: 'waterfall_endurance',
      map: 4, mapName: 'Ember Hills', bossName: 'Flame Ape'),
  GroundDef(id: 'ruined_meditation_hall', name: 'Ruined Meditation Hall', kind: 'meditate', mult: 1.30, minRealm: 3, minLevel: 8,
      image: 'ground_humble_hut', art: 'bg/grounds/ground05_ruined_meditation_hall', element: Elem.earth,
      map: 5, mapName: 'Old Sect Ruins', bossName: 'Fallen Elder'),
  GroundDef(id: 'thunderstruck_summit', name: 'Thunderstruck Summit', kind: 'train', mult: 1.35, minRealm: 4, minLevel: 2,
      image: 'ground_village_courtyard', art: 'bg/grounds/ground06_thunderstruck_summit', focus: 'iron_sand_palm',
      map: 6, mapName: 'Thunder Peak', bossName: 'Thunder Hawk'),
  GroundDef(id: 'venom_steeped_pools', name: 'Venom-Steeped Pools', kind: 'train', mult: 1.45, minRealm: 4, minLevel: 5,
      image: 'ground_village_courtyard', art: 'bg/grounds/ground07_venom_steeped_pools', focus: 'waterfall_endurance',
      map: 7, mapName: 'Poison Marsh', bossName: 'Thousand-Year Toad'),
  GroundDef(id: 'glacial_cave_of_stillness', name: 'Glacial Cave of Stillness', kind: 'meditate', mult: 1.50, minRealm: 4, minLevel: 8,
      image: 'ground_humble_hut', art: 'bg/grounds/ground08_glacial_cave_of_stillness', element: Elem.water,
      map: 8, mapName: 'Frozen Abyss', bossName: 'Frost Qilin'),
];

GroundDef groundById(String id) => grounds.firstWhere((g) => g.id == id);

/// The ground unlocked by the first clear of combat map [map] (1-based), if any.
GroundDef? groundForMap(int map) {
  for (final g in grounds) {
    if (g.map == map) return g;
  }
  return null;
}
