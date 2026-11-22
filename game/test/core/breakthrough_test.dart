// Qi breakthroughs for M1: chained levels, gate pills, the roll with Insight pity and chance pills,
// the FE -> GC tribulation hand-off and the GC 9 ceiling (content/01-Realms, F03-F08, VESSEL-V2).
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

/// A cultivator at the peak of [realm] with a pool that holds the gate cost.
Sim atPeak(int realm, {double qiShare = 1.0}) {
  final s = GameState()
    ..realm = realm
    ..level = 9
    ..bodyStage = 0;
  s.qiMax = qiCap(realm, 9) * 1.5;
  s.qi = qiCap(realm, 9) * qiShare;
  return Sim(s);
}

void main() {
  test('chain: a big pool pays MO 1 -> 9 in a row; the tutorial gate needs Qi only (no pill, no roll)', () {
    final sim = Sim(GameState());
    // the pool is written in MO 1's ramped unit (content/realms.dart qiRamp): it reads 20 x cap(MO 9) by MO 9
    sim.s.qiMax = 20 * qiCap(0, 9) * qiRamp(0, 1);
    sim.s.qi = sim.s.qiMax;
    final results = <String>[];
    while (sim.qiStatus == BtStatus.ready && sim.s.realm == 0) {
      results.add(sim.attemptQi());
    }
    expect(results.take(8), everyElement('level'));
    expect(results.last, 'realm');
    expect(sim.s.realm, 1);
    expect(sim.gateChance, isNull, reason: 'QC 1 is no gate');
    expect(sim.s.qiMax, closeTo(20 * qiCap(0, 9), 1e-6), reason: 'Max only moves into the unit of each level; spending lowers current only');
    expect(sim.events.where((e) => e.type == 'levelUp').length, 8);
  });

  test('FE gate: Foundation Pill required, base 80%; QS 9 gate roll exists, QC 9 has none', () {
    expect(atPeak(1).gateChance, isNull);
    final sim = atPeak(2);
    expect(sim.qiStatus, BtStatus.needPill);
    expect(sim.attemptQi(), 'blocked');
    sim.addItem('foundation_pill');
    expect(sim.qiStatus, BtStatus.ready);
    expect(sim.gateChance, closeTo(0.80 + 0.0, 1e-9), reason: 'Copper Skin is not completed yet: no body bonus');
  });

  test('roll breakdown: base + pill grade + 2 chance pills + Insight + body + ad, capped at 100%', () {
    final sim = atPeak(3);
    sim.s.bodyStage = 1; // Copper Skin completed: +2%
    sim.s.insight = 1;
    sim.addItem('golden_core_pill', stats: {'grade': 2}); // High: +10%
    sim.addItem('clear_mind_pill', count: 2);
    sim.setChancePill(0, 'clear_mind_pill');
    sim.setChancePill(1, 'clear_mind_pill');
    final parts = sim.gateChanceBreakdown();
    expect(parts.map((p) => p.kind), ['base', 'gatePill', 'chancePill', 'chancePill', 'insight', 'body']);
    expect(sim.gateChance, closeTo(0.65 + 0.10 + 0.10 + 0.05 + 0.02, 1e-9));
    expect(sim.gateChanceWith(ad: true), closeTo(1.0, 1e-9), reason: '0.92 + 0.10 is capped at 100%');
    // one Clear Mind owned -> only one slot counts
    sim.removeItem('clear_mind_pill', 1);
    expect(sim.chancePillsInUse, ['clear_mind_pill']);
    expect(sim.setChancePill(0, 'foundation_pill'), false, reason: 'only chance pills fit the slots');
    expect(sim.setChancePill(2, 'insight_pill'), false, reason: 'two slots');
  });

  test('failed roll (F08): half the cost lost, chance pills spent, gate pill kept, +1 Insight, no injury', () {
    var fails = 0;
    for (var seed = 1; seed < 200 && fails == 0; seed++) {
      final sim = atPeak(2);
      sim.s.rng = Rng(seed * 2654435761); // spread the seeds: tiny xorshift seeds start with tiny rolls
      sim.addItem('foundation_pill');
      sim.addItem('heart_calming_pill', count: 1);
      sim.setChancePill(0, 'heart_calming_pill');
      final cost = sim.qiCost, q0 = sim.s.qi;
      expect(sim.gateChance, closeTo(0.90, 1e-9));
      final r = sim.attemptQi();
      if (r != 'failRoll') {
        expect(r, 'realm');
        expect(sim.count('foundation_pill'), 0);
        expect(sim.count('heart_calming_pill'), 0, reason: 'spent on success too');
        continue;
      }
      fails++;
      expect(sim.s.qi, closeTo(q0 - 0.5 * cost, 1e-6));
      expect(sim.count('foundation_pill'), 1);
      expect(sim.count('heart_calming_pill'), 0);
      expect(sim.s.insight, 1);
      expect(sim.s.injuries, isEmpty);
      expect(sim.s.realm, 2);
      final ev = sim.events.lastWhere((e) => e.type == 'btFail');
      expect(ev.d['kind'], 'roll');
      expect(ev.d['lost'], closeTo(0.5 * cost, 1e-6));
      expect(sim.gateChance, closeTo(0.85, 1e-9), reason: 'next roll: base + 1 Insight (the chance pill is gone)');
    }
    expect(fails, 1, reason: 'some seed fails a 90% roll');
  });

  test('pool check failure (F07): Qi to 0, +1 Qi Deviation, gate and chance pills kept', () {
    final sim = atPeak(3, qiShare: 0.5);
    sim.addItem('golden_core_pill');
    sim.addItem('insight_pill');
    sim.setChancePill(0, 'insight_pill');
    expect(sim.qiStatus, BtStatus.short);
    expect(sim.attemptQi(), 'failPool');
    expect(sim.s.qi, 0);
    expect(sim.stacks(InjuryType.qiDeviation), 1);
    expect(sim.count('golden_core_pill'), 1);
    expect(sim.count('insight_pill'), 1);
  });

  test('FE 9 -> GC: a successful roll leaves the realm pending (Tribulation I); Insight spent', () {
    final sim = atPeak(3);
    sim.addItem('golden_core_pill');
    sim.s.insight = 10; // makes the roll certain
    final max0 = sim.s.qiMax, q0 = sim.s.qi, cost = sim.qiCost;
    expect(sim.attemptQi(), 'tribulation');
    expect(sim.s.realm, 3, reason: 'still FE 9 until the tribulation is cleared');
    expect(sim.s.level, 9);
    expect(sim.s.tribPending, 'trib1');
    expect(sim.qiStatus, BtStatus.tribulation);
    expect(sim.attemptQi(), 'blocked');
    expect(sim.count('golden_core_pill'), 0);
    expect(sim.s.qi, closeTo(q0 - cost, 1e-6));
    expect(sim.s.qiMax, max0);
    expect(sim.s.insight, 0);
    expect(sim.events.any((e) => e.type == 'tribulationPending'), true);
    // pools still refill and Max keeps growing while pending
    sim.setActivity(Activity.meditate);
    sim.advance(3 * 3600);
    expect(sim.s.qiMax, greaterThan(max0));
  });

  test('VB 9 is the v1.0 ceiling: "Mahayana opens in a coming update"; GC 9 now leads on to Nascent Soul', () {
    final sim = atPeak(7);
    expect(sim.qiStatus, BtStatus.nextMilestone);
    expect(sim.qiBlockedReason, 'Mahayana opens in a coming update');
    expect(sim.attemptQi(), 'blocked');
    expect(sim.gateRealm?.name, 'Mahayana');
    expect(sim.nextRealm, isNull);
    final gc = atPeak(4)..addItem('nascent_pill');
    expect(gc.qiBlockedReason, isNull, reason: 'the M1 limit at GC 9 is gone');
    expect(gc.nextRealm?.name, 'Nascent Soul');
    expect(atPeak(3).qiBlockedReason, isNull, reason: 'the M0 limit at FE is gone');
  });

  test('GC levels use the workbook constants: cost = 0.8 x 0.76 x BASE x 1.15^(L-1)', () {
    final sim = Sim(GameState()
      ..realm = 4
      ..level = 1);
    // 243,200 x the unit (03-Economy pacing table, x100 since 2026-10-25)
    expect(sim.qiCost, closeTo(0.8 * 0.76 * 400000 * Balance.unit, 1e-3));
    expect(qiCap(4, 9), closeTo(1.6 * 0.76 * 400000 * Balance.unit * 1.15 * 1.15 * 1.15 * 1.15 * 1.15 * 1.15 * 1.15, 1));
    expect(qiRate(4, 1), 25 * Balance.unit);
  });
}
