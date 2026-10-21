// Runs the simulation in real time, saves, applies offline progress on start, routes events to
// audio, toasts and the battle stage.

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../core/state/save_codec.dart';
import '../core/data.dart';
import '../core/model.dart';
import '../core/sim.dart';
import 'audio.dart';
import 'env.dart';
import 'services/save_store.dart';

class Toast {
  final String kind, text;
  final DateTime at = DateTime.now();
  Toast(this.kind, this.text);
}

class GameController extends ChangeNotifier with WidgetsBindingObserver {
  late SaveStore store;
  GameState state = GameState();
  late Sim sim = Sim(state);
  double timeScale = 1;
  OfflineSummary? pendingOffline;
  final List<Toast> toasts = [];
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

  Future<void> init(TickerProvider vsync) async {
    WidgetsBinding.instance.addObserver(this);
    final q = Uri.base.queryParameters;
    final demo = Env.current.debugTools ? (q['demo'] ?? boardDemos[q['board']?.toUpperCase()]) : null;
    var saves = const <String>[];
    try {
      store = await SaveStore.open();
      if (demo == null) saves = await store.candidates();
    } catch (e) {
      storageError = '$e';
    }
    if (demo != null) _demo(demo);
    // newest first; a corrupt main file falls back to bak1, then bak2 (M1-PLAN §2.4)
    for (final raw in saves) {
      try {
        state = SaveCodec.decode(raw);
        sim = Sim(state);
        final away = (DateTime.now().millisecondsSinceEpoch - state.lastSaveMs) / 1000.0;
        if (away > 60) pendingOffline = sim.simulateOffline(away);
        break;
      } on SaveCorrupt catch (e) {
        storageError = '$e'; // M1: report as a Crashlytics non-fatal
        state = GameState();
        sim = Sim(state);
      }
    }
    _drainNotices();
    ready = true;
    _ticker = vsync.createTicker(_onTick)..start();
    _autosave = Timer.periodic(const Duration(seconds: 30), (_) => save());
    audio.setScene(state.activity == Activity.battle ? 'battle' : 'hub');
    notifyListeners();
  }

  /// `?board=F01` (or the older `?demo=hub`) loads a prepared state matching a board, for screenshots
  /// compared against the canvas (never saved over). Dev builds only.
  static const boardDemos = {
    'F01': 'hub', 'F02': 'train', 'F03': 'gate', 'F04': 'fail', 'F06': 'realm', 'F10': 'battle',
    'F16': 'boss', 'F30': 'character', 'F61': 'offline',
  };

  void _demo(String which) {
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
    switch (which) {
      case 'hub':
        _boardSample(st);
        st.activity = Activity.meditate;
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
      case 'gate':
        st.realm = 2;
        st.level = 9;
        st.qiMax = qiCap(2, 9);
        st.qi = st.qiMax;
        st.insight = 1;
        st.activity = Activity.meditate;
        sim.addItem('foundation_pill');
      case 'character':
        st.activity = Activity.meditate;
        initialRoute = '/gear';
      case 'realm':
        st.realm = 1;
        _pushResult({'type': 'realm', 'realm': 1, 'from': 0});
      case 'fail':
        st.activity = Activity.meditate;
        st.injuries.add(Injury(InjuryType.qiDeviation, 300));
        _pushResult({'type': 'fail', 'kind': 'pool', 'had': 290.0, 'need': 370.0});
      default:
        st.activity = Activity.meditate;
        st.injuries.add(Injury(InjuryType.qiDeviation, 184));
    }
  }

  /// The boards' sample save (SCREENS-BRIEF §2) as far as the state allows, for F01/F02: Lin Yue,
  /// Golden Core 4, Iron Bone 6, 48.2K stones, 320 Jade, Qi 296K / 462K, HP 14.2K / 16.8K, meditating at
  /// Moonlit Lake Pavilion with the Water method (x1.32), training at Ember Hot Springs (x1.25) on
  /// Waterfall Endurance with a Medicinal Bath running. What the core cannot produce yet comes from
  /// ui/vm/board_fixture.dart.
  void _boardSample(GameState st) {
    st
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
      ..unlockedGrounds = [...st.unlockedGrounds, 'bamboo_hermitage', 'moonlit_lake_pavilion', 'ember_hot_springs']
      ..meditateGround = 'moonlit_lake_pavilion'
      ..trainGround = 'ember_hot_springs'
      ..exercise = 'waterfall_endurance'
      ..mastery = {'stone_lifting': 23, 'waterfall_endurance': 31, 'iron_sand_palm': 12}
      ..bath = 'medicinal_bath'
      ..bathLeft = 18 * 60;
    sim.addItem('thunder_hawk_blood', count: 2);
    sim.addGear('cloth_boots', Rarity.spirit); // unequipped upgrade: the "!" on Gear
    st.hpMax = (16.8e3 - sim.gearStat(ItemKind.robe, 'hp')) / sim.masteryMult('hp');
    st.hp = 14.2e3;
  }

  bool demoMode = false;
  /// Set by the app: full-screen views are routes (router/routes.dart).
  GoRouter? router;
  /// A route to open once init finishes (board demos).
  String? initialRoute;

  /// Opens a full-screen view by name ('character' = Gear), or closes the current one with null.
  void openOverlay(String? o) {
    if (o == 'character') {
      router?.push('/gear');
    } else if (router?.canPop() ?? false) {
      router!.pop();
    }
    audio.sfx('ui_tap');
  }

  /// Result cards queue up (chained breakthroughs can produce several): the overlay host shows the first.
  final List<Map<String, dynamic>> resultQueue = [];
  Map<String, dynamic>? get result => resultQueue.isEmpty ? null : resultQueue.first;
  void _pushResult(Map<String, dynamic> r) => resultQueue.add(r);

  void closeResult() {
    if (resultQueue.isNotEmpty) resultQueue.removeAt(0);
    audio.sfx('ui_tap');
    notifyListeners();
  }
  String? storageError;

  void _onTick(Duration elapsed) {
    var dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (dt > 0.25) dt = 0.25;
    if (pendingOffline != null) return; // paused under the welcome-back screen
    final before = state.activity;
    sim.advance(dt * timeScale);
    if (state.activity != before) audio.setScene(state.activity == Activity.battle ? 'battle' : 'hub');
    _route();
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

  void _recordLoot(List loot) {
    for (final l in loot.cast<Map<String, dynamic>>()) {
      final i = recentLoot.indexWhere((r) => r['id'] == l['id'] && r['r'] == l['r']);
      var n = l['n'] as int;
      if (i >= 0) {
        n += recentLoot[i]['n'] as int;
        recentLoot.removeAt(i);
      }
      recentLoot.insert(0, {'id': l['id'], 'r': l['r'], 'n': n, 'fresh': frame});
    }
    while (recentLoot.length > 5) {
      recentLoot.removeLast();
    }
  }

  void _route() {
    final evs = List<SimEvent>.of(sim.events);
    sim.events.clear();
    final fast = timeScale > 10;
    for (final e in evs) {
      switch (e.type) {
        case 'notice':
          _toast(e.d['kind'], e.d['text']);
          audio.forNotice(e.d['kind']);
        case 'hit':
          if (!fast) {
            battleEvents.add(e);
            audio.forHit(e.d);
          }
        case 'kill':
          killTimes.add(state.playSeconds);
          _recordLoot(e.d['loot'] as List);
          if (!fast || (e.d['enemy'] as Enemy).boss) battleEvents.add(e);
          audio.forKill(e.d);
        case 'spawn':
          battleEvents.add(e);
          if (!fast) audio.sfx('enemy_spawn', vol: 0.4);
        case 'levelUp':
          audio.sfx('prg_level');
        case 'realmUp':
          audio.stinger('stg_realm');
          _pushResult({'type': 'realm', 'realm': e.d['realm'], 'from': e.d['from']});
        case 'bodyUp':
          audio.sfx('prg_level');
        case 'bodyStageUp':
          audio.stinger('stg_breakthrough');
          _pushResult({'type': 'body', 'stage': e.d['stage']});
        case 'btFail':
          audio.stinger('stg_fail');
          final k = e.d['kind'];
          _pushResult({'type': k == 'pool' ? 'fail' : k == 'roll' ? 'roll' : 'bodyFail', ...e.d});
        case 'phase2':
          battleEvents.add(e);
          audio.sfx('boss_phase2');
        case 'bossDefeated':
          audio.stinger('stg_boss_win');
        case 'retreat':
          battleEvents.add(e);
        case 'tapGained':
          tapFloats.add((at: DateTime.now(), amount: e.d['amount'] as double, kind: e.d['kind'] as String));
          if (tapFloats.length > 8) tapFloats.removeAt(0);
          audio.sfx('ui_tap', vol: 0.25);
        default:
          battleEvents.add(e);
      }
    }
  }

  void _drainNotices() {
    for (final e in sim.events) {
      if (e.type == 'notice') _toast(e.d['kind'], e.d['text']);
    }
    sim.events.clear();
  }

  void _toast(String kind, String text) {
    toasts.add(Toast(kind, text));
    if (toasts.length > 4) toasts.removeAt(0);
  }

  List<Toast> get liveToasts {
    final now = DateTime.now();
    toasts.removeWhere((t) => now.difference(t.at).inMilliseconds > 3800);
    return toasts;
  }

  // ------------------------------------------------------------------ player actions
  void act(void Function(Sim s) f, {String? sfx}) {
    f(sim);
    if (sfx != null) audio.sfx(sfx);
    audio.unlock();
    _route();
    notifyListeners();
  }

  void setActivity(Activity a) {
    act((s) => s.setActivity(a), sfx: 'ui_tap');
    if (a == Activity.meditate) audio.sfx('prg_meditate_start', vol: 0.6);
    if (a == Activity.train) audio.sfx('prg_train_start', vol: 0.8);
    audio.setScene(a == Activity.battle ? 'battle' : 'hub');
  }

  void collectOffline() {
    pendingOffline = null;
    audio.unlock();
    audio.stinger('stg_offline');
    _last = Duration.zero;
    notifyListeners();
  }

  Future<void> save() async {
    if (demoMode) return;
    state.lastSaveMs = DateTime.now().millisecondsSinceEpoch;
    try {
      await store.write(SaveCodec.encode(state, savedAt: state.lastSaveMs));
    } catch (e) {
      storageError = '$e';
    }
  }

  Future<void> resetSave() async {
    await store.clear();
    state = GameState();
    sim = Sim(state);
    toasts.clear();
    audio.setScene('hub');
    notifyListeners();
  }

  void debugOffline(double seconds) {
    pendingOffline = sim.simulateOffline(seconds);
    _drainNotices();
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused || s == AppLifecycleState.inactive || s == AppLifecycleState.detached) save();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _autosave?.cancel();
    save();
    super.dispose();
  }
}
