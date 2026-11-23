// `?board=` states of the M2 world (v1.0: maps 9-17, regions 4-6, D2-D5) for captures next to the M1
// boards (dev builds only). The canvas has no M2 world boards; these reuse the F10-F18 screens with a
// player deep in the v1.0 world. Screens show live numbers; only the inputs are set here:
//   F12M2  World map: on Ghost Mist Forest (region 4), Sky Bridge Heights next and locked.
//   F13M2  Region 4 Ghost Mist Wilds: Crimson Desert cleared, on Ghost Mist Forest zone 2, Beast Valley.
//   F13M3  Region 5 Sky Bridge Heights: on Scorched Volcano, Herb King's Garden.
//   F15M2  Stage map of Scorched Volcano (zone 1 open).
//   F16M2  Boss-unlock storyboard of Crimson Desert (Sand Wyrm defeated), frozen on its last beat.
//   F10M2  Battle on Scorched Volcano zone 1 (stand-in sprites for the monsters still to be drawn).
//   F10M3  Battle on Crimson Desert zone 3 (delivered sprites).
//   F17M2  Dungeons: Spirit Vein Cave and the Tomb open, Beast Valley sealed (or open once NS is built).
//   F18D2  Dungeon cleared: a Tomb Tier II run.     F18D3  a Beast Valley sweep.
//   F17M4  Dungeons at Soul Formation: D1-D4 open (the list scrolls), the Void Labyrinth sealed.
//   F17M5  Dungeons at Void Breaking: all five open.
//   F18D4  a Herb King's Garden Tier III sweep.     F18D5  a Void Labyrinth Tier V sweep.
//   F10D5  Battle in the Void Labyrinth, waiting at the fork after wave 3 (paths chosen by hand).
// The realm is the map's own when this build models it (NS/SF/VB come with the M2 progression work),
// else Golden Core 9 with the body and pools of the reference cultivator at the map's power point.

import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../controller.dart';

abstract final class WorldFixture {
  static const demos = {
    'F12M2': 'w:F12M2', 'F13M2': 'w:F13M2', 'F13M3': 'w:F13M3', 'F15M2': 'w:F15M2', 'F16M2': 'w:F16M2', 'F10M2': 'w:F10M2',
    'F10M3': 'w:F10M3', 'F17M2': 'w:F17M2', 'F18D2': 'w:F18D2', 'F18D3': 'w:F18D3',
    'F17M4': 'w:F17M4', 'F17M5': 'w:F17M5', 'F18D4': 'w:F18D4', 'F18D5': 'w:F18D5', 'F10D5': 'w:F10D5',
  };

  /// A Monday with Elemental Surge · Metal (vm/m1_fixture.dart fixedClockMs).
  static const _clock = (2910 * 7 - 3) * 86400000 + 4 * 3600000 + 1000;

  static void apply(GameController g, String demo) {
    final board = demo.substring(2);
    g.demoMode = true;
    // the map the player stands on (0-based) and the zone
    final (at, zone) = switch (board) {
      'F12M2' || 'F13M2' => (9, 1),
      'F13M3' || 'F15M2' || 'F10M2' => (12, 0),
      'F16M2' || 'F10M3' => (8, 2),
      'F17M4' || 'F18D4' => (11, 0), // early Soul Formation
      'F17M5' || 'F18D5' || 'F10D5' => (14, 0), // early Void Breaking
      _ => (8, 0), // dungeons: early Nascent Soul
    };
    final m = maps[at];
    final g0 = m.zones[zone].power;
    final st = GameState();
    if (m.minRealm < realms.length) {
      st
        ..realm = m.minRealm
        ..level = m.minLevel + 1;
    } else {
      st
        ..realm = realms.length - 1
        ..level = 9;
    }
    final (bs, bl) = refBody2(g0);
    st
      ..bodyStage = bs.clamp(0, bodyStages.length - 1)
      ..bodyLayer = bs < bodyStages.length ? bl : 9
      ..hpMax = refHp2(g0)
      ..qiMax = qiCap(st.realm, st.level) * .9
      ..stones = 3.4e6
      ..jade = 860
      ..knownMethods = ['basic_breathing', 'azure_cloud', 'thunder_sovereign']
      ..equippedMethod = 'thunder_sovereign'
      ..knownArts = ['flying_sword', 'lightning_spear', 'frost_needle']
      ..artSlots = ['lightning_spear', 'flying_sword', null]
      ..activity = Activity.battle;
    st.hp = st.hpMax * .82;
    st.qi = st.qiMax * .7;
    for (var i = 0; i < at; i++) {
      st.mapWins[maps[i].id] = [20, 20, 20];
      st.bossesCleared.add(maps[i].id);
      st.firstClears.add(maps[i].id);
      final gr = groundForMap(maps[i].n);
      if (gr != null) st.unlockedGrounds.add(gr.id);
    }
    st.mapWins[m.id] = [for (var z = 0; z < 3; z++) z < zone ? 20 : z == zone ? 12 : 0];
    st.mapIdx = at;
    st.zone = zone;
    st.towerFloor = 46;
    st.dungeonStars['d1'] = [3, 3, 3, 3, 2];
    st.dungeonStars['d2'] = [3, 3, 2, 0, 0];
    if (at >= 11) {
      st.dungeonStars['d2'] = [3, 3, 3, 3, 2];
      st.dungeonStars['d3'] = [3, 3, 2, 0, 0];
    }
    if (at >= 14) {
      st.dungeonStars['d3'] = [3, 3, 3, 3, 3];
      st.dungeonStars['d4'] = [3, 3, 3, 2, 0];
    }
    g.state = st;
    final sim = Sim(st)..clock = () => _clock;
    g.sim = sim;
    g.timeScale = Uri.base.queryParameters['live'] == '1' ? 1 : 0;
    sim.addItem('healing_pill', count: 12);
    for (final id in ['ice_jade_jian', 'robe_t4', 'bracers_t4', 'boots_t4']) {
      final it = sim.addGear(id, Rarity.earth, ilvl: 3);
      if (it != null) sim.equip(it.uid);
    }
    // the fight in progress (frozen): the zone's first monster at 55% HP
    final e = sim.makeEnemy(m.zones[zone].roster.first, g0, field: true);
    e.hp = e.hpMax * .55;
    sim.enemy = e;
    switch (board) {
      case 'F12M2':
        g.initialRoute = '/map';
      case 'F13M2':
        g.initialRoute = '/map/region/4?sel=${m.id}';
      case 'F13M3':
        g.initialRoute = '/map/region/5';
      case 'F15M2':
        g.initialRoute = '/map/stage/${m.n}?zone=0';
      case 'F16M2':
        st.mapWins[m.id] = [20, 20, 20];
        st.bossesCleared.add(m.id);
        st.firstClears.add(m.id);
        st.unlockedGrounds.add(m.unlockGround);
        st.bossTimers[m.id] = 600;
        sim.enemy = null;
        g.initialRoute = '/map/unlock/${m.n}';
      case 'F10M2' || 'F10M3':
        break; // the play view on Battle
      case 'F17M2':
        g.initialRoute = '/dungeons';
      case 'F18D2':
        st.hp = st.hpMax * .64;
        sim.sweepDungeon('d2', tier: 1);
        g.initialRoute = '/dungeons/clear';
      case 'F18D3':
        st.dungeonStars['d3'] = [3, 2, 0, 0, 0];
        sim.sweepDungeon('d3', tier: 1);
        g.initialRoute = '/dungeons/clear';
      case 'F17M4' || 'F17M5':
        g.initialRoute = '/dungeons';
      case 'F18D4':
        st.dungeonStars['d4'] = [3, 3, 2, 0, 0];
        sim.sweepDungeon('d4', tier: 2);
        g.initialRoute = '/dungeons/clear';
      case 'F18D5':
        st.dungeonStars['d5'] = [3, 3, 3, 3, 1];
        sim.sweepDungeon('d5', tier: 4);
        g.initialRoute = '/dungeons/clear';
      case 'F10D5':
        // a Void Labyrinth run just past wave 3, waiting at the fork for a hand-picked path
        st.labyrinthManual = true;
        sim.enemy = null;
        sim.startDungeon('d5', 0);
        final run = sim.dungeonRun!;
        run
          ..wave = 4
          ..cleared = 3
          ..time = 38
          ..fork = List.of(labyrinthPaths)
          ..forkWait = 3;
        sim.enemy = null;
    }
    sim.invalidateGear();
  }
}
