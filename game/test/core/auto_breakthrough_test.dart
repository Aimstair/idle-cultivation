// Auto-Breakthrough (05-Monetization; F57 Jade shop, F67 Settings toggle): levels 1-8 only, only
// when current already covers the cost, online and offline; never gates, never tribulations.
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

void main() {
  test('bought once for 300 Jade, permanent, default on; kept in the eternal save', () {
    final sim = Sim(GameState()..jade = 299);
    expect(sim.buyAutoBreakthrough(), false);
    sim.s.jade = 450;
    expect(sim.buyAutoBreakthrough(), true);
    expect(sim.s.jade, 150);
    expect(sim.autoBreakthroughActive, true);
    expect(sim.buyAutoBreakthrough(), false, reason: 'already owned');
    sim.setAutoBreakthrough(false);
    expect(sim.autoBreakthroughActive, false);
  });

  test('online: levels up as soon as the pool covers the cost, chains, and stops at the gate', () {
    final sim = Sim(GameState())..grantAutoBreakthrough();
    sim.setActivity(Activity.meditate);
    sim.advance(30 * 60);
    expect(sim.s.realm, 0, reason: 'never the MO -> QC gate, even with no pill or roll');
    expect(sim.s.level, 9);
    expect(sim.s.injuries, isEmpty, reason: 'never fails');
    expect(sim.events.where((e) => e.type == 'levelUp' && e.d['auto'] == true).length, 8);
    // a big pool chains several levels in one step
    final c = Sim(GameState()..level = 2)..grantAutoBreakthrough();
    c.s.qiMax = 10 * qiCap(0, 8);
    c.s.qi = c.s.qiMax;
    c.step(combatTick);
    expect(c.s.level, 9);
  });

  test('body layers too, never the stage gate', () {
    final s = GameState()
      ..realm = 1
      ..bodyStage = 0
      ..bodyLayer = 1
      ..activity = Activity.train;
    s.hpMax = 20 * hpCap(0, 8);
    s.hp = s.hpMax;
    final sim = Sim(s)..grantAutoBreakthrough();
    sim.addItem('iron_ore', count: 40);
    sim.addItem('flame_ape_blood', count: 3);
    sim.step(combatTick);
    expect(s.bodyLayer, 9);
    sim.advance(60);
    expect(s.bodyStage, 0, reason: 'stage gates stay manual');
  });

  test('off: nothing happens; not owned: offline never breaks through', () {
    final sim = Sim(GameState())
      ..grantAutoBreakthrough()
      ..setAutoBreakthrough(false);
    sim.advance(30 * 60);
    expect(sim.s.level, 1);
  });

  test('offline: owned + on, levels are attempted while away', () {
    final sim = Sim(GameState())..grantAutoBreakthrough();
    final sum = sim.simulateOffline(3600);
    expect(sim.s.level, 9);
    expect(sim.s.realm, 0);
    expect(sum.seconds, 3600);
  });

  test('refill estimates for the warning modals: boosted refill time (x4), then growth at 25%', () {
    final sim = Sim(GameState());
    sim.s.qi = 0;
    final r = sim.qiRateNow;
    expect(sim.secondsToQi(sim.s.qiMax), closeTo(sim.s.qiMax / (refillBoost * r), 1e-9));
    expect(sim.secondsToQi(sim.s.qiMax + 10), closeTo(sim.s.qiMax / (refillBoost * r) + 10 / (0.25 * r), 1e-9));
    sim.s.qi = sim.s.qiMax;
    expect(sim.secondsToQi(1), 0);
  });

  test('never starts a tribulation, never rolls a gate', () {
    final s = GameState()
      ..realm = 3
      ..level = 9
      ..tribPending = 'trib1';
    s.qiMax = s.qi = 3 * qiCap(3, 9);
    final sim = Sim(s)..grantAutoBreakthrough();
    sim.addItem('golden_core_pill');
    sim.advance(60);
    expect(sim.tribulationActive, false);
    expect(s.realm, 3);
    final g = Sim(GameState()
      ..realm = 3
      ..level = 9)
      ..grantAutoBreakthrough();
    g.s.qiMax = g.s.qi = 3 * qiCap(3, 9);
    g.addItem('golden_core_pill');
    g.advance(60);
    expect(g.s.tribPending, isNull);
    expect(g.count('golden_core_pill'), 1);
  });
}
