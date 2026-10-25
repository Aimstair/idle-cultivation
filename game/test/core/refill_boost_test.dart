// Refill boost (2026-10-25, Balance.refillBoost, Inputs B60): every rate-driven refill (Meditate,
// Train, base regen) runs x4 while the pool is below Max, then drops back to 1x at full; growth past
// full stays at 25% of the plain rate, and taps / pills stay amount-based with no boost.
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

const _now = 1760000000000;

/// FE 3 with no Auto-Breakthrough, no workers, no injuries: rates stay constant while the pools move.
Sim _sim({Activity activity = Activity.meditate}) {
  final s = GameState()
    ..realm = 3
    ..level = 3
    ..bodyStage = 1
    ..bodyLayer = 2
    ..activity = activity;
  s.qiMax = qiCap(3, 3);
  s.qi = 0;
  s.hpMax = hpCap(1, 2);
  s.hp = 0;
  return Sim(s)..clock = () => _now;
}

/// Steps of [combatTick] until [done]; returns the seconds taken.
double _until(Sim sim, bool Function() done, {double limit = 48 * 3600}) {
  var t = 0.0;
  while (!done() && t < limit) {
    sim.step(combatTick);
    t += combatTick;
  }
  return t;
}

void main() {
  test('the boost is the workbook cell (x4)', () {
    expect(refillBoost, Balance.refillBoost);
    expect(refillBoost, 4.0);
  });

  test('Meditate: an empty Qi pool refills in 1/K of the time, then Max grows at 25% of the plain rate', () {
    final sim = _sim();
    final s = sim.s;
    final r = sim.qiRateNow, max0 = s.qiMax;
    final t = _until(sim, () => s.qi >= s.qiMax - poolEps);
    expect(t, closeTo(max0 / (refillBoost * r), combatTick + 1e-6), reason: 'deficit / (K x rate)');
    expect(s.qiMax, lessThanOrEqualTo(max0 + growthEfficiency * r * combatTick + 1e-6), reason: 'no growth while refilling');
    // back to 1x at full: 100 s of Meditate add exactly 25% of 100 s of the plain rate to Max
    final full = s.qiMax;
    for (var i = 0; i < 1000; i++) {
      sim.step(combatTick);
    }
    expect(s.qiMax - full, closeTo(growthEfficiency * r * 100, full * 1e-9));
    expect(s.qi, s.qiMax);
  });

  test('one step that fills the pool part-way: the boosted fill, then the rest of the step grows unboosted', () {
    final sim = _sim();
    final s = sim.s;
    final r = sim.qiRateNow;
    s.qi = s.qiMax - refillBoost * r * 0.03; // fills after 0.03 s of the 0.1 s step
    final max0 = s.qiMax;
    sim.step(combatTick);
    expect(s.qi, s.qiMax);
    expect(s.qiMax - max0, closeTo(growthEfficiency * r * (combatTick - 0.03), max0 * 1e-12));
  });

  test('Train: HP refills x4, grows at 25% at full; base regen of the other pool is boosted too', () {
    final sim = _sim(activity: Activity.train);
    final s = sim.s;
    final tr = sim.temperNow, qr = sim.qiRateNow, hpMax0 = sim.hpMaxEff;
    s.qi = s.qiMax * 0.5;
    sim.step(1.0);
    expect(s.hp, closeTo(refillBoost * tr, 1e-9));
    expect(s.qi, closeTo(s.qiMax * 0.5 + refillBoost * baseRegen * qr, 1e-6), reason: 'base regen x4 while below Max');
    final t = 1.0 + _until(sim, () => s.hp >= sim.hpMaxEff - poolEps);
    expect(t, closeTo(hpMax0 / (refillBoost * tr), combatTick + 1e-6));
    final hpMaxRaw = s.hpMax;
    sim.step(10);
    expect(s.hpMax - hpMaxRaw, closeTo(growthEfficiency * tr * 10, hpMaxRaw * 1e-9));
  });

  test('base regen never grows Max: a full pool outside its activity stays put', () {
    final sim = _sim(activity: Activity.train);
    final s = sim.s;
    s.qi = s.qiMax;
    final max0 = s.qiMax;
    sim.step(10);
    expect(s.qiMax, max0);
    expect(s.qi, max0);
  });

  test('taps are not boosted: one tap = one second of the plain rate, into an empty pool', () {
    final sim = _sim();
    final s = sim.s;
    final r = sim.qiRateNow;
    final got = sim.tap();
    expect(got, closeTo(r * tapSeconds, 1e-9));
    expect(s.qi, closeTo(r * tapSeconds, 1e-9));
  });

  test('refill estimates use the boost: secondsToQi / secondsToHp', () {
    final sim = _sim();
    final s = sim.s;
    final r = sim.qiRateNow;
    s.qi = s.qiMax * 0.25;
    expect(sim.secondsToQi(s.qiMax), closeTo(0.75 * s.qiMax / (refillBoost * r), 1e-9));
    expect(sim.secondsToQi(s.qiMax * 1.5), closeTo(0.75 * s.qiMax / (refillBoost * r) + 0.5 * s.qiMax / (growthEfficiency * r), 1e-9));
    final tr = sim.temperNow;
    s.hp = 0;
    expect(sim.secondsToHp(sim.hpMaxEff), closeTo(sim.hpMaxEff / (refillBoost * tr), 1e-9));
  });

  test('offline: the analytic run splits at "pool full" and matches the 100 ms replay and the closed form', () {
    for (final act in [Activity.meditate, Activity.train]) {
      Sim make() {
        final sim = _sim(activity: act);
        // the activity's pool from 20%, the other (base regen, x4 too) from 80%: both fill within the hour
        sim.s.qi = sim.s.qiMax * (act == Activity.meditate ? 0.2 : 0.8);
        sim.s.hp = sim.hpMaxEff * (act == Activity.train ? 0.2 : 0.8);
        return sim;
      }

      final a = make(), b = make(), c = make();
      final qr = c.qiRateNow, tr = c.temperNow;
      final qiDef = c.s.qiMax - c.s.qi, hpDef = c.hpMaxEff - c.s.hp;
      a.simulateOffline(3600);
      b.simulateOffline(3600, fine: true);
      // the replay counts its 100 ms steps in floating point and may run one step more: one tick of growth
      expect(a.s.qiMax, closeTo(b.s.qiMax, growthEfficiency * qr * combatTick * 1.01), reason: '${act.name} Max Qi');
      expect(a.s.hpMax, closeTo(b.s.hpMax, growthEfficiency * tr * combatTick * 1.01 + 1e-6), reason: '${act.name} Max HP');
      expect(a.s.qi, closeTo(a.s.qiMax, a.s.qiMax * 1e-9), reason: '${act.name}: Qi refilled');
      expect(a.s.hp, closeTo(a.hpMaxEff, a.hpMaxEff * 1e-9), reason: '${act.name}: HP refilled');
      if (act == Activity.meditate) {
        final grow = growthEfficiency * qr * (3600 - qiDef / (refillBoost * qr));
        expect(a.s.qiMax, closeTo(c.s.qiMax + grow, grow * 1e-6), reason: 'closed form: boosted fill, then 1x growth');
        expect(a.s.hpMax, c.s.hpMax, reason: 'base regen never grows Max HP');
      } else {
        final grow = growthEfficiency * tr * (3600 - hpDef / (refillBoost * tr));
        expect(a.s.hpMax, closeTo(c.s.hpMax + grow, grow * 1e-6), reason: 'closed form: boosted fill, then 1x growth');
        expect(a.s.qiMax, c.s.qiMax, reason: 'base regen never grows Max Qi');
      }
    }
  });
}
