// Per-step progression upkeep: bath timer, tribulation retry cooldown, mastery XP, the
// Postpone & refill plan, Auto-Breakthrough (05-Monetization) and the unlock schedule
// (00-Registry §1, content/unlocks.dart) that drives F69 cards and the Hub rails.
part of '../sim.dart';

extension SimProgression on Sim {
  /// Real-time timers (they run offline too).
  void _progressionTick(double dt) {
    if (s.tribCooldown > 0) s.tribCooldown = math.max(0, s.tribCooldown - dt);
    _groundUpkeepTick(dt); // SF+ grounds cost Spirit Stones per hour while in use (sim/grounds.dart)
    if (s.bath != null) {
      s.bathLeft -= dt;
      if (s.bathLeft <= 0) {
        final id = s.bath;
        s.bath = null;
        s.bathLeft = 0;
        emit('bathEnded', {'id': id});
      }
    }
  }

  /// After the activity tick: mastery XP while Training, the refill plan, Auto-Breakthrough.
  void _afterActivity(double dt) {
    if (s.activity == Activity.train && bodyUnlocked) _gainMastery(dt);
    _refillPlanStep();
    if (s.autoBtOwned && s.autoBtOn) _autoBreakthrough();
  }

  void _refillPlanStep() {
    if (s.refillPlan == 1 && (s.activity != Activity.train || s.hp >= hpMaxEff - poolEps)) {
      s.refillPlan = 2;
      s.activity = Activity.meditate;
    }
    if (s.refillPlan == 2 && (s.activity != Activity.meditate || s.qi >= s.qiMax - poolEps)) {
      s.refillPlan = 0;
      emit('refillDone', {'tribulation': s.tribPending});
      if (s.tribPending != null) notice('tribulation', ct('n.heavensWait', 'The Heavens wait'), {'detail': ct('n.heavensWaitDetail', 'HP and Qi refilled · the Heavens are waiting')});
    }
  }

  // ------------------------------------------------------------------ refill estimates (F04, F05, F07, F08)
  /// Seconds of Meditating until current Qi reaches [target] at today's rate: refill to Max at the
  /// refill boost (x4), then Max growth at 25% of the plain rate (Vessel v2). Infinite when the rate is 0.
  double secondsToQi(double target) {
    final r = qiRateNow;
    if (r <= 0) return double.infinity;
    final fill = math.max(0.0, math.min(target, s.qiMax) - s.qi) / (refillBoost * r);
    final grow = math.max(0.0, target - s.qiMax) / (growthEfficiency * r * s.qiMaxMult); // growth carries the Max Qi % bonus
    return fill + grow;
  }

  /// Seconds of Training until current HP reaches [target] (an active bath counts, as on Train).
  double secondsToHp(double target) {
    var r = temperNow;
    final b = activeBath;
    if (b != null && s.activity != Activity.train) r *= b.temperMult;
    if (r <= 0) return double.infinity;
    final max = hpMaxEff;
    final fill = math.max(0.0, math.min(target, max) - s.hp) / (refillBoost * r);
    final grow = math.max(0.0, target - max) / (growthEfficiency * r * masteryMult('hp'));
    return fill + grow;
  }

  // ------------------------------------------------------------------ Auto-Breakthrough
  /// Owned (bought once, kept through every rebirth) and switched on in Settings.
  bool get autoBreakthroughActive => s.autoBtOwned && s.autoBtOn;

  /// Buys the permanent toggle in the Jade shop (300 Jade). Returns false if owned or short of Jade.
  bool buyAutoBreakthrough() {
    if (s.autoBtOwned || s.jade < autoBreakthroughJade) return false;
    s.jade -= autoBreakthroughJade;
    grantAutoBreakthrough();
    return true;
  }

  /// Grants it without Jade (debug menu, tests, restore).
  void grantAutoBreakthrough() {
    s.autoBtOwned = true;
    s.autoBtOn = true;
    emit('autoBtOwned');
  }

  void setAutoBreakthrough(bool on) => s.autoBtOn = on;

  /// Attempts Qi levels and body layers 1-8 only, and only when current already covers the cost, so
  /// it never fails or injures; never a realm/stage gate, never a tribulation, and no body layer while a
  /// tribulation is pending. Chains while the pool
  /// holds the next cost. Runs online and offline (simulateOffline replays this step).
  int _autoBreakthrough() {
    var n = 0;
    if (btRun?.running == true) return 0; // the player's own run owns the pools until it ends
    while (n < 20 && s.level < 9 && s.tribPending == null && qiStatus == BtStatus.ready) {
      attemptQi(auto: true);
      n++;
    }
    // body layers wait while a tribulation is pending: the fight uses current HP, and spending it on a
    // layer would undo Postpone & refill (Train to full) again and again (playthrough fix 2026-10-22)
    while (n < 40 && bodyUnlocked && s.bodyLayer < 9 && s.tribPending == null && bodyStatus == BtStatus.ready) {
      attemptBody(auto: true);
      n++;
    }
    return n;
  }

  // ------------------------------------------------------------------ unlocks (00-Registry §1)
  /// Opened by the realm/level reached and shipped in this build (M2 rows stay hidden).
  bool isUnlocked(String id) {
    final u = unlocks.where((x) => x.id == id).firstOrNull;
    return u != null && u.shipped && ladderPos(s.realm, s.level) >= ladderPos(u.realm, u.level);
  }

  /// The shipped unlocks reached so far (Hub rails).
  List<UnlockDef> get unlockedNow =>
      [for (final u in unlocks) if (u.shipped && ladderPos(s.realm, s.level) >= ladderPos(u.realm, u.level)) u];

  /// The next shipped unlock ahead (tips: "Routines open at FE 1").
  UnlockDef? get nextUnlock {
    final here = ladderPos(s.realm, s.level);
    for (final u in unlocks) {
      if (u.shipped && ladderPos(u.realm, u.level) > here) return u;
    }
    return null;
  }

  /// Emits 'unlocked' {ids, card, realm, level} for the shipped unlocks crossed since (r0, l0) that
  /// were never announced; `card` is the banner id of the F69 card (null if none of them has one).
  void _checkUnlocks(int r0, int l0) {
    final fresh = [
      for (final u in unlocksBetween(r0, l0, s.realm, s.level))
        if (u.shipped && !s.unlocksSeen.contains(u.id)) u
    ];
    if (fresh.isEmpty) return;
    s.unlocksSeen.addAll(fresh.map((u) => u.id));
    final card = fresh.where((u) => u.card).firstOrNull;
    emit('unlocked', {'ids': [for (final u in fresh) u.id], 'card': card?.id, 'realm': s.realm, 'level': s.level});
  }
}
