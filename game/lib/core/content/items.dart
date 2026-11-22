// Items: gear bases T1-T3 (7 slots), materials, boss drops, pills and baths, plus the gear tables
// (rarity, main stats, enhancement, salvage, bag). Sources: content/05-Equipment, content/00-Registry §5,
// content/03-Combat-Maps A12, content/07-Alchemy (pill ids and effects only; recipes live with the
// life skills), content/02-Body (baths).
// `icon` is the path under assets/m1/ui/ without extension (from art/ui/<icon>.svg via tool/assets_m1.txt).
part of '../data.dart';

enum ItemKind { sword, robe, bracers, boots, material, pill, talisman, ring, pendant }

enum Rarity { mortal, spirit, earth, heaven, immortal }

const rarityNames = TrList('rarity', ['Mortal', 'Spirit', 'Earth', 'Heaven', 'Immortal']);

class ItemDef {
  final String id, nameEn, icon;
  final ItemKind kind;
  final int tier; // gear tier T1-T3 (0 for non-gear); sets the realm requirement
  final String? swordType; // jian | saber | great | twin | legendary
  final String descEn; // the doc's effect line (pills, special materials)
  final double hpPct, qiPct; // restoration pills: share of Max HP / Max Qi restored
  const ItemDef(this.id, this.nameEn, this.icon, this.kind,
      {this.tier = 0, this.swordType, String desc = '', this.hpPct = 0, this.qiPct = 0}) : descEn = desc;
  String get name => ContentText.t('item.$id.name', nameEn);
  String get desc => descEn.isEmpty ? '' : ContentText.t('item.$id.desc', descEn);
  bool get isGear => gearSlots.contains(kind);
  bool get stacks => kind == ItemKind.material || kind == ItemKind.pill;
  bool get isAccessory => kind == ItemKind.talisman || kind == ItemKind.ring || kind == ItemKind.pendant;
  /// Required realm index (05-Equipment: T1 MO, T2 FE, T3 GC, T4 NS, T5 SF, T6 VB).
  int get reqRealm => tier <= 1 ? 0 : tier + 1;
}

const _sw = 'items/swords/', _ar = 'items/armor/', _ma = 'items/materials/', _dr = 'items/drops/', _pi = 'items/pills/';

const items = <String, ItemDef>{
  ...petItems, ...fieldItems, // M2: eggs, pet food and pills (content/pets.dart), seeds, herbs, Pill Residue (content/fields.dart)
  ...ascentItems, // v1.0 realms 6-8: gate pills, baths, tribulation pills and their materials (content/ascent.dart)
  ...itemsM2, // M2 world: gear T4-T6, Flying Swords, the D2 legendary, maps 9-17 materials and drops (content/items_m2.dart)
  ...lifeItems, // M2: wood T4-T7, fish, pearls and meals (content/life_skills.dart)
  // ---- swords (05-Equipment "Sword list by tier"; M1 = T1-T3)
  'iron_jian': ItemDef('iron_jian', 'Iron Jian', '${_sw}jian_t1_iron', ItemKind.sword, tier: 1, swordType: 'jian'),
  'bamboo_saber': ItemDef('bamboo_saber', 'Bamboo-Cutter Saber', '${_sw}saber_t1_bamboo_cutter', ItemKind.sword, tier: 1, swordType: 'saber'),
  'copper_greatsword': ItemDef('copper_greatsword', 'Copper Greatsword', '${_sw}great_t1_copper', ItemKind.sword, tier: 1, swordType: 'great'),
  'viper_twin_fangs': ItemDef('viper_twin_fangs', 'Viper Twin Fangs', '${_sw}twin_t1_viper_fangs', ItemKind.sword, tier: 1, swordType: 'twin'),
  'bandit_twin_hooks': ItemDef('bandit_twin_hooks', 'Bandit Twin Hooks', '${_sw}twin_t2_bandit_hooks', ItemKind.sword, tier: 2, swordType: 'twin'),
  'spirit_steel_jian': ItemDef('spirit_steel_jian', 'Spirit Steel Jian', '${_sw}jian_t2_spirit_steel', ItemKind.sword, tier: 2, swordType: 'jian'),
  'moonlit_saber': ItemDef('moonlit_saber', 'Moonlit Saber', '${_sw}saber_t2_moonlit', ItemKind.sword, tier: 2, swordType: 'saber'),
  'ember_greatsword': ItemDef('ember_greatsword', 'Ember Greatsword', '${_sw}great_t2_ember', ItemKind.sword, tier: 2, swordType: 'great'),
  'serpent_twin_blades': ItemDef('serpent_twin_blades', 'Serpent Twin Blades', '${_sw}twin_t2_serpent_blades', ItemKind.sword, tier: 2, swordType: 'twin'),
  'thunder_crystal_jian': ItemDef('thunder_crystal_jian', 'Thunder Crystal Jian', '${_sw}jian_t3_thunder_crystal', ItemKind.sword, tier: 3, swordType: 'jian'),
  'frostbite_saber': ItemDef('frostbite_saber', 'Frostbite Saber', '${_sw}saber_t3_frostbite', ItemKind.sword, tier: 3, swordType: 'saber'),
  'thunder_hawk_greatsword': ItemDef('thunder_hawk_greatsword', 'Thunder Hawk Greatsword', '${_sw}great_t3_thunder_hawk', ItemKind.sword, tier: 3, swordType: 'great'),
  'toad_venom_twins': ItemDef('toad_venom_twins', 'Toad-Venom Twins', '${_sw}twin_t3_toad_venom', ItemKind.sword, tier: 3, swordType: 'twin'),
  'thunder_hawks_talon': ItemDef('thunder_hawks_talon', "Thunder Hawk's Talon", '${_sw}leg_thunder_hawks_talon', ItemKind.sword, tier: 3, swordType: 'legendary',
      desc: 'Crits chain lightning to 2 more enemies for 60% damage'),
  'frost_qilin_horn_blade': ItemDef('frost_qilin_horn_blade', 'Frost Qilin Horn Blade', '${_sw}leg_frost_qilin_horn_blade', ItemKind.sword, tier: 3, swordType: 'legendary',
      desc: 'Hits have a 10% chance to Freeze. +20% damage to frozen enemies'),
  // ---- armour (names on the boards are rarity + slot: "Earth Robe"); T1 keeps the M0 ids
  'hemp_robe': ItemDef('hemp_robe', 'Robe', '${_ar}robe_t1', ItemKind.robe, tier: 1),
  'robe_t2': ItemDef('robe_t2', 'Robe', '${_ar}robe_t2', ItemKind.robe, tier: 2),
  'robe_t3': ItemDef('robe_t3', 'Robe', '${_ar}robe_t3', ItemKind.robe, tier: 3),
  'leather_bracers': ItemDef('leather_bracers', 'Bracers', '${_ar}bracers_t1', ItemKind.bracers, tier: 1),
  'bracers_t2': ItemDef('bracers_t2', 'Bracers', '${_ar}bracers_t2', ItemKind.bracers, tier: 2),
  'bracers_t3': ItemDef('bracers_t3', 'Bracers', '${_ar}bracers_t3', ItemKind.bracers, tier: 3),
  'cloth_boots': ItemDef('cloth_boots', 'Boots', '${_ar}boots_t1', ItemKind.boots, tier: 1),
  'boots_t2': ItemDef('boots_t2', 'Boots', '${_ar}boots_t2', ItemKind.boots, tier: 2),
  'boots_t3': ItemDef('boots_t3', 'Boots', '${_ar}boots_t3', ItemKind.boots, tier: 3),
  // ---- accessories (no main stat; 1-3 random stats from the slot pool)
  'talisman_t1': ItemDef('talisman_t1', 'Talisman', '${_ar}talisman_t1', ItemKind.talisman, tier: 1),
  'talisman_t2': ItemDef('talisman_t2', 'Talisman', '${_ar}talisman_t2', ItemKind.talisman, tier: 2),
  'talisman_t3': ItemDef('talisman_t3', 'Talisman', '${_ar}talisman_t3', ItemKind.talisman, tier: 3),
  'ring_t1': ItemDef('ring_t1', 'Ring', '${_ar}ring_t1', ItemKind.ring, tier: 1),
  'ring_t2': ItemDef('ring_t2', 'Ring', '${_ar}ring_t2', ItemKind.ring, tier: 2),
  'ring_t3': ItemDef('ring_t3', 'Ring', '${_ar}ring_t3', ItemKind.ring, tier: 3),
  'pendant_t1': ItemDef('pendant_t1', 'Pendant', '${_ar}pendant_t1', ItemKind.pendant, tier: 1),
  'pendant_t2': ItemDef('pendant_t2', 'Pendant', '${_ar}pendant_t2', ItemKind.pendant, tier: 2),
  'pendant_t3': ItemDef('pendant_t3', 'Pendant', '${_ar}pendant_t3', ItemKind.pendant, tier: 3),

  // ---- ores (Mining, 00-Registry §5; M1 nodes to Thunder Rock, Ice Jade drops in map 8)
  'copper_ore': ItemDef('copper_ore', 'Copper Ore', '${_ma}ore_copper', ItemKind.material),
  'iron_ore': ItemDef('iron_ore', 'Iron Ore', '${_ma}ore_iron', ItemKind.material),
  'spirit_crystal': ItemDef('spirit_crystal', 'Spirit Crystal', '${_ma}ore_spirit_crystal', ItemKind.material),
  'thunder_crystal': ItemDef('thunder_crystal', 'Thunder Crystal', '${_ma}ore_thunder_crystal', ItemKind.material),
  'ice_jade': ItemDef('ice_jade', 'Ice Jade', '${_ma}ore_ice_jade', ItemKind.material),
  // ---- herbs (map drops before Spirit Fields)
  'spirit_grass': ItemDef('spirit_grass', 'Spirit Grass', '${_ma}herb_spirit_grass', ItemKind.material),
  'spirit_rice': ItemDef('spirit_rice', 'Spirit Rice', '${_ma}herb_spirit_rice', ItemKind.material),
  'fire_lotus': ItemDef('fire_lotus', 'Fire Lotus', '${_ma}herb_fire_lotus', ItemKind.material),
  'purple_cloud_grass': ItemDef('purple_cloud_grass', 'Purple Cloud Grass', '${_ma}herb_purple_cloud_grass', ItemKind.material),
  'snow_lotus': ItemDef('snow_lotus', 'Snow Lotus', '${_ma}herb_snow_lotus', ItemKind.material),
  // ---- wood (map drops in M1; Woodcutting is M2)
  'spirit_wood': ItemDef('spirit_wood', 'Spirit Wood', '${_ma}wood_spirit', ItemKind.material),
  'ironwood': ItemDef('ironwood', 'Ironwood', '${_ma}wood_ironwood', ItemKind.material),
  'phoenix_parasol_wood': ItemDef('phoenix_parasol_wood', 'Phoenix Parasol Wood', '${_ma}wood_phoenix_parasol', ItemKind.material),
  // ---- monster materials
  'beast_core_t1': ItemDef('beast_core_t1', 'Beast Core (T1)', '${_ma}beast_core', ItemKind.material, tier: 0),
  'beast_core_t2': ItemDef('beast_core_t2', 'Beast Core (T2)', '${_ma}beast_core', ItemKind.material),
  'beast_core_t3': ItemDef('beast_core_t3', 'Beast Core (T3)', '${_ma}beast_core', ItemKind.material),
  // ---- special materials (00-Registry §5)
  'refining_stone': ItemDef('refining_stone', 'Refining Stone', '${_ma}refining_stone', ItemKind.material, desc: 'Gear enhancement (with Spirit Stones)'),
  'manual_fragment': ItemDef('manual_fragment', 'Manual Fragment', '${_ma}manual_fragment', ItemKind.material, desc: 'Combine ×10 into a technique manual'),
  'dao_pattern_stone': ItemDef('dao_pattern_stone', 'Dao Pattern Stone', '${_ma}dao_pattern_stone', ItemKind.material, desc: 'Reforging affixes'),
  'spirit_pearl': ItemDef('spirit_pearl', 'Spirit Pearl', '${_ma}pearl_spirit', ItemKind.material),
  'thunder_essence': ItemDef('thunder_essence', 'Thunder Essence', '${_ma}thunder_essence', ItemKind.material, desc: 'Lightning Tempering, tribulation gear'),
  // ---- boss signature drops, maps 1-8
  'viper_fang': ItemDef('viper_fang', 'Viper Fang', '${_dr}drop_viper_fang', ItemKind.material),
  'viper_blood': ItemDef('viper_blood', 'Viper Blood', '${_dr}drop_viper_blood', ItemKind.material),
  'bandit_treasure_map': ItemDef('bandit_treasure_map', 'Bandit Treasure Map', '${_dr}drop_bandit_treasure_map', ItemKind.material,
      desc: 'Opens for 50× map stone value'),
  'serpent_scale': ItemDef('serpent_scale', 'Serpent Scale', '${_dr}drop_serpent_scale', ItemKind.material),
  'flame_ape_blood': ItemDef('flame_ape_blood', 'Flame Ape Blood', '${_dr}drop_flame_ape_blood', ItemKind.material),
  'elders_manual_fragment': ItemDef('elders_manual_fragment', "Elder's Manual Fragment", '${_dr}drop_elders_manual_fragment', ItemKind.material,
      desc: 'Counts as ×3 Manual Fragment'),
  'thunder_hawk_blood': ItemDef('thunder_hawk_blood', 'Thunder Hawk Blood', '${_dr}drop_thunder_hawk_blood', ItemKind.material),
  'toad_venom_sac': ItemDef('toad_venom_sac', 'Toad Venom Sac', '${_dr}drop_toad_venom_sac', ItemKind.material),
  'qilin_blood': ItemDef('qilin_blood', 'Qilin Blood', '${_dr}drop_qilin_blood', ItemKind.material),
  'frost_qilin_horn': ItemDef('frost_qilin_horn', 'Frost Qilin Horn', '${_dr}drop_frost_qilin_horn', ItemKind.material),

  // ---- gate pills (07-Alchemy "Realm Gate Pills", up to the GC -> NS gate)
  'foundation_pill': ItemDef('foundation_pill', 'Foundation Pill', '${_pi}pill_foundation', ItemKind.pill, desc: 'Gate pill · Qi Sea → Foundation Establishment'),
  'golden_core_pill': ItemDef('golden_core_pill', 'Golden Core Pill', '${_pi}pill_golden_core', ItemKind.pill, desc: 'Gate pill · Foundation Establishment → Golden Core'),
  'nascent_pill': ItemDef('nascent_pill', 'Nascent Pill', '${_pi}pill_nascent', ItemKind.pill, desc: 'Gate pill · Golden Core → Nascent Soul'),
  // ---- breakthrough and tribulation pills
  'clear_mind_pill': ItemDef('clear_mind_pill', 'Clear Mind Pill', '${_pi}pill_clear_mind', ItemKind.pill, desc: '+5% Qi breakthrough chance'),
  'heart_calming_pill': ItemDef('heart_calming_pill', 'Heart-Calming Pill', '${_pi}pill_heart_calming', ItemKind.pill, desc: '+10% breakthrough chance'),
  'insight_pill': ItemDef('insight_pill', 'Insight Pill', '${_pi}pill_insight', ItemKind.pill, desc: '+15% breakthrough chance'),
  'lightning_ward_pill': ItemDef('lightning_ward_pill', 'Lightning Ward Pill', '${_pi}pill_lightning_ward', ItemKind.pill,
      desc: '−20% lightning damage in the next tribulation'),
  // ---- Qi buff pills
  'qi_gathering_pill': ItemDef('qi_gathering_pill', 'Qi Gathering Pill', '${_pi}pill_qi_gathering', ItemKind.pill, desc: '+50% Qi rate, 30 min'),
  'greater_qi_gathering_pill': ItemDef('greater_qi_gathering_pill', 'Greater Qi Gathering Pill', '${_pi}pill_greater_qi_gathering', ItemKind.pill,
      desc: '+75% Qi rate, 1 h'),
  // ---- combat pills
  'healing_pill': ItemDef('healing_pill', 'Healing Pill', '${_pi}pill_healing', ItemKind.pill,
      desc: 'Restore 30% Max HP (auto below 40% HP, or tap anytime)', hpPct: 0.30),
  'greater_healing_pill': ItemDef('greater_healing_pill', 'Greater Healing Pill', '${_pi}pill_greater_healing', ItemKind.pill,
      desc: 'Restore 60% Max HP (auto below 40% HP, or tap anytime)', hpPct: 0.60),
  'strength_pill': ItemDef('strength_pill', 'Strength Pill', '${_pi}pill_strength', ItemKind.pill, desc: '+15% ATK, 1 h'),
  'iron_skin_pill': ItemDef('iron_skin_pill', 'Iron Skin Pill', '${_pi}pill_iron_skin', ItemKind.pill, desc: '+15% DEF, 1 h'),
  'swift_wind_pill': ItemDef('swift_wind_pill', 'Swift Wind Pill', '${_pi}pill_swift_wind', ItemKind.pill, desc: '+10% SPD, 1 h'),
  // ---- restoration and injury pills
  'minor_qi_recovery_pill': ItemDef('minor_qi_recovery_pill', 'Minor Qi Recovery Pill', '${_pi}pill_minor_qi_recovery', ItemKind.pill,
      desc: 'Restore 25% Max Qi', qiPct: 0.25),
  'qi_recovery_pill': ItemDef('qi_recovery_pill', 'Qi Recovery Pill', '${_pi}pill_qi_recovery', ItemKind.pill,
      desc: 'Restore 50% Max Qi (auto below 30% Qi, or tap anytime)', qiPct: 0.50),
  // ---- breakthrough-run pills (board F09): faster runs, same cost
  'swift_breath_pill': ItemDef('swift_breath_pill', 'Swift Breath Pill', '${_pi}pill_swift_breath', ItemKind.pill,
      desc: 'During a breakthrough: ×2 speed for 30 s (same cost)'),
  'surging_qi_pill': ItemDef('surging_qi_pill', 'Surging Qi Pill', '${_pi}pill_surging_qi', ItemKind.pill,
      desc: 'During a breakthrough: leap one meridian node at once (same cost)'),
  'dragon_pulse_pill': ItemDef('dragon_pulse_pill', 'Dragon Pulse Pill', '${_pi}pill_dragon_pulse', ItemKind.pill,
      desc: 'During a breakthrough: ×3 speed for 30 s (same cost)'),
  'mending_pill': ItemDef('mending_pill', 'Meridian Mending Pill', '${_pi}pill_meridian_mending', ItemKind.pill,
      desc: 'Cures Qi Deviation and Internal Injury: clears all stacks at once'),
  // ---- body pills and baths (02-Body, 07-Alchemy)
  'marrow_pill': ItemDef('marrow_pill', 'Marrow Pill', '${_pi}pill_marrow', ItemKind.pill, desc: 'Required for the Silver Marrow body breakthrough'),
  'medicinal_bath': ItemDef('medicinal_bath', 'Medicinal Bath', '${_pi}bath_medicinal', ItemKind.pill, desc: '×3 Tempering, 30 min'),
  'purple_cloud_bath': ItemDef('purple_cloud_bath', 'Purple Cloud Bath', '${_pi}bath_purple_cloud', ItemKind.pill, desc: '×3 Tempering + ×2 mastery XP, 45 min'),
};

const gearSlots = [ItemKind.sword, ItemKind.robe, ItemKind.bracers, ItemKind.boots, ItemKind.talisman, ItemKind.ring, ItemKind.pendant];
const armorSlots = [ItemKind.robe, ItemKind.bracers, ItemKind.boots];
const accessorySlots = [ItemKind.talisman, ItemKind.ring, ItemKind.pendant];
const gearKindNames = TrMap('gearKind', {
  ItemKind.sword: 'Sword', ItemKind.robe: 'Robe', ItemKind.bracers: 'Bracers', ItemKind.boots: 'Boots',
  ItemKind.talisman: 'Talisman', ItemKind.ring: 'Ring', ItemKind.pendant: 'Pendant',
});
const swordTypeNames = TrMap('swordType', {'jian': 'Jian', 'saber': 'Saber', 'great': 'Greatsword', 'twin': 'Twin Swords', 'flying': 'Flying Sword',
  'legendary': 'Legendary'});
/// Type traits (05-Equipment "Types"; the Saber's grows +5% per tier: "+30% Crit Dmg" at T3 on F53).
String swordTrait(String type, int tier) => switch (type) {
      'jian' => ct('trait.jian', '+1 affix slot'),
      'saber' => ct('trait.saber', '+{pct}% Crit Dmg', {'pct': 20 + 5 * (tier - 1)}),
      'great' => ct('trait.great', '+15% Damage, −10% SPD'),
      'twin' => ct('trait.twin', '25% chance of an extra hit for 50% damage, +5% SPD'),
      'flying' => ct('trait.flying', '+2% of Max Qi per hit · Flying Sword art +30%'),
      _ => '',
    };

/// Slot ids that unlock later: the Pendant at Qi Sea 1 (00-Registry §1).
const pendantRealm = 2;

/// Gear of a slot by tier (index = tier - 1): what map drops and the Pavilion pick from.
const armorByTier = {
  ItemKind.robe: ['hemp_robe', 'robe_t2', 'robe_t3', 'robe_t4', 'robe_t5', 'robe_t6'],
  ItemKind.bracers: ['leather_bracers', 'bracers_t2', 'bracers_t3', 'bracers_t4', 'bracers_t5', 'bracers_t6'],
  ItemKind.boots: ['cloth_boots', 'boots_t2', 'boots_t3', 'boots_t4', 'boots_t5', 'boots_t6'],
  ItemKind.talisman: ['talisman_t1', 'talisman_t2', 'talisman_t3', 'talisman_t4', 'talisman_t5', 'talisman_t6'],
  ItemKind.ring: ['ring_t1', 'ring_t2', 'ring_t3', 'ring_t4', 'ring_t5', 'ring_t6'],
  ItemKind.pendant: ['pendant_t1', 'pendant_t2', 'pendant_t3', 'pendant_t4', 'pendant_t5', 'pendant_t6'],
};
const jianByTier = ['iron_jian', 'spirit_steel_jian', 'thunder_crystal_jian', 'ice_jade_jian', 'starsilver_jian', 'void_stone_jian'];
const saberByTier = ['bamboo_saber', 'moonlit_saber', 'frostbite_saber', 'desert_wind_saber', 'roc_wing_saber', 'starsea_saber'];
const greatswordByTier = ['copper_greatsword', 'ember_greatsword', 'thunder_hawk_greatsword', 'wyrm_bone_greatsword', 'salamander_greatsword',
  'void_golem_greatsword'];
/// Flying Swords by tier (index = tier - 1; none at T1-T2): D2 and D5 drops (05-Equipment).
const flyingByTier = <String?>[null, null, 'sword_saints_flying_sword', 'ghost_light_flying_sword', 'starfall_flying_sword', 'void_weavers_needle'];
const beastCoreByTier = ['beast_core_t1', 'beast_core_t1', 'beast_core_t2', 'beast_core_t3', 'beast_core_t4', 'beast_core_t5', 'beast_core_t6'];
/// The ore of an item's tier, returned by Earth salvage (Mining table: T1 Copper, T2 Iron, T3 Spirit Crystal).
const oreByTier = ['copper_ore', 'copper_ore', 'iron_ore', 'spirit_crystal', 'ice_jade', 'starsilver', 'void_stone'];
const maxGearTier = 6; // v1.0 ships T1-T6 (M1: T1-T3; M2: T4-T6 for NS, SF and VB)

/// Content tier of a realm (00-Registry: T1 MO-QS, T2 FE, T3 GC, T4 NS, T5 SF, T6 VB; MA and up stay T6 until M3).
int tierOfRealm(int realm) => realm <= 2 ? 1 : math.min(maxGearTier, realm - 1);

// ---- main stats (05-Equipment)
/// Sword × Damage by rarity at T1, plus 0.05 per tier above T1.
const swordDamage = [[1.05, 1.15], [1.15, 1.30], [1.30, 1.50], [1.50, 1.80], [1.80, 2.50]];
const swordTierBonus = 0.05;
/// Armour main-stat roll (× base) by rarity.
const mainRoll = [[0.8, 1.0], [1.0, 1.2], [1.2, 1.5], [1.5, 1.9], [2.0, 2.5]];
/// T1 base main / secondary stats. Flat stats scale ×2.5 per tier, % secondaries don't. HP, DEF and ATK
/// are in game units (× Balance.unit); SPD, crit and dodge are not amounts and stay as they are.
const robeBaseHp = 60.0 * Balance.unit, robeBaseDef = 6.0 * Balance.unit, bracerBaseAtk = 5.0 * Balance.unit, bracerBaseCrit = 0.01, bootBaseSpd = 3.0, bootBaseDodge = 0.01;
const tierStatGrowth = 2.5;
/// Boots SPD per tier past T3 (balance pass 2026-11-23): SPD is not a realm-scaled stat (the base SPD of 100
/// and every monster's SPD never grow), so ×2.5 a tier took T6 boots to +293 SPD (+550 enhanced): ×5-6
/// actions a second at Void Breaking against ×1.7 at Golden Core. T1-T3 keep ×2.5 (3 · 7.5 · 18.75 SPD), then
/// ×1.2 a tier (T4 22.5 · T5 27 · T6 32.4).
const bootSpdTierGrowthPastT3 = 1.2;
/// Tier factor of the boots' SPD (see [bootSpdTierGrowthPastT3]).
double bootSpdTierScale(int tier) =>
    math.pow(tierStatGrowth, math.min(tier, 3) - 1).toDouble() * math.pow(bootSpdTierGrowthPastT3, math.max(0, tier - 3));
const itemLevelStep = 0.10; // each item level (zone 1 -> 1 ... boss/dungeon -> 4) adds +10% main stat
/// Affix count by rarity (gear); the Jian adds one (max 5).
const affixCount = [0, 1, 2, 3, 4];
/// Accessory stat count range by rarity.
const accessoryStatCount = [[1, 2], [1, 2], [1, 3], [2, 3], [3, 3]];

// ---- drops (03-Combat-Maps A12, 05-Equipment Rarity)
/// Gear rarity weights (05-Equipment: 60 / 28 / 10 / 1.9 / 0.1, Immortal from bosses and dungeons only).
const dropRarityWeights = [60.0, 28.0, 10.0, 1.9, 0.0];
/// Boss kills: weights ×3 for Earth and above.
const bossRarityWeights = [60.0, 28.0, 30.0, 5.7, 0.3];
const dropBeastCore = 0.20, dropGear = 0.05, dropMaterial = 0.15, dropRefining = 0.02;
const swordShare = 1 / 6; // about 1 in 6 normal gear drops is a sword (Jian or Saber)
const bossGearChance = 0.6; // M0 value: a boss kill drops gear 60% of the time
const twinShare = 0.15; // 15% of a boss's gear drops are its Twin Swords
const legendaryChance = 0.003, legendaryPity = 400;
const bossFragmentChance = 0.05; // Manual Fragments from all bosses (06-Techniques Sources)
const bossManualChance = 0.03; // any manual from that boss on repeat kills
const bossDaoChance = 0.05; // Dao Pattern Stones from any boss kill from FE on (05-Equipment Reforging)
const offlineCombatEfficiency = 0.8;
const offlineCapSeconds = 8 * 3600.0;

// ---- enhancement (05-Equipment "Enhancement"; +1..+10 in M1, +11..+15 at NS in M2)
/// Spirit Stones per strike at T1 (×7 per tier). Steep on purpose (retuned 2026-10-22, user: stones must keep
/// mattering past day 3): ×1.6 per level to +5 (the FE band), then ×2 per level from +6 (the Golden Core
/// band opens with GC's ×10+ income), ×1.8 from +11. A T3 piece costs ~2.5M stones from +0 to +10 before
/// failures (+10 alone 1.25M, one or two Golden Core check-ins), so seven slots outlast two lives.
const enhanceStones = [60.0, 100, 160, 260, 420, 1600, 3200, 6400, 12800, 25600, 46000, 83000, 150000, 270000, 485000];
const enhanceRefining = [1, 1, 2, 2, 3, 4, 5, 6, 8, 10, 12, 15, 18, 22, 26];
const enhanceSuccess = [1.0, 1, 1, 1, 1, 0.9, 0.8, 0.7, 0.6, 0.5, 0.45, 0.4, 0.35, 0.3, 0.25];
/// Armour main-stat bonus (cumulative) at +1..+15.
const enhanceMainBonus = [0.04, 0.08, 0.12, 0.16, 0.20, 0.26, 0.32, 0.38, 0.44, 0.50, 0.58, 0.66, 0.74, 0.82, 0.90];
const enhanceSwordStep = 0.02; // swords and accessories: +2% of the bonus per level
const enhancePityStep = 0.10; // +10% success per consecutive failure
const enhanceFailRefund = 0.5; // a failure refunds 50% of the Spirit Stones
const enhanceTransferShare = 0.20; // Enhancement Transfer: 20% of the total original stone cost
const tierCostGrowth = 7.0; // stone costs ×7 per tier above T1
/// Enhancement cap by realm: +5 at FE, +10 at GC, +15 at NS (none before FE: the Forge unlocks at FE 1).
int enhanceCap(int realm) => realm < 3 ? 0 : realm == 3 ? 5 : realm == 4 ? 10 : 15;

// ---- salvage (05-Equipment "Salvage"; stones ×7 per tier)
const salvageStones = [10.0, 30, 100, 400, 2000];
const salvageRefining = [0, 1, 3, 8, 25];
const salvageMortalRefiningChance = 0.3;
const salvageHeavenDaoChance = 0.1;
const salvageEnhanceRefund = 0.5; // enhanced items return 50% of the Refining Stones spent
const autoSalvageUnlockCount = 200; // achievement "Hoarder's Regret": salvage 200 items by hand

// ---- bag (05-Equipment "Inventory": 50 + 10 per major realm reached, +10 per Jade expansion)
const bagBase = 50, bagPerRealm = 10, bagPerBuy = 10;
