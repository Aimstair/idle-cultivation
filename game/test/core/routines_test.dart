// Routines (02-Systems §0b, 14-UI-Tutorial §2.6, board F60).
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

/// FE 2 on map 1 zone 1 with sturdy stats, so a battle step lasts a while.
Sim fe() {
  final s = GameState()
    ..realm = 3
    ..level = 2
    ..bodyStage = 1
    ..bodyLayer = 1
    ..bestLadder = ladderPos(3, 2)
    ..activity = Activity.meditate;
  s.qiMax = s.qi = qiCap(3, 2);
  s.hpMax = s.hp = hpCap(1, 1);
  return Sim(s)..clock = () => 1760000000000;
}

void main() {
  test('Routines open at FE 1 (deepest realm ever); before that the Auto button is the default routine', () {
    final mo = Sim(GameState());
    expect(mo.routinesUnlocked, false);
    expect(mo.startRoutine(), false);
    expect(mo.autoOn, true, reason: 'the default routine is on by default');
    mo.toggleAuto();
    expect(mo.s.autoRoutine, false);
    final reborn = Sim(GameState()..bestLadder = ladderPos(4, 9));
    expect(reborn.routinesUnlocked, true, reason: 'a saved Routine stays usable in a new life');
  });

  test('presets: Grind & Grow, Body Focus, Pure Cultivation; plain-language summary; no "affordable" condition', () {
    final sim = fe();
    expect(routinePresetIds, ['grind', 'body', 'pure']);
    sim.applyRoutinePreset('grind');
    final r = sim.s.routine!;
    expect(r.name, 'Grind & Grow');
    expect([for (final st in r.steps) st.until], ['hpBelow', 'hpFull', 'minutes']);
    expect(r.steps[0].v, sim.s.retreatPct);
    expect(sim.routineSummary(), startsWith('Fight in Misty Bamboo Grove · Zone 1 until HP < 30%, then train at Village Courtyard until HP is full, '
        'then meditate at Humble Hut for 1 h.'));
    expect(routinePreset('body').steps.last.v, 120);
    expect([for (final st in routinePreset('pure').steps) Activity.values[st.act]], [Activity.meditate, Activity.train]);
    expect(routineConditions.contains('affordable'), false);
    expect(sim.saveRoutine(RoutineDef('x', [RoutineStep(0, 'affordable')])), false);
    expect(sim.saveRoutine(RoutineDef('x', [for (var i = 0; i < 4; i++) RoutineStep(1, 'minutes', v: 1)])), false, reason: '3 steps in M1');
  });

  test('Grind & Grow loops: Battle -> retreat -> Train to full -> Meditate 1 h -> Battle, with loop stats', () {
    final sim = fe();
    sim.applyRoutinePreset('grind');
    final r = sim.s.routine!..steps[0].v = 0.98; // a strong cultivator on map 1: leave battle at 98% HP
    sim.saveRoutine(r);
    expect(sim.startRoutine(), true);
    expect(sim.s.activity, Activity.battle);
    var sawTrain = false, sawMeditate = false;
    for (var i = 0; i < 3 * 3600 * 10 && sim.s.routineLoops == 0; i++) {
      sim.step(0.1);
      if (sim.s.activity == Activity.train) sawTrain = true;
      if (sim.s.activity == Activity.meditate) {
        sawMeditate = true;
        expect(sawTrain, true, reason: 'Train comes before Meditate');
      }
    }
    expect(sawMeditate, true);
    expect(sim.s.routineLoops, 1);
    expect(sim.s.activity, Activity.battle, reason: 'back to step 1');
    expect(sim.s.routineLast['t'], greaterThan(3600));
    expect(sim.s.routineLast['kills'], greaterThan(0));
    expect(sim.events.any((e) => e.type == 'routineLoop'), true);
  });

  test('after a breakthrough Battle waits until HP reaches the resume point', () {
    final sim = fe();
    sim.s.hp = sim.hpMaxEff * 0.5;
    sim.saveRoutine(RoutineDef('b', [RoutineStep(Activity.battle.index, 'minutes', v: 10)]));
    sim.startRoutine();
    expect(sim.s.activity, Activity.train);
    expect(sim.s.routineWait, true);
    for (var i = 0; i < 36000 && sim.s.activity != Activity.battle; i++) {
      sim.step(0.1);
    }
    expect(sim.s.activity, Activity.battle);
    expect(sim.s.hp, greaterThanOrEqualTo(sim.hpMaxEff * sim.s.resumePct - 1e-6));
  });

  test('"full" conditions need at least a minute, so full pools can not flip every tick', () {
    final sim = fe();
    sim.applyRoutinePreset('pure');
    sim.startRoutine();
    expect(sim.s.activity, Activity.meditate);
    sim.advance(30);
    expect(sim.s.activity, Activity.meditate);
    sim.advance(31);
    expect(sim.s.activity, Activity.train);
  });

  test('a manual tile tap pauses the Routine; Postpone & refill and a non-looping Routine stop it', () {
    final sim = fe();
    sim.saveRoutine(RoutineDef('m', [RoutineStep(Activity.meditate.index, 'minutes', v: 1)], loop: false));
    sim.startRoutine();
    sim.setActivity(Activity.train);
    expect(sim.s.routineOn, false);
    expect(sim.events.any((e) => e.type == 'routinePaused'), true);
    sim.startRoutine();
    sim.advance(61);
    expect(sim.s.routineOn, false);
    expect(sim.events.any((e) => e.type == 'routineDone'), true);
  });

  test('the Routine and its running state survive a save round-trip', () {
    final sim = fe()..applyRoutinePreset('body');
    sim.startRoutine();
    sim.advance(5);
    final back = GameState.fromJson(jsonRoundTrip(sim.s.toJson()));
    expect(back.routine!.name, 'Body Focus');
    expect(back.routine!.steps.length, 3);
    expect(back.routineOn, true);
    expect(back.routineT, closeTo(sim.s.routineT, 1e-9));
  });
}
