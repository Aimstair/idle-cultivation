import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

/// Meditate with auto level-ups (what an attentive player does) until the target realm.
double meditateTo(Sim sim, int realm, {double maxSeconds = 4 * 3600}) {
  sim.setActivity(Activity.meditate);
  var t = 0.0;
  while (sim.s.realm < realm && t < maxSeconds) {
    sim.step(combatTick);
    t += combatTick;
    if (sim.qiStatus == BtStatus.ready) {
      final r = sim.attemptQi();
      if (r == 'failRoll') continue;
    }
  }
  return t;
}

void main() {
  test('Vessel v2: Max Qi grows only while the pool is full, at 25%, with no cap', () {
    final sim = Sim(GameState());
    sim.s.qi = 0;
    final max0 = sim.s.qiMax;
    sim.advance(2);
    expect(sim.s.qiMax, max0, reason: 'refilling, not growing');
    sim.advance(2000);
    expect(sim.s.qiMax, greaterThan(3 * qiCap(0, 1)), reason: 'no ceiling at the old cap');
    expect(sim.s.qi, closeTo(sim.s.qiMax, 1e-6));
    final m = sim.s.qiMax;
    sim.advance(10);
    expect(sim.s.qiMax - m, closeTo(growthEfficiency * sim.qiRateNow * 10, 1e-6));
  });

  test('Chained breakthroughs: a big pool pays several costs in a row', () {
    final sim = Sim(GameState());
    sim.s.qiMax = 10 * qiCap(0, 1);
    sim.s.qi = sim.s.qiMax;
    var levels = 0;
    while (sim.qiStatus == BtStatus.ready && sim.s.level < 9) {
      expect(sim.attemptQi(), 'level');
      levels++;
    }
    expect(levels, greaterThan(2));
    expect(sim.s.qiMax, 10 * qiCap(0, 1), reason: 'spending lowers current only');
    expect(sim.s.qi, lessThan(sim.qiCost));
  });

  test('Tap: one second of the rate, at most once per 0.1 s, never in battle', () {
    final sim = Sim(GameState());
    sim.s.qi = 0;
    final rate = sim.qiRateNow;
    expect(sim.tap(), closeTo(rate, 1e-9));
    expect(sim.s.qi, closeTo(rate, 1e-9));
    expect(sim.tap(), 0, reason: 'too soon');
    sim.advance(0.1);
    expect(sim.tap(), greaterThan(0));
    expect(sim.events.where((e) => e.type == 'tapGained').length, 2);
    sim.s.qi = sim.s.qiMax;
    sim.advance(0.1);
    final m = sim.s.qiMax;
    sim.tap();
    expect(sim.s.qiMax, closeTo(m + growthEfficiency * rate, 1e-9), reason: 'a full pool grows Max at 25%');
    sim.s.activity = Activity.battle;
    sim.advance(0.1);
    expect(sim.tap(), 0);
  });

  test('Battle and Train give only 10% base regen to Qi, and never grow Max Qi', () {
    final sim = Sim(GameState());
    sim.s.qi = 0;
    sim.s.activity = Activity.train;
    final max0 = sim.s.qiMax;
    sim.advance(1000);
    expect(sim.s.qiMax, max0);
    expect(sim.s.qi, closeTo(max0, 1e-6));
  });

  test('Level-up spends 80% of the cap; too little Qi gives Qi Deviation', () {
    final sim = Sim(GameState());
    sim.advance(120);
    expect(sim.qiStatus, BtStatus.ready);
    final cap = qiCap(0, 1);
    final q = sim.s.qi;
    expect(sim.attemptQi(), 'level');
    expect(sim.s.level, 2);
    expect(sim.s.qi, closeTo(q - 0.8 * cap, 1e-6));
    // force a short attempt
    sim.advance(400);
    sim.s.qi = 0.1;
    expect(sim.attemptQi(), 'failPool');
    expect(sim.s.qi, 0);
    expect(sim.stacks(InjuryType.qiDeviation), 1);
    final slowed = sim.qiRateNow;
    sim.s.injuries.clear();
    expect(slowed, closeTo(sim.qiRateNow * 0.8, 1e-9));
  });

  test('Pacing: QC within minutes, Foundation Establishment within the first hour of meditation (03-Economy)', () {
    final sim = Sim(GameState());
    final tQC = meditateTo(sim, 1);
    final tFE = tQC + meditateTo(sim, 3);
    // ignore: avoid_print
    print('meditation to QC: ${(tQC / 60).toStringAsFixed(1)} min, to FE: ${(tFE / 60).toStringAsFixed(1)} min');
    expect(tQC / 60, inInclusiveRange(3, 12));
    expect(tFE / 60, inInclusiveRange(25, 90));
    expect(sim.s.giftedFoundationPill, true);
    expect(sim.s.realm, 3);
    expect(sim.bodyUnlocked, true, reason: 'Body Cultivation unlocks at QC 1');
  });

  test('QS -> FE needs the Foundation Pill; a failed roll gives Insight and no injury', () {
    final s = GameState()
      ..realm = 2
      ..level = 9;
    s.qiMax = qiCap(2, 9);
    s.qi = s.qiMax;
    final sim = Sim(s);
    expect(sim.qiStatus, BtStatus.needPill);
    sim.addItem('foundation_pill');
    expect(sim.qiStatus, BtStatus.ready);
    var fails = 0;
    while (sim.s.realm == 2 && fails < 50) {
      sim.s.qi = sim.s.qiMax;
      final r = sim.attemptQi();
      if (r == 'failRoll') fails++;
    }
    expect(sim.s.realm, 3);
    expect(sim.count('foundation_pill'), 0, reason: 'pill consumed only on success');
    expect(sim.s.injuries, isEmpty);
  });

  test('Combat: an MO 5 cultivator wins zone 1 fights and retreats to train when HP is low', () {
    final s = GameState()
      ..level = 5
      ..activity = Activity.battle;
    final sim = Sim(s);
    var t = 0.0, sawRetreat = false;
    while (t < 600) {
      sim.step(combatTick);
      t += combatTick;
      if (sim.events.any((e) => e.type == 'retreat')) sawRetreat = true;
      sim.events.clear();
    }
    // ignore: avoid_print
    print('10 min at MO 5 in zone 1: ${s.kills} kills, stones ${s.stones.toStringAsFixed(1)}, zone wins ${s.zoneWins}');
    expect(s.kills, greaterThan(20));
    expect(sawRetreat, true);
    expect(s.injuries.where((i) => i.type == InjuryType.internalInjury), isEmpty, reason: 'zone 1 should be safe at MO 5');
  });

  test('Zone rule: 20 wins clear a zone and advance; zone 3 opens the boss', () {
    final s = GameState()
      ..realm = 1
      ..level = 9
      ..bodyStage = 0
      ..bodyLayer = 9;
    s.hpMax = hpCap(0, 9);
    s.hp = s.hpMax;
    s.activity = Activity.battle;
    final sim = Sim(s);
    var t = 0.0;
    while (!sim.bossUnlocked && t < 3 * 3600) {
      sim.step(combatTick);
      t += combatTick;
      sim.events.clear();
    }
    expect(sim.bossUnlocked, true);
    expect(s.zoneWins, [20, 20, 20]);
    expect(sim.challengeBoss(), true);
    while (!s.bossCleared && t < 6 * 3600) {
      sim.step(combatTick);
      t += combatTick;
      sim.events.clear();
      if (s.activity == Activity.battle && s.zone == 2 && sim.bossReady) sim.challengeBoss();
    }
    expect(s.bossCleared, true);
    expect(s.knownArts, contains('vine_bind'));
    expect(s.unlockedGrounds, contains('bamboo_hermitage'));
  });

  test('Death resets the current zone to 0/20; cleared zones stay cleared', () {
    final s = GameState()
      ..zone = 1
      ..zoneWins = [20, 6, 0]
      ..activity = Activity.battle;
    final sim = Sim(s);
    sim.advance(1); // spawn
    s.hp = -1; // a killing blow (regen this step can't lift it above 0)
    sim.advance(0.1);
    expect(s.zoneWins, [20, 0, 0]);
    expect(sim.events.any((e) => e.type == 'zoneReset'), true);
    // retreating at the retreat point keeps progress
    final s2 = GameState()
      ..zone = 1
      ..zoneWins = [20, 6, 0]
      ..activity = Activity.battle;
    final sim2 = Sim(s2);
    sim2.advance(1);
    s2.hp = s2.hpMax * 0.2;
    sim2.advance(0.1);
    expect(s2.activity, Activity.train);
    expect(s2.zoneWins, [20, 6, 0]);
  });

  test('Save round-trip keeps the state', () {
    final sim = Sim(GameState());
    sim.advance(300);
    sim.addGear('iron_jian', Rarity.spirit);
    sim.equip(sim.s.bag.last.uid);
    final json = jsonEncode(sim.s.toJson());
    final back = GameState.fromJson(jsonDecode(json));
    expect(back.qiMax, sim.s.qiMax);
    expect(back.level, sim.s.level);
    expect(back.bag.single.stats['dmg'], sim.s.bag.single.stats['dmg']);
    expect(back.equipped['sword'], sim.s.bag.single.uid);
    expect(back.rng.s, sim.s.rng.s);
  });

  test('Offline: capped at 8 h, grows while meditating, never breaks through', () {
    final sim = Sim(GameState());
    final level0 = sim.s.level;
    final sum = sim.simulateOffline(12 * 3600);
    expect(sum.capped, true);
    expect(sum.seconds, offlineCapSeconds);
    expect(sum.qiMaxGained, greaterThan(0));
    expect(sim.s.level, level0, reason: 'breakthroughs are never automatic');
  });
}
