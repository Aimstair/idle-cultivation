// The v1.0 life skills: Woodcutting, Fishing, Cooking (content/08-Life-Skills) and their hooks: worker
// jobs, tools, perks, meals and their buffs, offline parity, quests, achievements, saves and pacing.
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:idle_cultivation/core/state/save_codec.dart';

Sim at(int realm, int level) => Sim(GameState()
  ..realm = realm
  ..level = level
  ..bestLadder = ladderPos(realm, level))
  ..clock = () => 1760000000000;

void main() {
  test('unlocks by the registry: Woodcutting FE 1, Fishing and Cooking GC 1 (deepest realm ever); Farming is Spirit Fields', () {
    expect(at(2, 9).skillUnlocked('woodcutting'), false);
    expect(at(3, 1).skillUnlocked('woodcutting'), true);
    expect(at(3, 9).skillUnlocked('fishing'), false);
    expect(at(4, 1).skillUnlocked('fishing'), true);
    expect(at(4, 1).skillUnlocked('cooking'), true);
    final reborn = Sim(GameState()..bestLadder = ladderPos(4, 3));
    expect(reborn.skillUnlocked('cooking'), true, reason: '12-Rebirth: life skills are kept');
    for (final id in ['woodcutting', 'fishing', 'cooking']) {
      final u = unlockById(id);
      expect(u.shipped, true, reason: id);
      expect(u.card, true, reason: '$id shows an unlock card (14-UI-Tutorial §5)');
    }
    expect(at(3, 1).jobBlockReason(Job('fishing', 'village_pond')), 'Reach Golden Core 1');
  });

  test('woodcutting: a log every action, XP and levels, rare focus −40%, axe −8% per tier', () {
    final sim = at(3, 1);
    expect(sim.startGathering(0, 'spirit_pine'), true);
    sim.advance(100.05); // 10 actions of 10 s
    expect(sim.count('spirit_wood'), 10);
    expect(sim.skillLevel('woodcutting'), 2, reason: '80 XP: past the 55 to Lv 2');
    expect(sim.jobBlockReason(Job('woodcutting', 'ironwood_tree')), 'Needs Woodcutting 15');
    final rare = at(3, 1)..startGathering(0, 'spirit_pine', rare: true);
    rare.advance(1000.05);
    expect(rare.count('spirit_wood'), 60);
    final axe = at(3, 1);
    axe.s.axe = 2;
    expect(axe.jobActionSeconds(Job('woodcutting', 'spirit_pine')), closeTo(10 * 0.84, 1e-9));
    expect(axe.toolDefOf('woodcutting').name, 'Spirit Crystal Axe');
    expect(axe.nextToolOf('woodcutting')!.forging, 45);
  });

  test('woodcutting perks: double logs (25), Seasoned Wood fuel +1% (50), −15% time (75), +1 log (99)', () {
    final sim = at(3, 1);
    final n = gatherNode('spirit_pine')!;
    sim.s.skillLv['woodcutting'] = 25;
    expect(sim.gatherYieldPerAction(n), closeTo(1.1, 1e-9));
    expect(sim.seasonedWoodBonus, 0);
    sim.s.skillLv['woodcutting'] = 50;
    expect(sim.seasonedWoodBonus, woodSeasonedFuel);
    final r = alchemyRecipes['healing_pill']!;
    sim.s.skillLv['alchemy'] = 5;
    expect(sim.alchemySuccess(r, fuelTier: 1) - sim.alchemySuccess(r), closeTo(fuelSuccessStep + 0.01, 1e-9));
    sim.s.skillLv['woodcutting'] = 75;
    expect(sim.gatherActionSeconds(n), closeTo(8.5, 1e-9));
    sim.s.skillLv['woodcutting'] = 99;
    expect(sim.gatherYieldPerAction(n), closeTo(2.1, 1e-9));
    expect(sim.gatherYieldPerAction(n, rare: true), closeTo(0.6 * 1.1 + 1, 1e-9));
  });

  test('fishing: a catch every 12 s at the Village Pond; pearls +50% at 25, ×2 at 99, ×2 on rare focus; double catch at 50', () {
    final sim = at(4, 1)..startGathering(0, 'village_pond');
    sim.advance(120.05);
    expect(sim.count('silver_carp'), 10);
    final n = gatherNode('village_pond')!;
    expect(sim.gatherRareChance(n), 0.01);
    expect(sim.gatherRareChance(n, rare: true), 0.02);
    sim.s.skillLv['fishing'] = 25;
    expect(sim.gatherRareChance(n), closeTo(0.015, 1e-12));
    sim.s.skillLv['fishing'] = 50;
    expect(sim.gatherYieldPerAction(n), closeTo(1.1, 1e-9));
    sim.s.skillLv['fishing'] = 99;
    expect(sim.gatherRareChance(n), closeTo(0.03, 1e-12));
    expect(sim.gatherActionSeconds(n), closeTo(12 * 0.85, 1e-9));
    // pearls do drop over a long run (rare focus, Fishing 99: 6% a cast)
    final p = at(4, 1);
    p.s.skillLv['fishing'] = 99;
    p.startGathering(0, 'village_pond', rare: true);
    p.advanceWorker(0, 3600 * 4);
    expect(p.count('spirit_pearl'), greaterThan(30));
    expect(p.events.any((e) => e.type == 'gatherRare'), true);
  });

  test('cooking: takes the ingredients, burns 20% at the recipe level (0% at +20, 50% XP), stops when they run out', () {
    final sim = at(4, 1);
    final r = cookRecipes['grilled_silver_carp']!;
    expect(sim.cookBurnChance(r), closeTo(0.20, 1e-12));
    sim.s.skillLv['cooking'] = 11;
    expect(sim.cookBurnChance(r), closeTo(0.10, 1e-12));
    sim.s.skillLv['cooking'] = 21;
    expect(sim.cookBurnChance(r), 0);
    sim.s.skillLv['cooking'] = 1;
    sim.addItem('silver_carp', count: 40);
    expect(sim.startCooking(0, 'grilled_silver_carp'), true);
    expect(sim.queueEtaSeconds(0), closeTo(20 * 15, 1e-6));
    sim.advance(20 * 15 + 1);
    expect(sim.count('silver_carp'), 0);
    expect(sim.s.workers[0].idle, true, reason: 'the job ends when the ingredients run out');
    final cooked = sim.count('grilled_silver_carp');
    final burnt = sim.events.where((e) => e.type == 'cookBurnt').length;
    expect(cooked + burnt, 20);
    expect(burnt, inInclusiveRange(1, 10), reason: '20% burn: about 4 of 20');
    expect(sim.events.any((e) => e.type == 'workerIdle'), true);
    expect(sim.jobBlockReason(Job('cooking', 'eel_soup')), 'Needs Cooking 15');
    expect(sim.cookRecipeState(cookRecipes['star_beast_feast']!), items.containsKey('beast_core_t5') ? 'locked' : 'sealed');
  });

  test('cooking perks: cook 2 (25), meals +25% time (50), −20% cook time (75), +10% effect (99)', () {
    final sim = at(4, 1);
    final r = cookRecipes['spirit_rice_porridge']!;
    expect(sim.mealSeconds(r), 7200);
    sim.s.skillLv['cooking'] = 25;
    expect(sim.cookPerCraft, closeTo(1.1, 1e-9));
    sim.s.skillLv['cooking'] = 50;
    expect(sim.mealSeconds(r), 9000);
    sim.s.skillLv['cooking'] = 75;
    expect(sim.cookSeconds(r), closeTo(16, 1e-9));
    sim.s.skillLv['cooking'] = 99;
    expect(sim.mealEffectMult, closeTo(1.1, 1e-9));
  });

  test('pet food cooks into the pet items (Beast Chow)', () {
    final sim = at(4, 1);
    sim.s.skillLv['cooking'] = 30; // 0% burn
    sim.addItem('beast_core_t1', count: 4);
    sim.addItem('silver_carp', count: 2);
    sim.startCooking(0, 'beast_chow');
    sim.advance(31);
    expect(sim.count('beast_chow'), greaterThanOrEqualTo(2));
    expect(petFoods.any((f) => f.id == 'beast_chow'), true);
  });

  test('meals: one at a time, stack with pills, raise HP / Qi / ATK / DEF / SPD / Crit Dmg / gathering; they run out', () {
    final sim = at(4, 1);
    final hp0 = sim.hpMaxEff, qi0 = sim.qiRateNow, atk0 = sim.atk, def0 = sim.def, cd0 = sim.critDmg;
    sim.addItem('grilled_silver_carp', count: 2);
    expect(sim.eatMeal('grilled_silver_carp'), true);
    expect(sim.activeMeal?.id, 'grilled_silver_carp');
    expect(sim.hpMaxEff / hp0, closeTo(1.10, 1e-9));
    expect(sim.mealLeft, 3600);
    sim.eatMeal('grilled_silver_carp');
    expect(sim.mealLeft, 7200, reason: 'the same meal adds its time');
    sim.addItem('spirit_rice_porridge');
    sim.useConsumable('spirit_rice_porridge');
    expect(sim.activeMeal?.id, 'spirit_rice_porridge', reason: 'a new meal replaces the old one');
    expect(sim.s.buffs.keys.where((k) => k.startsWith(mealBuffPrefix)).length, 1);
    expect(sim.hpMaxEff, closeTo(hp0, 1e-6));
    expect(sim.qiRateNow / qi0, closeTo(1.05, 1e-9));
    // stacks with a Qi pill (07-Alchemy / 08-Life-Skills: different buff category)
    sim.addItem('qi_gathering_pill');
    sim.useBuffPill('qi_gathering_pill');
    expect(sim.qiRateNow / qi0, closeTo(1.05 * 1.5, 1e-9));
    // all stats and crit damage
    sim.addItem('void_angler_sashimi');
    sim.eatMeal('void_angler_sashimi');
    expect(sim.critDmg - cd0, closeTo(0.25, 1e-9));
    sim.addItem('star_shrimp_dumplings');
    sim.useItem('star_shrimp_dumplings');
    expect(sim.atk / atk0, closeTo(1.15, 1e-9));
    expect(sim.def / def0, closeTo(1.15, 1e-9));
    // gathering speed (Fire Lotus Tea): Mining, Woodcutting and Fishing
    sim.addItem('fire_lotus_tea');
    sim.eatMeal('fire_lotus_tea');
    expect(sim.jobActionSeconds(Job('fishing', 'village_pond')), closeTo(12 / 1.1, 1e-9));
    expect(sim.jobActionSeconds(Job('mining', 'copper_vein')), closeTo(10 / 1.1, 1e-9));
    // runs out in real time
    sim.advance(7200 + 1);
    expect(sim.activeMeal, isNull);
    expect(sim.events.any((e) => e.type == 'mealEaten'), true);
  });

  test('a bulk advance equals many small steps for gathering and cooking (offline replays exactly)', () {
    for (final (skill, id) in [('woodcutting', 'spirit_pine'), ('fishing', 'village_pond'), ('cooking', 'grilled_silver_carp')]) {
      Sim make() {
        final s = at(4, 1);
        s.s.skillLv['fishing'] = 99;
        if (skill == 'cooking') s.addItem('silver_carp', count: 400);
        s.setJob(0, Job(skill, id, rare: skill == 'fishing'));
        return s;
      }

      final a = make(), b = make();
      a.advanceWorker(0, 3600);
      for (var i = 0; i < 36000; i++) {
        b.advanceWorker(0, 0.1);
      }
      for (final item in {...a.s.bag.map((i) => i.defId), ...b.s.bag.map((i) => i.defId)}) {
        expect(a.count(item), b.count(item), reason: '$skill $item');
      }
      expect(a.skillXpInto(skill), closeTo(b.skillXpInto(skill), 1e-6), reason: skill);
    }
  });

  test('offline: workers on the new skills keep going and the return lists their output', () {
    final sim = at(4, 1)..startGathering(0, 'village_pond');
    final sum = sim.simulateOffline(3600);
    expect(sim.count('silver_carp'), greaterThanOrEqualTo(299));
    expect(sum.lifeSkills['fishing']?['silver_carp'], greaterThanOrEqualTo(299));
  });

  test('tools: axes and rods forge like pickaxes (Iron: Forging 15, 10.5K stones); Ice Jade tools need Moon Cassia Wood', () {
    final ia = forgeRecipe('iron_axe')!, ir = forgeRecipe('iron_rod')!;
    expect(ia.level, 15);
    expect(ia.stones, 10500);
    expect(ia.inputs, {'iron_ore': 20, 'ironwood': 10});
    expect(ir.isTool, true);
    expect(forgeRecipe('ice_jade_pickaxe')!.inputs, {'ice_jade': 20, 'moon_cassia_wood': 10});
    expect(forgeRecipe('ice_jade_pickaxe')!.m2, false);
    expect(forgeRecipe('ice_jade_rod')!.stones, 514500);
    final sim = at(4, 1);
    sim.s.skillLv['forging'] = 15;
    sim.s.stones = 1e6;
    sim.addItem('iron_ore', count: 20);
    sim.addItem('ironwood', count: 10);
    expect(sim.forgeRecipeState(ia), 'open');
    expect(sim.startForging(0, 'iron_axe'), true);
    sim.advance(61);
    expect(sim.s.axe, 1);
    expect(sim.s.pickaxe, 0);
    expect(sim.forgeRecipeState(ia), 'owned');
    expect(sim.jobBlockReason(Job('forging', 'iron_axe')), 'Already owned');
    expect(sim.forgeTab('tools').length, (pickaxes.length - 1) + (axes.length - 1) + (rods.length - 1));
  });

  test('Forge accessories from T3 take the Moon Pearl (Fishing); T1-T2 keep the Spirit Stones in its place', () {
    final t3 = forgeRecipe('ring_t3')!;
    expect(t3.m2, false);
    expect(t3.inputs['moon_pearl'], 1);
    final t2 = forgeRecipe('ring_t2')!;
    expect(t2.inputs.containsKey('spirit_pearl'), false);
    expect(t2.stones, 2100 * 2);
    expect(t3.stones, 14700);
  });

  test('quests and achievements: wood / fish / cook dailies count, the fish reward is the tier fish, Gourmet, Woodcutter speed', () {
    final sim = at(4, 1);
    final fish = dailyQuestById('dq_fish');
    expect(sim.resolveReward(fish.reward)['jade_koi'], 5, reason: 'GC is content tier 3');
    expect(fish.go, 'fishing');
    expect(dailyQuestById('dq_wood').go, 'woodcutting');
    expect(dailyQuestById('dq_cook').go, 'cooking');
    // Gourmet: every meal cooked once
    final ach = achievements.firstWhere((a) => a.id == 'gourmet');
    expect(sim.achProgress(ach).$1, 0);
    sim.s.qst.c['meal.grilled_silver_carp'] = 1;
    expect(sim.achProgress(ach).$1, 1);
  });

  test('saves: axe and rod tiers are eternal; the meal is a buff (left behind by Rebirth)', () {
    final sim = at(4, 1);
    sim.s.axe = 2;
    sim.s.rod = 1;
    sim.addItem('eel_soup');
    sim.eatMeal('eel_soup');
    final back = SaveCodec.decode(SaveCodec.encode(sim.s, savedAt: 1));
    expect(back.axe, 2);
    expect(back.rod, 1);
    expect(back.buffs['${mealBuffPrefix}eel_soup'], 3600);
    expect(SaveCodec.eternalKeys.containsAll(['axe', 'rod']), true);
    expect(SaveCodec.eternalKeys.contains('buffs'), false);
    // an older save without the keys loads with the Copper tools
    final old = GameState.fromJson({'pickaxe': 2});
    expect(old.axe, 0);
    expect(old.rod, 0);
  });

  test('pacing: one slot from Woodcutting / Fishing 1 to 99 on the best node, with the tools a player can forge, '
      'sits near the doc target (08-Life-Skills ~120-150 h; the per-node XP is the doc table)', () {
    double hours(String skill, {int tool = 3}) {
      final sim = at(7, 1);
      sim.s.axe = tool;
      sim.s.rod = tool;
      var t = 0.0;
      for (var l = 1; l < 99; l++) {
        sim.s.skillLv[skill] = l;
        var best = 0.0;
        for (final n in gatherNodesOf(skill)) {
          if (n.level <= l) best = best > n.xp / sim.gatherActionSeconds(n) ? best : n.xp / sim.gatherActionSeconds(n);
        }
        t += lifeXpToNext(l) / best;
      }
      return t / 3600;
    }

    final wood = hours('woodcutting'), fish = hours('fishing');
    // ~149 h (Woodcutting) and ~146 h (Fishing) with the Ice Jade tool and the 75 perk, no meals, pets or
    // achievements: inside the 120-150 h target with the doc's per-node XP. Without tools: ~220 h.
    expect(wood, inInclusiveRange(120, 155));
    expect(fish, inInclusiveRange(120, 155));
    expect(hours('woodcutting', tool: 0), greaterThan(wood));
    // Cooking has no tool (only −20% at 75): at the first table's XP it took ~278 h of cook time; the balance
    // pass of 2026-11-23 doubled every recipe's XP (each cook also eats 2-3 caught or farmed ingredients), so it
    // sits in the same 120-150 h band (~139 h, no burns).
    var tc = 0.0;
    for (var l = 1; l < 99; l++) {
      final sim = at(7, 1)..s.skillLv['cooking'] = l;
      var best = 0.0;
      for (final r in cookRecipes.values) {
        if (r.level <= l && r.xp / sim.cookSeconds(r) > best) best = r.xp / sim.cookSeconds(r);
      }
      tc += lifeXpToNext(l) / best;
    }
    expect(tc / 3600, inInclusiveRange(120, 155));
    // the first unlock pays off fast: Woodcutting 15 (Ironwood) in under 4 h of one slot
    var t15 = 0.0;
    for (var l = 1; l < 15; l++) {
      t15 += lifeXpToNext(l) / (8 / 10);
    }
    expect(t15 / 3600, lessThan(4));
  });
}
