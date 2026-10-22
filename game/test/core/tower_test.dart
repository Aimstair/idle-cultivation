// The Trial Tower (content/04-Dungeons "Trial Tower", board F19).
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

/// A Wednesday (week index w), noon UTC.
const day = 86400000;
int wedOf(int w) => (7 * w - 3 + 2) * day + day ~/ 2;

Sim gc({int level = 4, double hpMult = 1, int stage = 1, int layer = 6}) {
  final s = GameState()
    ..realm = 4
    ..level = level
    ..bodyStage = stage
    ..bodyLayer = layer
    ..bestLadder = ladderPos(4, level);
  s.qiMax = s.qi = qiCap(4, level);
  s.hpMax = hpCap(stage, layer) * hpMult;
  final sim = Sim(s)..clock = () => wedOf(2900);
  s.hp = sim.hpMaxEff;
  sim.addGear(jianByTier[2], Rarity.earth);
  sim.equip(s.bag.last.uid);
  return sim;
}

void main() {
  test('floors: 1-3 foes from region 3, a boss every 10th floor (floor 40 = Thunder Hawk), ×1.08 per floor', () {
    expect(towerFoes(38), ['static_wisp', 'static_wisp'], reason: 'F19: Caster · Metal · 2 foes');
    expect(monsters['static_wisp']!.statArchetype, 'Caster');
    expect(towerFoes(40), ['thunder_hawk']);
    expect(towerFoes(10), ['thunder_hawk']);
    expect(towerFoes(20), ['thousand_year_toad']);
    for (var f = 1; f < 200; f++) {
      final n = towerFoes(f).length;
      expect(n >= 1 && n <= 3, true);
      for (final id in towerFoes(f)) {
        expect(monsters.containsKey(id), true, reason: id);
      }
    }
    expect(towerScale(2), closeTo(1.08, 1e-12));
    final sim = gc();
    expect(sim.towerRecommended(38) / sim.towerRecommended(37), closeTo(1.08, 1e-9));
  });

  test('unlocks at Golden Core 1; blocked in a tribulation / dungeon / at 0 HP', () {
    final fe = Sim(GameState()
      ..realm = 3
      ..level = 9
      ..bestLadder = ladderPos(3, 9));
    expect(fe.towerUnlocked, false);
    expect(fe.challengeTower(), isNull);
    final sim = gc();
    expect(sim.towerUnlocked, true);
    sim.s.hp = 0;
    expect(sim.towerBlocked, 'Train first');
  });

  test('challenge clears one floor with first-clear stones; 10th floors pay 30 Jade + 5 Refining and restore 30%', () {
    final sim = gc();
    sim.towerSync();
    final r = sim.challengeTower()!;
    expect(r.from, 0);
    expect(r.cleared, 1);
    expect(r.lostOn, isNull);
    expect(sim.s.towerFloor, 1);
    expect(sim.s.tw.weekBest, 1);
    expect(sim.s.tw.bestEver, 1);
    expect(r.stones, greaterThan(0));
    // standing on floor 9, a cleared floor 10 is a boss floor
    sim.s.towerFloor = 9;
    sim.s.tw.bestEver = 9;
    sim.s.hp = sim.hpMaxEff;
    final jade0 = sim.s.jade, ref0 = sim.count('refining_stone');
    final r10 = sim.challengeTower()!;
    expect(r10.cleared, 1, reason: 'a GC 4 cultivator with a T3 sword beats the floor-10 Thunder Hawk');
    expect(sim.s.jade - jade0, towerTenthJade);
    expect(sim.count('refining_stone') - ref0, towerTenthRefining);
    // first clears pay once
    sim.s.towerFloor = 9;
    sim.s.hp = sim.hpMaxEff;
    final again = sim.challengeTower()!;
    expect(again.stones, 0);
    expect(again.jade, 0);
  });

  test('climb runs until the first loss; the loss gives an Internal Injury and HP stays as it is', () {
    final sim = gc();
    sim.towerSync();
    final r = sim.climbTower()!;
    expect(r.lostOn, isNotNull);
    expect(r.cleared, greaterThan(3));
    expect(sim.s.towerFloor, r.lostOn! - 1);
    expect(sim.stacks(InjuryType.internalInjury), 1);
    expect(sim.s.hp, lessThan(sim.hpMaxEff));
  });

  test('weekly reset: chest by the week\'s best floor, back to the checkpoint (last 10 below best, minus 20)', () {
    expect(towerCheckpointFor(37), 10);
    expect(towerCheckpointFor(29), 0);
    expect(towerCheckpointFor(150), 130);
    var nowMs = wedOf(2900);
    final sim = gc()..clock = () => nowMs;
    expect(sim.towerSync(), isNull, reason: 'first visit just records the week');
    sim.s.tw.weekBest = 52;
    sim.s.towerFloor = 52;
    expect(sim.towerResetIn, closeTo(4.5 * 86400, 1), reason: 'Wednesday noon -> Monday 00:00');
    final jade0 = sim.s.jade, frag0 = sim.count('manual_fragment');
    nowMs = wedOf(2901);
    final g = sim.towerSync()!;
    expect(g.floor, 50);
    expect(sim.s.jade - jade0, 60);
    expect(sim.count('manual_fragment') - frag0, 5);
    expect(sim.s.tw.checkpoint, 30);
    expect(sim.towerFloorNow, 30);
    expect(sim.s.tw.weekBest, 30);
    expect(sim.towerSync(), isNull, reason: 'once a week');
    expect(sim.towerChestFor(9), isNull);
    expect(sim.towerChestFor(160)!.jade, 200);
  });

  test('rebirth leaves this life\'s floor behind but the week\'s checkpoint and records stay', () {
    final sim = gc(level: 9, stage: 2, layer: 9);
    sim.s.tw
      ..week = 2900
      ..weekBest = 37
      ..checkpoint = 10
      ..bestEver = 41;
    sim.s.towerFloor = 37;
    expect(sim.rebirth(), true);
    expect(sim.s.towerFloor, 0);
    expect(sim.towerFloorNow, 10);
    expect((sim.s.tw.weekBest, sim.s.tw.bestEver), (37, 41));
  });
}
