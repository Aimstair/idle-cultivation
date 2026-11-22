// The Forge (08-Life-Skills "Forging", 05-Equipment; boards F43, F45, F46, F47).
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
  test('F45: Spirit Steel Jian = T2 · Forging 15 · 1 min · +60 XP · 15 ore, 6 wood, 5 cores, 2,100 stones; odds at Forging 28', () {
    final r = forgeRecipe('spirit_steel_jian')!;
    // 300 stones at T1, ×7 per tier (retuned 2026-10-22; the board's sample said 700)
    expect([r.tier, r.level, r.seconds, r.xp, r.stones], [2, 15, 60, 60, 2100]);
    expect(r.inputs, {'iron_ore': 15, 'ironwood': 6, 'beast_core_t2': 5});
    final sim = at(4, 4);
    sim.s.skillLv['forging'] = 28;
    final o = sim.forgeRarityOdds(r);
    expect([for (final x in o) (x * 1000).round() / 10], [37.0, 41.5, 17.6, 4.0]);
    // T3 weapons use Thunder Crystal; the Greatsword adds its boss material; the Robe any T1 signature drop
    expect(forgeRecipe('thunder_crystal_jian')!.inputs.containsKey('thunder_crystal'), true);
    expect(forgeRecipe('copper_greatsword')!.inputs['viper_fang'], 2);
    expect(forgeRecipe('hemp_robe')!.anyOf, containsAll(['viper_fang', 'viper_blood']));
    expect(forgeRecipe('talisman_t3')!.inputs['moon_pearl'], 1, reason: 'T3 accessories take the Moon Pearl (Fishing, v1.0)');
    expect(sim.forgeTab('tools').map((x) => x.id), contains('iron_pickaxe'));
  });

  test('crafting runs on a worker and makes rolled gear; a pickaxe raises the tool tier', () {
    final sim = at(3, 1);
    sim.s.stones = 10000;
    sim.addItem('copper_ore', count: 30);
    sim.addItem('spirit_wood', count: 10);
    sim.addItem('beast_core_t1', count: 10);
    expect(sim.startForging(0, 'iron_jian', count: 2), true);
    sim.advance(60.2);
    final made = sim.s.bag.where((i) => i.defId == 'iron_jian').toList();
    expect(made.length, 2);
    expect(made.first.src, 'Forged');
    expect(made.first.stats['dmg'], isNotNull);
    expect(sim.s.stones, 10000 - 600);
    expect(sim.count('copper_ore'), 10);
    expect(sim.skillXpInto('forging') + (sim.skillLevel('forging') - 1) * 1000, greaterThan(0));
    // the Iron Pickaxe needs Forging 15
    expect(sim.jobBlockReason(Job('forging', 'iron_pickaxe')), 'Needs Forging 15');
    sim.s.skillLv['forging'] = 15;
    expect(forgeRecipe('iron_pickaxe')!.stones, 10500, reason: 'tools: 1,500 at T1, ×7 per tier');
    sim.s.stones = 20000;
    sim.addItem('iron_ore', count: 20);
    sim.addItem('ironwood', count: 10);
    expect(sim.startForging(0, 'iron_pickaxe'), true);
    sim.advance(60.2);
    expect(sim.s.pickaxe, 1);
    expect(sim.forgeRecipeState(forgeRecipe('iron_pickaxe')!), 'owned');
    expect(sim.miningActionSeconds(miningNode('copper_vein')), closeTo(9.2, 1e-9));
  });

  test('missing materials stop the job; nothing is taken', () {
    final sim = at(3, 1);
    sim.s.stones = 50;
    expect(sim.forgeMissing(forgeRecipe('iron_jian')!), {'copper_ore': 10.0, 'spirit_wood': 4.0, 'beast_core_t1': 3.0, 'stones': 250.0});
    sim.startForging(0, 'iron_jian');
    sim.advance(1);
    expect(sim.s.workers[0].idle, true);
    expect(sim.s.stones, 50);
  });

  test('F43/F46: an enhance strike gives 10 × tier XP; Reforge I costs 1 Dao Pattern Stone + the +5 strike or half the last one (T3: 20,580)', () {
    final sim = at(4, 1);
    sim.s.stones = 100000;
    sim.addItem('refining_stone', count: 20);
    final sword = sim.addGear('iron_jian', Rarity.spirit)!;
    expect(sim.forgeEnhance(sword.uid), 'success');
    expect(sim.skillXpInto('forging'), 10);
    final robe = sim.addGear('robe_t3', Rarity.earth)!;
    final key = robe.affixes.keys.first;
    final q = sim.reforgeQuote(robe.uid, key);
    expect(q.stones, 420 * 49);
    robe.enh = 10;
    expect(sim.reforgeQuote(robe.uid, key).stones, 0.5 * 25600 * 49, reason: 'half the +10 strike');
    robe.enh = 0;
    expect(q.xp, 150);
    expect(q.blocked, 'Needs a Dao Pattern Stone');
    sim.addItem('dao_pattern_stone', count: 2);
    final n0 = robe.affixes.length;
    expect(sim.reforge(robe.uid, key), key);
    final rg = sim.reforgeRange(robe, key.split('.').first);
    expect(robe.affixes[key], inInclusiveRange(rg[0] - 1e-3, rg[1] + 1e-3));
    final k2 = sim.reforge(robe.uid, key, type: true)!;
    expect(robe.affixes.length, n0, reason: 'never changes the affix count');
    expect(robe.affixes.containsKey(k2), true);
    expect(sim.count('dao_pattern_stone'), 0);
    expect(sim.s.reforgeLog[robe.uid]!.length, 2);
    // accessories reroll a stat within the slot pool, keeping the count
    sim.addItem('dao_pattern_stone');
    final ring = sim.addGear('ring_t3', Rarity.heaven)!;
    final rk = ring.stats.keys.first, rn = ring.stats.length;
    sim.reforge(ring.uid, rk, type: true);
    expect(ring.stats.length, rn);
  });

  test('F47: the salvage pile preview and salvage give stones, Refining Stones and 2 × tier XP each', () {
    final sim = at(4, 1);
    final ids = [
      sim.addGear('iron_jian', Rarity.mortal)!.uid,
      sim.addGear('robe_t2', Rarity.spirit)!.uid,
      sim.addGear('robe_t3', Rarity.earth)!.uid,
    ];
    final eq = sim.addGear('boots_t3', Rarity.spirit)!;
    sim.equip(eq.uid);
    final p = sim.salvagePreview([...ids, eq.uid]);
    expect(p.items, 3, reason: 'equipped items are skipped');
    expect(p.stones, 10 + 30 * 7 + 100 * 49);
    expect(p.refining, 0 + 1 + 3);
    expect(p.ores, {'spirit_crystal': 1});
    expect(p.xp, 2 * (1 + 2 + 3));
    expect(p.hasEarthPlus, true);
    final s0 = sim.s.stones;
    expect(sim.salvageMany(ids), 3);
    expect(sim.s.stones - s0, 10 + 210 + 4900);
    expect(sim.skillXpInto('forging'), 12);
    expect(sim.salvageCandidates.any((i) => i.uid == eq.uid), false);
  });
}
