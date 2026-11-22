// The v1.0 cultivation ascent, realms 6-8 (Nascent Soul -> Void Breaking) and body stages Jade Flesh ->
// Golden Body: the items and Alchemy recipes their gates, tribulations and baths need (content/01-Realms,
// 02-Body, 07-Alchemy, 00-Registry §2/§5). Spread into `items` (content/items.dart) and
// `alchemyRecipes` (content/recipes.dart), so the M2 world content (maps 9-17, dungeons) can add its own
// tables beside these without touching the same lines.
part of '../data.dart';

const _ap = 'items/pills/', _ad = 'items/drops/', _am = 'items/materials/';

const ascentItems = <String, ItemDef>{
  // ---- gate pills NS -> SF and SF -> VB (07-Alchemy "Realm Gate Pills"; the Nascent Pill is in items.dart)
  'soul_nurturing_pill': ItemDef('soul_nurturing_pill', 'Soul Nurturing Pill', '${_ap}pill_soul_nurturing', ItemKind.pill,
      desc: 'Gate pill · Nascent Soul → Soul Formation (with Soul Lotus ×3)'),
  'void_pill': ItemDef('void_pill', 'Void Pill', '${_ap}pill_void', ItemKind.pill, desc: 'Gate pill · Soul Formation → Void Breaking'),
  // ---- breakthrough and tribulation pills
  'dao_heart_pill': ItemDef('dao_heart_pill', 'Dao Heart Pill', '${_ap}pill_dao_heart', ItemKind.pill, desc: '+20% breakthrough chance'),
  'heart_demon_ward_pill': ItemDef('heart_demon_ward_pill', 'Heart Demon Ward Pill', '${_ap}pill_heart_demon_ward', ItemKind.pill,
      desc: 'Heart Demon Trial (Tribulation IV): the mirror −25% HP'),
  // ---- restoration and Qi buff pills of the NS-VB band (07-Alchemy "Tier coverage")
  'profound_qi_pill': ItemDef('profound_qi_pill', 'Profound Qi Pill', '${_ap}pill_profound_qi', ItemKind.pill, desc: '+100% Qi rate, 1 h'),
  'greater_qi_recovery_pill': ItemDef('greater_qi_recovery_pill', 'Greater Qi Recovery Pill', '${_ap}pill_greater_qi_recovery', ItemKind.pill,
      desc: 'Restore 75% Max Qi', qiPct: 0.75),
  'supreme_healing_pill': ItemDef('supreme_healing_pill', 'Supreme Healing Pill', '${_ap}pill_supreme_healing', ItemKind.pill,
      desc: 'Restore 100% Max HP', hpPct: 1.0),
  // ---- baths (02-Body "Baths")
  'snow_lotus_bath': ItemDef('snow_lotus_bath', 'Snow Lotus Cold Bath', '${_ap}bath_snow_lotus_cold', ItemKind.pill, desc: '×4 Tempering, 60 min'),
  'blood_ginseng_bath': ItemDef('blood_ginseng_bath', 'Blood Ginseng Bath', '${_ap}bath_blood_ginseng', ItemKind.pill,
      desc: '×4 Tempering + ×2 mastery XP, 60 min'),
  // ---- materials the gates above need (00-Registry §3 signature drops of maps 9-16, §5 Mining 60). The
  //      maps that drop them are M2 world content; if that branch defines the same ids, keep one copy.
  'starsilver': ItemDef('starsilver', 'Starsilver', '${_am}ore_starsilver', ItemKind.material),
  'wyrm_blood': ItemDef('wyrm_blood', 'Wyrm Blood', '${_ad}drop_wyrm_blood', ItemKind.material),
  'yin_soul_jade': ItemDef('yin_soul_jade', 'Yin Soul Jade', '${_ad}drop_yin_soul_jade', ItemKind.material),
  'roc_feather': ItemDef('roc_feather', 'Roc Feather', '${_ad}drop_roc_feather', ItemKind.material),
  'roc_blood': ItemDef('roc_blood', 'Roc Blood', '${_ad}drop_roc_blood', ItemKind.material),
  'salamander_heart': ItemDef('salamander_heart', 'Salamander Heart', '${_ad}drop_salamander_heart', ItemKind.material),
  'sovereign_blood': ItemDef('sovereign_blood', 'Sovereign Blood', '${_ad}drop_sovereign_blood', ItemKind.material),
  'leviathan_blood': ItemDef('leviathan_blood', 'Leviathan Blood', '${_ad}drop_leviathan_blood', ItemKind.material),
};

const _am60 = 60.0;

/// 07-Alchemy recipes of the NS-VB band (ids = the items above).
const ascentRecipes = <String, AlchemyRecipe>{
  'soul_nurturing_pill': AlchemyRecipe('soul_nurturing_pill', 'gate', 50, 60 * _am60, 0.50, 5000,
      {'snow_lotus': 5, 'soul_lotus': 1, 'wyrm_blood': 2, 'yin_soul_jade': 1}),
  'void_pill': AlchemyRecipe('void_pill', 'gate', 60, 120 * _am60, 0.45, 12000,
      {'blood_ginseng': 5, 'starsilver': 5, 'roc_feather': 2, 'salamander_heart': 1}),
  'dao_heart_pill': AlchemyRecipe('dao_heart_pill', 'chance', 65, 60 * _am60, 0.50, 18000, {'star_orchid': 2, 'yin_soul_jade': 1, 'spirit_pearl': 2}),
  'heart_demon_ward_pill': AlchemyRecipe('heart_demon_ward_pill', 'chance', 58, 45 * _am60, 0.50, 9000, {'blood_ginseng': 2, 'yin_soul_jade': 1}),
  'profound_qi_pill': AlchemyRecipe('profound_qi_pill', 'buff', 45, 15 * _am60, 0.65, 3000, {'snow_lotus': 2, 'ice_jade': 1}),
  'greater_qi_recovery_pill': AlchemyRecipe('greater_qi_recovery_pill', 'restore', 55, 15 * _am60, 0.60, 6000, {'soul_lotus': 1, 'ice_jade': 1}),
  'supreme_healing_pill': AlchemyRecipe('supreme_healing_pill', 'combat', 66, 30 * _am60, 0.55, 18000, {'blood_ginseng': 3, 'roc_feather': 1}),
  'snow_lotus_bath': AlchemyRecipe('snow_lotus_bath', 'body', 46, 20 * _am60, 0.65, 3500, {'snow_lotus': 4, 'ice_jade': 1}),
  'blood_ginseng_bath': AlchemyRecipe('blood_ginseng_bath', 'body', 64, 40 * _am60, 0.55, 16000, {'blood_ginseng': 3, 'roc_blood': 1}),
};
