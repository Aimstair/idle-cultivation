// Body track for M1: Copper Skin -> Iron Bone -> Silver Marrow, exercises + mastery, baths, bloods,
// Internal Injury (content/02-Body, 07-Alchemy, boards F02/F05).
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

Sim body(int stage, int layer, {double hpShare = 1.0}) {
  final s = GameState()
    ..realm = 3
    ..level = 5
    ..bodyStage = stage
    ..bodyLayer = layer
    ..activity = Activity.train;
  s.hpMax = hpCap(stage, layer) * 1.2;
  s.hp = s.hpMax * hpShare;
  return Sim(s);
}

void main() {
  test('stages and BODY_BASE come from the workbook: 400 / 12,500 / 1,100,000 x the unit (100)', () {
    expect(bodyStages.map((b) => b.name), ['Copper Skin', 'Iron Bone', 'Silver Marrow', 'Jade Flesh', 'Golden Body']);
    expect(Balance.unit, 100);
    expect(bodyStages.map((b) => b.base), [400e2, 12500e2, 1100000e2, 29000000e2, 290000000e2]);
    expect(temperRate(2, 1), 16 * Balance.unit, reason: 'x4 per stage');
  });

  test('Mortal Body before QC 1; QC 1 starts Copper Skin 1', () {
    final sim = Sim(GameState());
    expect(sim.bodyStatus, BtStatus.locked);
    expect(sim.attemptBody(), 'blocked');
    sim.s.level = 9;
    sim.s.qiMax = sim.s.qi = qiCap(0, 9);
    expect(sim.attemptQi(), 'realm');
    expect(sim.s.bodyStage, 0);
    expect(sim.s.bodyLayer, 1);
  });

  test('Copper Skin 9 -> Iron Bone: Iron Ore x40 + Flame Ape Blood x3, no roll; DEF x1.4; Max HP jumps', () {
    final sim = body(0, 9);
    expect(sim.bodyStatus, BtStatus.needPill);
    expect(sim.bodyGateMissing, {'iron_ore': 40, 'flame_ape_blood': 3});
    sim.addItem('iron_ore', count: 40);
    sim.addItem('flame_ape_blood', count: 3);
    expect(sim.bodyStatus, BtStatus.ready);
    final def9 = sim.def;
    expect(sim.attemptBody(), 'stage');
    expect(sim.s.bodyStage, 1);
    expect(sim.count('iron_ore'), 0);
    expect(sim.def, closeTo(def9 / 1.06 / 1.06 / 1.06 / 1.06 / 1.06 / 1.06 / 1.06 / 1.06 * 1.4, 1e-9));
    expect(sim.s.hpMax, closeTo(hpStartMax(1), 1e-6), reason: 'Max HP jumps to the new stage base');
    expect(sim.events.any((e) => e.type == 'bodyStageUp'), true);
  });

  test('Iron Bone 9 -> Silver Marrow (F05): Spirit Crystal x20, Thunder Hawk Blood x3, Marrow Pill', () {
    final sim = body(1, 9);
    expect(sim.bodyGateMaterials, {'spirit_crystal': 20, 'thunder_hawk_blood': 3, 'marrow_pill': 1});
    sim.addItem('spirit_crystal', count: 20);
    sim.addItem('thunder_hawk_blood', count: 2);
    sim.addItem('marrow_pill');
    expect(sim.bodyGateMissing, {'thunder_hawk_blood': 1});
    sim.addItem('thunder_hawk_blood');
    expect(sim.attemptBody(), 'stage');
    expect(sim.s.bodyStage, 2);
    expect(sim.nextBodyStage, isNull);
  });

  test('Golden Body 9 is the v1.0 ceiling (Silver Marrow 9 -> Jade Flesh needs its gate materials)', () {
    expect(body(2, 9).bodyStatus, BtStatus.needPill);
    final sim = body(4, 9);
    expect(sim.bodyStatus, BtStatus.nextMilestone);
    expect(sim.bodyBlockedReason, bodyBeyondCeilingText);
    expect(sim.attemptBody(), 'blocked');
  });

  test('not enough HP: HP drops to 1, +1 Internal Injury (x0.8 Tempering, -5% DEF), materials kept', () {
    final sim = body(0, 9, hpShare: 0.3);
    sim.addItem('iron_ore', count: 40);
    sim.addItem('flame_ape_blood', count: 3);
    final t0 = sim.temperNow, d0 = sim.def;
    expect(sim.attemptBody(), 'failPool');
    expect(sim.s.hp, hpLeftOnFail, reason: '1 HP in workbook units (x the unit)');
    expect(sim.count('iron_ore'), 40);
    expect(sim.temperNow, closeTo(t0 * 0.8, 1e-9));
    expect(sim.def, closeTo(d0 * 0.95, 1e-9));
  });

  test('layers chain while current HP covers each cost', () {
    final sim = body(0, 1);
    sim.s.hpMax = 6 * hpCap(0, 4);
    sim.s.hp = sim.s.hpMax;
    var n = 0;
    while (sim.bodyStatus == BtStatus.ready && sim.s.bodyLayer < 9) {
      expect(sim.attemptBody(), 'level');
      n++;
    }
    expect(n, greaterThan(3));
  });

  test('exercises: Stone Lifting and Waterfall Endurance from the start, Iron Sand Palm x1.1 from Copper Skin', () {
    final mortal = Sim(GameState());
    expect(mortal.availableExercises.map((e) => e.id), ['stone_lifting', 'waterfall_endurance']);
    expect(mortal.setExercise('iron_sand_palm'), false);
    final sim = body(0, 3);
    final t = sim.temperNow;
    expect(sim.setExercise('iron_sand_palm'), true);
    expect(sim.temperNow, closeTo(t * 1.1, 1e-9));
  });

  test('mastery: 1 XP/s while Training, x1.5 at the focus ground, x2 in a Purple Cloud Bath; +1% per level', () {
    final sim = body(0, 3);
    sim.s.activity = Activity.train;
    sim.advance(60);
    expect(sim.masteryLevel('stone_lifting'), 1, reason: '50 XP to level 1');
    expect(sim.s.masteryXp['stone_lifting'], closeTo(10, 0.2));
    expect(sim.masteryMult('def'), closeTo(1.01, 1e-9));
    // Pass Fort Drill Yard: Stone Lifting focus (needs Bandit Chief Zhao and QC 7)
    sim.s.unlockedGrounds.add('pass_fort_drill_yard');
    sim.selectGround('pass_fort_drill_yard');
    expect(sim.masteryXpRate, closeTo(1.5, 1e-9));
    sim.s.bodyStage = 2;
    sim.addItem('purple_cloud_bath');
    expect(sim.useBath('purple_cloud_bath'), true);
    expect(sim.masteryXpRate, closeTo(3.0, 1e-9));
    // meditating earns no mastery
    sim.setActivity(Activity.meditate);
    final xp = sim.s.masteryXp['stone_lifting']!;
    sim.advance(30);
    expect(sim.s.masteryXp['stone_lifting'], xp);
    // Waterfall Endurance mastery raises Max HP (the pool), not the layer cost
    final hp0 = sim.hpMaxEff, cost0 = sim.bodyCost;
    sim.s.mastery['waterfall_endurance'] = 10;
    expect(sim.hpMaxEff, closeTo(hp0 * 1.10, 1e-6));
    expect(sim.bodyCost, cost0);
  });

  test('baths: x3 Tempering only while Training, the timer runs anyway, one at a time', () {
    final sim = body(0, 3);
    expect(sim.useBath('medicinal_bath'), false, reason: 'none owned');
    sim.addItem('medicinal_bath', count: 2);
    expect(sim.bathUnlocked('purple_cloud_bath'), false, reason: 'Purple Cloud needs Silver Marrow');
    final t = sim.temperNow;
    expect(sim.useBath('medicinal_bath'), true);
    expect(sim.temperNow, closeTo(3 * t, 1e-9));
    expect(sim.s.bathLeft, 1800);
    sim.setActivity(Activity.meditate);
    expect(sim.temperNow, closeTo(t, 1e-9), reason: 'no boost outside Train');
    sim.advance(1000);
    expect(sim.s.bathLeft, closeTo(800, 0.2));
    sim.useBath('medicinal_bath'); // replaces the old one
    expect(sim.s.bathLeft, 1800);
    sim.advance(1800.5);
    expect(sim.s.bath, isNull);
    expect(sim.events.any((e) => e.type == 'bathEnded'), true);
  });

  test('beast blood: 20 min of Tempering at a matching tier (x tier ratio, max 60 min), heals first', () {
    final sim = body(1, 3, hpShare: 0.1); // Iron Bone = T2
    sim.addItem('flame_ape_blood');
    sim.addItem('thunder_hawk_blood');
    final rate = sim.temperNow;
    expect(sim.bloodBurstAmount('flame_ape_blood'), closeTo(rate * 20 * 60, 1e-6));
    expect(sim.bloodBurstAmount('thunder_hawk_blood'), closeTo(rate * 30 * 60, 1e-6), reason: 'T3 at T2: x1.5');
    final hp0 = sim.s.hp;
    final got = sim.consumeBlood('flame_ape_blood');
    expect(got, greaterThan(0));
    expect(sim.s.hp, greaterThan(hp0));
    expect(sim.count('flame_ape_blood'), 0);
    // a Copper Skin 9 cultivator is warned that Flame Ape Blood is a gate material
    final c = body(0, 9);
    c.addItem('flame_ape_blood', count: 3);
    expect(c.bloodNeededForGate('flame_ape_blood'), true);
  });
}
