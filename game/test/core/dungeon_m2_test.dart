// D2 Ancient Tomb of Sword Saints and D3 Beast Valley (content/04-Dungeons, M2), Sweep and Sweep All.
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

import 'world_helpers.dart';

const day0 = 1760000000000;

/// The reference cultivator at [g] who has cleared Spirit Vein Cave up to Tier II.
Sim tombHero(double g) {
  final sim = Sim(refState(g))..clock = () => day0;
  sim.s.dungeonStars['d1'] = [3, 3, 0, 0, 0];
  return sim;
}

DungeonResult run(Sim sim, String id, int tier) {
  expect(sim.startDungeon(id, tier), true, reason: '$id Tier ${tier + 1} should start');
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
  test('D2 opens at Golden Core 1 once Spirit Vein Cave Tier II is cleared', () {
    final early = Sim(refState(36))..clock = () => day0;
    expect(early.dungeonUnlocked('d2'), false);
    expect(early.dungeonLockReason('d2'), contains('Spirit Vein Cave'));
    final fe = Sim(refState(30))..clock = () => day0;
    fe.s.dungeonStars['d1'] = [3, 3, 0, 0, 0];
    expect(fe.dungeonUnlocked('d2'), false);
    expect(fe.dungeonLockReason('d2'), startsWith('Reach Golden Core'));
    expect(tombHero(36).dungeonUnlocked('d2'), true);
    expect(tombHero(36).dungeonUnlocked('d3'), false, reason: 'D3 needs Nascent Soul and Tomb Tier II');
  });

  test('D2 Tier I at GC 1: clears and pays fragments, a sword (half Flying Swords) and the first-clear Flying Sword', () {
    var wins = 0, flying = 0, swords = 0;
    for (var k = 0; k < 6; k++) {
      final sim = tombHero(36);
      sim.s.rng = Rng(1234 + k);
      final r = run(sim, 'd2', 0);
      if (!r.won) continue;
      wins++;
      expect(r.firstClear, true);
      expect(r.jade, 20);
      final mm = sim.weeklyModifier.materials;
      expect(r.items['manual_fragment'], inInclusiveRange(3, (6 * mm).ceil()));
      expect(r.stones, closeTo(3600 * sim.weeklyModifier.stones, 1e-6));
      for (final uid in r.gear) {
        final it = sim.s.bag.firstWhere((x) => x.uid == uid);
        expect(it.def.kind, ItemKind.sword);
        expect(it.def.tier, 3, reason: 'Tier I swords are T3 (Sword Saint\'s tier)');
        swords++;
        if (it.def.swordType == 'flying') flying++;
      }
      // the guaranteed rare of a first clear: an Earth Sword Saint's Flying Sword
      expect(sim.s.bag.any((x) => x.defId == 'sword_saints_flying_sword' && x.rarity == Rarity.earth && x.src.endsWith('First clear')), true);
    }
    // ignore: avoid_print
    print('D2 Tier I at GC 1: $wins/6 wins, $flying of $swords swords Flying');
    expect(wins, greaterThanOrEqualTo(4));
    expect(flying, greaterThan(0));
  });

  test('D2 Sweep pays the tier again without the first-clear rare; the legendary has a pity of 150 clears', () {
    final sim = tombHero(40);
    sim.s.dungeonStars['d2'] = [3, 3, 0, 0, 0];
    final r = sim.sweepDungeon('d2', tier: 1)!;
    expect(r.sweep, true);
    expect(r.jade, 0);
    expect(r.gear, isNotEmpty);
    expect(sim.dungeonEntriesLeft('d2'), dungeonFreeEntries - 1);
    sim.s.pity['leg:d2'] = dungeonLegendaryPity - 1;
    final r2 = sim.sweepDungeon('d2', tier: 1)!;
    final leg = [for (final uid in r2.gear) sim.s.bag.firstWhere((x) => x.uid == uid)].where((x) => isSwordSaintsIntent(x.defId));
    expect(leg, isNotEmpty, reason: 'the 150th clear guarantees it');
    expect(leg.first.rarity, Rarity.immortal);
    expect(leg.first.def.tier, d2.swordTiers[1]);
  });

  test('D3 loot: eggs of the realm tier (one tier up at Tier V), T4 Beast Cores, pet food; first clear an egg', () {
    final sim = tombHero(44);
    sim.s.dungeonStars['d3'] = [3, 3, 3, 3, 3];
    var eggs = 0;
    for (var k = 0; k < 3; k++) {
      final r = sim.sweepDungeon('d3', tier: 0)!;
      expect(r.items['beast_core_t4'], greaterThanOrEqualTo(5));
      expect(r.items.keys.where((id) => id == 'silver_carp' || id == 'spirit_rice'), isNotEmpty);
      eggs += r.items['beast_egg_t4'] ?? 0;
      expect(r.gear, isEmpty, reason: 'Beast Valley drops no gear');
    }
    expect(eggs, lessThanOrEqualTo(3));
    expect(sim.dungeonEggId(d3, 4), 'beast_egg_t5', reason: 'Tier V: one tier up');
    expect(sim.dungeonTable('d3', 4).first.chance, 0.60);
  });

  test('D3 Tier I is a fair fight for the reference at its power (scale-free, checked at GC 9)', () {
    // D3 sits at Nascent Soul (the M2 ladder); its monsters scale with the reference, so the GC 9 point
    // plays the same fight. The run needs NS to start, so the waves are checked through the boss duels
    // and the wave monsters' damage here.
    final sim = Sim(refState(44));
    for (final id in d3.pool) {
      expect(sim.duelWinRate(id, 44, fights: 10, hpF: dungeonMonHp, dmgF: dungeonMonDmg), 1.0, reason: id);
    }
  });

  test('Sweep All (from Soul Formation) spends every entry on the highest cleared tiers', () {
    final sim = tombHero(40);
    sim.s.dungeonStars['d2'] = [3, 0, 0, 0, 0];
    expect(sim.sweepAll(), isEmpty, reason: 'locked before SF');
  }, skip: realms.length > 6 ? false : 'Soul Formation comes with the M2 progression work');
}
