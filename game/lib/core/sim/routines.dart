// Routines (02-Systems §0b, content/14-UI-Tutorial §2.6, boards F60 and F69): up to 3 steps, each an
// activity + a location + an until condition (HP below X% = the retreat point, HP full = the resume
// point, Qi full, for X min). Unlocks at FE 1 and is kept through Rebirth. Routines never break
// through and never start a tribulation (Auto-Breakthrough, if owned, still runs on its own rules).
// Before FE 1, or with no Routine running, the default routine stays: Battle -> Train when HP is low
// -> back to Battle at the resume point (GameState.autoRoutine, sim.dart / combat.dart).
part of '../sim.dart';

/// Step conditions (no "until affordable", decided 2026-10-21).
const routineConditions = ['hpBelow', 'hpFull', 'qiFull', 'minutes'];
/// Steps without the Karma perk Disciplined Routine (v1.0 adds steps 4-5).
const routineMaxSteps = 3;
/// A "full" condition holds only after the step has run this long, so a loop whose pools are already
/// full can't flip every tick (Vessel v2 has no cap; assumption, 1 min).
const routineMinFullSeconds = 60.0;
/// A Battle step "until HP below X%" also ends after this long (playthrough hardening 2026-10-22,
/// assumption): in a zone the cultivator over-powers, base regen covers the damage (A7 "Easy zones last
/// longer", A11 "dmgPerFight <= 0 -> never retreats"), so without a limit the step never ends and the
/// loop stops cultivating (no Train or Meditate step ever runs again, online or offline). One hour
/// matches the Battle steps of boards F60/F61.
const routineBattleMaxSeconds = 3600.0;

/// The three presets of F60 / 14-UI-Tutorial §2.6. Locations default to where you are / your best ground.
RoutineDef routinePreset(String id, {double retreat = retreatDefault}) => switch (id) {
      'grind' => RoutineDef(ct('routine.grind', 'Grind & Grow'), [
          RoutineStep(Activity.battle.index, 'hpBelow', v: retreat),
          RoutineStep(Activity.train.index, 'hpFull'),
          RoutineStep(Activity.meditate.index, 'minutes', v: 60),
        ]),
      'body' => RoutineDef(ct('routine.body', 'Body Focus'), [
          RoutineStep(Activity.battle.index, 'hpBelow', v: retreat),
          RoutineStep(Activity.train.index, 'hpFull'),
          RoutineStep(Activity.train.index, 'minutes', v: 120),
        ]),
      'pure' => RoutineDef(ct('routine.pure', 'Pure Cultivation'), [
          RoutineStep(Activity.meditate.index, 'qiFull'),
          RoutineStep(Activity.train.index, 'hpFull'),
        ]),
      _ => throw ArgumentError('preset $id'),
    };
const routinePresetIds = ['grind', 'body', 'pure'];

extension SimRoutines on Sim {
  /// Opens at FE 1 (deepest realm ever, so a new life keeps its saved Routine usable).
  bool get routinesUnlocked {
    final u = unlockById('routines');
    return s.bestLadder >= ladderPos(u.realm, u.level);
  }

  RoutineDef get routineOrPreset => s.routine ?? routinePreset('grind', retreat: s.retreatPct);
  bool get routineRunning => s.routineOn && s.routine != null;
  RoutineStep? get routineStepNow =>
      routineRunning && s.routineStep < s.routine!.steps.length ? s.routine!.steps[s.routineStep] : null;

  /// The Auto button (F01/F02/F10): the Routine when it exists and is unlocked, else the default routine.
  bool get autoOn => routinesUnlocked && s.routine != null ? s.routineOn : s.autoRoutine;
  void toggleAuto() {
    if (routinesUnlocked && s.routine != null) {
      s.routineOn ? pauseRoutine() : startRoutine();
    } else {
      s.autoRoutine = !s.autoRoutine;
    }
  }

  /// Saves the edited Routine (F60). Steps are clipped to 3; unknown conditions are refused.
  bool saveRoutine(RoutineDef r) {
    if (r.steps.isEmpty || r.steps.length > routineStepsMax) return false; // Disciplined Routine (sim/karma.dart)
    for (final st in r.steps) {
      if (!routineConditions.contains(st.until) || st.act < 0 || st.act >= Activity.values.length) return false;
    }
    s.routine = r.copy();
    if (s.routineStep >= r.steps.length) s.routineStep = 0;
    emit('routineSaved', {'name': r.name});
    return true;
  }

  /// "Start from a preset" (F60): replaces the saved Routine with preset [id].
  bool applyRoutinePreset(String id) => saveRoutine(routinePreset(id, retreat: s.retreatPct));

  /// Start Routine (F60): runs from step 1.
  bool startRoutine() {
    if (!routinesUnlocked) return false;
    s.routine ??= routinePreset('grind', retreat: s.retreatPct);
    if (trib != null) return false;
    s.routineOn = true;
    s.refillPlan = 0;
    s.routineLoops = 0;
    _routineLoopStart();
    _enterRoutineStep(0);
    emit('routineStarted', {'name': s.routine!.name});
    return true;
  }

  /// Pause (F60), or a manual activity tap ("Routine paused — Resume?").
  void pauseRoutine() {
    if (!s.routineOn) return;
    s.routineOn = false;
    s.routineWait = false;
    emit('routinePaused', {'name': s.routine?.name});
  }

  /// Plain-language summary for F60 ("Fight in Thunder Peak Z2 until HP < 30%, then ...").
  String routineSummary([RoutineDef? r]) {
    final def = r ?? routineOrPreset;
    final parts = <String>[];
    for (final st in def.steps) {
      final act = Activity.values[st.act];
      final where = routineStepPlace(st);
      final until = switch (st.until) {
        'hpBelow' => ct('routine.untilHpBelow', 'until HP < {pct}%', {'pct': (st.v * 100).round()}),
        'hpFull' => ct('routine.untilHpFull', 'until HP is full'),
        'qiFull' => ct('routine.untilQiFull', 'until Qi is full'),
        _ => st.v >= 60 && st.v % 60 == 0
            ? ct('routine.forHours', 'for {n} h', {'n': (st.v / 60).round()})
            : ct('routine.forMinutes', 'for {n} min', {'n': st.v.round()}),
      };
      final args = {'where': where, 'until': until};
      parts.add(switch (act) {
        Activity.battle => ct('routine.stepFight', 'fight in {where} {until}', args),
        Activity.train => ct('routine.stepTrain', 'train at {where} {until}', args),
        Activity.meditate => ct('routine.stepMeditate', 'meditate at {where} {until}', args),
      });
    }
    final s0 = parts.join(ct('routine.then', ', then '));
    final line = ct('routine.summary', '{steps}.', {'steps': '${s0[0].toUpperCase()}${s0.substring(1)}'});
    return def.loop ? ct('routine.summaryRepeat', '{line} Repeat.', {'line': line}) : line;
  }

  /// "Thunder Peak · Zone 2", "Ember Hot Springs" (the step's location, or where it would go).
  String routineStepPlace(RoutineStep st) {
    final act = Activity.values[st.act];
    if (act == Activity.battle) {
      final (m, z) = _routineBattleWhere(st);
      return ct('place.mapZone', '{map} · Zone {n}', {'map': maps[m].name, 'n': z + 1});
    }
    return groundById(_routineGround(st, act)).name;
  }

  (int, int) _routineBattleWhere(RoutineStep st) {
    final w = st.where;
    if (w != null) {
      final p = w.split(':');
      final m = int.tryParse(p[0]) ?? s.mapIdx, z = p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0;
      if (mapUnlocked(m) && zoneOpen(m, z)) return (m, z);
    }
    return (s.mapIdx, math.min(s.zone, 2));
  }

  String _routineGround(RoutineStep st, Activity act) {
    final kind = act == Activity.meditate ? 'meditate' : 'train';
    final w = st.where;
    if (w != null && grounds.any((g) => g.id == w && g.kind == kind) && groundUsable(w)) return w;
    return bestGround(kind).id;
  }

  // ------------------------------------------------------------------ the step machine
  void _routineLoopStart() {
    s.routineLoop0 = {'t': s.playSeconds, 'qiMax': s.qiMax, 'hpMax': s.hpMax, 'kills': s.kills.toDouble()};
  }

  /// Sets the activity for the Routine itself (no pause, no refill-plan reset).
  void _routineActivity(Activity a) {
    if (s.activity == a) return;
    s.activity = a;
    s.routineReturnToBattle = false;
    if (a == Activity.battle) {
      respawnTimer = 0.6;
      enemy = null;
    }
  }

  void _enterRoutineStep(int i) {
    final r = s.routine!;
    s.routineStep = i;
    s.routineT = 0;
    s.routineFought = false;
    s.routineWait = false;
    final st = r.steps[i];
    final act = Activity.values[st.act];
    if (act == Activity.battle) {
      if (!battleUnlocked) {
        _routineActivity(Activity.meditate);
        return;
      }
      final (m, z) = _routineBattleWhere(st);
      if (m != s.mapIdx || z != s.zone) {
        rt3.driving = true;
        travel(m, zone: z);
        rt3.driving = false;
      }
      // after a breakthrough (or any low HP) Battle waits until HP reaches the resume point
      if (s.hp < s.resumePct * hpMaxEff - poolEps) {
        s.routineWait = true;
        _routineActivity(Activity.train);
      } else {
        _routineActivity(Activity.battle);
        s.routineFought = true;
      }
    } else {
      selectGround(_routineGround(st, act));
      _routineActivity(act);
    }
    emit('routineStep', {'step': i, 'act': act.name});
  }

  void _nextRoutineStep() {
    final r = s.routine!;
    final next = s.routineStep + 1;
    if (next < r.steps.length) {
      _enterRoutineStep(next);
      return;
    }
    s.routineLoops++;
    final l0 = s.routineLoop0;
    s.routineLast = {
      't': s.playSeconds - (l0['t'] ?? s.playSeconds),
      'qiMax': s.qiMax - (l0['qiMax'] ?? s.qiMax),
      'hpMax': s.hpMax - (l0['hpMax'] ?? s.hpMax),
      'kills': s.kills - (l0['kills'] ?? s.kills.toDouble()),
    };
    emit('routineLoop', {'loop': s.routineLoops, ...s.routineLast});
    if (!r.loop) {
      s.routineOn = false;
      emit('routineDone', {'name': r.name});
      return;
    }
    _routineLoopStart();
    _enterRoutineStep(0);
  }

  /// Seconds the current step's condition still needs at today's rates (offline phase boundaries),
  /// or infinity when it is not a timed/pool condition of the current activity.
  double _routineConditionEta() {
    final st = routineStepNow;
    if (st == null) return double.infinity;
    if (st.until == 'minutes') return math.max(0, st.v * 60 - s.routineT);
    if (st.until == 'hpBelow' && st.act == Activity.battle.index) return math.max(0, routineBattleMaxSeconds - s.routineT);
    final minLeft = math.max(0.0, routineMinFullSeconds - s.routineT);
    if (st.until == 'hpFull' && s.activity == Activity.train) return math.max(minLeft, _secondsToHpNow(hpMaxEff));
    if (st.until == 'qiFull' && s.activity == Activity.meditate) return math.max(minLeft, _secondsToQiNow(s.qiMax));
    return double.infinity;
  }

  /// A Battle step that has run [routineBattleMaxSeconds] (see there).
  bool _routineBattleTimedOut(RoutineStep st) =>
      st.act == Activity.battle.index && st.until == 'hpBelow' && s.routineT >= routineBattleMaxSeconds - 1e-9;

  bool _routineConditionMet(RoutineStep st) {
    switch (st.until) {
      case 'hpBelow':
        return s.hp < st.v * hpMaxEff || _routineBattleTimedOut(st);
      case 'hpFull':
        return s.routineT >= routineMinFullSeconds - 1e-9 && s.hp >= hpMaxEff - poolEps;
      case 'qiFull':
        return s.routineT >= routineMinFullSeconds - 1e-9 && s.qi >= s.qiMax - poolEps;
      case 'minutes':
        return s.routineT >= st.v * 60 - 1e-9;
    }
    return false;
  }

  /// After every step: advances the Routine. Paused by a tribulation fight, a dungeon run and
  /// Postpone & refill (they hand back to it when they end).
  void _routineTick(double dt) {
    if (!s.routineOn) return;
    final r = s.routine;
    if (r == null || r.steps.isEmpty || !routinesUnlocked) {
      s.routineOn = false;
      return;
    }
    if (trib != null || cr.run != null || s.refillPlan != 0) return;
    if (s.routineStep >= r.steps.length) s.routineStep = 0;
    s.routineT += dt;
    s.routineReturnToBattle = false; // the Routine decides what follows a retreat
    final st = r.steps[s.routineStep];
    final act = Activity.values[st.act];
    if (act == Activity.battle && s.routineWait) {
      if (s.hp >= s.resumePct * hpMaxEff - poolEps) {
        s.routineWait = false;
        s.routineFought = true;
        _routineActivity(Activity.battle);
      } else if (s.activity != Activity.train) {
        _routineActivity(Activity.train);
      }
      if ((st.until == 'minutes' && _routineConditionMet(st)) || _routineBattleTimedOut(st)) _nextRoutineStep();
      return;
    }
    if (act == Activity.battle && s.routineFought && s.activity != Activity.battle) {
      // the retreat point (or a lost fight) ended the battle step
      _nextRoutineStep();
      return;
    }
    if (s.activity != act) _routineActivity(act); // a dungeon or refill handed back
    if (_routineConditionMet(st)) _nextRoutineStep();
  }

  /// Seconds until the Routine waiting on the resume point can fight (offline boundaries).
  double _routineWaitEta() =>
      s.routineOn && s.routineWait ? _secondsToHpNow(s.resumePct * hpMaxEff) : double.infinity;

  // ------------------------------------------------------------------ pool timing at today's rates
  /// Seconds until current Qi reaches [target] in the current activity (Meditate grows Max at 25%).
  /// Refills below Max run at the refill boost (x4).
  double _secondsToQiNow(double target) {
    if (s.qi >= target - poolEpsFine) return 0;
    if (s.activity == Activity.meditate) return secondsToQi(target);
    if (target > s.qiMax + poolEpsFine) return double.infinity;
    final r = qiRateNow * baseRegenNow * refillBoost;
    return r <= 0 ? double.infinity : (target - s.qi) / r;
  }

  /// Seconds until current HP reaches [target] in the current activity (Train grows Max at 25%).
  /// Refills below Max run at the refill boost (x4).
  double _secondsToHpNow(double target) {
    if (s.hp >= target - poolEpsFine) return 0;
    final max = hpMaxEff;
    if (s.activity == Activity.train) {
      final r = temperNow;
      if (r <= 0) return double.infinity;
      final fill = (math.min(target, max) - s.hp) / (refillBoost * r);
      if (target <= max + poolEpsFine || !bodyUnlocked) return target <= max + poolEpsFine ? fill : double.infinity;
      // growth raises raw Max HP at 25%; the effective Max moves by d(hpMaxEff)/d(hpMax)
      final k = gearHpMax((s.hpMax + 1) * masteryMult('hp')) - max;
      return fill + (target - max) / (growthEfficiency * r * math.max(1e-9, k));
    }
    if (target > max + poolEpsFine) return double.infinity;
    final r = temperNow * baseRegenNow * refillBoost;
    return r <= 0 ? double.infinity : (target - s.hp) / r;
  }
}
