// Board fixtures for the Character screens (dev only, `?board=F30|F31|F32|F33|F34|F53`): the sample
// save of SCREENS-BRIEF §2 (Lin Yue, GC 4, Iron Bone 6, 48.2K stones, 320 Jade, Thunder Peak Z2) with
// the gear, techniques, bag and Pavilion stock drawn on the boards. Stats are set so the derived
// numbers match the boards (Iron Jian +6 ×1.38, Earth Robe +5 +1,240 HP, Ring +3 ×1.31...). Values no
// core system produces yet (the title) come from [GearFixture].

import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../controller.dart';

class GearFixture {
  /// F31 title row: no titles table in the core yet.
  final String? title, titleBonus;
  const GearFixture({this.title, this.titleBonus});

  static const _sample = GearFixture(title: 'Core Disciple', titleBonus: '+1% Qi · +1% HP');
  static const boards = {'F30', 'F31', 'F32', 'F33', 'F34', 'F53'};

  static GearFixture? of(GameController g) {
    if (!g.demoMode) return null;
    final b = Uri.base.queryParameters['board']?.toUpperCase();
    return boards.contains(b) ? _sample : null;
  }
}

/// Builds the board state on top of `_boardSample` and returns the route to open.
String gearBoardDemo(GameController g, String which) {
  final sim = g.sim, s = g.state;
  s.bag.clear();
  s.equipped.clear();
  s.mapIdx = 5; // Thunder Peak (map 6)
  s.zone = 1;
  s.activity = Activity.meditate;

  Item add(String id, Rarity r, Map<String, double>? stats,
      {Map<String, double>? affixes, int enh = 0, bool isNew = false, bool locked = false, int ilvl = 1, String src = '', bool equip = false}) {
    final roll = sim.makeGear(id, r, ilvl: ilvl);
    final it = sim.addItem(id, rarity: r, stats: stats ?? roll.stats, affixes: affixes ?? roll.affixes, ilvl: ilvl, src: src)!;
    it.enh = enh;
    it.locked = locked;
    if (equip) sim.equip(it.uid);
    it.isNew = isNew;
    return it;
  }

  // ---- the bag (F34: 62 / 90), oldest first so "newest" lists the board's order
  const filler = ['leather_bracers', 'hemp_robe', 'cloth_boots', 'ring_t1', 'talisman_t1', 'pendant_t1', 'bamboo_saber', 'iron_jian',
      'copper_greatsword', 'robe_t2', 'bracers_t2', 'boots_t2'];
  for (var i = 0; i < 34; i++) {
    add(filler[i % filler.length], i % 3 == 0 ? Rarity.spirit : Rarity.mortal, null, src: 'Bamboo Grove · Zone ${1 + i % 3}');
  }
  // the board's visible rows, last to first
  add('leather_bracers', Rarity.mortal, null, src: 'Bamboo Grove · Zone 1');
  add('viper_twin_fangs', Rarity.spirit, null, src: 'Bamboo Grove · Boss');
  add('pendant_t1', Rarity.mortal, null);
  add('bamboo_saber', Rarity.mortal, null);
  add('talisman_t1', Rarity.mortal, null);
  add('ring_t2', Rarity.mortal, null);
  add('spirit_steel_jian', Rarity.mortal, null);
  add('boots_t3', Rarity.spirit, null, src: 'Thunder Peak · Zone 1');
  add('robe_t3', Rarity.mortal, null, src: 'Thunder Peak · Zone 1');
  add('frostbite_saber', Rarity.mortal, null, src: 'Thunder Peak · Zone 1');
  add('bracers_t3', Rarity.spirit, null, src: 'Thunder Peak · Zone 2');
  add('talisman_t2', Rarity.mortal, null);
  add('pendant_t3', Rarity.spirit, null, src: 'Thunder Peak · Zone 2');
  add('boots_t3', Rarity.mortal, null, isNew: true, src: 'Thunder Peak · Zone 2');
  add('robe_t2', Rarity.spirit, null, enh: 1);
  add('bracers_t2', Rarity.mortal, null);
  add('serpent_twin_blades', Rarity.spirit, null, locked: true, src: 'Lake of Serpents · Boss');
  add('moonlit_saber', Rarity.spirit, null, enh: 2);
  add('thunder_hawk_greatsword', Rarity.earth, null, locked: true, src: 'Thunder Peak · Boss');
  add('thunder_crystal_jian', Rarity.spirit, null, isNew: true, src: 'Thunder Peak · Zone 2');
  // F32: the new Earth Ring
  add('ring_t3', Rarity.earth, {'temperMult': 1.29, 'hpPct': 0.09, 'dodgePct': 0.024}, ilvl: 2, isNew: true, src: 'Thunder Peak · Zone 2');

  // ---- equipped (F30)
  add('iron_jian', Rarity.spirit, {'dmg': 1.339}, affixes: {'atkPct': 0.03, 'critPct': 0.015}, enh: 6, equip: true);
  add('robe_t3', Rarity.earth, {'hp': 1033 * Balance.unit, 'def': 62 * Balance.unit}, affixes: {'defPct': 0.05, 'spd': 5}, enh: 5, equip: true);
  add('bracers_t3', Rarity.earth, {'atk': 160.3 * Balance.unit, 'crit': 0.01}, affixes: {'atkPct': 0.05, 'critDmgPct': 0.12}, enh: 4, equip: true);
  add('boots_t2', Rarity.spirit, {'spd': 8.04, 'dodge': 0.01}, affixes: {'dodgePct': 0.015}, enh: 3, equip: true);
  add('talisman_t3', Rarity.heaven, {'qiMult': 1.42, 'btChance': 0.034}, equip: true);
  add('ring_t3', Rarity.earth, {'temperMult': 1.2925, 'healPct': 0.0755}, enh: 3, equip: true);
  add('pendant_t2', Rarity.spirit, {'stonesMult': 1.12, 'dmgMult': 1.09, 'critDmgPct': 0.06}, equip: true);

  // ---- materials and pills (Bag tabs)
  sim.addItem('manual_fragment', count: 7);
  sim.addItem('refining_stone', count: 42);
  sim.addItem('spirit_crystal', count: 16);
  sim.addItem('thunder_crystal', count: 5);
  sim.addItem('beast_core_t3', count: 23);
  sim.addItem('dao_pattern_stone', count: 2);
  sim.addItem('healing_pill', count: 12);
  sim.addItem('qi_recovery_pill', count: 6);
  sim.addItem('mending_pill', count: 1);
  sim.addItem('clear_mind_pill', count: 3);

  // ---- auto-salvage unlocked and on (F34 strip)
  s.manualSalvages = autoSalvageUnlockCount;
  sim.setAutoSalvage(on: true, maxRarity: 1, belowTier: true);

  // ---- techniques (F33)
  s.knownMethods = ['basic_breathing', 'verdant_spring', 'azure_cloud', 'thunder_sovereign'];
  s.equippedMethod = 'thunder_sovereign';
  s.knownArts
    ..clear()
    ..addAll(['flying_sword', 'mountain_fist', 'vine_bind', 'verdant_heal', 'water_mirror_shield', 'flame_palm', 'golden_bell_guard']);
  s.techLevels = {
    'thunder_sovereign': 4, 'azure_cloud': 3, 'verdant_spring': 2,
    'flying_sword': 5, 'mountain_fist': 3, 'vine_bind': 2, 'verdant_heal': 3, 'water_mirror_shield': 1, 'flame_palm': 2,
    'golden_bell_guard': 1,
  };
  s.comprehension = {'thunder_sovereign': 12, 'flying_sword': 18, 'mountain_fist': 6};
  s.artSlots = ['flying_sword', 'mountain_fist', null];
  s.artModes = [0, 0, 0];

  // ---- Sword Pavilion (F53): the board's stock, the timer at 3h 42m, 1 refresh used today
  const per = pavilionPeriodSeconds * 1000;
  final now = DateTime.now().millisecondsSinceEpoch;
  final virtualNow = (now ~/ per + 1) * per - (3 * 3600 + 42 * 60 + 30) * 1000;
  final off = virtualNow - now;
  sim.clock = () => DateTime.now().millisecondsSinceEpoch + off;
  Item offer(String id, Rarity r, Map<String, double> st, [Map<String, double>? af]) =>
      Item(0, id, rarity: r, stats: st, affixes: af ?? const {}, src: 'Sword Pavilion');
  s.pavStock = [
    offer('thunder_crystal_jian', Rarity.mortal, {'dmg': 1.10}),
    offer('frostbite_saber', Rarity.mortal, {'dmg': 1.12, 'critDmg': 0.30}),
    offer('thunder_hawk_greatsword', Rarity.mortal, {'dmg': 1.13}),
    offer('thunder_crystal_jian', Rarity.spirit, {'dmg': 1.27}, {'atkPct': 0.06, 'critPct': 0.03}),
    offer('frostbite_saber', Rarity.earth, {'dmg': 1.42, 'critDmg': 0.30}, {'critPct': 0.025, 'spd': 6}),
    offer('frostbite_saber', Rarity.spirit, {'dmg': 1.21, 'critDmg': 0.30}, {'spd': 6}),
  ];
  s.pavSold = List.filled(6, false, growable: true);
  s.pavPeriod = virtualNow ~/ per;
  s.pavTier = tierOfRealm(s.realm);
  sim.daily['pavRefresh'] = 1;

  sim.invalidateGear();
  s.hp = sim.hpMaxEff * 0.85;

  if (which == 'equipment:L') {
    // F30 Loadouts: the board's gear is the Meditate set; the Battle set (the Thunder Hawk greatsword) is
    // worn; the Tribulation set holds the board's gear under the longest name (16 letters)
    sim.overwriteLoadout(2);
    sim.renameLoadout(2, 'Heaven Thunder G');
    sim.switchLoadout(1);
    sim.equip(s.bag.firstWhere((i) => i.defId == 'thunder_hawk_greatsword').uid);
    sim.invalidateGear();
    s.hp = sim.hpMaxEff * 0.85;
  }
  return switch (which) {
    'overview' => '/character/overview',
    'compare' => '/character/equipment?item=${s.bag.firstWhere((i) => i.defId == 'ring_t3' && i.isNew).uid}',
    'techniques' => '/character/techniques',
    'bag' => '/character/bag',
    'pavilion' => '/pavilion',
    _ => '/character/equipment',
  };
}
