// Offline progress (02-Systems §10, 03-Economy "Offline Gains", M1-PLAN §2.5; board F61).
//
// The analytic run is a phase machine over the current activity or Routine step:
//  * Meditate / Train are closed-form: one Sim.step(dt) per segment, where dt runs to the next thing
//    that changes a rate or a decision (an injury or buff ending, a mastery level, a pool filling up
//    (the refill boost ends there), the cost that Auto-Breakthrough waits for, a Routine condition, the
//    resume point, the offline end). The vessel rules are piecewise linear inside a segment (boosted
//    refill, then 1x growth at 25%), so a long step is exact.
//  * Battle is sampled: the real fight runs in short windows; once a regime is stable its kill rate and
//    HP/Qi drift are extrapolated (loot is still rolled per kill, at the 80% offline efficiency) up to
//    the next regime change (zone clear, boss respawn, the retreat/pill zone, timers), then it samples again.
//  * Workers advance action by action in every step (bulk), injuries and buffs tick in real time,
//    Auto-Breakthrough runs per segment. The cap is 8 h (12 h with the Immortal Cave).
// simulateOfflineFine keeps the 100 ms replay as the reference (parity test, test/offline/).
// runOfflineJob is a pure function over a copied state (JSON in, JSON out) for Isolate.run / compute.
part of '../sim.dart';

/// One band of the incense-stick timeline (F61): an activity at a place.
class OfflineBand {
  final Activity activity;
  final String place; // map id + zone ("map06:1") or ground id
  final String label; // "Thunder Peak · Zone 2", "Moonlit Lake Pavilion"
  double seconds;
  int retreats;
  OfflineBand(this.activity, this.place, this.label, {this.seconds = 0, this.retreats = 0});
  Map<String, dynamic> toJson() => {'a': activity.index, 'p': place, 'l': label, 's': seconds, 'r': retreats};
  factory OfflineBand.fromJson(Map<String, dynamic> j) =>
      OfflineBand(Activity.values[j['a'] as int], j['p'] as String, j['l'] as String, seconds: (j['s'] as num).toDouble(), retreats: j['r'] as int);
}

class OfflineSummary {
  /// Seconds simulated (the away time clamped to the cap).
  final double seconds;
  final double qiMaxGained, hpMaxGained, stonesGained;
  final int kills;
  /// Item id -> count gained (stackables and gear pieces).
  final Map<String, int> itemsGained;
  final Map<Activity, double> activityTime;
  final int retreats;
  final int injuriesHealed;
  final bool capped;
  /// The real time away and the cap that applied (8 h or 12 h).
  final double awaySeconds, capSeconds;
  /// Time per activity and place, in the order they first ran.
  final List<OfflineBand> bands;
  /// Gear that dropped (or was forged): {uid, id, r}.
  final List<Map<String, dynamic>> gear;
  /// Life-skill output: skill -> item id / 'stones' / 'xp' -> amount ("Mining +44 Iron Ore").
  final Map<String, Map<String, double>> lifeSkills;
  /// Injuries that ended while away: {type: 'qiDeviation' | 'internalInjury', ago: seconds before the return}.
  final List<Map<String, dynamic>> healed;
  final String? routineName;
  /// The map you fought on longest (for "512 kills in Thunder Peak").
  final String? battleMap;
  /// Qi levels + body layers taken by Auto-Breakthrough while away.
  final int levelsGained;
  /// Collect ×2 (ad) used on this summary.
  bool doubled;
  OfflineSummary(this.seconds, this.qiMaxGained, this.hpMaxGained, this.stonesGained, this.kills, this.itemsGained,
      this.activityTime, this.retreats, this.injuriesHealed, this.capped,
      {double? awaySeconds, this.capSeconds = offlineCapSeconds, this.bands = const [], this.gear = const [], this.lifeSkills = const {},
      this.healed = const [], this.routineName, this.battleMap, this.levelsGained = 0, this.doubled = false})
      : awaySeconds = awaySeconds ?? seconds;

  /// "1h 48m unused" on the cap line.
  double get unusedSeconds => capped ? 0 : math.max(0, capSeconds - seconds);

  Map<String, dynamic> toJson() => {
        'seconds': seconds, 'qiMax': qiMaxGained, 'hpMax': hpMaxGained, 'stones': stonesGained, 'kills': kills, 'items': itemsGained,
        'act': {for (final e in activityTime.entries) e.key.index.toString(): e.value}, 'retreats': retreats, 'healedN': injuriesHealed,
        'capped': capped, 'away': awaySeconds, 'cap': capSeconds, 'bands': [for (final b in bands) b.toJson()], 'gear': gear,
        'life': lifeSkills, 'healed': healed, 'routine': routineName, 'map': battleMap, 'levels': levelsGained, 'doubled': doubled,
      };

  factory OfflineSummary.fromJson(Map<String, dynamic> j) {
    double d(Object? v) => (v as num).toDouble();
    return OfflineSummary(
      d(j['seconds']), d(j['qiMax']), d(j['hpMax']), d(j['stones']), j['kills'] as int, Map<String, int>.from(j['items'] as Map),
      {for (final e in (j['act'] as Map).entries) Activity.values[int.parse(e.key as String)]: d(e.value)},
      j['retreats'] as int, j['healedN'] as int, j['capped'] as bool,
      awaySeconds: d(j['away']), capSeconds: d(j['cap']),
      bands: [for (final b in j['bands'] as List) OfflineBand.fromJson(Map<String, dynamic>.from(b as Map))],
      gear: [for (final g in j['gear'] as List) Map<String, dynamic>.from(g as Map)],
      lifeSkills: {
        for (final e in (j['life'] as Map).entries)
          e.key as String: {for (final f in (e.value as Map).entries) f.key as String: d(f.value)}
      },
      healed: [for (final h in j['healed'] as List) Map<String, dynamic>.from(h as Map)],
      routineName: j['routine'] as String?, battleMap: j['map'] as String?, levelsGained: j['levels'] as int? ?? 0,
      doubled: j['doubled'] as bool? ?? false,
    );
  }
}

/// Tuning of the sampled battle (M1-PLAN §2.5: sample, then extrapolate to the next regime change).
const offlineBattleWindow = 30.0; // seconds of real fighting per sample window
const offlineBattleMinSample = 120.0; // sample this much of a regime before extrapolating
const offlineBattleRatio = 4.0; // extrapolate at most this × the sampled time in one go
const offlineSegmentMax = 3600.0;

/// Pure offline job for an isolate: {'state': GameState.toJson(), 'seconds': away, 'nowMs': clock}
/// -> {'state': ..., 'summary': OfflineSummary.toJson(), 'notices': [...]}. Nothing is shared with
/// the caller, so `Isolate.run(() => runOfflineJob(job))` (or Flutter's compute) is safe.
Map<String, dynamic> runOfflineJob(Map<String, dynamic> job) {
  final s = GameState.fromJson(Map<String, dynamic>.from(job['state'] as Map));
  final now = (job['nowMs'] as num?)?.toInt() ?? wallClockMs();
  final sim = Sim(s)..clock = () => now;
  final sum = sim.simulateOffline((job['seconds'] as num).toDouble(), fine: job['fine'] == true);
  return {
    'state': s.toJson(),
    'summary': sum.toJson(),
    'notices': [for (final e in sim.events) if (e.type == 'notice') e.d],
  };
}

/// Sampled battle cycles: sums over complete kill-to-kill intervals of contiguous fine fighting, so the
/// spawn delay at the start of a phase and the fight cut by an extrapolation don't bias the rates.
class _BattleAcc {
  double t = 0, kills = 0, hp = 0, qi = 0;
  double? lastT;
  double lastHp = 0, lastQi = 0;
  void reset() {
    t = kills = hp = qi = 0;
    lastT = null;
  }

  void kill(double now, int n, double hpNow, double qiNow) {
    if (lastT != null) {
      t += now - lastT!;
      kills += n;
      hp += hpNow - lastHp;
      qi += qiNow - lastQi;
    }
    lastT = now;
    lastHp = hpNow;
    lastQi = qiNow;
  }
}

extension SimOffline on Sim {
  /// Offline return (F61): simulates [seconds] away, clamped to the offline cap. Analytic by default;
  /// [fine] replays every 100 ms step (the reference for the parity test).
  OfflineSummary simulateOffline(double seconds, {bool fine = false}) {
    if (btRun?.running == true) cancelBreakthrough(); // away far past the grace: the run is lost
    final cap = offlineCapNow;
    final capped = seconds > cap;
    final secs = math.max(0.0, math.min(seconds, cap));
    _syncQiMaxBonus();
    final qi0 = s.qiMax, hp0 = s.hpMax, st0 = s.stones, k0 = s.kills;
    final lv0 = s.realm * 9 + s.level + s.bodyStage * 9 + s.bodyLayer;
    final counts0 = <String, int>{};
    final uids0 = <int>{};
    for (final it in s.bag) {
      counts0[it.defId] = (counts0[it.defId] ?? 0) + it.count;
      uids0.add(it.uid);
    }
    final injuries0 = [for (final i in s.injuries) (i.type, i.remaining)];
    final routineName = s.routineOn ? s.routine?.name : null;
    _retreats = 0;
    _healed = 0;
    _actTime.clear();
    rt3.lifeOut.clear();
    final bands = <String, OfflineBand>{};
    offline = true;
    if (fine) {
      var t = 0.0;
      while (t < secs - 1e-9) {
        _bandStep(bands, combatTick);
        t += combatTick;
      }
    } else {
      _runAnalytic(secs, bands);
    }
    if (seconds > secs) _realTimeTick(seconds - secs); // fields and the Incubator run on real time, past the cap
    offline = false;
    events.removeWhere((e) => e.type != 'notice');
    _eventOnOffline(secs); // +10 Lanterns per offline hour (sim/cosmetics.dart)
    final gained = <String, int>{};
    final counts = <String, int>{};
    final gear = <Map<String, dynamic>>[];
    for (final it in s.bag) {
      counts[it.defId] = (counts[it.defId] ?? 0) + it.count;
      if (it.isGear && !uids0.contains(it.uid)) gear.add({'uid': it.uid, 'id': it.defId, 'r': it.rarity.index});
    }
    counts.forEach((id, n) {
      final d = n - (counts0[id] ?? 0);
      if (d > 0) gained[id] = d;
    });
    final healed = [
      for (final (type, left) in injuries0)
        if (left <= secs) {'type': type.name, 'ago': secs - left}
    ];
    String? battleMap;
    var best = 0.0;
    final perMap = <String, double>{};
    for (final b in bands.values) {
      if (b.activity != Activity.battle) continue;
      final m = b.place.split(':').first;
      perMap[m] = (perMap[m] ?? 0) + b.seconds;
      if (perMap[m]! > best) {
        best = perMap[m]!;
        battleMap = maps[int.parse(m)].id;
      }
    }
    // re-entering after offline can't carry an unfinished fight
    enemy = null;
    respawnTimer = 0.6;
    final lv1 = s.realm * 9 + s.level + s.bodyStage * 9 + s.bodyLayer;
    return OfflineSummary(secs, s.qiMax - qi0, s.hpMax - hp0, s.stones - st0, s.kills - k0, gained, Map.of(_actTime), _retreats,
        _healed, capped,
        awaySeconds: seconds, capSeconds: cap, bands: bands.values.toList(), gear: gear,
        lifeSkills: {for (final e in rt3.lifeOut.entries) e.key: Map.of(e.value)}, healed: healed, routineName: routineName,
        battleMap: battleMap, levelsGained: math.max(0, lv1 - lv0));
  }

  // ------------------------------------------------------------------ bands
  (String, String) _bandPlace() {
    switch (s.activity) {
      case Activity.battle:
        final z = math.min(s.zone, 2);
        return ('${s.mapIdx}:$z', ct('place.mapZone', '{map} · Zone {n}', {'map': curMap.name, 'n': z + 1}));
      case Activity.meditate:
        final g = activeGround('meditate');
        return (g.id, g.name);
      case Activity.train:
        final g = activeGround('train');
        return (g.id, g.name);
    }
  }

  OfflineBand _band(Map<String, OfflineBand> bands) {
    final (place, label) = _bandPlace();
    return bands.putIfAbsent('${s.activity.index}|$place', () => OfflineBand(s.activity, place, label));
  }

  /// One sim step of [dt], booked to the band it started in.
  void _bandStep(Map<String, OfflineBand> bands, double dt) {
    final b = _band(bands);
    final r0 = _retreats;
    step(dt);
    b.seconds += dt;
    if (_retreats != r0) b.retreats += _retreats - r0;
  }

  // ------------------------------------------------------------------ the phase machine
  void _runAnalytic(double secs, Map<String, OfflineBand> bands) {
    var t = 0.0;
    var guard = 0;
    final carry = [0.0]; // fractional extrapolated kill, kept across battle phases
    while (t < secs - 1e-9 && guard++ < 2000000) {
      final left = secs - t;
      if (s.activity == Activity.battle && trib == null) {
        t += _offlineBattle(left, bands, carry);
        continue;
      }
      var dt = math.min(left, _offlineBoundary(math.min(left, offlineSegmentMax)));
      if (dt < combatTick) dt = math.min(left, combatTick);
      _bandStep(bands, dt);
      t += dt;
    }
  }

  /// Seconds until the next event that changes a rate or a decision, outside Battle.
  double _offlineBoundary(double maxDt) {
    var b = maxDt;
    void at(double x) {
      if (x.isFinite && x < b) b = math.max(0.0, x);
    }

    const eps = 1e-6;
    // timers end at the start of the next segment (step() ticks them before the activity)
    for (final i in s.injuries) {
      at(i.remaining - eps);
    }
    if (s.bath != null && s.bathLeft > 0) at(s.bathLeft - eps);
    for (final v in s.buffs.values) {
      at(v - eps);
    }
    // mastery level (Max HP % and the effective pool move with it)
    if (s.activity == Activity.train && bodyUnlocked) {
      final lvl = masteryLevel(s.exercise);
      if (lvl < masteryMaxLevel) {
        final need = masteryXpToNext(lvl) - (s.masteryXp[s.exercise] ?? 0);
        final r = masteryXpRate;
        if (r > 0) at(need / r + eps);
      }
    }
    // a pool filling up: the refill boost (x4) ends and rates that depend on a non-full pool change
    if (s.qi < s.qiMax - poolEpsFine) at(_secondsToQiNow(s.qiMax) + eps);
    if (s.hp < hpMaxEff - poolEpsFine) at(_secondsToHpNow(hpMaxEff) + eps);
    // Auto-Breakthrough: the moment current covers the next cost
    if (autoBreakthroughActive) {
      if (s.level < 9 && s.tribPending == null && qiStatus == BtStatus.short) at(_secondsToQiNow(qiCost) + eps);
      if (bodyUnlocked && s.bodyLayer < 9 && s.tribPending == null && bodyStatus == BtStatus.short) at(_secondsToHpNow(bodyCost) + eps);
    }
    // the default routine's resume point, Postpone & refill, the Routine's conditions
    // the default routine's resume check runs before mastery XP in step(), so the segment stops just short
    // of it and the switch happens in a normal 100 ms step (as in the fine replay)
    if ((s.activity == Activity.train || (s.activity == Activity.meditate && !bodyUnlocked)) && s.routineReturnToBattle && !s.routineOn) {
      at(_secondsToHpNow(s.resumePct * hpMaxEff) - eps);
    }
    if (s.refillPlan == 1 && s.activity == Activity.train) at(_secondsToHpNow(hpMaxEff) + eps);
    if (s.refillPlan == 2 && s.activity == Activity.meditate) at(_secondsToQiNow(s.qiMax) + eps);
    if (s.routineOn) {
      at(_routineConditionEta() + eps);
      at(_routineWaitEta() + eps);
    }
    return b;
  }

  // ------------------------------------------------------------------ sampled battle
  int _battleRegime() => Object.hashAll([
        s.mapIdx, s.zone, s.zoneWins[math.min(s.zone, 2)] >= winsToClear, s.bossCleared, s.bossRespawn > 0, s.farmMode,
        s.realm, s.level, s.bodyStage, s.bodyLayer, s.injuries.length, cr.gearVersion, s.buffs.length, s.routineStep,
      ]);

  /// Runs Battle for up to [budget] seconds (sampled + extrapolated); returns the seconds used.
  double _offlineBattle(double budget, Map<String, OfflineBand> bands, List<double> carry) {
    var used = 0.0;
    final acc = _BattleAcc();
    var key = _battleRegime();
    while (used < budget - 1e-9) {
      if (s.activity != Activity.battle || trib != null) break;
      final w = math.min(budget - used, offlineBattleWindow);
      var e = 0.0;
      var boss = false;
      while (e < w - 1e-9 && s.activity == Activity.battle && trib == null) {
        final dt = math.min(combatTick, w - e);
        final k0 = s.kills;
        _bandStep(bands, dt);
        e += dt;
        if (enemy?.boss == true || cr.run != null) boss = true;
        if (s.kills != k0) acc.kill(used + e, s.kills - k0, s.hp, s.qi);
      }
      used += e;
      if (s.activity != Activity.battle || trib != null) break;
      final k2 = _battleRegime();
      if (k2 != key || boss) {
        acc.reset();
        key = k2;
        continue;
      }
      if (acc.t < offlineBattleMinSample - 1e-9 || acc.kills < 2) continue;
      final d = math.min(budget - used, _battleSafeTime(acc));
      if (d < offlineBattleWindow) continue;
      carry[0] = _extrapolateBattle(d, acc, carry[0], bands);
      used += d;
      acc.lastT = null; // the next interval would span the jump
      final k3 = _battleRegime();
      if (k3 != key) {
        acc.reset();
        key = k3;
      }
    }
    return used;
  }

  /// How long the sampled regime can be extrapolated before something changes.
  double _battleSafeTime(_BattleAcc acc) {
    var d = acc.t * offlineBattleRatio;
    void at(double x) {
      if (x < d) d = x;
    }

    final kr = acc.kills / acc.t, dh = acc.hp / acc.t, dq = acc.qi / acc.t;
    final max = hpMaxEff;
    // stay clear of the retreat point, the Healing Pill zone and a Routine's "HP below"
    var low = s.retreatPct;
    if (count('healing_pill') + count('greater_healing_pill') > 0) low = math.max(low, s.healPillPct);
    final st = routineStepNow;
    if (st != null && st.until == 'hpBelow') low = math.max(low, st.v);
    final hpLow = (low + 0.05) * max;
    if (dh < -poolEpsFine) at((s.hp - hpLow) / -dh);
    if (s.hp < hpLow) return 0;
    // Qi: combat arts stop near the floor; Auto-Breakthrough waits for a cost
    var maxArt = 0.0;
    for (var i = 0; i < openArtSlots; i++) {
      final id = s.artSlots[i];
      if (id != null && arts[id] != null) maxArt = math.max(maxArt, artCost(arts[id]!));
    }
    if (maxArt > 0 && dq < -poolEpsFine) at((s.qi - (s.qiFloor + 2 * maxArt) * s.qiMax) / -dq);
    if (autoBreakthroughActive && s.level < 9 && s.tribPending == null && qiStatus == BtStatus.short && dq > poolEpsFine) {
      at((qiCost - s.qi) / dq);
    }
    // zone progress: a clear, an auto-advance, the boss
    final z = math.min(s.zone, 2);
    final wins = s.zoneWins[z];
    if (wins < winsToClear) at((winsToClear - wins - 1) / kr);
    if (!s.farmMode && z < 2 && wins >= winsToClear) at((math.max(0, winsToClear - cr.fightsHere) - 1) / kr);
    if (z == 2 && wins >= winsToClear) {
      if (s.bossCleared && s.bossRespawn > 0) at(s.bossRespawn - 0.5);
      if (!s.bossCleared && !s.farmMode) return 0;
      if (s.bossCleared && s.bossRespawn <= 0) return 0;
    }
    // timers
    for (final i in s.injuries) {
      at(i.remaining);
    }
    for (final v in s.buffs.values) {
      at(v);
    }
    if (st != null && st.until == 'minutes') at(st.v * 60 - s.routineT);
    if (st != null && st.until == 'hpBelow' && s.routineOn) at(routineBattleMaxSeconds - s.routineT);
    return math.max(0, d);
  }

  /// Applies [d] seconds of the sampled regime: kills (loot rolled per kill), HP/Qi drift, timers.
  /// Returns the fractional kill carried to the next extrapolation.
  double _extrapolateBattle(double d, _BattleAcc acc, double carry, Map<String, OfflineBand> bands) {
    final b = _band(bands);
    final want = acc.kills / acc.t * d + carry;
    final n = want.floor();
    final zone0 = s.zone, map0 = s.mapIdx;
    // the fight in progress waits out the extrapolated cycles and then goes on
    final keep = enemy, ft = fightTime, pg = playerGauge, rt = respawnTimer, enr = enraged, pw = cr.power;
    for (var i = 0; i < n; i++) {
      if (s.zone != zone0 || s.mapIdx != map0 || s.zone > 2) break;
      final z = curMap.zones[s.zone];
      _onMapWin(makeEnemy(s.rng.pick(z.roster), z.power, field: true));
    }
    if (s.zone == zone0 && s.mapIdx == map0) {
      enemy = keep;
      fightTime = ft;
      playerGauge = pg;
      respawnTimer = rt;
      enraged = enr;
      cr.power = pw;
    }
    s.hp = (s.hp + acc.hp / acc.t * d).clamp(1.0, hpMaxEff);
    s.qi = (s.qi + acc.qi / acc.t * d).clamp(0.0, s.qiMax);
    for (final inj in s.injuries) {
      inj.remaining -= d;
    }
    for (final k in s.artCd.keys.toList()) {
      s.artCd[k] = math.max(0, s.artCd[k]! - d);
    }
    _progressionTick(d);
    _systemsTick(d);
    _bossTimerTick(d);
    cr.pillCd = 0;
    cr.bossCd = math.max(0, cr.bossCd - d);
    s.playSeconds += d;
    _actTime[Activity.battle] = (_actTime[Activity.battle] ?? 0) + d;
    if (s.routineOn) s.routineT += d;
    b.seconds += d;
    return want - n;
  }
}
