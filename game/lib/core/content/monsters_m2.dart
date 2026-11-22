// Monsters of maps 9-17, D2 Ancient Tomb of Sword Saints and D3 Beast Valley (M2 · v1.0), with the boss
// mechanics of content/03-Combat-Maps Part B and content/04-Dungeons. `sprite` is the final row id in
// art/character_manifest.csv: when that row's image is delivered (tools/inbox.py), build_assets.py
// writes assets/m1/chars/<sprite>.webp and the game draws it. Until then the app draws the stand-in
// below ([m2SpriteStandIn]: the manifest's attach_base, or the closest finished family sprite), tinted
// by the monster's element (app/ui/kit/monster_art.dart).
//
// Percent-of-Max-HP damage over time stays milder than A6, as for the M1 bosses (Whirlpool, the lava
// floor: 0.4-0.5% a second until the boss falls), and every boss's `atkScale` is calibrated to the ~60%
// win rate of the reference cultivator at the boss's power point (test/core/calibrate_m2_test.dart).
part of '../data.dart';

const monstersM2 = <String, MonsterDef>{
  // 9 Crimson Desert
  'sand_scorpion': MonsterDef('sand_scorpion', 'Sand Scorpion', 'm09_scorpion', 'Swift', Elem.fire),
  'dune_beetle': MonsterDef('dune_beetle', 'Dune Beetle', 'm09_beetle', 'Tank', Elem.earth),
  'mirage_djinn': MonsterDef('mirage_djinn', 'Mirage Djinn', 'm09_djinn', 'Caster', Elem.fire),
  'sandfly_swarm': MonsterDef('sandfly_swarm', 'Sandfly Swarm', 'm09_sandflies', 'Swarm', Elem.fire),
  'desert_raider': MonsterDef('desert_raider', 'Desert Raider', 'm09_raider', 'Brute', Elem.metal),
  'sunfire_lizard': MonsterDef('sunfire_lizard', 'Sunfire Lizard', 'm09_sunlizard', 'Caster', Elem.fire),
  'sand_wyrm': MonsterDef('sand_wyrm', 'Sand Wyrm', 'm09_wyrm', 'Brute', Elem.fire, rank: 'boss',
      mech: BossMech(burrowEvery: 15, burrowSeconds: 3, emergeStatus: 'stun', p2Dodge: 0.30, atkScale: 1.287)),
  // 10 Ghost Mist Forest
  'wandering_ghost': MonsterDef('wandering_ghost', 'Wandering Ghost', 'm10_ghost', 'Caster', Elem.water),
  'hopping_corpse': MonsterDef('hopping_corpse', 'Hopping Corpse', 'm10_corpse', 'Brute', Elem.earth),
  'ghost_lanterns': MonsterDef('ghost_lanterns', 'Ghost Lantern Swarm', 'm10_lanterns', 'Swarm', Elem.fire),
  'tomb_golem': MonsterDef('tomb_golem', 'Tomb Golem', 'm10_tombgolem', 'Tank', Elem.earth),
  'yin_puppet': MonsterDef('yin_puppet', 'Yin Puppet', 'm10_yinpuppet', 'Swift', Elem.earth),
  'bone_priest': MonsterDef('bone_priest', 'Bone Priest', 'm10_boneprient', 'Caster', Elem.earth),
  'corpse_king': MonsterDef('corpse_king', 'Corpse King', 'm10_corpseking', 'Tank', Elem.earth, rank: 'boss',
      mech: BossMech(reviveAt: 0.30, poisonEveryHits: 3, dotPct: 0.003, dotSeconds: 6, dotMaxStacks: 3,
          summon: 'hopping_corpse', summonCount: 2, summonEvery: 10, summonP2Only: true, atkScale: 0.302)),
  // 11 Azure Sea Isles
  'reef_shark': MonsterDef('reef_shark', 'Reef Shark', 'm11_shark', 'Swift', Elem.water),
  'coral_golem': MonsterDef('coral_golem', 'Coral Golem', 'm11_coralgolem', 'Tank', Elem.earth),
  'siren': MonsterDef('siren', 'Siren', 'm11_siren', 'Caster', Elem.water),
  'jellyfish_bloom': MonsterDef('jellyfish_bloom', 'Jellyfish Bloom', 'm11_jelly', 'Swarm', Elem.water),
  'pirate_cultivator': MonsterDef('pirate_cultivator', 'Pirate Cultivator', 'm11_pirate', 'Brute', Elem.metal),
  'tide_priest': MonsterDef('tide_priest', 'Tide Priest', 'm11_tidepriest', 'Caster', Elem.water),
  'kraken_matriarch': MonsterDef('kraken_matriarch', 'Kraken Matriarch', 'm11_kraken', 'Caster', Elem.water, rank: 'boss',
      mech: BossMech(startAddsPct: 0.06, startAddsCount: 4, addsDrEach: 0.25, specialEvery: 12, specialMult: 1.2, specialName: 'Ink Cloud',
          specialStatus: 'slow', p2StormPct: 0.005, p2StormSeconds: 999, atkScale: 1.008)),
  // 12 Sky Bridge Peaks
  'cloud_crane': MonsterDef('cloud_crane', 'Cloud Crane', 'm12_crane', 'Swift', Elem.metal),
  'peak_guardian': MonsterDef('peak_guardian', 'Peak Guardian', 'm12_peakguard', 'Tank', Elem.earth),
  'wind_blade_spirit': MonsterDef('wind_blade_spirit', 'Wind Blade Spirit', 'm12_windblade', 'Caster', Elem.metal),
  'eagle_flock': MonsterDef('eagle_flock', 'Eagle Flock', 'm12_eagles', 'Swarm', Elem.metal),
  'golden_griffin': MonsterDef('golden_griffin', 'Golden Griffin', 'm12_griffin', 'Brute', Elem.metal),
  'sky_monk': MonsterDef('sky_monk', 'Sky Monk', 'm12_monk', 'Caster', Elem.metal),
  'golden_roc': MonsterDef('golden_roc', 'Golden Roc', 'm12_roc', 'Swift', Elem.metal, rank: 'boss',
      mech: BossMech(dodge: 0.40, specialEvery: 10, specialMult: 3.0, specialName: 'Feather Storm', specialStatus: 'bleed', p2FlySeconds: 5,
          atkScale: 0.672)),
  // 13 Scorched Volcano
  'magma_hound': MonsterDef('magma_hound', 'Magma Hound', 'm13_magmahound', 'Swift', Elem.fire),
  'obsidian_golem': MonsterDef('obsidian_golem', 'Obsidian Golem', 'm13_obsidian', 'Tank', Elem.earth),
  'ember_sprites': MonsterDef('ember_sprites', 'Ember Sprites', 'm13_sprites', 'Swarm', Elem.fire),
  'fire_witch': MonsterDef('fire_witch', 'Fire Witch', 'm13_firewitch', 'Caster', Elem.fire),
  'lava_giant': MonsterDef('lava_giant', 'Lava Giant', 'm13_lavagiant', 'Brute', Elem.fire),
  'salamander_guard': MonsterDef('salamander_guard', 'Salamander Guard', 'm13_salguard', 'Tank', Elem.fire),
  'lava_salamander_lord': MonsterDef('lava_salamander_lord', 'Lava Salamander Lord', 'm13_salamander', 'Tank', Elem.fire, rank: 'boss',
      mech: BossMech(auraEvery: 3, auraStatus: 'burn', dotPct: 0.004, dotSeconds: 4, dotMaxStacks: 3, shieldEvery: 20, shieldEveryPct: 0.20,
          p2StormPct: 0.004, p2StormSeconds: 999, atkScale: 0.754)),
  // 14 Spirit Beast Plains
  'thunderhoof_bison': MonsterDef('thunderhoof_bison', 'Thunderhoof Bison', 'm14_bison', 'Brute', Elem.wood),
  'grass_serpent': MonsterDef('grass_serpent', 'Grass Serpent', 'm14_grasssnake', 'Swift', Elem.wood),
  'wolf_pack': MonsterDef('wolf_pack', 'Wolf Pack', 'm14_wolfpack', 'Swarm', Elem.wood),
  'elder_stag': MonsterDef('elder_stag', 'Elder Stag', 'm14_stag', 'Caster', Elem.wood),
  'ironhide_rhino': MonsterDef('ironhide_rhino', 'Ironhide Rhino', 'm14_rhino', 'Tank', Elem.earth),
  'ape_warrior': MonsterDef('ape_warrior', 'Ape Warrior', 'm14_apewarrior', 'Brute', Elem.wood),
  'ancient_ape_sovereign': MonsterDef('ancient_ape_sovereign', 'Ancient Ape Sovereign', 'm14_sovereign', 'Brute', Elem.wood, rank: 'boss',
      mech: BossMech(stackEvery: 8, stackAtk: 0.20, stackMax: 5, stacksClearOnSummonsDown: true, summon: 'ape_warrior', summonCount: 2,
          summonEvery: 15, summonP2Only: true, atkScale: 0.991)),
  // 15 Shattered Realm
  'rift_crawler': MonsterDef('rift_crawler', 'Rift Crawler', 'm15_crawler', 'Swift', Elem.earth),
  'floating_rock_golem': MonsterDef('floating_rock_golem', 'Floating Rock Golem', 'm15_rockgolem', 'Tank', Elem.earth),
  'void_moth_swarm': MonsterDef('void_moth_swarm', 'Void Moth Swarm', 'm15_moths', 'Swarm', Elem.water),
  'space_tearer': MonsterDef('space_tearer', 'Space Tearer', 'm15_tearer', 'Caster', Elem.metal),
  'gravity_beast': MonsterDef('gravity_beast', 'Gravity Beast', 'm15_gravity', 'Brute', Elem.earth),
  'void_sentinel': MonsterDef('void_sentinel', 'Void Sentinel', 'm15_voidsentinel', 'Tank', Elem.earth),
  'void_golem': MonsterDef('void_golem', 'Void Golem', 'm15_voidgolem', 'Tank', Elem.earth, rank: 'boss',
      mech: BossMech(defScale: 2.0, specialEvery: 15, specialMult: 1.2, specialName: 'Gravity Well', specialStatus: 'stun', p2SplitHp: 0.25,
          atkScale: 0.789)),
  // 16 Star Sea Ruins
  'starfish_swarm': MonsterDef('starfish_swarm', 'Starfish Swarm', 'm16_starfish', 'Swarm', Elem.water),
  'astral_ray': MonsterDef('astral_ray', 'Astral Ray', 'm16_ray', 'Swift', Elem.water),
  'sunken_star_priest': MonsterDef('sunken_star_priest', 'Sunken Star Priest', 'm16_starpriest', 'Caster', Elem.water),
  'ruin_colossus': MonsterDef('ruin_colossus', 'Ruin Colossus', 'm16_colossus', 'Tank', Elem.earth),
  'comet_shark': MonsterDef('comet_shark', 'Comet Shark', 'm16_cometshark', 'Swift', Elem.water),
  'abyssal_knight': MonsterDef('abyssal_knight', 'Abyssal Knight', 'm16_knight', 'Brute', Elem.metal),
  'star_eater_leviathan': MonsterDef('star_eater_leviathan', 'Star-Eater Leviathan', 'm16_leviathan', 'Brute', Elem.water, rank: 'boss',
      mech: BossMech(specialEvery: 14, specialMult: 3.0, specialName: 'Devour', specialHeal: 0.20, pulseEvery: 9, pulseMult: 1.0,
          p2PetSwallow: 6, atkScale: 0.828)),
  // 17 Demon Border
  'imp_horde': MonsterDef('imp_horde', 'Imp Horde', 'm17_imps', 'Swarm', Elem.fire),
  'hellhound': MonsterDef('hellhound', 'Hellhound', 'm17_hellhound', 'Swift', Elem.fire),
  'demon_cultivator': MonsterDef('demon_cultivator', 'Demon Cultivator', 'm17_demoncult', 'Caster', Elem.fire),
  'bone_fiend': MonsterDef('bone_fiend', 'Bone Fiend', 'm17_bonefiend', 'Brute', Elem.earth),
  'demon_vanguard': MonsterDef('demon_vanguard', 'Demon Vanguard', 'm17_vanguard', 'Tank', Elem.metal),
  'blood_witch': MonsterDef('blood_witch', 'Blood Witch', 'm17_bloodwitch', 'Caster', Elem.fire),
  'demon_general': MonsterDef('demon_general', 'Demon General', 'm17_general', 'Brute', Elem.fire, rank: 'boss',
      mech: BossMech(healCut: 0.20, specialEvery: 8, specialMult: 1.8, specialName: 'Cleave', specialStatus: 'burn', dotPct: 0.005, dotSeconds: 4,
          dotMaxStacks: 3, p2AtkGrowEvery: 10, p2AtkGrowPct: 0.10, atkScale: 1.247)),
  // D2 Ancient Tomb of Sword Saints (GC 1-9: the M1 reference, see monstersM2Gc)
  'sword_puppet': MonsterDef('sword_puppet', 'Sword Puppet', 'd2_swordpuppet', 'Tank', Elem.metal),
  'sword_spirit': MonsterDef('sword_spirit', 'Sword Spirit', 'd2_swordspirit', 'Swift', Elem.metal),
  'tomb_guardian': MonsterDef('tomb_guardian', 'Tomb Guardian', 'd2_tombguard', 'Brute', Elem.metal),
  'sword_ghost': MonsterDef('sword_ghost', 'Sword Ghost', 'd2_swordghost', 'Caster', Elem.metal),
  'first_blade_guardian': MonsterDef('first_blade_guardian', 'Guardian of the First Blade', 'd2_firstblade', 'Brute', Elem.metal, rank: 'miniboss',
      mech: BossMech(openingArmorBreak: true, specialEvery: 10, specialMult: 1.5, specialName: 'Armor Break', specialStatus: 'armorBreak')),
  'sword_saints_shade': MonsterDef('sword_saints_shade', "Sword Saint's Shade", 'd2_shade', 'Swift', Elem.metal, rank: 'boss',
      mech: BossMech(copyArtAt: 8, pulseEvery: 1, pulseMult: 0.6, pulseStatus: 'bleed', pulseP2Only: true, atkScale: 0.8)),
  // D3 Beast Valley
  'horned_wolf': MonsterDef('horned_wolf', 'Horned Wolf', 'd3_hornedwolf', 'Swift', Elem.wood),
  'rock_bear': MonsterDef('rock_bear', 'Rock Bear', 'd3_rockbear', 'Brute', Elem.earth),
  'spirit_monkey_troop': MonsterDef('spirit_monkey_troop', 'Spirit Monkey Troop', 'd3_monkeys', 'Swarm', Elem.wood),
  'elder_owl': MonsterDef('elder_owl', 'Elder Owl', 'd3_owl', 'Caster', Elem.water),
  'armored_boar': MonsterDef('armored_boar', 'Armored Boar', 'd3_boar', 'Tank', Elem.earth),
  'alpha_tiger': MonsterDef('alpha_tiger', 'Alpha Tiger', 'd3_tiger', 'Brute', Elem.wood, rank: 'miniboss',
      mech: BossMech(specialEvery: 10, specialMult: 1.6, specialName: 'Leap', specialStatus: 'stun')),
  'beast_mother': MonsterDef('beast_mother', 'Beast Mother', 'd3_mother', 'Tank', Elem.wood, rank: 'boss',
      mech: BossMech(summon: 'horned_wolf', summonCount: 2, summonEvery: 15, summonAtkEach: 0.10, atkScale: 0.8)),
};

/// The sprite to draw while a monster's own image is not delivered: the manifest's attach_base for EDIT
/// rows, otherwise the closest finished sprite of the same archetype and look. The app tints it by the
/// monster's element. Keys are manifest row ids (MonsterDef.sprite).
const m2SpriteStandIn = <String, String>{
  'm09_scorpion': 'B2', 'm09_beetle': 'm01_tortoise', 'm09_djinn': 'm04_shaman', 'm09_sandflies': 'm04_imps', 'm09_raider': 'm02_thug',
  'm09_sunlizard': 'm07_lizard', 'm09_wyrm': 'm03_serpent',
  'm10_ghost': 'm03_wraith', 'm10_corpse': 'm05_grave', 'm10_lanterns': 'm04_imps', 'm10_tombgolem': 'm04_charcoal',
  'm10_yinpuppet': 'm05_puppet', 'm10_boneprient': 'm05_skeletons', 'm10_corpseking': 'm10_corpse',
  'm11_shark': 'm03_eel', 'm11_coralgolem': 'm04_charcoal', 'm11_siren': 'm08_witch', 'm11_jelly': 'm03_frogs', 'm11_pirate': 'm02_swordsman',
  'm11_tidepriest': 'm03_drowned', 'm11_kraken': 'm03_serpent',
  'm12_crane': 'm03_heron', 'm12_peakguard': 'm05_guardian', 'm12_windblade': 'm06_wisp', 'm12_eagles': 'm06_fledglings',
  'm12_griffin': 'm06_thunderbird', 'm12_monk': 'm02_hedge', 'm12_roc': 'm06_hawk',
  'm13_magmahound': 'B2', 'm13_obsidian': 'm04_charcoal', 'm13_sprites': 'm04_imps', 'm13_firewitch': 'm08_witch', 'm13_lavagiant': 'm07_troll',
  'm13_salguard': 'm07_lizard', 'm13_salamander': 'm07_lizard',
  'm14_bison': 'm01_boar', 'm14_grasssnake': 'B1', 'm14_wolfpack': 'B2', 'm14_stag': 'm01_mistfox', 'm14_rhino': 'm09_beetle',
  'm14_apewarrior': 'm04_redape', 'm14_sovereign': 'm04_flameape',
  'm15_crawler': 'm06_mantis', 'm15_rockgolem': 'm04_charcoal', 'm15_moths': 'm08_bats', 'm15_tearer': 'm12_windblade', 'm15_gravity': 'm01_boar',
  'm15_voidsentinel': 'm06_bronze', 'm15_voidgolem': 'm04_charcoal',
  'm16_starfish': 'm03_frogs', 'm16_ray': 'm03_eel', 'm16_starpriest': 'm03_drowned', 'm16_colossus': 'm05_guardian', 'm16_cometshark': 'm11_shark',
  'm16_knight': 'm02_swordsman', 'm16_leviathan': 'm03_serpent',
  'm17_imps': 'm04_imps', 'm17_hellhound': 'B2', 'm17_demoncult': 'm02_hedge', 'm17_bonefiend': 'm05_skeletons', 'm17_vanguard': 'm06_bronze',
  'm17_bloodwitch': 'm08_witch', 'm17_general': 'm17_vanguard',
  'd2_swordpuppet': 'm05_puppet', 'd2_swordspirit': 'm06_wisp', 'd2_tombguard': 'm05_guardian', 'd2_swordghost': 'm03_wraith',
  'd2_firstblade': 'd2_tombguard', 'd2_shade': 'm02_swordsman',
  'd3_hornedwolf': 'B2', 'd3_rockbear': 'm08_bear', 'd3_monkeys': 'm04_redape', 'd3_owl': 'm03_heron', 'd3_boar': 'm01_boar',
  'd3_tiger': 'B2', 'd3_mother': 'm08_bear',
};
