// Board fixtures for F10-F18 (dev builds only, `?board=F10` ... `?board=F18`, plus F16A-F16D for the four
// beats of the boss-unlock storyboard). They load the boards' sample save (SCREENS-BRIEF §2: Lin Yue,
// Golden Core 4, Thunder Peak Zone 2 at 16/20, maps 1-5 cleared, Flying Sword + Vine Bind) into the
// real state, freeze the sim (timeScale 0; add `&live=1` to let it run) and list the board values the
// core cannot produce from that state (readouts of a headless estimate, session counters, the M2
// dungeon D2 that F17/F18 show). Never used outside board demos.

import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../controller.dart';

/// A sample dungeon result for F18 (the board clears D2, which is M2 content).
class FixtureRun {
  final String name, tier, modifier;
  final int stars;
  final String time, hp, entries;
  final double hpShare, qiShare;
  const FixtureRun(this.name, this.tier, this.modifier, this.stars, this.time, this.hp, this.entries, this.hpShare, this.qiShare);
}

class M1Fixture {
  final String board;
  // F10 / F11 readouts (the headless estimate gives other numbers for this hand-made state)
  final String? kpm, sph, dph, retreat, kills;
  final bool openSettings;
  // F13 / F14 / F17: entries of the M2 dungeon D2 and the Trial Tower floor shown on the boards
  final bool showM2;
  // F16: the storyboard frozen at this time (s)
  final double? unlockAt;
  // F17: D1 tier selected on the board
  final int? d1Tier;
  const M1Fixture(this.board, {this.kpm, this.sph, this.dph, this.retreat, this.kills, this.openSettings = false, this.showM2 = false,
      this.unlockAt, this.d1Tier});

  static const _battle = M1Fixture('F10', kpm: '7.2', sph: '17.3K', dph: '38', retreat: '~14m', kills: '36');
  static final _all = <String, M1Fixture>{
    'F10': _battle,
    'F11': const M1Fixture('F11', kpm: '7.2', sph: '17.3K', dph: '38', retreat: '~14m', kills: '36', openSettings: true),
    'F12': const M1Fixture('F12'),
    'F13': const M1Fixture('F13', kpm: '7.2', showM2: true),
    'F14': const M1Fixture('F14', showM2: true),
    'F15': const M1Fixture('F15', kpm: '7.2', sph: '17.3K', dph: '38'),
    'F16A': const M1Fixture('F16A', unlockAt: .5, showM2: true),
    'F16B': const M1Fixture('F16B', unlockAt: 1.45, showM2: true),
    'F16C': const M1Fixture('F16C', unlockAt: 2.55, showM2: true),
    'F16D': const M1Fixture('F16D', unlockAt: 9, showM2: true),
    'F17': const M1Fixture('F17', showM2: true, d1Tier: 4),
    'F18': const M1Fixture('F18', showM2: true),
  };

  /// The board ids handled here and the demo key the controller passes back to [apply].
  static Map<String, String> get demos => {for (final k in _all.keys) k: 'm1:$k'};

  static M1Fixture? of(GameController g) {
    if (!g.demoMode) return null;
    final b = Uri.base.queryParameters['board']?.toUpperCase();
    return _all[b];
  }

  /// A Monday 00:00 UTC whose weekly modifier is Elemental Surge · Metal (F17: "Elemental Surge · Metal this week").
  static const fixedClockMs = (2910 * 7 - 3) * 86400000 + 4 * 3600000 + 1000;

  /// F18's run (the board's D2 clear).
  static const tombRun = FixtureRun('Ancient Tomb of Sword Saints', 'II', 'Metal Surge · +20% materials', 3, '1:24', '64% HP', '1/3', .64, .41);

  static void apply(GameController g, String demo) {
    final board = demo.substring(3);
    g.demoMode = true;
    final live = Uri.base.queryParameters['live'] == '1';
    final st = GameState()
      ..realm = 4
      ..level = 4
      ..qiMax = 462e3
      ..qi = 296e3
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
      ..knownArts = ['vine_bind', 'flying_sword']
      ..artSlots = ['flying_sword', 'vine_bind', null]
      ..artCd = {'vine_bind': 3.3}
      ..activity = Activity.battle;
    for (var i = 0; i < 5; i++) {
      st.mapWins[maps[i].id] = [20, 20, 20];
      st.bossesCleared.add(maps[i].id);
      st.firstClears.add(maps[i].id);
    }
    st.mapWins['map06'] = [20, 16, 0];
    st.mapIdx = 5;
    st.towerFloor = 12; // F14: "Trial Tower · Floor 12"
    st.zone = 1;
    st.hpMax = 19.1e3;
    st.hp = st.hpMax * .71;
    g.state = st;
    final sim = Sim(st)..clock = () => fixedClockMs;
    g.sim = sim;
    sim.addItem('healing_pill', count: 12);
    st.dungeonStars['d1'] = [3, 3, 2, 1, 0];
    g.timeScale = live ? 1 : 0;
    // the fight in progress: Storm Mantis at 48% HP (F11)
    final z = maps[5].zones[1];
    final e = sim.makeEnemy('storm_mantis', z.power)..hp = 0;
    e.hp = e.hpMax * .48;
    sim.enemy = e;
    g.recentLoot
      ..clear()
      ..addAll([
        {'id': 'beast_core_t3', 'r': Rarity.spirit.index, 'n': 3, 'fresh': -99},
        {'id': 'thunder_crystal', 'r': Rarity.mortal.index, 'n': 7, 'fresh': -99},
        {'id': 'spirit_crystal', 'r': Rarity.mortal.index, 'n': 2, 'fresh': -99},
        {'id': 'bracers_t3', 'r': Rarity.earth.index, 'n': 1, 'fresh': -99},
      ]);
    switch (board) {
      case 'F12':
        g.initialRoute = '/map';
      case 'F13':
        g.initialRoute = '/map/region/3?sel=map06';
      case 'F14':
        g.initialRoute = '/map/region/3?f=meditate&sel=glacial_cave_of_stillness';
      case 'F15':
        g.initialRoute = '/map/stage/6?zone=1';
      case 'F16A' || 'F16B' || 'F16C' || 'F16D':
        st.mapWins['map06'] = [20, 20, 20];
        st.zone = 2;
        st.bossesCleared.add('map06');
        st.firstClears.add('map06');
        st.unlockedGrounds.add('thunderstruck_summit');
        st.bossTimers['map06'] = 600;
        sim.enemy = null;
        g.initialRoute = '/map/unlock/6';
      case 'F17':
        st.hp = 16.4e3;
        g.initialRoute = '/dungeons';
      case 'F18':
        st.hp = st.hpMax * .64;
        st.qi = st.qiMax * .41;
        g.initialRoute = '/dungeons/clear';
    }
  }
}
