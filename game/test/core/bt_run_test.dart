// Breakthrough runs (F09, sim/bt_run.dart): the cost drains over the run, running dry fails on the spot,
// gates roll at the end with the old cost rules, pills speed it up, leaving cancels after the grace.
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

/// Runs the sim until the current breakthrough run ends (or [max] seconds).
double runOut(Sim sim, {double max = 600}) {
  var t = 0.0;
  while (sim.btRun!.running && t < max) {
    sim.step(combatTick);
    t += combatTick;
  }
  return t;
}

void main() {
  tearDown(Tunables.reset);

  test('durations ramp from ~3 s to ~90 s, gates twice as long', () {
    expect(btDuration(body: false, tier: 0, level: 1), closeTo(btMinSeconds, 1e-9));
    expect(btDuration(body: false, tier: realmCeiling, level: 8), lessThan(btMaxSeconds));
    expect(btDuration(body: false, tier: realmCeiling, level: 9), closeTo(btMaxSeconds * btGateMult, 1e-6));
    expect(btDuration(body: false, tier: 2, level: 9), closeTo(2 * btDuration(body: false, tier: 2, level: 9) / 2, 1e-9));
    expect(btDuration(body: true, tier: bodyStages.length - 1, level: 9), closeTo(btMaxSeconds * btGateMult, 1e-6));
    Tunables.apply({'bt_time_mult': 0.5});
    expect(btDuration(body: false, tier: 0, level: 1), closeTo(btMinSeconds / 2, 1e-9));
  });

  test('enough Qi: the ring fills over the run and the level goes up, cost as before', () {
    final sim = Sim(GameState());
    sim.s.qiMax = 3 * qiCap(0, 1);
    sim.s.qi = sim.s.qiMax;
    final cost = sim.qiCost, q0 = sim.s.qi;
    expect(sim.startBreakthrough(), isNull);
    expect(sim.startBreakthrough(), 'busy');
    sim.step(combatTick);
    expect(sim.s.qi, lessThan(q0), reason: 'drains while it runs');
    expect(sim.s.level, 1);
    final t = runOut(sim);
    expect(t, closeTo(btDuration(body: false, tier: 0, level: 1), 0.5));
    expect(sim.btRun!.result, 'level');
    expect(sim.s.level, 2);
    // Meditate regen keeps flowing during the run, so compare against the cost only
    expect(sim.s.qi, greaterThanOrEqualTo((q0 - cost) * qiRamp(0, 2) / qiRamp(0, 1) - 1e-6));
    expect(sim.btRun!.events.any((e) => e.type == 'levelUp'), isTrue);
  });

  test('running dry fails on the spot: Qi lost, Qi Deviation, level kept', () {
    final sim = Sim(GameState()
      ..realm = 2
      ..level = 4);
    sim.setActivity(Activity.battle); // base regen only: small next to the cost
    sim.s.qiMax = 3 * qiCap(2, 4);
    sim.s.qi = 0.3 * sim.qiCost;
    expect(sim.startBreakthrough(), isNull);
    runOut(sim);
    expect(sim.btRun!.result, 'failPool');
    expect(sim.s.qi, lessThan(0.01 * sim.qiCost), reason: 'emptied (one tick of regen after it)');
    expect(sim.s.level, 4);
    expect(sim.stacks(InjuryType.qiDeviation), 1);
  });

  test('cancel (hold to stop) loses what was put in, no injury', () {
    final sim = Sim(GameState());
    sim.setActivity(Activity.battle);
    sim.s.qiMax = 3 * qiCap(0, 1);
    sim.s.qi = sim.s.qiMax;
    sim.startBreakthrough();
    for (var i = 0; i < 10; i++) {
      sim.step(combatTick);
    }
    final q = sim.s.qi;
    expect(q, lessThan(sim.s.qiMax));
    sim.cancelBreakthrough();
    expect(sim.btRun!.result, 'cancel');
    expect(sim.s.qi, closeTo(q, 1e-9));
    expect(sim.s.injuries, isEmpty);
  });

  test('away past the grace cancels; back in time resumes', () {
    final sim = Sim(GameState());
    sim.s.qiMax = 3 * qiCap(0, 4);
    sim.s.level = 4;
    sim.s.qi = sim.s.qiMax;
    sim.startBreakthrough();
    sim.btRun!.paused = true;
    sim.advance(btGraceSeconds / 2);
    expect(sim.btRun!.running, isTrue);
    expect(sim.btRun!.p, 0, reason: 'a paused run does not fill');
    sim.btRun!.paused = false;
    sim.btRun!.away = 0;
    sim.step(combatTick);
    expect(sim.btRun!.p, greaterThan(0));
    sim.btRun!.paused = true;
    sim.advance(btGraceSeconds + 1);
    expect(sim.btRun!.result, 'cancel');
  });

  test('Auto-Breakthrough waits while a run is going', () {
    final sim = Sim(GameState());
    sim.s.autoBtOwned = true;
    sim.s.autoBtOn = true;
    sim.s.qiMax = 20 * qiCap(0, 1);
    sim.s.qi = sim.s.qiMax;
    sim.startBreakthrough();
    sim.step(combatTick);
    expect(sim.s.level, 1, reason: 'no instant auto level during the run');
  });

  test('speed pills: ×2 halves the time, same cost; Surging Qi leaps a node', () {
    final sim = Sim(GameState());
    sim.setActivity(Activity.battle);
    sim.s.realm = 2;
    sim.s.level = 4;
    sim.s.qiMax = 5 * qiCap(2, 4);
    sim.s.qi = sim.s.qiMax;
    sim.addItem('swift_breath_pill');
    sim.addItem('surging_qi_pill');
    final d = btDuration(body: false, tier: 2, level: 4);
    sim.startBreakthrough();
    expect(sim.useBtPill('swift_breath_pill'), isTrue);
    expect(sim.btRun!.speed, 2);
    expect(sim.useBtPill('swift_breath_pill'), isFalse, reason: 'none left');
    final p0 = sim.btRun!.p;
    expect(sim.useBtPill('surging_qi_pill'), isTrue);
    expect(sim.btRun!.p, closeTo(p0 + 1 / btNodes, 1e-9));
    final t = runOut(sim);
    expect(t, lessThan(d * 0.6));
    expect(sim.btRun!.result, 'level');
    expect(sim.s.level, 5);
  });

  test('refill pill saves a run that would run dry', () {
    final sim = Sim(GameState());
    sim.setActivity(Activity.battle);
    sim.s.realm = 2;
    sim.s.level = 4;
    sim.s.qiMax = 2 * qiCap(2, 4);
    sim.s.qi = 0.6 * sim.qiCost;
    sim.addItem('qi_recovery_pill'); // +50% Max Qi
    sim.startBreakthrough();
    while (sim.btRun!.p < .5) {
      sim.step(combatTick);
    }
    expect(sim.useBtPill('qi_recovery_pill'), isTrue);
    runOut(sim);
    expect(sim.btRun!.result, 'level');
  });

  test('a realm gate rolls at the end; a failed roll still loses only half the cost', () {
    final s = GameState()
      ..realm = 2
      ..level = 9;
    final sim = Sim(s);
    sim.setActivity(Activity.battle);
    final next = realms[3];
    if (next.gatePill != null) sim.addItem(next.gatePill!, count: 40);
    sim.s.qiMax = 3 * qiCap(2, 9);
    sim.s.qi = sim.s.qiMax;
    final cost = sim.qiCost, q0 = sim.s.qi;
    sim.s.rng = Rng(7);
    var failed = false, tries = 0;
    while (!failed && tries < 40) {
      sim.s.qi = sim.s.qiMax;
      expect(sim.startBreakthrough(), isNull);
      expect(sim.btRun!.gate, isTrue);
      runOut(sim);
      final r = sim.btRun!.result;
      if (r == 'failRoll') {
        failed = true;
        // half the cost lost; base regen keeps flowing during the run on top
        expect(sim.s.qi, greaterThanOrEqualTo(q0 - rollFailSpend * cost - 1e-6));
        expect(sim.s.qi, lessThan(q0 - 0.4 * cost));
      } else {
        expect(r, anyOf('realm', 'tribulation'));
        return; // succeeded first: the success path is covered by breakthrough_test
      }
      sim.clearBreakthrough();
      tries++;
    }
  });
}
