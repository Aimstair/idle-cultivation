import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

import 'world_helpers.dart';

const day0 = 1760000000000; // a fixed wall clock

Sim d1Hero(double g, {int now = day0}) {
  final sim = Sim(refState(g))..clock = () => now;
  return sim;
}

DungeonResult runDungeon(Sim sim, int tier) {
  expect(sim.startDungeon('d1', tier), true);
  var t = 0.0;
  while (sim.inDungeon && t < 400) {
    sim.step(combatTick);
    t += combatTick;
    sim.events.clear();
  }
  expect(sim.inDungeon, false);
  return sim.lastDungeonResult!;
}

void main() {
  test('D1 Spirit Vein Cave: Tier I at FE 1 clears 10 waves + boss inside 3 min and pays its loot', () {
    final sim = d1Hero(27);
    expect(sim.dungeonUnlocked('d1'), true);
    expect(sim.dungeonTierOpen('d1', 0), true);
    expect(sim.dungeonTierOpen('d1', 1), false, reason: 'Tier II needs FE 3 and Tier I cleared');
    final r = runDungeon(sim, 0);
    // ignore: avoid_print
    print('D1 Tier I at FE 1: won ${r.won}, ${r.seconds.toStringAsFixed(0)} s, HP left ${(r.hpShare * 100).round()}%, stars ${r.stars}, '
        'waves ${r.waves}, stones ${r.stones.round()}, items ${r.items}');
    expect(r.won, true);
    expect(r.waves, dungeonWaves + 1);
    expect(r.seconds, lessThan(dungeonTimeLimit));
    expect(r.stars, inInclusiveRange(1, 3));
    expect(r.firstClear, true);
    expect(r.jade, 20);
    final mm = sim.weeklyModifier.materials; // Elemental Surge: +20% materials
    expect(r.items['spirit_crystal'], inInclusiveRange(3, (6 * mm).ceil()));
    expect(r.items['refining_stone'], inInclusiveRange(3, 5));
    expect(r.stones, closeTo(450 * sim.weeklyModifier.stones, 1e-6));
    expect(sim.dungeonStars('d1')[0], r.stars);
    expect(sim.dungeonEntriesLeft('d1'), 2);
    expect(sim.s.hp, lessThan(sim.hpMaxEff), reason: 'pools stay depleted after the run');
  });

  test('D1 loss: the run ends at 0 HP with an Internal Injury and pays 50% of the waves cleared', () {
    final sim = d1Hero(27);
    expect(sim.startDungeon('d1', 0), true);
    var t = 0.0;
    while (sim.inDungeon && (sim.dungeonRun!.wave < 4) && t < 400) {
      sim.step(combatTick);
      t += combatTick;
    }
    final cleared = sim.dungeonRun!.cleared;
    sim.s.hp = -Balance.unit;
    while (sim.inDungeon && t < 500) {
      sim.step(combatTick);
      t += combatTick;
    }
    final r = sim.lastDungeonResult!;
    expect(r.won, false);
    expect(r.waves, cleared);
    expect(r.stars, 0);
    expect(r.stones, closeTo(450 * sim.weeklyModifier.stones * 0.5 * cleared / 11, 1e-6));
    expect(sim.s.injuries.where((i) => i.type == InjuryType.internalInjury).length, 1);
    expect(sim.dungeonStars('d1')[0], 0);
  });

  test('D1 entries: 3 a day, +1 by ad (2 a day across dungeons), +1 for 20 Jade (2 a day), daily reset', () {
    var now = day0;
    final sim = Sim(refState(27))..clock = () => now;
    sim.s.jade = 100;
    expect(sim.dungeonEntriesLeft('d1'), 3);
    expect(sim.grantAdEntry('d1'), true);
    expect(sim.grantAdEntry('d1'), true);
    expect(sim.grantAdEntry('d1'), false);
    expect(sim.buyDungeonEntry('d1'), true);
    expect(sim.buyDungeonEntry('d1'), true);
    expect(sim.buyDungeonEntry('d1'), false);
    expect(sim.s.jade, 60);
    expect(sim.dungeonEntriesLeft('d1'), 7);
    now += 86400000;
    expect(sim.dungeonEntriesLeft('d1'), 3, reason: "unused entries don't stack");
    expect(sim.grantAdEntry('d1'), true);
  });

  test('Sweep after a ★ clear: 100% rewards instantly, no first-clear bonus', () {
    final sim = d1Hero(27);
    expect(sim.sweepDungeon('d1'), isNull, reason: 'not cleared yet');
    runDungeon(sim, 0);
    final jade = sim.s.jade;
    final r = sim.sweepDungeon('d1')!;
    expect(r.sweep, true);
    expect(r.firstClear, false);
    expect(sim.s.jade, jade);
    expect(r.stones, closeTo(450 * sim.weeklyModifier.stones, 1e-6));
    expect(sim.dungeonEntriesLeft('d1'), 1);
  });

  test('Higher tiers: open 2 levels apart after the previous clear, pay ×1.6 … ×6', () {
    final sim = d1Hero(29);
    sim.s.dungeonStars['d1'] = [1, 0, 0, 0, 0];
    expect(sim.dungeonTierOpen('d1', 1), true);
    expect(sim.dungeonTierOpen('d1', 2), false);
    expect(sim.dungeonLootPreview('d1', 4)['mult'], 6.0);
    final r = runDungeon(sim, 1);
    // ignore: avoid_print
    print('D1 Tier II at FE 3: won ${r.won}, ${r.seconds.toStringAsFixed(0)} s, HP left ${(r.hpShare * 100).round()}%, stars ${r.stars}');
    expect(r.won, true);
    expect(r.stones, closeTo(450 * 1.6 * sim.weeklyModifier.stones, 1e-6));
    expect(r.jade, 30);
  });
}
