// Worker slots, life-skill XP and Mining (content/08-Life-Skills, boards F40/F41).
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

Sim at(int realm, int level) => Sim(GameState()
  ..realm = realm
  ..level = level
  ..bestLadder = ladderPos(realm, level))
  ..clock = () => 1760000000000;

void main() {
  test('slots: 1, +1 at FE 1 (kept by the deepest realm), +1 with the Immortal Cave; F40 rows', () {
    expect(at(0, 1).workerSlots, 1);
    expect(at(2, 9).workerSlots, 1);
    final fe = at(3, 1);
    expect(fe.workerSlots, 2);
    fe.s.immortalCave = true;
    expect(fe.workerSlots, 3);
    // a new life at MO keeps the FE slot (12-Rebirth: worker slots are kept)
    final reborn = Sim(GameState()..bestLadder = ladderPos(4, 9));
    expect(reborn.workerSlots, 2);
    final rows = at(3, 1).workerViews;
    expect(rows.length, 4);
    expect(rows.where((r) => r.open).length, 2);
    expect(rows[2].lockReason, 'Reach Nascent Soul 1');
    expect(rows[3].lockReason, 'Reach Mahayana 1 or Immortal Cave');
  });

  test('skills unlock by the registry (Mining MO 1, Alchemy QC 5, Forging FE 1); XP curve 50 × 1.10^L', () {
    expect(at(0, 1).skillUnlocked('mining'), true);
    expect(at(1, 4).skillUnlocked('alchemy'), false);
    expect(at(1, 5).skillUnlocked('alchemy'), true);
    expect(at(2, 9).skillUnlocked('forging'), false);
    expect(at(3, 1).skillUnlocked('forging'), true);
    expect(at(4, 1).skillUnlocked('woodcutting'), false, reason: 'v1.0');
    expect(lifeXpToNext(42).round(), 2738, reason: 'F41: Lv 42 · 2,110 / 2,740 XP');
    // cumulative ~1,600 XP to Lv 15 (08-Life-Skills)
    var xp = 0.0;
    for (var l = 1; l < 15; l++) {
      xp += lifeXpToNext(l);
    }
    expect(xp, closeTo(1600, 100));
  });

  test('F41 readouts: Thunder Rock 30 s -> 27.6 s with the Iron Pickaxe, ≈143 / h and 9.8K XP / h at Mining 42', () {
    final sim = at(4, 4);
    sim.s.skillLv['mining'] = 42;
    sim.s.pickaxe = 1;
    final j = Job('mining', 'thunder_rock');
    expect(sim.jobActionSeconds(j), closeTo(27.6, 1e-9));
    final r = sim.jobRates(j);
    expect(r.perHour.round(), 143);
    expect((r.xpPerHour / 100).round() / 10, 9.8);
    expect(sim.jobRates(Job('mining', 'copper_vein')).perHour.round(), 430);
    expect(sim.jobRates(Job('mining', 'iron_vein')).perHour.round(), 287);
    expect(sim.jobRates(Job('mining', 'spirit_crystal_vein')).perHour.round(), 215);
    expect(sim.miningNodeState(miningNode('glacial_vein')), 'locked');
    expect(sim.miningNodeState(miningNode('starsilver_lode')), 'locked', reason: 'v1.0: Starsilver opens at Mining 60');
    expect(sim.jobBlockReason(Job('mining', 'glacial_vein')), 'Needs Mining 50');
  });

  test('mining runs on a worker: ore every action, XP and levels, rare focus −40% ore', () {
    final sim = at(0, 1);
    expect(sim.startMining(0, 'copper_vein'), true);
    sim.advance(100.05); // 10 actions
    expect(sim.count('copper_ore'), 10);
    expect(sim.skillLevel('mining'), 2, reason: '80 XP: past the 55 to Lv 2');
    expect(sim.events.any((e) => e.type == 'skillUp'), true);
    final rare = at(0, 1);
    rare.startMining(0, 'copper_vein', rare: true);
    rare.s.workers[0].job!.rare = true;
    rare.advance(1000.05); // 100 actions × 0.6
    expect(rare.count('copper_ore'), 60);
    expect(rare.sim3Out('mining')['copper_ore'], 60);
  });

  test('queue: up to 3 jobs; a target ends the job and the next one starts; idle when empty', () {
    final sim = at(0, 1);
    sim.setJob(0, Job('mining', 'copper_vein', target: 2));
    expect(sim.queueJob(0, Job('mining', 'copper_vein', target: 1)), true);
    expect(sim.queueJob(0, Job('mining', 'copper_vein', target: 1)), true);
    expect(sim.queueJob(0, Job('mining', 'copper_vein')), false, reason: 'queue 3/3');
    expect(sim.queueEtaSeconds(0), closeTo(40, 1e-6));
    sim.advance(25);
    expect(sim.s.workers[0].queue.length, 2);
    sim.advance(20);
    expect(sim.s.workers[0].idle, true);
    expect(sim.count('copper_ore'), 4);
    expect(sim.events.any((e) => e.type == 'workerIdle'), true);
    expect(sim.setJob(1, Job('mining', 'copper_vein')), false, reason: 'slot 2 opens at FE 1');
    expect(sim.setJob(0, Job('mining', 'iron_vein')), false, reason: 'Mining 15');
  });

  test('a speed-up does 30 minutes of work at once', () {
    final sim = at(0, 1)..startMining(0, 'copper_vein');
    expect(sim.advanceWorker(0, 1800), true);
    expect(sim.count('copper_ore'), greaterThanOrEqualTo(180));
    expect(sim.advanceWorker(1, 1800), false);
  });

  test('a bulk advance equals many small steps (offline replays exactly)', () {
    final a = at(0, 1)..startMining(0, 'copper_vein');
    final b = at(0, 1)..startMining(0, 'copper_vein');
    a.advanceWorker(0, 7200);
    for (var i = 0; i < 72000; i++) {
      b.advanceWorkerSilently(0.1);
    }
    expect(a.count('copper_ore'), b.count('copper_ore'));
    expect(a.s.stones, b.s.stones);
    expect(a.skillXpInto('mining'), closeTo(b.skillXpInto('mining'), 1e-6));
  });
}

extension on Sim {
  Map<String, double> sim3Out(String skill) => rt3.lifeOut[skill] ?? const {};
  void advanceWorkerSilently(double dt) => advanceWorker(0, dt);
}
