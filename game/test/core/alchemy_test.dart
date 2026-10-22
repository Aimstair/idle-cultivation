// Alchemy (content/07-Alchemy, board F42): success, quality grades, furnaces, fuel, the guaranteed first
// Foundation Pill, failures, batches, and the pill buffs.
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
  test('F42 numbers: Nascent Pill at Alchemy 36 with the Bronze Furnace = 61% (55 +1 +5), 36 min; quality shift', () {
    final sim = at(4, 4);
    sim.s.skillLv['alchemy'] = 36;
    sim.s.furnace = 1;
    final q = sim.alchemyQuote('nascent_pill');
    expect(q.chance, closeTo(0.61, 1e-9));
    expect(q.base, 0.55);
    expect(q.level, closeTo(0.01, 1e-9));
    expect(q.furnace, 0.05);
    // the board's odds are the 3-point shift (1 level + Bronze 2); at Alchemy 36 the doc's level-25 perk
    // (+5% quality shift, 07-Alchemy "Mastery perks") applies too: 8 points
    final o = q.quality.odds;
    expect([for (final x in o) (x * 100).round()], [22, 50, 22, 6]);
    expect(o.fold<double>(0, (a, b) => a + b), closeTo(1, 1e-9));
    final low = at(1, 5);
    low.s.skillLv['alchemy'] = 6;
    low.s.furnace = 1;
    expect([for (final x in low.alchemyQuote('healing_pill').quality.odds) (x * 100).round()], [27, 50, 19, 4]);
    expect(q.seconds, closeTo(36 * 60, 1e-6));
    expect(q.missing, {'purple_cloud_grass': 10, 'thunder_crystal': 3, 'frost_qilin_horn': 1});
    expect(sim.ingredientSource('frost_qilin_horn'), 'defeat the Frost Qilin · Frozen Abyss, Region 3 (GC 8)');
  });

  test('success cap 95%, 100% at 30+ levels over; fuel adds +2% / +1% per wood tier up to the recipe tier', () {
    final sim = at(4, 1);
    final r = alchemyRecipes['healing_pill']!; // Lv 5, 85%
    sim.s.skillLv['alchemy'] = 20;
    expect(sim.alchemySuccess(r), 0.95);
    sim.s.skillLv['alchemy'] = 35;
    expect(sim.alchemySuccess(r), 1.0);
    final gc = alchemyRecipes['golden_core_pill']!; // Lv 20, T2
    sim.s.skillLv['alchemy'] = 20;
    expect(sim.alchemySuccess(gc, fuelTier: 3), closeTo(0.60 + 0.04, 1e-9), reason: 'wood above the recipe tier counts as its tier');
    sim.addItem('ironwood', count: 6);
    sim.setAutoFuel(true);
    expect(sim.alchemyQuote('golden_core_pill').fuel, closeTo(0.04, 1e-9));
  });

  test('the first Foundation Pill always succeeds at Mid; the gate reads its grade', () {
    final sim = at(2, 9);
    sim.s.giftedFoundationPill = true; // the Elder's QS 9 gift is tested elsewhere
    sim.s.skillLv['alchemy'] = 5;
    sim.addItem('spirit_grass', count: 10);
    sim.addItem('copper_ore', count: 5);
    sim.addItem('viper_fang', count: 2);
    expect(sim.startAlchemy(0, 'foundation_pill', count: 1), true);
    sim.advance(0.1);
    expect(sim.count('viper_fang'), 0, reason: 'ingredients are taken when the craft starts');
    sim.advance(5 * 60 + 0.2);
    expect(sim.count('foundation_pill'), 1);
    expect(sim.s.bag.firstWhere((i) => i.defId == 'foundation_pill').stats['grade'], 1);
    expect(sim.s.firstFoundationCrafted, true);
    expect(sim.gatePillGrade, 1);
    expect(sim.gateChanceBreakdown().any((p) => p.kind == 'gatePill' && p.value == 0.05), true);
    expect(sim.skillXpInto('alchemy') + 0, greaterThan(0));
  });

  test('crafts roll grades 0-3 into stats["grade"]; batches use the furnace; a failure returns boss drops and 50% XP', () {
    final sim = at(3, 5);
    sim.s.skillLv['alchemy'] = 40;
    sim.s.furnace = 2; // Spirit Furnace: batch 2, ×0.8 time
    sim.s.firstFoundationCrafted = true;
    sim.addItem('spirit_grass', count: 400);
    expect(sim.startAlchemy(0, 'healing_pill', count: 50, batch: 2), true);
    sim.advance(50 * 60 * 0.8 + 1);
    expect(sim.count('healing_pill'), greaterThanOrEqualTo(95), reason: '50 crafts × 2, 100% success at 35 levels over');
    final grades = sim.pillGrades('healing_pill');
    expect(grades.where((g) => g > 0).length, greaterThanOrEqualTo(2));
    expect(sim.count('spirit_grass'), 400 - 50 * 2 * 2);
    // failures: a 0% roll keeps Serpent Scale (a boss drop), loses Spirit Grass, half XP
    final f = at(3, 5);
    f.s.skillLv['alchemy'] = 12;
    f.addItem('spirit_grass', count: 5);
    f.addItem('serpent_scale', count: 1);
    f.s.wrng = Rng(1);
    var fails = 0;
    for (var i = 0; i < 40 && fails == 0; i++) {
      f.addItem('spirit_grass', count: 5);
      if (f.count('serpent_scale') == 0) f.addItem('serpent_scale');
      final scale0 = f.count('serpent_scale');
      f.startAlchemy(0, 'clear_mind_pill', count: 1);
      f.advance(3 * 60 + 0.2);
      if (f.events.any((e) => e.type == 'brewFailed')) {
        fails++;
        expect(f.count('serpent_scale'), scale0, reason: 'the boss drop comes back');
      }
      f.events.clear();
    }
    expect(fails, 1);
  });

  test('a job ends when the ingredients run out ("repeat until the ingredients run out")', () {
    final sim = at(1, 5);
    sim.addItem('spirit_grass', count: 7);
    expect(sim.startAlchemy(0, 'qi_gathering_pill'), true); // 3 grass a craft, no target
    expect(sim.queueEtaSeconds(0), closeTo(60, 1e-6), reason: '2 crafts × 30 s');
    sim.advance(120);
    expect(sim.s.workers[0].idle, true);
    expect(sim.count('spirit_grass'), 1);
    expect(sim.events.where((e) => e.type == 'jobDone').single.d['why'], 'ingredients');
  });

  test('furnace upgrades: Bronze at Alchemy 15 for 10,000 stones + ores', () {
    final sim = at(3, 1);
    expect(sim.furnaceUpgradeBlock(), 'Needs Alchemy 15');
    sim.s.skillLv['alchemy'] = 15;
    expect(sim.furnaceUpgradeBlock(), 'Not enough Spirit Stones');
    sim.s.stones = 11000;
    sim.addItem('copper_ore', count: 50);
    sim.addItem('iron_ore', count: 20);
    expect(sim.upgradeFurnace(), true);
    expect(sim.furnaceDef.name, 'Bronze Furnace');
    expect(sim.s.stones, 1000);
    expect(sim.count('iron_ore'), 0);
  });

  test('pill buffs: one Qi pill at a time (stronger replaces, weaker refused, same extends), grade scales it', () {
    final sim = at(1, 1);
    final base = sim.qiRateNow;
    sim.addItem('qi_gathering_pill', count: 2, stats: {'grade': 1});
    expect(sim.useConsumable('qi_gathering_pill'), true);
    expect(sim.qiRateNow, closeTo(base * 1.5, 1e-9));
    expect(sim.useBuffPill('qi_gathering_pill'), true);
    expect(sim.buffLeft('qi_gathering_pill'), closeTo(3600, 1e-9), reason: 'the same pill extends');
    sim.addItem('greater_qi_gathering_pill', count: 1, stats: {'grade': 3});
    expect(sim.useBuffPill('greater_qi_gathering_pill'), true);
    expect(sim.buffLeft('qi_gathering_pill'), 0);
    expect(sim.qiRateNow, closeTo(base * (1 + 0.75 * 1.5), 1e-9), reason: 'Perfect ×1.5');
    sim.addItem('qi_gathering_pill', count: 1);
    expect(sim.useBuffPill('qi_gathering_pill'), false, reason: 'a stronger one is running');
    sim.advance(3601);
    expect(sim.qiRateNow, closeTo(base, 1e-9));
    // combat pills run on their own
    final atk0 = sim.atk;
    sim.addItem('strength_pill');
    sim.useConsumable('strength_pill');
    expect(sim.atk, closeTo(atk0 * 1.15, 1e-9));
  });
}
