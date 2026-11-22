// Combat maps 9-17 (M2 · v1.0): Nascent Soul (T4), Soul Formation (T5) and Void Breaking (T6), their
// zones, bosses, drops, first clears and grounds, plus the reference cultivator past Golden Core 9 that
// sets their monster stats. Sources: content/00-Registry §3/§3b, content/03-Combat-Maps Part B
// ("Nascent Soul" .. "Void Breaking"), 06-Techniques (boss manuals), 15-Cultivation-Grounds,
// 01-Realms (ATK ×), 02-Body (stage bases, the body trailing the Qi realm by one step).
part of '../data.dart';

/// A realm's name for text that must not index [realms] past its end (item tiers and map ranges reach
/// NS, SF and VB; the names come from Balancing.xlsx for realms the build does not model yet).
String realmNameOf(int r) => r >= 0 && r < realms.length ? realms[r].name : Balance.realmNames[r.clamp(0, Balance.realmNames.length - 1)];

// ------------------------------------------------------------------ the reference cultivator past GC 9
// M1 content (maps 1-8, D1, D2, the Trial Tower) extrapolates past GC 9 by ×1.12 ATK / ×1.15 HP per step
// (content/maps.dart, kept as calibrated). M2 content (maps 9-17, D3) follows the real ladder: the ATK ×
// of each realm (01-Realms: NS 15.6, SF 39, VB 98, MA 244) and a body that trails the Qi realm by one
// step (02-Body "Design intent"): Silver Marrow 9 at NS 9, Jade Flesh 9 at SF 9, Golden Body 9 at VB 9.
// Below GC 9 both references are the same function.

/// Cumulative ATK × of each realm (01-Realms "Realm Overview").
const refRealmAtk = [1.0, 1.35, 1.85, 2.5, 6.25, 15.6, 39.0, 98.0, 244.0, 610.0];

/// Global level index of the last level a reference body stage is completed at (Iron 9 at GC 9 ... ).
const _refStageDone = <int, double>{1: 44, 2: 53, 3: 62, 4: 71};

double _refAtk2At(int g) {
  final gi = g.clamp(0, 89);
  final r = gi ~/ 9, l = gi % 9 + 1;
  return playerBaseAtk * math.pow(1.12, r * 8 + l - 1) * refRealmAtk[r];
}

/// Body work of stage [s] layer [layer] from the Balancing.xlsx bases (Balance.bodyBase holds all 7 stages).
double _bodyWork2(int s, int layer) {
  final b = Balance.bodyBase[s];
  if (layer >= 9) return 3 * b * math.pow(Balance.costGrowth, 7);
  return b * math.pow(Balance.costGrowth, layer - 1);
}

double refHpCap2(int s, int layer) => layer >= 9 ? Balance.peakCapMult * refHpCap2(s, 8) : Balance.capFactor * _bodyWork2(s, layer);

/// DEF × of a completed stage (02-Body: ×1.4 for every stage through Golden Body).
const refStageDef = [1.4, 1.4, 1.4, 1.4, 1.4, 1.6, 1.8];

/// Reference ATK at power point [g] on the M2 ladder.
double refAtk2(double g) {
  if (g <= 44) return refAtk(g);
  if (g == g.floorToDouble()) return _refAtk2At(g.toInt());
  final a = _refAtk2At(g.floor()), b = _refAtk2At(g.floor() + 1);
  return math.exp(math.log(a) + (math.log(b) - math.log(a)) * (g - g.floor()));
}

/// Reference Max HP on the M2 ladder: the Max HP of the reference body ([refBody2]) at [g]. Within a stage it
/// climbs log-linearly from the stage's starting Max (02-Body: "Max HP jumps to the new stage's base",
/// cap(S, 1) / 1.15) to its peak cap(S, 9); a new stage starts at its own base. (Before 2026-11-23 it ran
/// log-linear from one stage peak to the next, so at NS 1 it said 6.7M while a Silver Marrow 1 body holds
/// 73M+: M2 hits were sized for a body ~10x smaller than the one the realm asks for.)
double refHp2(double g) {
  if (g <= 44) return refHp(g);
  final ks = _refStageDone.keys.toList();
  for (var i = 0; i < ks.length - 1; i++) {
    final a = _refStageDone[ks[i]]!, b = _refStageDone[ks[i + 1]]!;
    if (g <= b) {
      final st = ks[i + 1];
      final lo = refHpCap2(st, 1) / Balance.costGrowth, hi = refHpCap2(st, 9);
      return math.exp(math.log(lo) + (math.log(hi) - math.log(lo)) * (g - a) / (b - a));
    }
  }
  return refHpCap2(ks.last, 9) * math.pow(1.15, g - _refStageDone[ks.last]!);
}

/// The kit a cultivator brings past Golden Core 9 (balance pass 2026-11-23). The reference has no gear, but
/// M2 content is only reached in later lives, whose T4-T6 swords and ×Damage pendants (enhanced to +11..+15),
/// boots and crit deal about 3× the M1 reference's share of damage at NS 1 and ~4.5× at VB 1 (measured with
/// the playthrough bot: a zone-1 monster of the realm's first map fell to 0.4-0.7 basic hits, against ~2.2 on
/// Thunder Peak at GC 1 in life 1; fights ended before the monster's first action, so nothing threatened).
/// M2 zone monsters carry this much more HP: ×[m2KitHpNs] at NS 1, ×[m2KitHpGrowth] every two realms. Their
/// DEF and hits are unchanged; bosses, their adds and D3 keep the reference's HP (their mechanics are
/// calibrated to ~60% for the reference, like M1's, and they gate the body and Qi materials).
const m2KitHpNs = 3.0, m2KitHpGrowth = 1.5;
double m2KitHp(double g) => g <= 44 ? 1.0 : m2KitHpNs * math.pow(m2KitHpGrowth, (g - 45) / 18);

/// Reference body (stage, layer) on the M2 ladder.
(int, int) refBody2(double g) {
  if (g <= 44) return refBody(g);
  final ks = _refStageDone.keys.toList();
  for (var i = 0; i < ks.length - 1; i++) {
    final a = _refStageDone[ks[i]]!, b = _refStageDone[ks[i + 1]]!;
    if (g <= b) return (ks[i + 1], (1 + (g - a) * 8 / (b - a)).floor().clamp(1, 9));
  }
  return (ks.last, 9);
}

double refDef2(double g) {
  if (g <= 44) return refDef(g);
  final (st, layer) = refBody2(g);
  var d = baseDef * math.pow(1.06, layer - 1);
  for (var i = 0; i < st; i++) {
    d *= refStageDef[i];
  }
  return d;
}

/// Tempering of the reference body on the M2 ladder (Balance constants only: rate × 4 per stage).
double _temperRate2(int st, int layer) =>
    Balance.temperBaseRate * math.pow(Balance.bodyStageRateStep, st) * math.pow(Balance.rateGrowth, layer - 1);

double refTemper2(double g) {
  if (g <= 44) return refTemper(g);
  final (st, layer) = refBody2(g);
  return _temperRate2(st, layer) * Balance.extBody[st];
}

double refBodyTemper2(double g) {
  if (g <= 44) return refBodyTemper(g);
  final (st, layer) = refBody2(g);
  return _temperRate2(st, layer);
}

// ------------------------------------------------------------------ maps 9-17
// Zone names: the docs name no M2 zones; these come from each map's landmark and props in
// art/bg/MAPS-BRIEF.md (assumption, listed in the M2 world report).
// Power points follow the M1 spacing: zone 1 at the map's first level, zones 1.33 apart, the boss 3.4
// past zone 1 (the band's third map: 1 apart, boss 2.55 past zone 1, as Frozen Abyss). Tiers per the
// doc's flat band drops (all NS maps T4 · 280 stones/kill, SF T5 · 2K, VB T6 · 14K).
const mapsM2 = <MapDef>[
  MapDef(
    id: 'map09', name: 'Crimson Desert', n: 9, region: 4, element: Elem.fire, tier: 4,
    minRealm: 5, minLevel: 1, maxRealm: 5, maxLevel: 5,
    zones: [
      ZoneDef('Red Dunes', '一', ['sand_scorpion', 'dune_beetle'], 45, 4, 1.0),
      ZoneDef('Wyrm Ribs', '二', ['mirage_djinn', 'sandfly_swarm'], 46.33, 4, 1.25),
      ZoneDef('Buried Temple', '三', ['desert_raider', 'sunfire_lizard'], 47.67, 4, 1.5),
    ],
    boss: 'sand_wyrm', bossPower: 48.4, bossTier: 4,
    materials: {'ice_jade': 1, 'moon_cassia_wood': 1}, rareMaterials: {'blood_ginseng': 0.01}, manualFragmentChance: 0.005,
    bossSig: {'wyrm_blood': 0.3},
    bossManuals: ['fire_crow_strike'],
    firstClear: FirstClear(jade: 150, items: {'beast_egg_t4': 1}, manuals: ['fire_crow_strike']),
    unlockGround: 'sunscorch_dunes',
  ),
  MapDef(
    id: 'map10', name: 'Ghost Mist Forest', n: 10, region: 4, element: Elem.earth, tier: 4,
    minRealm: 5, minLevel: 4, maxRealm: 5, maxLevel: 9,
    zones: [
      ZoneDef('Talisman Woods', '一', ['wandering_ghost', 'hopping_corpse'], 48, 4, 1.0),
      ZoneDef('Sunken Coffins', '二', ['ghost_lanterns', 'tomb_golem'], 49.33, 4, 1.25),
      ZoneDef('Ancestral Tomb', '三', ['yin_puppet', 'bone_priest'], 50.67, 4, 1.5),
    ],
    boss: 'corpse_king', bossPower: 51.4, bossTier: 4,
    materials: {'soul_lotus': 1, 'ice_jade': 1}, manualFragmentChance: 0.01,
    bossSig: {'yin_soul_jade': 0.3},
    bossManuals: ['earth_wall', 'yellow_springs_yin'],
    firstClear: FirstClear(jade: 150, gear: 'robe_t4', gearRarity: Rarity.earth, manuals: ['earth_wall']),
    unlockGround: 'yin_spirit_altar',
  ),
  MapDef(
    id: 'map11', name: 'Azure Sea Isles', n: 11, region: 4, element: Elem.water, tier: 4,
    minRealm: 5, minLevel: 7, maxRealm: 6, maxLevel: 2,
    zones: [
      ZoneDef('Shell Beach', '一', ['reef_shark', 'coral_golem'], 51, 4, 1.0),
      ZoneDef('Sea Arches', '二', ['siren', 'jellyfish_bloom'], 52, 4, 1.25),
      ZoneDef('Pirate Cove', '三', ['pirate_cultivator', 'tide_priest'], 53, 4, 1.5),
    ],
    boss: 'kraken_matriarch', bossPower: 53.55, bossTier: 4,
    materials: {'lava_crab': 1, 'spirit_crystal': 1}, rareMaterials: {'moon_pearl': 0.02}, manualFragmentChance: 0.005,
    bossSig: {'kraken_ink': 0.4}, twinSword: 'kraken_twin_fangs',
    bossManuals: ['tidal_wave', 'endless_sea'],
    firstClear: FirstClear(jade: 200, items: {'manual_fragment': 10}, manuals: ['tidal_wave']),
    unlockGround: 'tidal_reef_platform',
  ),
  MapDef(
    id: 'map12', name: 'Sky Bridge Peaks', n: 12, region: 5, element: Elem.metal, tier: 5,
    minRealm: 6, minLevel: 1, maxRealm: 6, maxLevel: 5,
    zones: [
      ZoneDef('Pine Ledge', '一', ['cloud_crane', 'peak_guardian'], 54, 5, 1.0),
      ZoneDef('Sky Bridge', '二', ['wind_blade_spirit', 'eagle_flock'], 55.33, 5, 1.25),
      ZoneDef('Wind Summit', '三', ['golden_griffin', 'sky_monk'], 56.67, 5, 1.5),
    ],
    boss: 'golden_roc', bossPower: 57.4, bossTier: 5,
    materials: {'starsilver': 1, 'thunderstruck_peach_wood': 1, 'star_shrimp': 1}, manualFragmentChance: 0.005,
    bossSig: {'roc_feather': 0.4, 'roc_blood': 0.25},
    bossManuals: ['golden_roc_wing'],
    firstClear: FirstClear(jade: 200, gear: 'boots_t5', gearRarity: Rarity.heaven, manuals: ['golden_roc_wing']),
    unlockGround: 'cloud_sea_peak',
  ),
  MapDef(
    id: 'map13', name: 'Scorched Volcano', n: 13, region: 5, element: Elem.fire, tier: 5,
    minRealm: 6, minLevel: 4, maxRealm: 6, maxLevel: 9,
    zones: [
      ZoneDef('Obsidian Cliffs', '一', ['magma_hound', 'obsidian_golem'], 57, 5, 1.0),
      ZoneDef('Lava Rivers', '二', ['ember_sprites', 'fire_witch'], 58.33, 5, 1.25),
      ZoneDef('Caldera', '三', ['lava_giant', 'salamander_guard'], 59.67, 5, 1.5),
    ],
    boss: 'lava_salamander_lord', bossPower: 60.4, bossTier: 5,
    materials: {'blood_ginseng': 1, 'starsilver': 1.2}, manualFragmentChance: 0.005,
    bossSig: {'salamander_heart': 0.3},
    bossManuals: ['lava_eruption'],
    firstClear: FirstClear(jade: 200, items: {'manual_fragment': 10}, manuals: ['lava_eruption']),
    unlockGround: 'volcano_crater_forge',
  ),
  MapDef(
    id: 'map14', name: 'Spirit Beast Plains', n: 14, region: 5, element: Elem.wood, tier: 5,
    minRealm: 6, minLevel: 7, maxRealm: 7, maxLevel: 2,
    zones: [
      ZoneDef('Flower Meadow', '一', ['thunderhoof_bison', 'grass_serpent'], 60, 5, 1.0),
      ZoneDef('Beast Trail', '二', ['wolf_pack', 'elder_stag'], 61, 5, 1.25),
      ZoneDef('Spirit Grove', '三', ['ironhide_rhino', 'ape_warrior'], 62, 5, 1.5),
    ],
    boss: 'ancient_ape_sovereign', bossPower: 62.55, bossTier: 5,
    materials: {'blood_ginseng': 1, 'thunderstruck_peach_wood': 1}, manualFragmentChance: 0.005,
    bossSig: {'sovereign_blood': 0.3}, twinSword: 'sovereign_twin_blades',
    bossManuals: ['thorn_storm', 'ten_thousand_beast'],
    firstClear: FirstClear(jade: 250, items: {'beast_egg_t5': 1}, manuals: ['thorn_storm']),
    unlockGround: 'primal_spirit_spring',
  ),
  MapDef(
    id: 'map15', name: 'Shattered Realm', n: 15, region: 6, element: Elem.earth, tier: 6,
    minRealm: 7, minLevel: 1, maxRealm: 7, maxLevel: 5,
    zones: [
      ZoneDef('Floating Shards', '一', ['rift_crawler', 'floating_rock_golem'], 63, 6, 1.0),
      ZoneDef('Space Cracks', '二', ['void_moth_swarm', 'space_tearer'], 64.33, 6, 1.25),
      ZoneDef('Broken Mountain', '三', ['gravity_beast', 'void_sentinel'], 65.67, 6, 1.5),
    ],
    boss: 'void_golem', bossPower: 66.4, bossTier: 6,
    materials: {'void_stone': 1.2, 'void_willow': 1}, manualFragmentChance: 0.005,
    bossSig: {'void_core': 0.3},
    bossManuals: ['void_collapse', 'void_heart'],
    firstClear: FirstClear(jade: 250, items: {'dao_pattern_stone': 3}, manuals: ['void_collapse']),
    unlockGround: 'void_rift_edge',
  ),
  MapDef(
    id: 'map16', name: 'Star Sea Ruins', n: 16, region: 6, element: Elem.water, tier: 6,
    minRealm: 7, minLevel: 4, maxRealm: 7, maxLevel: 9,
    zones: [
      ZoneDef('Starlit Shallows', '一', ['starfish_swarm', 'astral_ray'], 66, 6, 1.0),
      ZoneDef('Star Temple', '二', ['sunken_star_priest', 'ruin_colossus'], 67.33, 6, 1.25),
      ZoneDef('Leviathan Arch', '三', ['comet_shark', 'abyssal_knight'], 68.67, 6, 1.5),
    ],
    boss: 'star_eater_leviathan', bossPower: 69.4, bossTier: 6,
    materials: {'star_orchid': 1, 'void_angler': 1}, rareMaterials: {'star_pearl': 0.02}, manualFragmentChance: 0.005,
    bossSig: {'leviathan_blood': 0.25}, twinSword: 'leviathan_twin_fins',
    bossManuals: ['star_sea_torrent'],
    firstClear: FirstClear(jade: 250, gear: 'ring_t6', gearRarity: Rarity.heaven, manuals: ['star_sea_torrent']),
    unlockGround: 'starlight_observatory',
  ),
  MapDef(
    id: 'map17', name: 'Demon Border', n: 17, region: 6, element: Elem.fire, tier: 6,
    minRealm: 7, minLevel: 7, maxRealm: 8, maxLevel: 2,
    zones: [
      ZoneDef('Scorched Field', '一', ['imp_horde', 'hellhound'], 69, 6, 1.0),
      ZoneDef('Burning Towers', '二', ['demon_cultivator', 'bone_fiend'], 70, 6, 1.25),
      ZoneDef('Border Fortress', '三', ['demon_vanguard', 'blood_witch'], 71, 6, 1.5),
    ],
    boss: 'demon_general', bossPower: 71.55, bossTier: 6,
    materials: {'star_orchid': 1, 'void_stone': 1.2}, manualFragmentChance: 0.005,
    bossSig: {'demon_seal': 0.3},
    bossManuals: ['demon_flame'],
    firstClear: FirstClear(jade: 300, items: {'manual_fragment': 15}, manuals: ['demon_flame']),
    unlockGround: 'demon_slaying_wall',
  ),
];

/// True for content on the M2 ladder (maps 9-17 and D3 monsters).
bool usesM2Ladder(MonsterDef m) => monstersM2.containsKey(m.id) && !monstersM2Gc.contains(m.id);

/// M2 monsters fought at Golden Core power (D2 Ancient Tomb of Sword Saints, GC 1-9): the M1 reference.
const monstersM2Gc = {'sword_puppet', 'sword_spirit', 'tomb_guardian', 'sword_ghost', 'first_blade_guardian', 'sword_saints_shade'};

/// Technique ids the M2 map bosses teach (06-Techniques Sources). They come with the M2 techniques
/// work; until those tables hold them a first clear or a repeat drop skips the missing ones.
const m2BossTechniques = ['fire_crow_strike', 'earth_wall', 'yellow_springs_yin', 'tidal_wave', 'endless_sea', 'golden_roc_wing',
  'lava_eruption', 'thorn_storm', 'ten_thousand_beast', 'void_collapse', 'void_heart', 'star_sea_torrent', 'demon_flame'];
