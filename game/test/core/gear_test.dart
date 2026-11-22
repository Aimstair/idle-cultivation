import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

Sim gcHero() {
  final s = GameState()
    ..realm = 4
    ..level = 4
    ..bodyStage = 1
    ..bodyLayer = 6;
  s.hpMax = hpCap(1, 6);
  s.hp = s.hpMax;
  return Sim(s)..clock = () => 1760000000000;
}

void main() {
  test('Gear rolls stay in the 05-Equipment ranges (main stat, tier, item level, affix counts)', () {
    final sim = gcHero();
    for (final d in items.values.where((d) => d.isGear)) {
      for (final r in Rarity.values) {
        for (var k = 0; k < 12; k++) {
          final ilvl = 1 + k % 4;
          final it = sim.makeGear(d.id, r, ilvl: ilvl);
          final t = d.tier, i = r.index;
          final scale = math.pow(2.5, t - 1) * (1 + 0.1 * (ilvl - 1));
          switch (d.kind) {
            case ItemKind.sword:
              final lo = swordDamage[i][0] + 0.05 * (t - 1), hi = swordDamage[i][1] + 0.05 * (t - 1);
              expect(it.stats['dmg']!, inInclusiveRange(lo - 1e-3, hi + 1e-3), reason: '${d.id} $r');
              if (d.swordType == 'saber') expect(it.stats['critDmg'], closeTo(0.20 + 0.05 * (t - 1), 1e-9));
            case ItemKind.robe:
              // HP, DEF and ATK in game units (x Balance.unit); SPD is not an amount
              // rolls round at the workbook grain: 1 unit for HP, 0.1 unit for DEF and ATK
              const u = Balance.unit;
              expect(it.stats['hp']!, inInclusiveRange(60 * u * scale * mainRoll[i][0] - u / 2, 60 * u * scale * mainRoll[i][1] + u / 2));
              expect(it.stats['hp']! % u, 0);
              expect(it.stats['def']!, closeTo(6 * u * scale, 0.05 * u + 1e-6));
            case ItemKind.bracers:
              expect(it.stats['atk']!, inInclusiveRange(5 * Balance.unit * scale * mainRoll[i][0] - 0.05 * Balance.unit, 5 * Balance.unit * scale * mainRoll[i][1] + 0.05 * Balance.unit));
              expect(it.stats['crit'], 0.01);
            case ItemKind.boots:
              // SPD: x2.5 a tier to T3, x1.2 a tier after (balance pass 2026-11-23, content/items.dart bootSpdTierScale)
              final ss = math.pow(2.5, math.min(t, 3) - 1) * math.pow(1.2, math.max(0, t - 3)) * (1 + 0.1 * (ilvl - 1));
              expect(it.stats['spd']!, inInclusiveRange(3 * ss * mainRoll[i][0] - 0.1, 3 * ss * mainRoll[i][1] + 0.1));
              expect(it.stats['dodge'], 0.01);
            default:
              // accessories: no main stat, 1-3 stats from the slot pool, no repeats
              final n = it.stats.length;
              expect(n, inInclusiveRange(accessoryStatCount[i][0], accessoryStatCount[i][1]), reason: '${d.id} $r');
              final pool = accessoryPools[d.kind]!;
              it.stats.forEach((key, v) {
                final st = pool.firstWhere((p) => p.id == key);
                final rg = accessoryRanges[st.kind]![i];
                if (st.kind == StatKind.mult) {
                  expect(v, inInclusiveRange(rg[0] + 0.03 * (t - 1) - 0.006, rg[1] + 0.03 * (t - 1) + 0.006), reason: '$key $r T$t');
                } else {
                  expect(v, inInclusiveRange(rg[0] * (1 + 0.05 * (t - 1)) - 6e-4, rg[1] * (1 + 0.05 * (t - 1)) + 6e-4), reason: '$key $r T$t');
                }
              });
              expect(it.affixes, isEmpty);
          }
          if (!d.isAccessory) {
            expect(it.affixes.length, math.min(5, affixCount[i] + (d.swordType == 'jian' ? 1 : 0)), reason: '${d.id} $r');
            it.affixes.forEach((key, v) {
              final a = affixById(key);
              final rg = a.range(t);
              final floor = rg[0] + (rg[1] - rg[0]) * affixRollFloor[i];
              expect(v, inInclusiveRange(floor - 0.6, rg[1] + 0.6), reason: key); // flat SPD rounds to a whole point
              if (a.id != 'spd') expect(v, inInclusiveRange(floor - 1e-3, rg[1] + 1e-3), reason: '$key $r T$t');
              if (a.robeOnly) expect(d.kind, ItemKind.robe);
            });
          }
        }
      }
    }
  });

  test('Equip: realm requirement by tier, Pendant slot at Qi Sea 1, stats feed the combat getters', () {
    final low = Sim(GameState()..level = 5);
    final t2 = low.addGear('spirit_steel_jian', Rarity.spirit)!;
    expect(low.equip(t2.uid), false, reason: 'T2 needs Foundation Establishment');
    expect(low.equipBlockReason(t2), contains('Foundation'));
    final pend = low.addGear('pendant_t1', Rarity.spirit)!;
    expect(low.equip(pend.uid), false, reason: 'Pendant opens at QS 1');
    low.s.realm = 2;
    expect(low.equip(pend.uid), true);

    final sim = gcHero();
    final atk0 = sim.atk, hp0 = sim.hpMaxEff, spd0 = sim.spd;
    final br = sim.addItem('bracers_t3', rarity: Rarity.earth, stats: {'atk': 40, 'crit': 0.01}, affixes: {'atkPct': 0.05})!;
    sim.equip(br.uid);
    expect(sim.atk, closeTo((atk0 / sim.masteryMult('atk') + 40) * 1.05 * sim.masteryMult('atk'), 1e-6));
    expect(sim.crit, closeTo(playerBaseCrit + 0.01, 1e-9));
    final robe = sim.addItem('robe_t3', rarity: Rarity.spirit, stats: {'hp': 500, 'def': 37.5}, affixes: {'hpPct': 0.04})!;
    sim.equip(robe.uid);
    expect(sim.hpMaxEff, closeTo((hp0 + 500) * 1.04, 1e-6));
    final gs = sim.addItem('thunder_hawk_greatsword', rarity: Rarity.earth, stats: {'dmg': 1.5})!;
    sim.equip(gs.uid);
    expect(sim.damageMult, closeTo(1.5 * 1.15, 1e-9), reason: 'Greatsword +15% damage');
    expect(sim.spd, closeTo(spd0 * 0.9, 1e-9), reason: 'Greatsword −10% SPD');
    final ring = sim.addItem('ring_t3', rarity: Rarity.earth, stats: {'temperMult': 1.31, 'healPct': 0.08})!;
    final t0 = sim.temperNow;
    sim.equip(ring.uid);
    expect(sim.temperNow, closeTo(t0 * 1.31, 1e-9));
    expect(sim.combatPower, greaterThan(0));
  });

  test('Compare (F32): stat-by-stat deltas with new and lost stats', () {
    final sim = gcHero();
    final cur = sim.addItem('ring_t3', rarity: Rarity.earth, stats: {'temperMult': 1.31, 'healPct': 0.08})!;
    sim.equip(cur.uid);
    final cand = sim.addItem('ring_t3', rarity: Rarity.earth, stats: {'temperMult': 1.29, 'hpPct': 0.09, 'dodgePct': 0.024})!;
    final rows = {for (final r in sim.compare(cand)) r.key: r};
    expect(rows['temperMult']!.delta, closeTo(-0.02, 1e-9));
    expect(rows['temperMult']!.status, 'down');
    expect(rows['hpPct']!.status, 'new');
    expect(rows['healPct']!.status, 'lost');
    expect(fmtStat('temperMult', 1.29), '×1.29');
    expect(fmtStat('dodgePct', 0.024), '+2.4%');
    expect(statLabel('temperMult'), '× Tempering rate');
    final d = sim.equipDelta(cand);
    expect(d['hp']!, greaterThan(0));
    expect(d['temper']!, lessThan(0));
    expect(sim.isEquipped(cur.uid), true, reason: 'equipDelta restores the slot');
  });

  test('Enhance (+1…+15): costs ×7 per tier, realm caps, failure refunds half the stones, pity +10%', () {
    final sim = gcHero();
    final jian = sim.addItem('iron_jian', rarity: Rarity.spirit, stats: {'dmg': 1.339})!;
    jian.enh = 6;
    var q = sim.enhanceQuote(jian.uid);
    // board F43: +6 -> +7 at 80% success with 5 Refining Stones; 3,200 stones at T1 (retuned 2026-10-22)
    expect(q.stones, 3200);
    expect(q.refining, 5);
    expect(q.chance, closeTo(0.8, 1e-9));
    expect(q.cap, 10);
    expect(sim.effStats(jian)['dmg'], closeTo(1 + 0.339 * 1.12, 1e-9));
    final t3 = sim.addItem('robe_t3', rarity: Rarity.earth, stats: {'hp': 600, 'def': 37.5})!;
    q = sim.enhanceQuote(t3.uid);
    expect(q.stones, 60 * 49);
    expect(q.refining, 3);
    t3.enh = 5;
    expect(sim.effStats(t3)['hp'], closeTo(600 * 1.20, 1e-9));
    // short on materials
    expect(sim.enhance(jian.uid), 'short');
    sim.s.stones = 100000;
    sim.addItem('refining_stone', count: 200);
    var fails = 0;
    while (jian.enh == 6) {
      final stones = sim.s.stones;
      final r = sim.enhance(jian.uid);
      if (r == 'fail') {
        fails++;
        expect(sim.s.stones, closeTo(stones - 1600, 1e-6), reason: 'half the stones come back');
        expect(jian.fails, fails);
        expect(sim.enhanceQuote(jian.uid).chance, closeTo(math.min(1, 0.8 + 0.1 * fails), 1e-9));
      }
    }
    expect(jian.enh, 7);
    expect(jian.fails, 0);
    expect(sim.enhanceTo(jian.uid, 15), greaterThan(0));
    expect(jian.enh, 10, reason: 'Golden Core caps at +10');
    expect(sim.enhanceQuote(jian.uid).blocked, isNotNull);
    final qs = Sim(GameState()..realm = 2);
    final it = qs.addGear('iron_jian', Rarity.mortal)!;
    expect(qs.enhanceQuote(it.uid).blocked, isNotNull, reason: 'the Forge opens at FE 1');
  });

  test('Enhancement Transfer: 20% of the original stone cost at the new tier', () {
    final sim = gcHero();
    final a = sim.addItem('iron_jian', rarity: Rarity.spirit, stats: {'dmg': 1.3})!..enh = 6;
    final b = sim.addItem('thunder_crystal_jian', rarity: Rarity.spirit, stats: {'dmg': 1.4})!;
    expect(sim.transferCost(a.uid, b.uid), closeTo(0.2 * (60 + 100 + 160 + 260 + 420 + 1600) * 49, 1e-6));
    sim.s.stones = 1e6;
    expect(sim.transferEnhance(a.uid, b.uid), true);
    expect(b.enh, 6);
    expect(a.enh, 0);
  });

  test('Salvage (F32: Earth Ring T3 = 4,900 stones + 3 Refining), locked and equipped items are kept', () {
    final sim = gcHero();
    final ring = sim.addItem('ring_t3', rarity: Rarity.earth, stats: {'temperMult': 1.29})!;
    final v = sim.salvageValue(ring);
    expect(v.stones, 4900);
    expect(v.refining, 3);
    expect(v.ore, 'spirit_crystal');
    final stones = sim.s.stones;
    expect(sim.salvage(ring.uid), true);
    expect(sim.s.stones - stones, 4900);
    expect(sim.count('refining_stone'), 3);
    expect(sim.count('spirit_crystal'), 1);
    expect(sim.s.manualSalvages, 1);
    final locked = sim.addGear('iron_jian', Rarity.mortal)!;
    sim.toggleLock(locked.uid);
    expect(sim.salvage(locked.uid), false);
    final worn = sim.addGear('iron_jian', Rarity.mortal)!;
    sim.equip(worn.uid);
    expect(sim.salvage(worn.uid), false);
    final enhanced = sim.addGear('iron_jian', Rarity.spirit)!..refSpent = 9;
    expect(sim.salvageValue(enhanced).refining, 1 + 4, reason: '50% of the Refining Stones spent come back');
  });

  test('Bag: 50 + 10 per realm (90 at Golden Core) + Jade slots; a full bag auto-salvages new gear', () {
    final sim = gcHero();
    expect(sim.bagCapacity, 90);
    sim.s.jade = 1000;
    expect(sim.nextBagBuyPrice, 100);
    expect(sim.buyBagSlots(), true);
    expect(sim.buyBagSlots(), true);
    expect(sim.buyBagSlots(), true);
    expect(sim.buyBagSlots(), false, reason: '3 purchases');
    expect(sim.s.jade, 400);
    expect(sim.bagCapacity, 120);
    sim.addItem('copper_ore', count: 999); // materials never take slots
    while (!sim.bagFull) {
      sim.addGear('iron_jian', Rarity.mortal);
    }
    expect(sim.bagUsed, 120);
    final stones = sim.s.stones;
    expect(sim.addGear('iron_jian', Rarity.spirit), isNull);
    expect(sim.bagUsed, 120);
    expect(sim.s.stones - stones, 30, reason: 'auto-salvaged, not lost');
    expect(sim.events.any((e) => e.type == 'autoSalvaged'), true);
  });

  test("Auto-salvage unlocks after 200 manual salvages (Hoarder's Regret) and follows its rule", () {
    final sim = gcHero();
    sim.setAutoSalvage(on: true);
    expect(sim.s.autoSalvage['on'], false, reason: 'locked');
    sim.s.manualSalvages = 199;
    sim.salvage(sim.addGear('iron_jian', Rarity.mortal)!.uid);
    expect(sim.autoSalvageUnlocked, true);
    sim.setAutoSalvage(on: true, maxRarity: Rarity.spirit.index, belowTier: true, keepBetter: false);
    final low = sim.makeGear('iron_jian', Rarity.spirit);
    expect(sim.autoSalvageMatches(low), true, reason: 'Spirit and below, T1 below GC');
    expect(sim.autoSalvageMatches(sim.makeGear('iron_jian', Rarity.earth)), false);
    expect(sim.autoSalvageMatches(sim.makeGear('thunder_crystal_jian', Rarity.mortal)), false, reason: 'current tier');
    final before = sim.bagUsed;
    expect(sim.addGear('iron_jian', Rarity.mortal, drop: true), isNull);
    expect(sim.bagUsed, before);
  });

  test('Pills: Healing restores 30% Max HP (less under Poison), Mending clears injuries, treasure map pays stones', () {
    final sim = gcHero();
    sim.addItem('healing_pill', count: 2);
    sim.s.hp = sim.hpMaxEff * 0.2;
    expect(sim.usePill('healing_pill'), true);
    expect(sim.s.hp, closeTo(sim.hpMaxEff * 0.5, 1e-6));
    sim.poison.add(5);
    sim.s.hp = sim.hpMaxEff * 0.2;
    sim.usePill('healing_pill');
    expect(sim.s.hp, closeTo(sim.hpMaxEff * (0.2 + 0.3 * 0.7), 1e-6));
    sim.s.injuries.add(Injury(InjuryType.internalInjury, 300));
    sim.addItem('mending_pill');
    expect(sim.usePill('mending_pill'), true);
    expect(sim.s.injuries, isEmpty);
    sim.addItem('bandit_treasure_map');
    final st = sim.s.stones;
    expect(sim.useItem('bandit_treasure_map'), true);
    expect(sim.s.stones - st, 250);
    // graded pills stack separately
    sim.addItem('foundation_pill', stats: {'grade': 2});
    sim.addItem('foundation_pill');
    expect(sim.s.bag.where((i) => i.defId == 'foundation_pill').length, 2);
    expect(sim.count('foundation_pill'), 2);
  });

  test('Techniques: slots (2 at FE, 3 at SF), duplicates give Comprehension, levels, fragments', () {
    final sim = gcHero();
    expect(sim.openArtSlots, 2);
    expect(sim.learnTechnique('vine_bind'), true);
    expect(sim.learnTechnique('flying_sword'), true);
    expect(sim.s.artSlots.take(2), ['vine_bind', 'flying_sword']);
    expect(sim.learnTechnique('vine_bind'), false);
    expect(sim.s.comprehension['vine_bind'], 10);
    sim.s.stones = 1000;
    expect(sim.levelUpTechnique('vine_bind'), true);
    expect(sim.techLevel('vine_bind'), 2);
    expect(sim.artPower(arts['vine_bind']!), closeTo(1.08, 1e-9));
    sim.addItem('manual_fragment', count: 7);
    sim.addItem('elders_manual_fragment');
    expect(sim.fragments, 10);
    final id = sim.combineFragments();
    expect(id, isNotNull);
    expect(sim.fragments, 0);
    expect(isTechnique(id!), true);
    sim.setArtMode(0, artModeOff);
    expect(sim.s.artModes[0], artModeOff);
    expect(sim.learnTechnique('azure_cloud'), true, reason: 'methods learn through the method list');
    expect(sim.s.knownMethods, contains('azure_cloud'));
  });
}
