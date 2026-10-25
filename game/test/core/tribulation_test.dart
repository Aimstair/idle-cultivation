// Tribulation I · Three-Strike Lightning (content/01-Realms "Heavenly Tribulations", F21/F22).
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

/// FE 9 with Tribulation I pending, an Iron Bone 5 body (Copper Skin completed) and [hp] / [hpMax] (game units).
/// Literal HP below is written in the old units x [u] (Balance.unit, the x100 rescale of 2026-10-25).
const u = Balance.unit;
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
    final sim = pending(20000 * u);
    final d = tribulations['trib1']!;
    expect(d.strikes, 3);
    final dmg = sim.tribStrikeDamage(d, 0);
    expect(dmg, closeTo(d.strikePower * 0.95 * d.strikePower / (d.strikePower + sim.def), 1e-6));
    final p = sim.tribulationPreview()!;
    expect(p.strikeDamage.length, 3);
    expect(p.resistParts, {'Copper Skin': 0.05});
    // "Heaven asks": three strikes of ~43.5% of the recommended Max HP (one Healing Pill needed there)
    expect(p.totalDamage / d.recHp, inInclusiveRange(1.25, 1.36));
    // the recommended DEF is the intended body (Iron Bone 3) plus its robe: not a tiny number
    expect(p.recDef, closeTo(baseDef * 1.06 * 1.06 * 1.4 + d.recGearDef, 1e-6));
    expect(p.recDef, greaterThan(15 * u));
    // on the intended cultivator one strike takes strikeShare of recHp
    expect(sim.tribStrikeDamage(d, 0, defense: d.recDef), closeTo(d.strikeShare * d.recHp, 1e-6));
  });

  test('win: GC 1, Max Qi jumps, HP keeps the damage, first-clear rewards once', () {
    final sim = pending(16000 * u);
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
    expect(sim.s.hp, lessThan((16000 - 8000) * u), reason: 'damage taken stays after the fight');
    expect(sim.s.jade, jade0 + 50);
    expect(sim.count('thunder_essence'), 3);
    expect(sim.s.titles, contains('Thunder-Touched'));
    final up = sim.events.lastWhere((e) => e.type == 'realmUp');
    expect(up.d['trib'], 'trib1');
    expect(up.d['firstClear'], true);
    // a later life clears it again: no second reward
    final again = pending(16000 * u);
    again.s.tribCleared = List.of(sim.s.tribCleared);
    again.resolveTribulationNow();
    expect(again.s.realm, 4);
    expect(again.s.jade, 0);
    expect(again.count('thunder_essence'), 0);
  });

  test('loss: HP 0, Internal Injury, still pending, retry after 10 min (or at once via the ad)', () {
    final sim = pending(16000 * u, hp: 5000 * u);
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
    final none = pending(11000 * u);
    expect(none.tribulationPreview()!.survival, lessThan(0.40));
    final sim = pending(11000 * u);
    sim.addItem('healing_pill', count: 2);
    final p = sim.tribulationPreview()!;
    expect(p.healingPills, 2);
    expect(p.survival, greaterThan(0.90));
    expect(sim.resolveTribulationNow(), true);
    expect(sim.count('healing_pill'), 1);
    expect(sim.events.any((e) => e.type == 'tribHeal'), true);
  });

  test('a Lightning Ward Pill takes -20% and is used up by the fight', () {
    final sim = pending(30000 * u);
    final plain = sim.tribulationPreview()!.totalDamage;
    sim.addItem('lightning_ward_pill');
    final warded = sim.tribulationPreview()!;
    expect(warded.resist, closeTo(0.25, 1e-9));
    expect(warded.totalDamage, closeTo(plain * 0.75 / 0.95, 1e-6));
    sim.startTribulation();
    expect(sim.count('lightning_ward_pill'), 0);
  });

  test('Postpone & refill: Train to full, then Meditate to full; the fight never starts by itself', () {
    final sim = pending(16000 * u, hp: 4000 * u);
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
    expect(sim.s.hp, greaterThanOrEqualTo(sim.hpMaxEff - poolEps));
    expect(sim.s.qi, greaterThanOrEqualTo(sim.s.qiMax - poolEps));
    expect(sim.s.tribPending, 'trib1');
    expect(sim.tribulationActive, false);
    expect(sim.events.any((e) => e.type == 'refillDone'), true);
  });

  test('F21 balance: the typical GC-entry body faces a real but fair risk; pills help, Train fixes it', () {
    // the typical player of the playthrough bot at GC entry: Iron Bone 3, Max HP ~1.12x what Heaven asks
    // (F21: needed 36.0K, yours 40.4K, x100 in game units), DEF ~3K with a T2 robe, 3 Healing Pills (F21: "3 owned")
    final d = tribulations['trib1']!;
    Sim typical({required double hpShare, int pills = 3}) {
      final sim = pending(1.12 * d.recHp, hp: hpShare * 1.12 * d.recHp)
        ..s.bodyLayer = 3;
      if (pills > 0) sim.addItem('healing_pill', count: pills);
      return sim;
    }

    final after = typical(hpShare: 0.82).tribulationPreview()!; // F21: 33.1K / 40.4K "not full"
    expect(after.rating, TribRating.fair, reason: 'F21: 61% Fair from the current HP');
    expect(after.survival, inInclusiveRange(0.55, 0.75));
    expect(after.ratingAtFull, TribRating.good, reason: 'F21: "Train to full first and it becomes Good"');
    expect(after.survivalAtFull, inInclusiveRange(0.80, 0.95));
    // pills help but do not trivialise: without them the same body is Low, with 8 it is no better than with 3
    expect(typical(hpShare: 1, pills: 0).tribulationPreview()!.rating, TribRating.low);
    expect(typical(hpShare: 1, pills: 8).tribulationPreview()!.survival, closeTo(after.survivalAtFull, 0.03));
    // at exactly what Heaven asks, full HP and pills give a Fair-to-Low shot
    final rec = pending(d.recHp)..s.bodyLayer = 3;
    rec.addItem('healing_pill', count: 3);
    expect(rec.tribulationPreview()!.survival, inInclusiveRange(0.35, 0.65));
    // postponing to Train grows Max HP (no cap): +30% makes it Certain even without pills
    expect(typical(hpShare: 1, pills: 3).tribulationPreview(hp: null)!.survival, greaterThan(after.survival));
    final trained = pending(1.12 * 1.3 * d.recHp)..s.bodyLayer = 3;
    trained.addItem('healing_pill', count: 3);
    expect(trained.tribulationPreview()!.rating, TribRating.certain);
  });

  test('F21 balance: the estimate matches the real fight (win share over many fights)', () {
    final d = tribulations['trib1']!;
    var wins = 0;
    const n = 200;
    double? est;
    for (var k = 0; k < n; k++) {
      final sim = pending(1.12 * d.recHp, hp: 0.82 * 1.12 * d.recHp)
        ..s.bodyLayer = 3
        ..s.rng = Rng(1000 + k);
      sim.addItem('healing_pill', count: 3);
      est ??= sim.tribulationPreview()!.survival;
      if (sim.resolveTribulationNow()) wins++;
    }
    expect(wins / n, closeTo(est!, 0.10));
  });
}
