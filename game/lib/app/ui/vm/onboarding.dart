// The shell director (14-UI-Tutorial §5-6, 05-Monetization guardrails): watches the running game a few
// times a second and drives what no single screen owns.
//  - Tutorial 1-6 (board F64, the tap model): which guided step is due, read from the live state, with
//    saved progress (GameState.tutorialStep, in the save). 1 First breath (tap the cultivator until the pool covers
//    the first cost) · 2 Breakthrough · 3 Chaining (tip) · 4 Battle (MO 5) · 5 The fighter bars and the
//    retreat point (tip, on Battle) · 6 Train (QC 1). Skip tutorial ends it.
//  - Contextual tips (one line + one action in the F71 lane), each shown once.
//  - Memory Fragment I at Qi Condensation (a lane row; the journal F65 is M2).
//  - The Starter Pack offer (F52) when `Sim.starterOfferDue` (never in the first 10 min, once a day).
//  - The daily login (`Sim.onLogin`: install day, Monthly Card Jade) on start and resume.
//  - The login calendar (F72, sim/login.dart): opens by itself the first time the game is on the activity
//    screens each day while a claim is open, after the offline return and the tutorial, before the offers.
// Board demos keep it quiet except the F64 fixture.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../play_view.dart' show PlayKey;
import '../../services/notifications.dart';
import '../../services/prefs.dart';
import '../../services/telemetry.dart';
import '../modals/modal_queue.dart';
import '../modals/toast_center.dart';

class TutorialStep {
  final int index; // 0..5
  final bool forced; // a pointer the player must follow (taps elsewhere are held back)
  const TutorialStep(this.index, {this.forced = true});
}

class ShellDirector with WidgetsBindingObserver {
  final GameController g;
  ShellDirector._(this.g);
  static ShellDirector? _i;

  /// Attaches once per controller (router/routes.dart).
  static ShellDirector attach(GameController g) {
    if (_i?.g == g) return _i!;
    final d = ShellDirector._(g);
    _i = d;
    g.addListener(d._tick);
    WidgetsBinding.instance.addObserver(d);
    return d;
  }

  static ShellDirector? get current => _i;

  AppPrefs get p => AppPrefs.i;
  GameState get st => g.state;

  /// Marks a one-time flag (tips, hints, Memory Fragment I) as seen in the save; false if it already was.
  bool once(String flag) {
    if (st.tipsSeen.contains(flag)) return false;
    st.tipsSeen.add(flag);
    return true;
  }
  L10n get t => lookupL10n(const Locale('en'));
  bool _busy = false, _started = false;
  DateTime _last = DateTime.fromMillisecondsSinceEpoch(0);

  /// The current route path ('/' = the activity screens; pushed routes count, F09 included).
  String get path => g.routePath;

  /// Nothing of the director's (tutorial steps, tips, Memory Fragment I, offers) shows while the
  /// breakthrough run (F09) is on screen: it all waits for the Hub / Train the player returns to.
  bool get _held => path != '/' || g.btScreen || g.modals.modal != null || g.pendingOffline != null;

  bool get _quietDemo => g.demoMode && !fixtureTutorial;
  /// Set by the F64 board fixture.
  static bool fixtureTutorial = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && g.ready) g.whenSettled(_login); // after a return's offline catch-up
  }

  void _login() {
    if (g.demoMode) return;
    var jade = 0;
    _busy = true;
    try {
      g.act((s) => jade = s.onLogin());
    } finally {
      _busy = false;
    }
    if (jade > 0) {
      g.modals.toasts.addLog('gift', t.tuMonthlyLogin(jade));
      g.modals.toasts.gainAll(gainsOf({'jade': jade})); // flies to the Jade counter (F71A)
    }
  }

  void _tick() {
    if (_busy || !g.ready) return;
    final now = DateTime.now();
    if (now.difference(_last).inMilliseconds < 250) return;
    _last = now;
    _busy = true;
    try {
      if (!_started) {
        _started = true;
        _start();
      }
      if (_quietDemo) return;
      _advanceTutorial();
      if (_held) return;
      _memory();
      if (step != null) return;
      if (_loginCalendar()) return;
      _starterOffer();
      _tips();
    } finally {
      _busy = false;
    }
  }

  void _start() {
    final s = g.state;
    g.audio.setVolumes(music: p.music, sfx: p.effects, ambience: p.ambience); // Settings · Sound (F67)
    // saves from before the tutorial existed: nothing to teach
    if (!g.demoMode && s.tutorialStep == 0 && !s.tutorialSkipped && (s.realm > 0 || s.level > 2 || s.playSeconds > 600)) {
      s.tutorialSkipped = true;
    }
    if (!g.demoMode && !s.tutorialDone && s.tutorialStep == 0 && once('an_tutorial_begin')) Telemetry.tutorialStep(0);
    _busy = false;
    _login();
    _busy = true;
  }

  // ------------------------------------------------------------------ tutorial

  /// The guided step to draw now (null = nothing on screen).
  TutorialStep? get step {
    if (st.tutorialDone || _quietDemo) return null;
    if (_held) return null;
    final s = g.state;
    final sim = g.sim;
    final onBattle = g.view.key(s, sim) == PlayKey.battle; // a retreat recovers on Train (play_view.dart)
    final onHub = s.activity == Activity.meditate && !onBattle;
    switch (s.tutorialStep) {
      case 0 || 1 || 2:
        return onHub ? TutorialStep(s.tutorialStep, forced: s.tutorialStep != 2) : null;
      case 3:
        return sim.battleUnlocked && !onBattle ? const TutorialStep(3) : null;
      case 4:
        return onBattle ? const TutorialStep(4, forced: false) : null;
      case 5:
        return sim.bodyUnlocked && s.activity != Activity.train ? const TutorialStep(5) : null;
    }
    return null;
  }

  void _advanceTutorial() {
    if (st.tutorialDone) return;
    final s = g.state;
    final sim = g.sim;
    final past = s.realm > 0 || s.level > 1;
    var n = s.tutorialStep;
    if (n == 0 && (past || sim.qiStatus == BtStatus.ready)) n = 1;
    if (n == 1 && past) n = 2;
    if (n == 3 && s.activity == Activity.battle) n = 4;
    if (n == 5 && s.activity == Activity.train && !s.routineReturnToBattle) n = 6;
    if (n != s.tutorialStep) {
      s.tutorialStep = n;
      Telemetry.tutorialStep(n);
      g.saveSoon();
    }
  }

  /// "Got it" on the info steps (3 Chaining, 5 Fighter bars).
  void next() {
    g.audio.sfx('ui_tap');
    st.tutorialStep++;
    Telemetry.tutorialStep(st.tutorialStep);
    g.act((_) {});
    g.saveSoon();
  }

  void skip() {
    g.audio.sfx('ui_tap');
    if (!st.tutorialDone) Telemetry.tutorialSkip(st.tutorialStep);
    st.tutorialSkipped = true;
    g.act((_) {});
    g.saveSoon();
  }

  // ------------------------------------------------------------------ Memory Fragment I

  void _memory() {
    if (g.state.realm >= 1 && once('memory_1')) {
      g.modals.toasts.push(SealToast(ToastTier.progress, '憶', t.tuMemory1));
      g.audio.stinger('stg_unlock');
    }
  }

  // ------------------------------------------------------------------ login calendar (F72)

  /// Opens the login calendar once a day while today's claim is open (true when it opened now).
  bool _loginCalendar() {
    if (g.demoMode || !st.tutorialDone || g.modals.isOpen('F72')) return false;
    if (!g.sim.loginAutoOpenDue) return false;
    g.sim.markLoginShown();
    g.modals.open('F72', pri: ModalPri.login);
    g.saveSoon();
    g.act((_) {});
    return true;
  }

  // ------------------------------------------------------------------ Starter Pack offer

  void _starterOffer() {
    if (g.demoMode || g.modals.isOpen('F52')) return;
    if (!g.sim.starterOfferDue) return;
    g.sim.markStarterOfferShown();
    g.modals.open('F52');
    g.act((_) {});
  }

  // ------------------------------------------------------------------ contextual tips (14-UI-Tutorial §6)

  void _tip(String flag, {required String text, required String icon, required String action, required VoidCallback onTap}) {
    if (g.modals.tip != null || !once(flag)) return;
    g.modals.open('tip', d: {'kind': 'note', 'text': text, 'icon': icon, 'action': action, 'onTap': onTap}, pri: ModalPri.tip);
  }

  void _tips() {
    if (g.demoMode) return;
    final s = g.state;
    final sim = g.sim;
    void go(String r) => g.router?.push(r);
    if (sim.isUnlocked('mining') && s.tutorialStep >= 3 && !s.tipsSeen.contains('tip_workers')) {
      _tip('tip_workers', text: t.tuTipWorkers, icon: 'hub/alchemy', action: t.tuOk, onTap: () {});
      return;
    }
    if (sim.isUnlocked('sword_pavilion') && s.tutorialStep >= 5 && !s.tipsSeen.contains('tip_pavilion')) {
      _tip('tip_pavilion', text: t.tuTipPavilion, icon: 'items/swords/jian_t1_iron', action: t.tuVisit,
          onTap: () => go('/pavilion'));
      return;
    }
    if (sim.bagUsed >= sim.bagCapacity - 5 && s.autoSalvage['on'] != true) {
      _tip('tip_bag', text: t.tuTipBag, icon: 'hub/gear', action: t.tuBag, onTap: () => go('/character/bag'));
      return;
    }
    if (s.consecutiveLosses >= 3) {
      _tip('tip_losses', text: t.tuTipLosses, icon: 'hub/map', action: t.railMap,
          onTap: () => go('/map'));
      return;
    }
    if (s.tribPending != null && s.hp < sim.hpMaxEff * .95) {
      _tip('tip_trib_hp', text: t.tuTipTribHp, icon: 'hub/act_train', action: t.tileTrain,
          onTap: () => g.setActivity(Activity.train));
      return;
    }
    // minute 20 (14-UI-Tutorial §5): the Routine keeps running while away; the notification permission is
    // asked here, never at launch (services/notifications.dart)
    if (Notifications.supported && !p.notifyAsked && s.playSeconds >= 20 * 60 && s.tutorialDone && !s.tipsSeen.contains('tip_notify')) {
      _tip('tip_notify', text: t.tuTipNotify, icon: 'hub/act_auto', action: t.tuNotifyMe,
          onTap: () => Notifications.i.requestPermission('tip'));
      return;
    }
    const acc = {ItemKind.talisman, ItemKind.ring, ItemKind.pendant};
    if (s.bag.any((it) => acc.contains(it.def.kind))) {
      _tip('tip_accessory', text: t.tuTipAccessory, icon: 'hub/gear', action: t.railGear, onTap: () => go('/gear'));
    }
  }
}
