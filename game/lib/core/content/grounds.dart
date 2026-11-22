// Cultivation Grounds: Meditation Sites and Training Grounds (content/15-Cultivation-Grounds).
// M1 ships the two starting grounds and the 8 grounds of maps 1-8.
part of '../data.dart';

class GroundDef {
  final String id, nameEn, kind; // kind: meditate | train
  final double mult; // x Qi rate (meditate) or x Tempering rate (train)
  final int minRealm, minLevel; // usable from this realm and level (where its combat map starts)
  /// Legacy M0 picture under assets/img (kept so the M0 screens never miss an image).
  final String? image;
  /// M1 background under assets/m1 (build_assets.py --m1).
  final String art;
  final Elem element; // Meditation Sites: +10% with a cultivation method of the same element
  final String? focus; // Training Grounds: exercise id with +50% mastery XP
  final int map; // combat map whose boss first clear unlocks it; 0 = starting ground
  final String? mapNameEn, bossNameEn; // for "Defeat Frost Qilin in Frozen Abyss" (00-Registry §3)
  final double upkeep; // Spirit Stones per hour (from SF; none in M1)
  const GroundDef({required this.id, required String name, required this.kind, required this.mult, required this.minRealm,
      this.minLevel = 1, this.image, required this.art, this.element = Elem.none, this.focus, this.map = 0, String? mapName,
      String? bossName, this.upkeep = 0}) : nameEn = name, mapNameEn = mapName, bossNameEn = bossName;
  String get name => ContentText.t('ground.$id.name', nameEn);
  String? get mapName => mapNameEn == null ? null : ContentText.t('ground.$id.mapName', mapNameEn!);
  String? get bossName => bossNameEn == null ? null : ContentText.t('ground.$id.bossName', bossNameEn!);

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
  // ---- M2 (v1.0): the grounds of maps 9-17. Upkeep from SF (Spirit Stones per hour while in use); the
  // exercise focus ids shadow_footwork and golden_bell_cover come with the M2 body work.
  GroundDef(id: 'sunscorch_dunes', name: 'Sunscorch Dunes', kind: 'train', mult: 1.60, minRealm: 5,
      art: 'bg/grounds/ground09_sunscorch_dunes', focus: 'shadow_footwork', map: 9, mapName: 'Crimson Desert', bossName: 'Sand Wyrm'),
  GroundDef(id: 'yin_spirit_altar', name: 'Yin Spirit Altar', kind: 'meditate', mult: 1.65, minRealm: 5, minLevel: 4,
      art: 'bg/grounds/ground10_yin_spirit_altar', element: Elem.earth, map: 10, mapName: 'Ghost Mist Forest', bossName: 'Corpse King'),
  GroundDef(id: 'tidal_reef_platform', name: 'Tidal Reef Platform', kind: 'train', mult: 1.75, minRealm: 5, minLevel: 7,
      art: 'bg/grounds/ground11_tidal_reef_platform', focus: 'stone_lifting', map: 11, mapName: 'Azure Sea Isles', bossName: 'Kraken Matriarch'),
  GroundDef(id: 'cloud_sea_peak', name: 'Cloud Sea Peak', kind: 'meditate', mult: 1.90, minRealm: 6,
      art: 'bg/grounds/ground12_cloud_sea_peak', element: Elem.metal, map: 12, mapName: 'Sky Bridge Peaks', bossName: 'Golden Roc',
      upkeep: 70000),
  GroundDef(id: 'volcano_crater_forge', name: 'Volcano Crater Forge', kind: 'train', mult: 1.95, minRealm: 6, minLevel: 4,
      art: 'bg/grounds/ground13_volcano_crater_forge', focus: 'iron_sand_palm', map: 13, mapName: 'Scorched Volcano',
      bossName: 'Lava Salamander Lord', upkeep: 84000),
  GroundDef(id: 'primal_spirit_spring', name: 'Primal Spirit Spring', kind: 'meditate', mult: 2.05, minRealm: 6, minLevel: 7,
      art: 'bg/grounds/ground14_primal_spirit_spring', element: Elem.wood, map: 14, mapName: 'Spirit Beast Plains',
      bossName: 'Ancient Ape Sovereign', upkeep: 98000),
  GroundDef(id: 'void_rift_edge', name: 'Void Rift Edge', kind: 'train', mult: 2.20, minRealm: 7,
      art: 'bg/grounds/ground15_void_rift_edge', focus: 'shadow_footwork', map: 15, mapName: 'Shattered Realm', bossName: 'Void Golem',
      upkeep: 500000),
  GroundDef(id: 'starlight_observatory', name: 'Starlight Observatory', kind: 'meditate', mult: 2.30, minRealm: 7, minLevel: 4,
      art: 'bg/grounds/ground16_starlight_observatory', element: Elem.water, map: 16, mapName: 'Star Sea Ruins',
      bossName: 'Star-Eater Leviathan', upkeep: 590000),
  GroundDef(id: 'demon_slaying_wall', name: 'Demon-Slaying Wall', kind: 'train', mult: 2.45, minRealm: 7, minLevel: 7,
      art: 'bg/grounds/ground17_demon_slaying_wall', focus: 'golden_bell_cover', map: 17, mapName: 'Demon Border', bossName: 'Demon General',
      upkeep: 690000),
];

GroundDef groundById(String id) => grounds.firstWhere((g) => g.id == id);

/// The ground unlocked by the first clear of combat map [map] (1-based), if any.
GroundDef? groundForMap(int map) {
  for (final g in grounds) {
    if (g.map == map) return g;
  }
  return null;
}
