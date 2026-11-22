// Breakthrough runs (board F09, content/bt_run.dart): the cost drains from the pool while the ring fills;
// at 100% the existing breakthrough resolves (attemptQi / attemptBody: level, gate roll, realm, body
// stage, tribulation hand-off), with what was drained handed back first so the old cost rules apply
// unchanged (a failed roll still loses half the cost). Running dry resolves the same way as a "short"
// attempt: pool emptied, +1 Qi Deviation / Internal Injury. Not saved: a reload never resumes a run.
part of '../sim.dart';

class BtRun {
  /// Body track (HP) instead of Qi.
  final bool body;
  /// Level / layer 9: the realm gate (with its roll) or the body stage gate.
  final bool gate;
  /// The rewarded-ad +10% chosen on F03 for this attempt.
  final bool ad;
  final double cost, duration;
  /// Ring progress 0..1 and the pool spent so far.
  double p = 0, paid = 0;
  /// Speed pill: multiplier and seconds left.
  double speed = 1, speedLeft = 0;
  /// The screen (or app) is away; [away] counts toward the grace.
  bool paused = false;
  double away = 0;
  /// null while running; 'cancel', or attemptQi / attemptBody's result ('level', 'realm',
  /// 'tribulation', 'stage', 'failPool', 'failRoll').
  String? result;
  /// The SimEvents the resolution emitted (level up, realm up, fails, tribulation): the run screen
  /// shows them and hands the cards (F06, F21) to the modal queue when the player continues.
  List<SimEvent> events = const [];
  /// Where the track stood when the run started (titles on F09).
  final int tier, level;
  BtRun({required this.body, required this.gate, required this.ad, required this.cost, required this.duration,
      required this.tier, required this.level});

  bool get running => result == null;
  bool get failed => result == 'failPool' || result == 'failRoll';
  bool get succeeded => result != null && result != 'cancel' && !failed;
}

extension SimBtRun on Sim {
  /// Starts a breakthrough run on the Qi or body track. Returns null when it started, else why not:
  /// 'busy' (a run is going), 'blocked' (gate pill / materials missing, ceiling, tribulation pending),
  /// 'locked' (body track not open). There is no affordability check: the player finds out.
  String? startBreakthrough({bool body = false, bool ad = false}) {
    if (btRun?.running == true) return 'busy';
    final st = body ? bodyStatus : qiStatus;
    if (st == BtStatus.locked) return 'locked';
    if (st == BtStatus.needPill || st == BtStatus.nextMilestone || st == BtStatus.tribulation) return 'blocked';
    final tier = body ? s.bodyStage : s.realm, level = body ? s.bodyLayer : s.level;
    btRun = BtRun(
      body: body,
      gate: level >= 9,
      ad: ad && !body,
      cost: body ? bodyCost : qiCost,
      duration: btDuration(body: body, tier: tier, level: level),
      tier: tier,
      level: level,
    );
    emit('btStart', {'body': body, 'gate': level >= 9, 'duration': btRun!.duration});
    return null;
  }

  /// Called every step (online only).
  void _btRunTick(double dt) {
    final r = btRun;
    if (r == null || !r.running) return;
    if (r.paused) {
      r.away += dt;
      if (r.away >= btGraceSeconds) cancelBreakthrough();
      return;
    }
    if (r.speedLeft > 0) {
      r.speedLeft -= dt;
      if (r.speedLeft <= 0) {
        r.speedLeft = 0;
        r.speed = 1;
      }
    }
    final dp = math.min(1 - r.p, r.speed * dt / r.duration);
    if (_btPay(r, dp) && r.p >= 1 - 1e-9) _btResolve(r);
  }

  /// Drains [dp] of the ring's cost from the pool; false (and the run fails) when the pool runs dry.
  bool _btPay(BtRun r, double dp) {
    if (dp <= 0) return true;
    final need = r.cost * dp;
    final pool = r.body ? s.hp : s.qi;
    if (pool + 1e-9 < need) {
      _btResolve(r); // the hand-back leaves less than the cost: attempt* takes its "short" path
      return false;
    }
    if (r.body) {
      s.hp = math.max(0, s.hp - need);
    } else {
      s.qi = math.max(0, s.qi - need);
    }
    r.paid += need;
    r.p = math.min(1, r.p + dp);
    final node = (r.p * btNodes + 1e-9).floor(), before = ((r.p - dp) * btNodes + 1e-9).floor();
    if (node > before && node < btNodes) emit('btNode', {'node': node, 'body': r.body});
    return true;
  }

  void _btResolve(BtRun r) {
    // hand back what the run drained, then resolve with the old rules (cost paid / short fail / roll)
    if (r.body) {
      s.hp += r.paid;
    } else {
      s.qi += r.paid;
    }
    r.paid = 0;
    final n0 = events.length;
    r.result = r.body ? attemptBody() : attemptQi(ad: r.ad);
    r.events = List.of(events.sublist(n0));
    emit('btEnd', {'result': r.result, 'body': r.body, 'gate': r.gate});
  }

  /// Hold to stop, or away past the grace: what was put in is lost, no injury.
  void cancelBreakthrough() {
    final r = btRun;
    if (r == null || !r.running) return;
    r.result = 'cancel';
    emit('btEnd', {'result': 'cancel', 'body': r.body, 'gate': r.gate});
  }

  /// The run screen closed after the result: forget the run.
  void clearBreakthrough() {
    if (btRun?.running == true) cancelBreakthrough();
    btRun = null;
  }

  /// Pills the run screen offers for the current track: speed pills, Surging Qi, then refills.
  List<String> get btPillIds {
    final body = btRun?.body ?? false;
    return [...btSpeedPills.keys, btSurgePill, ...btRefillPills[body ? 'hp' : 'qi']!];
  }

  /// Uses a pill during a run. Speed pills set the speed for their time (a stronger one replaces a
  /// weaker one); Surging Qi pays and fills one node at once (it can run the pool dry); refills restore
  /// the pool (usePill). Returns false when the pill can't be used now.
  bool useBtPill(String id) {
    final r = btRun;
    if (r == null || !r.running || r.paused || count(id) == 0) return false;
    final sp = btSpeedPills[id];
    if (sp != null) {
      if (r.speedLeft > 0 && r.speed > sp.$1) return false;
      removeItem(id, 1);
      r.speed = sp.$1;
      r.speedLeft = sp.$2;
      emit('pillUsed', {'id': id, 'speed': sp.$1});
      return true;
    }
    if (id == btSurgePill) {
      removeItem(id, 1);
      emit('pillUsed', {'id': id, 'surge': true});
      final dp = math.min(1.0 / btNodes, 1 - r.p);
      if (_btPay(r, dp) && r.p >= 1 - 1e-9) _btResolve(r);
      return true;
    }
    if ((btRefillPills[r.body ? 'hp' : 'qi'] ?? const []).contains(id)) return usePill(id);
    return false;
  }
}
