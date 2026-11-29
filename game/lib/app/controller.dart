// Runs the simulation in real time, saves, applies offline progress on start, routes events to
// audio, toasts and the battle stage.

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../core/state/save_codec.dart';
import '../core/data.dart';
import '../core/model.dart';
import '../core/sim.dart';
import 'audio.dart';
import 'env.dart';
import 'play_view.dart';
import 'ui/modals/toast_center.dart' show SealToast, ToastTier;
import 'services/locale.dart' show loadCurrentContentText;
import 'services/prefs.dart';
import 'services/save_store.dart';
import 'ui/kit/monster_art.dart';
import 'ui/kit/sound.dart';
import 'ui/vm/shell_fixture.dart';
import 'ui/vm/cosm_fixture.dart';
import 'ui/vm/quests_fixture.dart';
import 'ui/vm/gear_fixture.dart';
import 'ui/vm/m1_fixture.dart';
import 'ui/vm/life_fixture.dart';
import 'ui/vm/skills_fixture.dart';
import 'ui/vm/pets_fixture.dart';
import 'ui/vm/board_fixture.dart' show BoardFixture;
import 'ui/modals/modal_queue.dart';
import 'ui/vm/modal_fixtures.dart';
import 'ui/vm/onboarding.dart';
import 'ui/vm/arc_fixture.dart';
import 'ui/vm/ascent_fixture.dart';
import 'ui/vm/world_fixture.dart';
import 'ui/screens/f09_breakthrough.dart' show btRunOwnedEvents;
import 'ui/screens/f63_create.dart' show randomBrushName;
import 'ui/vm/quests_vm.dart' show pushQuestToast;
import 'audio_lengths.g.dart';
import 'services/account.dart';
import 'services/leaderboard.dart' show lbSummary;
import 'services/rewarded_ad.dart' as rewarded;
import 'services/store.dart';
import 'services/notifications.dart';
import 'services/telemetry.dart';

class GameController extends ChangeNotifier with WidgetsBindingObserver {
  late SaveStore store;
  GameState state = GameState();
  late Sim sim = Sim(state);
  double timeScale = 1;
  OfflineSummary? pendingOffline;
  /// The overlay queue (modals F03-F08, F21/F22, F06, F69, F70, tips) and the F71 toast lane.
  final modals = ModalQueue();
  final battleEvents = StreamController<SimEvent>.broadcast();
  final audio = GameAudio();
  Ticker? _ticker;
  Duration _last = Duration.zero;
  Timer? _autosave;
  bool ready = false;
  int frame = 0;
  // battle readouts
  final List<double> killTimes = [];
  final List<Map<String, dynamic>> recentLoot = [];
  final List<List<double>> hpSamples = [];
  double _lastSample = -1;
  // "+N" floats from taps on the cultivator (Hub and Train)
  final List<({DateTime at, double amount, String kind})> tapFloats = [];
  /// What the play screen shows and the retreat / back-to-battle moves (play_view.dart).
  final view = PlayView();
  /// The boss entrance on Battle (play_view.dart), null when none runs.
  BossIntro? bossIntro;
  DateTime _introFiredAt = DateTime(0);
  /// Board fixtures only: called every frame with the real dt (vm/m1_fixture.dart `&retreatIn=`).
  void Function(double dt)? debugTick;
  PlayKey? _lastShown;

  Future<void> init(TickerProvider vsync) async {
    WidgetsBinding.instance.addObserver(this);
    modals.toasts.sound = _toastSound;
    _wireAudio();
    await MonsterArt.load(); // which M2 monster images the build ships (stand-ins for the rest, kit/monster_art.dart)
    final q = Uri.base.queryParameters;
    final demo = Env.current.debugTools ? (q['demo'] ?? boardDemos[q['board']?.toUpperCase()]) : null;
    var saves = const <String>[];
    try {
      store = await SaveStore.open();
      if (demo == null) saves = await store.candidates();
    } catch (e, st) {
      storageError = '$e';
      Telemetry.nonFatal(e, st, 'save storage open');
    }
    await AppPrefs.i.load(demo: demo != null); // device settings (services/prefs.dart)
    await loadCurrentContentText(); // the game data's names in the player's language (services/locale.dart)
    if (demo != null) {
      _demo(demo);
      // `&female=1`: the board state with Lin Yue's female sprites (store screenshots, tools/store/)
      if (q['female'] == '1') state.female = true;
      // `&realm=3&level=9`: the board state at another realm (captures of the long realm names on the Hub plate)
      if (int.tryParse(q['realm'] ?? '') case final rq?) {
        state.realm = rq.clamp(0, realms.length - 1);
        state.level = (int.tryParse(q['level'] ?? '') ?? state.level).clamp(1, 9);
      }
      // board demos show no tutorial (the F64 fixtures turn it on); the tap hints show as on F01/F02
      if (!ShellDirector.fixtureTutorial) state.tutorialSkipped = true;
      state.playerId = '7F3K-92QA';
    }
    // a fresh install starts with the opening cutscene (F62), then character creation (F63)
    if (demo == null && saves.isEmpty && storageError == null) initialRoute ??= '/intro';
    // newest first; a corrupt main file falls back to bak1, then bak2 (M1-PLAN §2.4)
    for (final raw in saves) {
      try {
        state = SaveCodec.decode(raw);
        AppPrefs.i.migrateInto(state); // brush name, dye, tutorial and tips from an older build's prefs (once)
        sim = Sim(state);
        final away = (DateTime.now().millisecondsSinceEpoch - state.lastSaveMs) / 1000.0;
        if (away > 60) await _offline(away);
        break;
      } on SaveCorrupt catch (e, st) {
        storageError = '$e';
        Telemetry.nonFatal(e, st, 'save corrupt, falling back');
        state = GameState();
        sim = Sim(state);
      }
    }
    if (demo == null && state.playerId.isEmpty) state.playerId = AppPrefs.newPlayerId();
    // no creation screen ahead (storage trouble): the cultivator still gets a name (F63 offers one too)
    if (demo == null && state.name.isEmpty && initialRoute != '/intro') state.name = randomBrushName(math.Random());
    _drainNotices();
    ready = true;
    _ticker = vsync.createTicker(_onTick)..start();
    _autosave = Timer.periodic(const Duration(seconds: 30), (_) => save());
    unawaited(syncStore());
    rewarded.instant = () => sim.adsInstant; // Remove Ads: rewarded placements grant with no video
    syncAudioScene();
    if (demo == null) _sessionStart();
    notifyListeners();
  }

  // ------------------------------------------------------------------ play sessions (analytics)
  int _sessionAtMs = 0;
  bool _away = false;
  /// When the app left the screen (the return runs the offline catch-up from here).
  int _leftAtMs = 0;
  /// The offline catch-up of a return is running in its isolate: the sim waits (like under F61).
  bool _catchingUp = false;
  final List<VoidCallback> _afterCatchUp = [];

  /// Runs [f] now, or once a return's offline catch-up has replaced the state (the daily login on
  /// resume, vm/onboarding.dart, must land on the new state, not the one being replaced).
  void whenSettled(VoidCallback f) => _catchingUp ? _afterCatchUp.add(f) : f();

  void _sessionStart() {
    _sessionAtMs = DateTime.now().millisecondsSinceEpoch;
    Telemetry.sessionStart(state);
  }

  void _sessionEnd() {
    if (_sessionAtMs == 0) return;
    Telemetry.sessionEnd(state, (DateTime.now().millisecondsSinceEpoch - _sessionAtMs) / 1000);
    _sessionAtMs = 0;
  }

  /// Music and ambience for what is on screen (11-Audio §2/§4): the title on the intro, the map theme on
  /// the world/region/stage maps, battle / boss / dungeon music, or the hub (day or night by ground).
  /// Menus, the shop, the bag and every other view keep the music of the current activity, so music
  /// never stops; the tribulation cards (F21/F22) bring the storm; the breakthrough run (F09) its war drums
  /// while the ring fills, then the hub again under the result's stinger.
  void syncAudioScene() {
    final path = router?.routeInformationProvider.value.uri.path ?? '/';
    final s = state;
    // the play screen's view (play_view.dart): a retreat keeps the battle music through its warning beat,
    // then Train's (or the Hub's) as the ink wipe lands there; back to battle the same way
    final shown = view.key(s, sim);
    final battle = shown == PlayKey.battle;
    // the boss music starts with the fight, after the entrance's war drums (stg_boss_intro)
    final intro = bossIntro;
    final bossNow = s.zone == 3 && (intro == null || intro.fired);
    final top = modals.modal?.board;
    final AudioScene scene;
    if (path.startsWith('/launch') || path.startsWith('/intro') || path.startsWith('/create')) {
      scene = AudioScene.of('title');
    } else if (top == 'F21' || top == 'F22') {
      scene = AudioScene.of('tribulation');
    } else if (btScreen && (sim.btRun?.running ?? false)) {
      scene = AudioScene.of('breakthrough', ground: sim.btRun!.body ? s.trainGround : s.meditateGround);
    } else if (path.startsWith('/map') || path.startsWith('/dungeons')) {
      scene = AudioScene.of('map');
    } else if (path.startsWith('/tower')) {
      scene = AudioScene.of('tower');
    } else if (battle) {
      scene = AudioScene.of('battle', map: s.mapIdx + 1, boss: bossNow, dungeon: sim.inDungeon);
    } else {
      scene = AudioScene.of('hub', ground: shown == PlayKey.train ? s.trainGround : s.meditateGround);
    }
    audio.setScene(scene);
  }

  /// Every action sounds (11-Audio §6): the kit's buttons, tabs and sliders play through the mixer
  /// (KitSound), queued modals sound as they open and close, and a route change turns a soft page.
  void _wireAudio() {
    KitSound.play = (id) => audio.sfx(id);
    KitSound.count = () => audio.requests;
    modals.onChange = (board, opened) {
      audio.forModal(board, opened);
      if (board == 'F21' || board == 'F22') syncAudioScene();
    };
  }

  String? _routePath;

  void _watchRoute() {
    final path = router?.routeInformationProvider.value.uri.path;
    if (path == null || path == _routePath) return;
    if (_routePath != null) audio.forRoute();
    _routePath = path;
    syncAudioScene();
  }

  /// The offline return runs off the UI thread (`compute(runOfflineJob)`, M1-PLAN §2.5), so F61 never janks.
  Future<void> _offline(double away) async {
    final Map<String, dynamic> res;
    try {
      res = await compute(runOfflineJob, <String, dynamic>{'state': state.toJson(), 'seconds': away, 'nowMs': DateTime.now().millisecondsSinceEpoch});
    } catch (e) {
      storageError = '$e'; // fall back to the same run on this thread
      pendingOffline = sim.simulateOffline(away);
      return;
    }
    state = GameState.fromJson(Map<String, dynamic>.from(res['state'] as Map));
    sim = Sim(state);
    pendingOffline = OfflineSummary.fromJson(Map<String, dynamic>.from(res['summary'] as Map));
    for (final n in res['notices'] as List) {
      _toast(Map<String, dynamic>.from(n as Map));
    }
  }

  /// `?board=F01` (or the older `?demo=hub`) loads a prepared state matching a board, for screenshots
  /// compared against the canvas (never saved over). Dev builds only.
  static const boardDemos = {
    'F01': 'hub', 'F02': 'train',
    // F01B: the Hub's Active buffs sheet open (pill, meal, Qi Surge, bath, Monthly Card, two injuries)
    'F01B': 'hub:buffs',
    // F00 launch frames, frozen (services/boot.dart: F00A splash, F00 / F00B loading, F00C ready)
    'F00': 'launch', 'F00A': 'launch', 'F00B': 'launch', 'F00C': 'launch',
    // F10-F18 battle, maps and dungeons (ui/vm/m1_fixture.dart; F16A-F16D = the four storyboard beats)
    'F10': 'm1:F10', 'F11': 'm1:F11', 'F12': 'm1:F12', 'F13': 'm1:F13', 'F14': 'm1:F14', 'F15': 'm1:F15', 'F16': 'm1:F16D',
    'F16A': 'm1:F16A', 'F16B': 'm1:F16B', 'F16C': 'm1:F16C', 'F16D': 'm1:F16D', 'F17': 'm1:F17', 'F18': 'm1:F18',
    // the retreat, the way back, the boss entrance and Battle's toasts, held at &fxAt= (vm/m1_fixture.dart)
    'F10R': 'm1:F10R', 'F10W': 'm1:F10W', 'F02R': 'm1:F02R', 'F02K': 'm1:F02K', 'F01R': 'm1:F01R', 'F10B': 'm1:F10B', 'F10T': 'm1:F10T',
    // the modal boards (ui/vm/modal_fixtures.dart)
    'F03': 'm:F03', 'F03Q': 'm:F03Q', 'F05': 'm:F05', 'F09': 'm:F09', 'F09H': 'm:F09H', 'F09W': 'm:F09W', 'F09F': 'm:F09F', 'F09R': 'm:F09R', 'F09B': 'm:F09B', 'F06': 'm:F06', 'F07': 'm:F07', 'F08': 'm:F08', 'F21': 'm:F21', 'F22': 'm:F22',
    'F69': 'm:F69', 'F70': 'm:F70', 'F71': 'm:F71', 'F71B': 'm:F71B', 'F71C': 'm:F71C', 'F71D': 'm:F71D',
    'F30': 'equipment',
    // life skills, Rebirth, Routine, Offline return (ui/vm/life_fixture.dart)
    'F23': 'life:F23', 'F40': 'life:F40', 'F41': 'life:F41', 'F42': 'life:F42', 'F43': 'life:F43', 'F45': 'life:F45', 'F46': 'life:F46',
    'F47': 'life:F47', 'F60': 'life:F60', 'F61': 'life:F61',
    // M2 Woodcutting / Fishing / Cooking (F41's layout) and Workers on them (ui/vm/skills_fixture.dart)
    ...SkillsFixture.demos,
    'F31': 'overview', 'F32': 'compare', 'F33': 'techniques', 'F34': 'bag', 'F53': 'pavilion',
    // the shell boards (ui/vm/shell_fixture.dart)
    'F50': 'shell:F50', 'F51': 'shell:F51', 'F52': 'shell:F52', 'F57': 'shell:F57', 'F63': 'shell:F63', 'F64': 'shell:F64',
    'F66': 'shell:F66', 'F67': 'shell:F67', 'F72A': 'shell:F72A', 'F72B': 'shell:F72B', 'F72C': 'shell:F72C', 'F64B': 'shell:F64B', 'F64C': 'shell:F64C', 'F64D': 'shell:F64D',
    // M2 Pets and Spirit Fields (ui/vm/pets_fixture.dart)
    ...PetsFixture.demos,
    // M2 Trial Tower, Past-Life Perks, opening cutscene (F62A-D = frames 1-4), Memory Fragments (ui/vm/arc_fixture.dart)
    ...ArcFixture.demos,
    ...AscentFixture.demos, // v1.0 ascent NS-VB, Tribulations II-IV (ui/vm/ascent_fixture.dart)
    // M2 world: maps 9-17, regions 4-6, D2 and D3 (ui/vm/world_fixture.dart)
    ...WorldFixture.demos,
    // M2 cosmetics and the Mountain Gate event (ui/vm/cosm_fixture.dart)
    'F35': 'cosm:F35', 'F58': 'cosm:F58', 'F59': 'cosm:F59', 'F57L': 'cosm:F57L',
    // M2 quests, honours, ranks and mail (ui/vm/quests_fixture.dart)
    'F54': 'q:F54', 'F55': 'q:F55', 'F56': 'q:F56', 'F68': 'q:F68',
    // F56 Ranks: the Realm and Trial Tower tabs, the offline state and the name sheet (vm/quests_fixture.dart)
    'F56R': 'q:F56R', 'F56T': 'q:F56T', 'F56O': 'q:F56O', 'F56N': 'q:F56N', 'F56NT': 'q:F56NT', 'F56NB': 'q:F56NB',
    // the Path tab mid chapter 3 (its story beat), and at Void Breaking with chapter 6 done (its closing beat)
    'F54P': 'q:F54P', 'F54V': 'q:F54V',
    // F30 Loadouts: the Battle set worn, the Tribulation set renamed (ui/vm/gear_fixture.dart)
    'F30L': 'equipment:L',
  };

  /// Tests only: load the board fixture `?board=[board]` loads (test/app/board_layout_test.dart).
  void debugBoard(String board) => _demo(boardDemos[board]!);

  /// The boards' sample hero is Lin Yue (林月) unless a fixture names its own.
  void _demo(String which) {
    _demoState(which);
    if (state.name.isEmpty) state.name = 'Lin Yue';
  }

  void _demoState(String which) {
    if (which.startsWith('m1:')) return M1Fixture.apply(this, which);
    if (which.startsWith('life:')) return LifeFixture.apply(this, which);
    if (which.startsWith('sk:')) return SkillsFixture.apply(this, which);
    if (which.startsWith('pets:')) return PetsFixture.apply(this, which);
    if (which.startsWith('arc:')) return ArcFixture.apply(this, which);
    if (which.startsWith('asc:')) return AscentFixture.apply(this, which);
    if (which.startsWith('w:')) return WorldFixture.apply(this, which); // M2 world: maps 9-17, regions 4-6, D2, D3
    demoMode = true;
    final st = GameState()
      ..realm = 1
      ..level = 5
      ..bodyStage = 0
      ..bodyLayer = 5;
    st.qiMax = qiCap(1, 5) * 0.86;
    st.qi = st.qiMax * 0.92;
    st.hpMax = hpCap(0, 5);
    st.hp = st.hpMax * 0.8;
    st.stones = 1284;
    st.jade = 50;
    state = st;
    sim = Sim(st);
    sim.addGear('iron_jian', Rarity.spirit);
    sim.equip(st.bag.last.uid);
    sim.addGear('hemp_robe', Rarity.mortal);
    sim.equip(st.bag.last.uid);
    sim.addItem('copper_ore', count: 7);
    sim.addItem('beast_core_t1', count: 12);
    st.knownArts.addAll(['vine_bind', 'flying_sword']);
    st.artSlots[0] = 'vine_bind';
    st.zoneWins = [20, 14, 0];
    st.zone = 1;
    if (which.startsWith('m:')) return applyModalFixture(this, st, which.substring(2));
    if (which.startsWith('q:')) {
      _boardSample(st);
      st.activity = Activity.meditate;
      return QuestsFixture.apply(this, which.substring(2));
    }
    if (which.startsWith('cosm:')) {
      _boardSample(st);
      st.activity = Activity.meditate;
      return CosmFixture.apply(this, which.substring(5));
    }
    if (which.startsWith('shell:')) {
      _boardSample(st);
      st.activity = Activity.meditate;
      return ShellFixture.apply(this, which.substring(6)); // ui/vm/shell_fixture.dart (F50-F67)
    }
    switch (which) {
      case 'launch': // the F00 board's Lin Yue at Moonlit Lake (usable from Foundation Establishment)
        _boardSample(st);
        st
          ..realm = 3
          ..level = 3
          ..activity = Activity.meditate;
      case 'hub':
        _boardSample(st);
        st.activity = Activity.meditate;
      case 'hub:buffs':
        _boardSample(st);
        st.activity = Activity.meditate;
        st.buffs
          ..['qi_gathering_pill'] = 12 * 60
          ..['meal:eel_soup'] = 48 * 60
          ..['qi_surge'] = 2 * 3600 + 42 * 60;
        st.monthlyUntilMs = sim.clock() + (21 * 24 + 6) * 3600000;
        st.injuries
          ..add(Injury(InjuryType.qiDeviation, 184))
          ..add(Injury(InjuryType.qiDeviation, 241));
        BoardFixture.openBuffs = true;
      case 'train':
        _boardSample(st);
        st.activity = Activity.train;
      case 'battle':
        st.activity = Activity.battle;
      case 'boss':
        st.realm = 1;
        st.level = 9;
        st.bodyLayer = 9;
        st.hpMax = hpCap(0, 9);
        st.hp = st.hpMax;
        st.zoneWins = [20, 20, 20];
        st.zone = 3;
        st.activity = Activity.battle;
      case 'offline':
        pendingOffline = sim.simulateOffline(3 * 3600);
      case 'character':
        st.activity = Activity.meditate;
        initialRoute = '/gear';
      case 'equipment' || 'equipment:L' || 'overview' || 'compare' || 'techniques' || 'bag' || 'pavilion':
        _boardSample(st);
        initialRoute = gearBoardDemo(this, which); // ui/vm/gear_fixture.dart
      default:
        st.activity = Activity.meditate;
        st.injuries.add(Injury(InjuryType.qiDeviation, 184));
    }
  }

  /// The boards' sample save (SCREENS-BRIEF §2) as far as the state allows, for F01/F02: Lin Yue,
  /// Golden Core 4, Iron Bone 6, 48.2K stones, 320 Jade, Qi 29.6M / 46.2M, HP 1.42M / 1.68M (the boards' 296K / 462K
  /// and 14.2K / 16.8K x Balance.unit since the big-numbers rescale of 2026-10-25), meditating at
  /// Moonlit Lake Pavilion with the Water method (x1.32), training at Ember Hot Springs (x1.25) on
  /// Waterfall Endurance with a Medicinal Bath running. What the core cannot produce yet comes from
  /// ui/vm/board_fixture.dart.
  void _boardSample(GameState st) {
    st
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
      ..unlockedGrounds = [...st.unlockedGrounds, 'bamboo_hermitage', 'moonlit_lake_pavilion', 'ember_hot_springs']
      ..meditateGround = 'moonlit_lake_pavilion'
      ..trainGround = 'ember_hot_springs'
      ..exercise = 'waterfall_endurance'
      ..mastery = {'stone_lifting': 23, 'waterfall_endurance': 31, 'iron_sand_palm': 12}
      ..bath = 'medicinal_bath'
      ..bathLeft = 18 * 60;
    sim.addItem('thunder_hawk_blood', count: 2);
    sim.addGear('cloth_boots', Rarity.spirit); // unequipped upgrade: the "!" on Gear
    st.hpMax = (16.8e3 * Balance.unit - sim.gearStat(ItemKind.robe, 'hp')) / sim.masteryMult('hp');
    st.hp = 14.2e3 * Balance.unit;
  }

  bool demoMode = false;
  /// Set by the app: full-screen views are routes (router/routes.dart).
  GoRouter? router;
  /// A route to open once init finishes (board demos).
  String? initialRoute;
  /// F09 is showing (the run pauses when it is not; the app going away pauses it too). While it shows a
  /// running breakthrough, the breakthrough loop plays (syncAudioScene).
  bool get btScreen => _btScreen;
  set btScreen(bool v) {
    if (v == _btScreen) return;
    _btScreen = v;
    syncAudioScene();
  }

  bool _btScreen = false;

  /// The path of the route on top ('/' = the activity screens). go_router's
  /// `currentConfiguration.uri` leaves out pushed routes (it would still read '/' with F09, Gear or the
  /// shop pushed over the Hub), so this reads the last match, pushed or not.
  String get routePath {
    final c = router?.routerDelegate.currentConfiguration;
    if (c == null) return '/';
    final last = c.isError ? null : c.lastOrNull;
    return last?.matchedLocation ?? c.uri.path;
  }
  int _awayAtMs = 0;

  /// Opens a full-screen view by name ('character' = Gear), or closes the current one with null.
  void openOverlay(String? o) {
    if (o == 'character') {
      router?.push('/gear');
    } else if (o == 'overview' || o == 'pavilion') {
      router?.push(o == 'overview' ? '/character/overview' : '/pavilion');
    } else if (router?.canPop() ?? false) {
      router!.pop();
    }
    audio.sfx('ui_tap');
  }

  String? storageError;

  void _onTick(Duration elapsed) {
    var dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (dt > 0.25) dt = 0.25;
    if (pendingOffline != null || _catchingUp) return; // paused under the welcome-back screen (and while it is worked out)
    final before = state.activity;
    // a boss that stepped in on its own waits under its entrance (a few seconds, play_view.dart BossIntro)
    final intro = bossIntro;
    debugTick?.call(dt);
    if (intro == null || !intro.hold || intro.fired) sim.advance(dt * timeScale);
    _watchRoute();
    if (state.activity != before || frame % 20 == 0) syncAudioScene();
    _route();
    _tickIntro(dt);
    view.still = AppPrefs.i.reduceMotion;
    view.update(state, sim, dt, fast: timeScale > 10);
    if (view.shown != _lastShown) {
      _lastShown = view.shown;
      syncAudioScene();
    }
    if (state.playSeconds - _lastSample >= 1) {
      _lastSample = state.playSeconds;
      hpSamples.add([state.playSeconds, state.hp, state.activity == Activity.battle ? 1 : 0]);
      if (hpSamples.length > 40) hpSamples.removeAt(0);
    }
    frame++;
    notifyListeners();
  }

  double get killsPerMin {
    final now = state.playSeconds;
    killTimes.removeWhere((t) => now - t > 120);
    if (killTimes.length < 2) return 0;
    final span = math.max(30.0, now - killTimes.first);
    return killTimes.length / span * 60;
  }

  /// Minutes until the retreat point at the recent HP drain rate (null when not draining).
  double? get retreatEtaMin {
    final b = hpSamples.where((x) => x[2] == 1).toList();
    if (b.length < 6) return null;
    final a = b[b.length - 6], z = b.last;
    final drain = (a[1] - z[1]) / (z[0] - a[0]);
    if (drain <= 0.01) return null;
    final left = state.hp - state.retreatPct * sim.hpMaxEff;
    return math.max(0, left / drain / 60);
  }

  /// Entries kept in [recentLoot]: the Battle loot panel shows up to 3 rows of 5 (F10).
  static const recentLootMax = 15;

  /// Battle's loot feed (F10): items by id + rarity and the currencies a fight pays (`'cur'`: stones,
  /// jade, lanterns), each stacked for the session and moved to the front (newest first) when it grows.
  void _recordLoot(List loot, {Map<String, num> currencies = const {}}) {
    void put(Map<String, dynamic> key, num n) {
      final i = recentLoot.indexWhere((r) => r['id'] == key['id'] && r['r'] == key['r'] && r['cur'] == key['cur']);
      if (i >= 0) {
        n += recentLoot[i]['n'] as num;
        recentLoot.removeAt(i);
      }
      recentLoot.insert(0, {...key, 'n': n, 'fresh': frame});
    }

    currencies.forEach((cur, n) {
      if (n > 0) put({'cur': cur, 'r': 0}, n);
    });
    for (final l in loot.cast<Map<String, dynamic>>()) {
      put({'id': l['id'], 'r': l['r']}, l['n'] as int);
    }
    while (recentLoot.length > recentLootMax) {
      recentLoot.removeLast();
    }
  }

  /// Key actions save soon after (M1-PLAN §2.4: breakthroughs, purchases, rebirth, first clears).
  static const _saveAfter = {'levelUp', 'realmUp', 'bodyUp', 'bodyStageUp', 'btFail', 'tribulationWon', 'tribulationLost', 'rebirth',
    'purchase', 'jadeSpent', 'bossDefeated', 'unlocked', 'dungeonEnd', 'forged', 'pavilionBuy', 'routineSaved',
    'questClaimed', 'mailClaimed', 'titleEquipped'};

  void _route() {
    final evs = List<SimEvent>.of(sim.events);
    sim.events.clear();
    final fast = timeScale > 10;
    var defeated = false; // a lost fight's 敗 strip already says why the hero leaves
    for (final e in evs) {
      Telemetry.onSimEvent(e); // analytics (services/telemetry.dart)
      // a breakthrough run shows its own result (F09); its cards go to the queue on Continue
      if (!(sim.btRun != null && btRunOwnedEvents.contains(e.type))) modals.onEvent(e, sim); // breakthrough results, unlock / ground cards, tribulation, level banners
      if (_saveAfter.contains(e.type)) saveSoon();
      switch (e.type) {
        case 'notice':
          if (e.d['kind'] == 'defeat') defeated = true;
          _toast(e.d);
          audio.forNotice(e.d['kind']);
        case 'hit':
          if (!fast) battleEvents.add(e);
          audio.forHit(e.d, fast: fast); // every hit sounds; fast combat only thins them (11-Audio §6)
        case 'kill':
          killTimes.add(state.playSeconds);
          _recordLoot(e.d['loot'] as List, currencies: {'stones': e.d['stones'] as double});
          if (!fast || (e.d['enemy'] as Enemy).boss) battleEvents.add(e);
          audio.forKill(e.d, fast: fast);
        case 'spawn':
          battleEvents.add(e);
          final en = e.d['enemy'] as Enemy;
          // a boss that steps in on its own (Auto-Advance, Boss Farm, a dungeon's last wave) gets its
          // entrance, the sim waiting under it; the boss button's fight already had one
          if (en.boss && !fast && bossIntro == null && DateTime.now().difference(_introFiredAt).inMilliseconds > 2500 &&
              view.shown == PlayKey.battle && _routePath == '/') {
            final run = sim.dungeonRun;
            startBossIntro(en.def.id, run != null ? dungeonById(run.id).name : sim.curMap.name, dungeon: run != null, hold: true);
          } else {
            audio.forSpawn(en, fast: fast);
          }
        case 'levelUp' || 'realmUp' || 'bodyUp' || 'bodyStageUp' || 'btFail':
          audio.forEvent(e.type, e.d, fast: fast);
        case 'phase2':
          battleEvents.add(e);
          audio.forEvent(e.type, e.d, fast: fast);
        case 'bossDefeated':
          audio.forEvent(e.type, e.d, fast: fast);
          battleEvents.add(e); // F10 opens the F16 storyboard on a first clear
        case 'retreat':
          battleEvents.add(e);
          audio.forEvent(e.type, e.d, fast: fast);
          // the warning beat, then the ink wipe to Train (play_view.dart); the 傷 strip shows through the
          // beat and goes as the wipe passes (Train's recovery chip takes over); a repeat merges into "×2"
          view.onRetreat('${e.d['to']}');
          if (!defeated) {
            modals.toasts.push(SealToast(ToastTier.setback, '傷', 'Low HP · retreating', textOf: (t) => t.bvRetreatToast,
                semanticsOf: (t) => t.bvRetreatToastLabel, key: 'retreat', ms: 2200));
          }
        case 'questDone' || 'achievementDone':
          // F71A Quest complete (tap to claim); board demos stay as drawn
          if (!demoMode) pushQuestToast(this, {...e.d, 'kind': e.d['kind'] ?? 'achievement'});
          audio.sfx('ui_claim', vol: 0.6);
        case 'lanterns' || 'firstClear':
          // Lanterns won in a fight and a map's first-clear Jade / Stones join Battle's loot feed
          if (e.type == 'firstClear') {
            _recordLoot(const [], currencies: {'jade': e.d['jade'] as num, 'stones': e.d['stones'] as num});
          } else if (e.d['src'] == 'battle') {
            _recordLoot(const [], currencies: {'lanterns': e.d['n'] as num});
          }
          battleEvents.add(e);
          audio.forEvent(e.type, e.d, fast: fast);
        case 'tapGained':
          tapFloats.add((at: DateTime.now(), amount: e.d['amount'] as double, kind: e.d['kind'] as String));
          if (tapFloats.length > 8) tapFloats.removeAt(0);
          audio.forTap();
        default:
          battleEvents.add(e);
          audio.forEvent(e.type, e.d, fast: fast); // every other event has its sound too (audio.dart)
      }
    }
    // a breakthrough run starts (again) or ends: its loop comes in, or leaves for the hub under the result
    if (evs.any((e) => e.type == 'btStart' || e.type == 'btEnd')) syncAudioScene();
  }

  void _drainNotices() {
    for (final e in sim.events) {
      if (e.type == 'notice') _toast(e.d);
    }
    sim.events.clear();
  }

  /// A sim notice into the F71A lane (ui/modals/toast_center.dart): its tier, seal and gains.
  void _toast(Map<String, dynamic> d) => modals.toasts.notice(d);

  /// The toast lane's sounds: the seal landing and a gain reaching its counter. Ids the audio set does
  /// not have yet stay silent.
  void _toastSound(String id) {
    if (audioLengths.containsKey(id)) audio.sfx(id, vol: .7, minGapMs: 140);
  }

  // ------------------------------------------------------------------ player actions
  void act(void Function(Sim s) f, {String? sfx}) {
    if (_catchingUp) return whenSettled(() => act(f, sfx: sfx)); // lands on the caught-up state
    f(sim);
    if (sfx != null) audio.sfx(sfx);
    audio.unlock();
    _route();
    notifyListeners();
  }

  void setActivity(Activity a) {
    act((s) => s.setActivity(a));
    audio.sfx(a == Activity.meditate ? 'prg_meditate_start' : a == Activity.train ? 'prg_train_start' : 'ui_tap');
    syncAudioScene();
  }

  // ------------------------------------------------------------------ the boss entrance (play_view.dart)
  /// Starts the boss entrance for [boss] (monster id) at [place]. [then] starts the fight when it ends
  /// (the boss button); [hold] keeps the sim waiting under it instead (a boss already on stage). At debug
  /// speed the fight starts at once.
  void startBossIntro(String boss, String place, {bool dungeon = false, bool hold = false, void Function()? then}) {
    if (timeScale > 10 || bossIntro != null) {
      then?.call();
      return;
    }
    bossIntro = BossIntro(boss, place, dungeon: dungeon, hold: hold, then: then);
    audio.unlock();
    audio.stinger('stg_boss_intro', duck: .2);
    syncAudioScene();
    notifyListeners();
  }

  /// A tap on the entrance after its first second: a quick fade-out, then the fight.
  void skipBossIntro() {
    final b = bossIntro;
    if (b == null || !b.canSkip) return;
    b.skippedAt = b.t;
    audio.cutStinger('stg_boss_intro');
    audio.sfx('ui_tap');
  }

  void _tickIntro(double dt) {
    final b = bossIntro;
    if (b == null) return;
    b.advance(dt);
    // the boss button's intro waits on a fight that has not started: a retreat (or leaving Battle) ends it
    if (!b.fired && !b.hold && (state.activity != Activity.battle || view.fx == PlayFx.retreat)) {
      bossIntro = null;
      audio.cutStinger('stg_boss_intro');
      syncAudioScene();
      return;
    }
    if (!b.fired && b.t >= b.fightAt) {
      b.fired = true;
      _introFiredAt = DateTime.now();
      b.then?.call();
      syncAudioScene(); // the boss music crossfades in under the end of the drums
    }
    if (b.done) bossIntro = null;
  }

  void collectOffline() {
    final away = pendingOffline?.seconds ?? 0;
    pendingOffline = null;
    sim.questOfflineCollected(away); // Daily quest "Collect offline gains once", Patient Cultivator (sim/quests.dart)
    audio.unlock();
    audio.stinger('stg_offline');
    _last = Duration.zero;
    notifyListeners();
  }

  Timer? _saveTimer;

  /// Saves within a second (several key actions in a row share one write).
  void saveSoon() {
    if (demoMode || !ready) return;
    _saveTimer ??= Timer(const Duration(seconds: 1), () {
      _saveTimer = null;
      save();
    });
  }

  Future<void> save() async {
    if (demoMode) return;
    state.lastSaveMs = DateTime.now().millisecondsSinceEpoch;
    final text = SaveCodec.encode(state, savedAt: state.lastSaveMs);
    try {
      await store.write(text);
    } catch (e, st) {
      storageError = '$e';
      Telemetry.nonFatal(e, st, 'save write');
    }
    // cloud copy, at most once a minute (services/account.dart)
    Account.i.queueUpload(text, SaveMeta(version: SaveCodec.version, realm: state.realm, level: state.level,
        rebirths: state.rebirths, playSeconds: state.playSeconds, summary: Account.i.enabled ? lbSummary(sim) : const {}));
  }

  /// Mirrors what the store says the player owns into the save (launch, resume); no-op offline / dev fake.
  Future<void> syncStore() async {
    final e = await Store.current.entitlements();
    if (e == null || !ready || demoMode) return;
    whenSettled(() => act((s) => s.syncEntitlements(removeAds: e.removeAds ? true : null, immortalCave: e.immortalCave ? true : null,
        starterPack: e.starterPack ? true : null, monthlyUntilMs: e.monthlyUntilMs)));
  }

  /// Replaces this device's progress with a cloud save the player chose (F67, after a Google sign-in).
  Future<bool> loadCloudSave(CloudSave c) async {
    try {
      final next = SaveCodec.decode(c.data);
      state = next;
      sim = Sim(state);
      modals.clear();
      await store.write(c.data);
      router?.go('/');
      syncAudioScene();
      notifyListeners();
      return true;
    } catch (e, st) {
      Telemetry.nonFatal(e, st, 'cloud save load');
      return false;
    }
  }

  /// [newPlayer]: account deletion (a new player id too); otherwise the debug reset keeps the id.
  Future<void> resetSave({bool newPlayer = false}) async {
    await store.clear();
    final id = newPlayer ? AppPrefs.newPlayerId() : state.playerId;
    state = GameState()..playerId = id; // a fresh start: creation (F63) and the tutorial again
    sim = Sim(state);
    modals.clear();
    router?.go('/intro');
    syncAudioScene();
    notifyListeners();
  }

  void debugOffline(double seconds) {
    pendingOffline = sim.simulateOffline(seconds);
    _drainNotices();
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused || s == AppLifecycleState.inactive || s == AppLifecycleState.hidden || s == AppLifecycleState.detached) {
      save().then((_) {
        if (s == AppLifecycleState.paused || s == AppLifecycleState.hidden) Account.i.flush(); // cloud copy on the way out
      });
    }
    // nothing plays while the app is away (11-Audio §6); a pulled-down shade (inactive) keeps the music
    if (s == AppLifecycleState.paused || s == AppLifecycleState.hidden) audio.suspend();
    // leaving: the session ends and the local notifications are planned (services/notifications.dart)
    if ((s == AppLifecycleState.paused || s == AppLifecycleState.hidden) && !_away && ready && !demoMode) {
      _away = true;
      _leftAtMs = DateTime.now().millisecondsSinceEpoch;
      _sessionEnd();
      unawaited(Notifications.i.onLeave(state, sim));
    }
    if (s == AppLifecycleState.paused || s == AppLifecycleState.hidden) {
      final r = sim.btRun;
      if (r != null && r.running) {
        r.paused = true; // F09: the app away pauses the run (sim/bt_run.dart grace)
        _awayAtMs = DateTime.now().millisecondsSinceEpoch;
      }
    }
    if (s == AppLifecycleState.resumed) {
      if (_away) {
        _away = false;
        unawaited(Notifications.i.onReturn()); // back: nothing scheduled fires any more
        _sessionStart();
      }
      audio.resumeAll();
      syncStore();
      final r = sim.btRun;
      if (r != null && r.running && r.paused && _awayAtMs > 0) {
        final away = (DateTime.now().millisecondsSinceEpoch - _awayAtMs) / 1000;
        _awayAtMs = 0;
        if (away >= btGraceSeconds) {
          act((sm) => sm.cancelBreakthrough());
        } else if (btScreen) {
          r.paused = false;
          r.away = 0;
        }
      }
      // a return after more than a minute away (the process kept alive, so no fresh launch ran it):
      // the same offline catch-up and welcome-back (F61) as a launch, so the away time is not lost. A
      // dungeon run or a tribulation fight (runtime only, not in the save) just waits, as before.
      final awayS = _leftAtMs > 0 ? (DateTime.now().millisecondsSinceEpoch - _leftAtMs) / 1000 : 0.0;
      _leftAtMs = 0;
      if (awayS > 60 && ready && !demoMode && pendingOffline == null && !_catchingUp && !sim.inDungeon && sim.trib == null) {
        _catchingUp = true;
        _offline(awayS).whenComplete(() {
          _catchingUp = false;
          _last = Duration.zero;
          for (final f in List.of(_afterCatchUp)) {
            f();
          }
          _afterCatchUp.clear();
          syncAudioScene();
          notifyListeners();
        });
      }
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _autosave?.cancel();
    _saveTimer?.cancel();
    save();
    super.dispose();
  }
}
