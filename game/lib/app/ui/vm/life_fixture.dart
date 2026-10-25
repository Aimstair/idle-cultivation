// Board fixtures for the life-skill, Rebirth, Routine and Offline boards (dev builds only,
// `?board=F23|F40|F41|F42|F43|F45|F46|F47|F60|F61`). They load the boards' sample save (SCREENS-BRIEF
// §2: Lin Yue, Golden Core 4, Iron Bone 6, 48.2K stones, 320 Jade; Mining 42, Alchemy 36, Forging 28)
// into the real state, freeze the sim (timeScale 0; `&live=1` lets it run) and list the few board
// values no M1 system produces: Spirit Fields (v1.0), Karma and the Merchant's Memory share (v1.0
// perks), quests (the unclaimed-rewards chip) and the mid-hold frame of F23.

import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../controller.dart';
import 'gear_fixture.dart';
import 'pets_fixture.dart';

class LifeFixture {
  final String board;
  /// F40: "Fields · 1 ready" on the Farming row (Spirit Fields are v1.0).
  final int? fieldsReady;
  /// F45: the recipe the board selects.
  final String? craftRecipe;
  /// F46: the piece the board reforges.
  final ItemKind? reforgeKind;
  /// F47: indices (in the Bag's unequipped gear) of the picked pieces.
  final List<int> salvagePicks;
  /// F23: Karma (+8, "5 Qi · 3 Body", balance 12), the kept share with 2 ranks of Merchant's Memory,
  /// the quest chip, and the hold frozen at 0.8 s.
  final int? karma, karmaBalance;
  final String? karmaSplit, warning;
  final double? keptShare, holdAt;
  const LifeFixture(this.board, {this.fieldsReady, this.craftRecipe, this.reforgeKind, this.salvagePicks = const [], this.karma,
      this.karmaBalance, this.karmaSplit, this.warning, this.keptShare, this.holdAt});

  static final _all = <String, LifeFixture>{
    'F40': const LifeFixture('F40', fieldsReady: 1),
    'F41': const LifeFixture('F41'),
    'F42': const LifeFixture('F42'),
    'F43': const LifeFixture('F43'),
    'F45': const LifeFixture('F45', craftRecipe: 'spirit_steel_jian'),
    'F46': const LifeFixture('F46', reforgeKind: ItemKind.robe),
    'F47': const LifeFixture('F47', salvagePicks: [0, 1, 2]),
    'F23': const LifeFixture('F23', karma: 8, karmaBalance: 12, karmaSplit: '5 Qi · 3 Body', warning: '2 quest rewards unclaimed',
        keptShare: .20, holdAt: .8),
    'F60': const LifeFixture('F60'),
    'F61': const LifeFixture('F61'),
  };

  static Map<String, String> get demos => {for (final k in _all.keys) k: 'life:$k'};

  static LifeFixture? of(GameController g) {
    if (!g.demoMode) return null;
    return _all[Uri.base.queryParameters['board']?.toUpperCase()];
  }

  static void apply(GameController g, String demo) {
    final board = demo.substring(5);
    g.demoMode = true;
    final live = Uri.base.queryParameters['live'] == '1';
    final st = GameState()
      ..realm = 4
      ..level = 4
      ..qiMax = 462e3 * Balance.unit
      ..qi = 296e3 * Balance.unit
      ..bodyStage = 1
      ..bodyLayer = 6
      ..stones = 48200
      ..jade = 320
      ..knownMethods = ['basic_breathing', 'azure_cloud']
      ..equippedMethod = 'azure_cloud'
      ..unlockedGrounds = ['humble_hut', 'village_courtyard', 'bamboo_hermitage', 'pass_fort_drill_yard', 'moonlit_lake_pavilion',
          'ember_hot_springs', 'ruined_meditation_hall']
      ..meditateGround = 'moonlit_lake_pavilion'
      ..trainGround = 'ember_hot_springs'
      ..activity = Activity.meditate;
    for (var i = 0; i < 5; i++) {
      st.mapWins[maps[i].id] = [20, 20, 20];
      st.bossesCleared.add(maps[i].id);
      st.firstClears.add(maps[i].id);
    }
    st.mapWins['map06'] = [20, 16, 0];
    st.mapIdx = 5;
    st.zone = 1;
    st.hpMax = 16.8e3 * Balance.unit;
    st.hp = 14.2e3 * Balance.unit;
    st.bestLadder = ladderPos(4, 4);
    st.skillLv = {'mining': 42, 'alchemy': 36, 'forging': 28, 'woodcutting': 12, 'fishing': 8, 'cooking': 5, 'farming': 18};
    st.skillXp = {'mining': 2110, 'alchemy': 610, 'forging': lifeXpToNext(28) * .22, 'woodcutting': lifeXpToNext(12) * .58,
      'fishing': lifeXpToNext(8) * .3, 'cooking': lifeXpToNext(5) * .12, 'farming': lifeXpToNext(18) * .4};
    st.pickaxe = 1;
    st.furnace = 1;
    st.autoFuel = true;
    g.state = st;
    final sim = Sim(st);
    g.sim = sim;
    g.timeScale = live ? 1 : 0;
    // the Character fixture's gear (Iron Jian +6, Earth Robe +5 ...) and bag
    gearBoardDemo(g, 'equipment');
    PetsFixture.sampleFields(sim); // F40 "Fields · 1 ready" (live), F44
    st.activity = Activity.meditate;
    st.equippedMethod = 'azure_cloud'; // the Water method of the boards' sample save (Moonlit Lake ×1.32)
    void setCount(String id, int n) {
      final have = sim.count(id);
      if (have > n) sim.removeItem(id, have - n);
      if (have < n) sim.addItem(id, count: n - have);
    }

    // materials and pills of the boards
    for (final e in {
      'purple_cloud_grass': 14, 'thunder_crystal': 27, 'frost_qilin_horn': 0, 'ironwood': 48, 'qi_gathering_pill': 12, 'healing_pill': 31,
      'qi_recovery_pill': 6, 'mending_pill': 2, 'marrow_pill': 0, 'heart_calming_pill': 3, 'medicinal_bath': 5, 'purple_cloud_bath': 1,
      'golden_core_pill': 1, 'nascent_pill': 0, 'refining_stone': 9, 'dao_pattern_stone': 2, 'iron_ore': 42, 'beast_core_t2': 14,
      'spirit_crystal': 16, 'viper_fang': 2,
    }.entries) {
      setCount(e.key, e.value);
    }
    // worker 1 mines Thunder Rock (17 s left, Spirit Crystal Vein ×200 queued); worker 2 brews Qi Recovery Pills 4/10 (5:12 left)
    st.workers = [
      WorkerSlot(queue: [Job('mining', 'thunder_rock'), Job('mining', 'spirit_crystal_vein', target: 200)], p: 10.6),
      WorkerSlot(queue: [Job('alchemy', 'qi_recovery_pill', target: 10, done: 4), Job('alchemy', 'healing_pill', target: 20)], p: 8 * 60 * .9 - 312,
          started: true, fuelTier: 2),
    ];
    String route = '/life/workers';
    switch (board) {
      case 'F41':
        route = '/life/mining';
      case 'F42':
        route = '/life/alchemy';
      case 'F43':
        route = '/life/forge?tab=enhance';
      case 'F45':
        setCount('ironwood', 9);
        st.workers[1] = WorkerSlot(queue: [Job('forging', 'moonlit_saber', target: 1)], p: 60 - 19, started: true);
        route = '/life/forge?tab=craft';
      case 'F46':
        final robe = sim.equippedItem(ItemKind.robe)!;
        robe.affixes
          ..clear()
          ..addAll({'hpPct': .052, 'temperPct': .048});
        st.reforgeLog[robe.uid] = [.044, .061, .052];
        setCount('dao_pattern_stone', 2);
        route = '/life/forge?tab=reforge';
      case 'F47':
        st.bag.removeWhere((it) => it.isGear && !sim.isEquipped(it.uid));
        Item add(String id, Rarity r, {int enh = 0, bool locked = false, int ref = 0}) {
          final it = sim.addItem(id, rarity: r, stats: sim.makeGear(id, r).stats)!;
          it.enh = enh;
          it.locked = locked;
          it.refSpent = ref;
          return it;
        }
        add('iron_jian', Rarity.mortal);
        add('moonlit_saber', Rarity.spirit);
        add('bracers_t3', Rarity.earth, enh: 2, ref: 6);
        add('hemp_robe', Rarity.mortal);
        add('boots_t2', Rarity.spirit);
        add('ring_t2', Rarity.spirit, locked: true);
        add('talisman_t1', Rarity.mortal);
        add('pendant_t2', Rarity.spirit);
        add('copper_greatsword', Rarity.mortal);
        add('spirit_steel_jian', Rarity.spirit, enh: 1);
        add('bamboo_saber', Rarity.mortal);
        add('talisman_t3', Rarity.heaven, locked: true);
        st.manualSalvages = 61;
        st.autoSalvage['on'] = false;
        route = '/life/forge?tab=salvage';
      case 'F23':
        st
          ..realm = 4
          ..level = 9
          ..bodyStage = 2
          ..bodyLayer = 9
          ..rebirths = 2
          ..rebirthQiMult = 1.5
          ..rebirthBodyMult = 1.28
          ..lifeStartMs = DateTime.now().millisecondsSinceEpoch - 14 * 86400000;
        st.qiMax = 1.29e6 * Balance.unit;
        st.qi = st.qiMax * .4;
        route = '/rebirth';
      case 'F60':
        st.routine = RoutineDef('Grind & Grow', [
          RoutineStep(Activity.battle.index, 'hpBelow', where: '5:1', v: .30),
          RoutineStep(Activity.train.index, 'hpFull', where: 'ember_hot_springs'),
          RoutineStep(Activity.meditate.index, 'minutes', where: 'moonlit_lake_pavilion', v: 60),
        ]);
        st.routineOn = true;
        st.routineLoops = 2;
        st.routineLast = {'t': 9600, 'qiMax': 12100 * Balance.unit, 'hpMax': 900 * Balance.unit, 'kills': 410};
        route = '/routine';
      case 'F61':
        st.qi = st.qiMax;
        st.routine = RoutineDef('Grind & Grow', [
          RoutineStep(Activity.battle.index, 'hpBelow', where: '5:1', v: .30),
          RoutineStep(Activity.train.index, 'hpFull', where: 'ember_hot_springs'),
          RoutineStep(Activity.meditate.index, 'minutes', where: 'moonlit_lake_pavilion', v: 60),
        ]);
        g.pendingOffline = OfflineSummary(22320, 38400, 2140, 12400, 512,
            {'thunder_essence': 6, 'beast_core_t3': 42, 'healing_pill': 6},
            {Activity.battle: 7800, Activity.train: 6000, Activity.meditate: 8520}, 2, 1, false,
            awaySeconds: 22320, capSeconds: offlineCapSeconds,
            bands: [
              OfflineBand(Activity.battle, 'map06:1', 'Thunder Peak · Zone 2', seconds: 7800, retreats: 2),
              OfflineBand(Activity.train, 'ember_hot_springs', 'Ember Hot Springs', seconds: 6000),
              OfflineBand(Activity.meditate, 'moonlit_lake_pavilion', 'Moonlit Lake Pavilion', seconds: 8520),
            ],
            gear: [{'uid': 0, 'id': 'frostbite_saber', 'r': Rarity.spirit.index}],
            lifeSkills: {'mining': {'iron_ore': 44, 'xp': 3300}, 'alchemy': {'healing_pill': 6, 'xp': 180}},
            healed: [{'type': 'qiDeviation', 'ago': 10800}],
            routineName: 'Grind & Grow',
            battleMap: 'map06');
        route = '/';
    }
    sim.invalidateGear();
    g.initialRoute = route == '/' ? null : route;
  }
}
