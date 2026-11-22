// Items of the M2 world (v1.0): gear T4-T6 (Nascent Soul, Soul Formation, Void Breaking), Flying Swords
// (D2, D5), the D2 legendary, Beast Cores T4-T6, the map 9-17 materials and boss signature drops.
// Sources: content/05-Equipment ("Sword list by tier", "Legendary swords"), content/00-Registry §5,
// content/03-Combat-Maps Part B, content/04-Dungeons. Icons: art/ui/items/ (all drawn).
part of '../data.dart';

const _sw2 = 'items/swords/', _ar2 = 'items/armor/', _ma2 = 'items/materials/', _dr2 = 'items/drops/';

/// Flying Sword trait (05-Equipment "Types"): each hit adds 2% of Max Qi as bonus damage, capped at this
/// share of the hit (assumption: uncapped, a Void Breaking pool would outdamage the sword many times over),
/// and the Flying Sword art deals +30%.
const flyingQiShare = 0.02, flyingBonusCap = 0.25, flyingArtBonus = 0.30;

/// Sword Saint's Last Intent (D2): every combat art cast also fires a sword strike for 100% ATK. It scales
/// with the D2 tier it drops from (T3-T7; T7 waits for M3, so Tier V drops the T6 blade).
const sswLegendary = 'sword_saints_last_intent';
const sswLegendaryByTier = {3: 'sword_saints_last_intent', 4: 'sword_saints_last_intent_t4', 5: 'sword_saints_last_intent_t5',
  6: 'sword_saints_last_intent_t6'};
bool isSwordSaintsIntent(String? id) => id != null && id.startsWith(sswLegendary);

const _sswDesc = 'Every combat art cast also fires a sword strike for 100% ATK';
const _flyDesc = 'Each hit adds 2% of Max Qi as bonus damage · Flying Sword art +30%';

const itemsM2 = <String, ItemDef>{
  // ---- swords T4-T6 (05-Equipment)
  'ice_jade_jian': ItemDef('ice_jade_jian', 'Ice Jade Jian', '${_sw2}jian_t4_ice_jade', ItemKind.sword, tier: 4, swordType: 'jian'),
  'starsilver_jian': ItemDef('starsilver_jian', 'Starsilver Jian', '${_sw2}jian_t5_starsilver', ItemKind.sword, tier: 5, swordType: 'jian'),
  'void_stone_jian': ItemDef('void_stone_jian', 'Void Stone Jian', '${_sw2}jian_t6_void_stone', ItemKind.sword, tier: 6, swordType: 'jian'),
  'desert_wind_saber': ItemDef('desert_wind_saber', 'Desert Wind Saber', '${_sw2}saber_t4_desert_wind', ItemKind.sword, tier: 4, swordType: 'saber'),
  'roc_wing_saber': ItemDef('roc_wing_saber', 'Roc-Wing Saber', '${_sw2}saber_t5_roc_wing', ItemKind.sword, tier: 5, swordType: 'saber'),
  'starsea_saber': ItemDef('starsea_saber', 'Starsea Saber', '${_sw2}saber_t6_starsea', ItemKind.sword, tier: 6, swordType: 'saber'),
  'wyrm_bone_greatsword': ItemDef('wyrm_bone_greatsword', 'Wyrm-Bone Greatsword', '${_sw2}great_t4_wyrm_bone', ItemKind.sword, tier: 4, swordType: 'great'),
  'salamander_greatsword': ItemDef('salamander_greatsword', 'Salamander Greatsword', '${_sw2}great_t5_salamander', ItemKind.sword, tier: 5,
      swordType: 'great'),
  'void_golem_greatsword': ItemDef('void_golem_greatsword', 'Void Golem Greatsword', '${_sw2}great_t6_void_golem', ItemKind.sword, tier: 6,
      swordType: 'great'),
  'kraken_twin_fangs': ItemDef('kraken_twin_fangs', 'Kraken Twin Fangs', '${_sw2}twin_t4_kraken_fangs', ItemKind.sword, tier: 4, swordType: 'twin'),
  'sovereign_twin_blades': ItemDef('sovereign_twin_blades', 'Sovereign Twin Blades', '${_sw2}twin_t5_sovereign', ItemKind.sword, tier: 5,
      swordType: 'twin'),
  'leviathan_twin_fins': ItemDef('leviathan_twin_fins', 'Leviathan Twin Fins', '${_sw2}twin_t6_leviathan_fins', ItemKind.sword, tier: 6,
      swordType: 'twin'),
  // Flying Swords (dungeon drops; D2 by tier I-II / III / IV, D5)
  'sword_saints_flying_sword': ItemDef('sword_saints_flying_sword', "Sword Saint's Flying Sword", '${_sw2}flying_t3_sword_saint', ItemKind.sword,
      tier: 3, swordType: 'flying', desc: _flyDesc),
  'ghost_light_flying_sword': ItemDef('ghost_light_flying_sword', 'Ghost-Light Flying Sword', '${_sw2}flying_t4_ghost_light', ItemKind.sword,
      tier: 4, swordType: 'flying', desc: _flyDesc),
  'starfall_flying_sword': ItemDef('starfall_flying_sword', 'Starfall Flying Sword', '${_sw2}flying_t5_starfall', ItemKind.sword, tier: 5,
      swordType: 'flying', desc: _flyDesc),
  'void_weavers_needle': ItemDef('void_weavers_needle', "Void Weaver's Needle", '${_sw2}flying_t6_void_weaver', ItemKind.sword, tier: 6,
      swordType: 'flying', desc: _flyDesc),
  // the D2 legendary, one def per tier it can drop at
  'sword_saints_last_intent': ItemDef('sword_saints_last_intent', "Sword Saint's Last Intent", '${_sw2}leg_sword_saints_last_intent', ItemKind.sword,
      tier: 3, swordType: 'legendary', desc: _sswDesc),
  'sword_saints_last_intent_t4': ItemDef('sword_saints_last_intent_t4', "Sword Saint's Last Intent", '${_sw2}leg_sword_saints_last_intent',
      ItemKind.sword, tier: 4, swordType: 'legendary', desc: _sswDesc),
  'sword_saints_last_intent_t5': ItemDef('sword_saints_last_intent_t5', "Sword Saint's Last Intent", '${_sw2}leg_sword_saints_last_intent',
      ItemKind.sword, tier: 5, swordType: 'legendary', desc: _sswDesc),
  'sword_saints_last_intent_t6': ItemDef('sword_saints_last_intent_t6', "Sword Saint's Last Intent", '${_sw2}leg_sword_saints_last_intent',
      ItemKind.sword, tier: 6, swordType: 'legendary', desc: _sswDesc),
  // ---- armour and accessories T4-T6
  'robe_t4': ItemDef('robe_t4', 'Robe', '${_ar2}robe_t4', ItemKind.robe, tier: 4),
  'robe_t5': ItemDef('robe_t5', 'Robe', '${_ar2}robe_t5', ItemKind.robe, tier: 5),
  'robe_t6': ItemDef('robe_t6', 'Robe', '${_ar2}robe_t6', ItemKind.robe, tier: 6),
  'bracers_t4': ItemDef('bracers_t4', 'Bracers', '${_ar2}bracers_t4', ItemKind.bracers, tier: 4),
  'bracers_t5': ItemDef('bracers_t5', 'Bracers', '${_ar2}bracers_t5', ItemKind.bracers, tier: 5),
  'bracers_t6': ItemDef('bracers_t6', 'Bracers', '${_ar2}bracers_t6', ItemKind.bracers, tier: 6),
  'boots_t4': ItemDef('boots_t4', 'Boots', '${_ar2}boots_t4', ItemKind.boots, tier: 4),
  'boots_t5': ItemDef('boots_t5', 'Boots', '${_ar2}boots_t5', ItemKind.boots, tier: 5),
  'boots_t6': ItemDef('boots_t6', 'Boots', '${_ar2}boots_t6', ItemKind.boots, tier: 6),
  'talisman_t4': ItemDef('talisman_t4', 'Talisman', '${_ar2}talisman_t4', ItemKind.talisman, tier: 4),
  'talisman_t5': ItemDef('talisman_t5', 'Talisman', '${_ar2}talisman_t5', ItemKind.talisman, tier: 5),
  'talisman_t6': ItemDef('talisman_t6', 'Talisman', '${_ar2}talisman_t6', ItemKind.talisman, tier: 6),
  'ring_t4': ItemDef('ring_t4', 'Ring', '${_ar2}ring_t4', ItemKind.ring, tier: 4),
  'ring_t5': ItemDef('ring_t5', 'Ring', '${_ar2}ring_t5', ItemKind.ring, tier: 5),
  'ring_t6': ItemDef('ring_t6', 'Ring', '${_ar2}ring_t6', ItemKind.ring, tier: 6),
  'pendant_t4': ItemDef('pendant_t4', 'Pendant', '${_ar2}pendant_t4', ItemKind.pendant, tier: 4),
  'pendant_t5': ItemDef('pendant_t5', 'Pendant', '${_ar2}pendant_t5', ItemKind.pendant, tier: 5),
  'pendant_t6': ItemDef('pendant_t6', 'Pendant', '${_ar2}pendant_t6', ItemKind.pendant, tier: 6),
  // ---- Beast Cores T4-T6
  'beast_core_t4': ItemDef('beast_core_t4', 'Beast Core (T4)', '${_ma2}beast_core', ItemKind.material),
  'beast_core_t5': ItemDef('beast_core_t5', 'Beast Core (T5)', '${_ma2}beast_core', ItemKind.material),
  'beast_core_t6': ItemDef('beast_core_t6', 'Beast Core (T6)', '${_ma2}beast_core', ItemKind.material),
  // ---- ores, woods, catches and pearls that maps 9-17 drop (00-Registry §5)
  'starsilver': ItemDef('starsilver', 'Starsilver', '${_ma2}ore_starsilver', ItemKind.material),
  'void_stone': ItemDef('void_stone', 'Void Stone', '${_ma2}ore_void_stone', ItemKind.material),
  'moon_cassia_wood': ItemDef('moon_cassia_wood', 'Moon Cassia Wood', '${_ma2}wood_moon_cassia', ItemKind.material),
  'thunderstruck_peach_wood': ItemDef('thunderstruck_peach_wood', 'Thunderstruck Peach Wood', '${_ma2}wood_thunderstruck_peach', ItemKind.material),
  'void_willow': ItemDef('void_willow', 'Void Willow', '${_ma2}wood_void_willow', ItemKind.material),
  'silver_carp': ItemDef('silver_carp', 'Silver Carp', '${_ma2}fish_silver_carp', ItemKind.material),
  'lava_crab': ItemDef('lava_crab', 'Lava Crab', '${_ma2}fish_lava_crab', ItemKind.material),
  'star_shrimp': ItemDef('star_shrimp', 'Star Shrimp', '${_ma2}fish_star_shrimp', ItemKind.material),
  'void_angler': ItemDef('void_angler', 'Void Angler', '${_ma2}fish_void_angler', ItemKind.material),
  'moon_pearl': ItemDef('moon_pearl', 'Moon Pearl', '${_ma2}pearl_moon', ItemKind.material),
  'star_pearl': ItemDef('star_pearl', 'Star Pearl', '${_ma2}pearl_star', ItemKind.material),
  // ---- boss signature drops, maps 9-17
  'wyrm_blood': ItemDef('wyrm_blood', 'Wyrm Blood', '${_dr2}drop_wyrm_blood', ItemKind.material),
  'yin_soul_jade': ItemDef('yin_soul_jade', 'Yin Soul Jade', '${_dr2}drop_yin_soul_jade', ItemKind.material),
  'kraken_ink': ItemDef('kraken_ink', 'Kraken Ink', '${_dr2}drop_kraken_ink', ItemKind.material),
  'roc_feather': ItemDef('roc_feather', 'Roc Feather', '${_dr2}drop_roc_feather', ItemKind.material),
  'roc_blood': ItemDef('roc_blood', 'Roc Blood', '${_dr2}drop_roc_blood', ItemKind.material),
  'salamander_heart': ItemDef('salamander_heart', 'Salamander Heart', '${_dr2}drop_salamander_heart', ItemKind.material),
  'sovereign_blood': ItemDef('sovereign_blood', 'Sovereign Blood', '${_dr2}drop_sovereign_blood', ItemKind.material),
  'void_core': ItemDef('void_core', 'Void Core', '${_dr2}drop_void_core', ItemKind.material),
  'leviathan_blood': ItemDef('leviathan_blood', 'Leviathan Blood', '${_dr2}drop_leviathan_blood', ItemKind.material),
  'demon_seal': ItemDef('demon_seal', 'Demon Seal', '${_dr2}drop_demon_seal', ItemKind.material),
};
