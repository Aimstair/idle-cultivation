// Tribulation I · Three-Strike Lightning (content/01-Realms "Heavenly Tribulations", F21/F22).
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

/// FE 9 with Tribulation I pending, an Iron Bone 5 body (Copper Skin completed) and [hp] / [hpMax].
Sim pending(double hpMax, {double? hp}) {
  final s = GameState()
    ..realm = 3
    ..level = 9
    ..bodyStage = 1
    ..bodyLayer = 5
    ..tribPending = 'trib1'
    ..activity = Activity.meditate;
  s.hpMax = hpMax;
  s.hp = hp ?? hpMax;
  s.qiMax = qiCap(3, 9);
  s.qi = 0.2 * s.qiMax;
  return Sim(s);
}

void main() {
  test('three strikes; damage = power x (1 - resist) x power/(power + DEF); Copper Skin gives -5%', () {
    final sim = pending(20000);
    final d = tribulations['trib1']!;
    expect(d.strikes, 3);
    final dmg = sim.tribStrikeDamage(d, 0);
    expect(dmg, closeTo(d.strikePower * 0.95 * d.strikePower / (d.strikePower + sim.def), 1e-6));
    final p = sim.tribulationPreview()!;
    expect(p.strikeDamage.length, 3);
    expect(p.resistParts, {'Copper Skin': 0.05});
    // "Heaven asks": at the recommended Max HP from full HP the strikes take about 80% of it
    expect(p.totalDamage / d.recHp, inInclusiveRange(0.75, 0.85));
    expect(p.recDef, closeTo(sim.def, 1e-6), reason: 'the intended body is Iron Bone 5, which this cultivator has');
  });

  test('win: GC 1, Max Qi jumps, HP keeps the damage, first-clear rewards once', () {
    final sim = pending(16000);
    final jade0 = sim.s.jade, qiMax0 = sim.s.qiMax;
    expect(sim.tribulationPreview()!.rating, TribRating.certain);
    expect(sim.startTribulation(), true);
    expect(sim.tribulationActive, true);
    sim.setActivity(Activity.battle);
    expect(sim.s.activity, Activity.meditate, reason: 'the fight finishes first');
    var t = 0.0;
    while (sim.tribulationActive && t < 60) {
      sim.step(combatTick);
      t += combatTick;
    }
    expect(t, inInclusiveRange(tribIntroSeconds + 2 * tribStrikeSeconds - 0.2, tribIntroSeconds + 2 * tribStrikeSeconds + 0.2));
    expect(sim.events.where((e) => e.type == 'tribStrike').length, 3);
    expect(sim.s.realm, 4);
    expect(sim.s.level, 1);
    expect(sim.s.tribPending, isNull);
    expect(sim.s.qiMax, greaterThanOrEqualTo(qiStartMax(4)));
    expect(qiStartMax(4), greaterThan(qiMax0));
    expect(sim.s.hp, lessThan(16000 - 8000), reason: 'damage taken stays after the fight');
    expect(sim.s.jade, jade0 + 50);
    expect(sim.count('thunder_essence'), 3);
    expect(sim.s.titles, contains('Thunder-Touched'));
    final up = sim.events.lastWhere((e) => e.type == 'realmUp');
    expect(up.d['trib'], 'trib1');
    expect(up.d['firstClear'], true);
    // a later life clears it again: no second reward
    final again = pending(16000);
    again.s.tribCleared = List.of(sim.s.tribCleared);
    again.resolveTribulationNow();
    expect(again.s.realm, 4);
    expect(again.s.jade, 0);
    expect(again.count('thunder_essence'), 0);
  });

  test('loss: HP 0, Internal Injury, still pending, retry after 10 min (or at once via the ad)', () {
    final sim = pending(16000, hp: 5000);
    final p = sim.tribulationPreview()!;
    expect(p.rating, TribRating.low);
    expect(p.hpFull, false);
    expect(p.ratingAtFull, TribRating.certain, reason: '"Train to full first and it becomes Good"');
    expect(sim.resolveTribulationNow(skipCooldown: false), false);
    expect(sim.s.hp, 0);
    expect(sim.s.realm, 3);
    expect(sim.s.tribPending, 'trib1');
    expect(sim.stacks(InjuryType.internalInjury), 1);
    expect(sim.s.tribCooldown, tribRetrySeconds);
    expect(sim.events.any((e) => e.type == 'tribulationLost'), true);
    expect(sim.startTribulation(), false, reason: 'cooldown');
    sim.advance(tribRetrySeconds + 1);
    expect(sim.s.tribCooldown, 0);
    sim.s.hp = sim.hpMaxEff;
    expect(sim.resolveTribulationNow(skipCooldown: false), true);
  });

  test('Healing Pills auto-fire below the 40% threshold and can turn a loss into a win', () {
    final none = pending(9000);
    expect(none.tribulationPreview()!.survival, lessThan(0.05));
    final sim = pending(9000);
    sim.addItem('healing_pill', count: 2);
    final p = sim.tribulationPreview()!;
    expect(p.healingPills, 2);
    expect(p.survival, greaterThan(0.95));
    expect(sim.resolveTribulationNow(), true);
    expect(sim.count('healing_pill'), 1);
    expect(sim.events.any((e) => e.type == 'tribHeal'), true);
  });

  test('a Lightning Ward Pill takes -20% and is used up by the fight', () {
    final sim = pending(30000);
    final plain = sim.tribulationPreview()!.totalDamage;
    sim.addItem('lightning_ward_pill');
    final warded = sim.tribulationPreview()!;
    expect(warded.resist, closeTo(0.25, 1e-9));
    expect(warded.totalDamage, closeTo(plain * 0.75 / 0.95, 1e-6));
    sim.startTribulation();
    expect(sim.count('lightning_ward_pill'), 0);
  });

  test('Postpone & refill: Train to full, then Meditate to full; the fight never starts by itself', () {
    final sim = pending(16000, hp: 4000);
    sim.postponeTribulation();
    expect(sim.s.activity, Activity.train);
    expect(sim.s.refillPlan, 1);
    var t = 0.0;
    while (sim.s.refillPlan != 0 && t < 48 * 3600) {
      sim.step(1.0);
      t += 1;
    }
    expect(sim.s.refillPlan, 0);
    expect(sim.s.activity, Activity.meditate);
    expect(sim.s.hp, greaterThanOrEqualTo(sim.hpMaxEff - 1e-6));
    expect(sim.s.qi, greaterThanOrEqualTo(sim.s.qiMax - 1e-6));
    expect(sim.s.tribPending, 'trib1');
    expect(sim.tribulationActive, false);
    expect(sim.events.any((e) => e.type == 'refillDone'), true);
  });
}
