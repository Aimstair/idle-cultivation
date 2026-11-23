// D4 Herb King's Garden and D5 Void Labyrinth (content/04-Dungeons D4/D5, M2 · v1.0): unlocks, the reference
// cultivator's runs at the intended realm, the loot tables and first clears, the Labyrinth's paths and the
// two bosses' mechanics.
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

import 'world_helpers.dart';

const day0 = 1760000000000;

/// The M2 reference cultivator at [g] with every dungeon before [id] cleared to Tier V.
Sim hero(double g, String id, {List<int>? stars}) {
  final sim = Sim(refState2(g))..clock = () => day0;
  for (final d in dungeons) {
    if (d.n < dungeonById(id).n) sim.s.dungeonStars[d.id] = [3, 3, 3, 3, 3];
  }
  if (stars != null) sim.s.dungeonStars[id] = stars;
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
  test('D4 opens at Soul Formation 1 after Beast Valley Tier II; D5 at Void Breaking 1 after the Garden Tier II', () {
    // SF 1 (power 54) without Beast Valley Tier II: sealed by the gate
    final sf = Sim(refState2(54))..clock = () => day0;
    sf.s.dungeonStars['d3'] = [3, 0, 0, 0, 0];
    expect(sf.dungeonUnlocked('d4'), false);
    expect(sf.dungeonLockReason('d4'), contains('Beast Valley'));
    sf.s.dungeonStars['d3'] = [3, 3, 0, 0, 0];
    expect(sf.dungeonUnlocked('d4'), true);
    // Nascent Soul 9 with Beast Valley done: still the realm
    final ns = Sim(refState2(53))..clock = () => day0;
    ns.s.dungeonStars['d3'] = [3, 3, 3, 3, 3];
    expect(ns.dungeonUnlocked('d4'), false);
    expect(ns.dungeonLockReason('d4'), startsWith('Reach Soul Formation'));
    // D5
    final vb = hero(63, 'd5');
    expect(vb.dungeonUnlocked('d5'), true);
    vb.s.dungeonStars['d4'] = [3, 0, 0, 0, 0];
    expect(vb.dungeonUnlocked('d5'), false);
    expect(vb.dungeonLockReason('d5'), contains("Herb King's Garden"));
    expect(hero(62, 'd5').dungeonUnlocked('d5'), false, reason: 'SF 9 is short of Void Breaking');
    // tiers at the realm's levels 1/3/5/7/9
    expect([for (final t in d4.tiers) '${t.realm}.${t.level}'], ['6.1', '6.3', '6.5', '6.7', '6.9']);
    expect([for (final t in d5.tiers) '${t.realm}.${t.level}'], ['7.1', '7.3', '7.5', '7.7', '7.9']);
    final v3 = hero(65, 'd5', stars: [3, 0, 0, 0, 0]);
    expect(v3.dungeonTierOpen('d5', 1), true);
    expect(v3.dungeonTierOpen('d5', 2), false, reason: 'Tier III needs VB 5');
    // the unlock cards ship (00-Registry: SF 1 Dungeon 4, VB 1 Dungeon 5) and the regions carry them
    for (final id in ['dungeon_4', 'dungeon_5']) {
      expect(unlocks.firstWhere((u) => u.id == id).shipped, true);
    }
    expect(regions[4].dungeon, 'd4');
    expect(regions[5].dungeon, 'd5');
  });

  test('the reference clears D4 at SF and D5 at VB (Tier I and Tier V at their recommended levels)', () {
    for (final (id, g, tier) in [('d4', 54.0, 0), ('d4', 62.0, 4), ('d5', 63.0, 0), ('d5', 71.0, 4)]) {
      var wins = 0;
      final secs = <int>[];
      for (var k = 0; k < 6; k++) {
        final sim = hero(g, id, stars: [for (var i = 0; i < 5; i++) i < tier ? 3 : 0]);
        sim.s.rng = Rng(900 + k);
        final r = run(sim, id, tier);
        if (r.won) {
          wins++;
          secs.add(r.seconds.round());
          expect(r.waves, dungeonWaves + 1);
        }
      }
      // ignore: avoid_print
      print('$id Tier ${tier + 1} at power $g: $wins/6 wins, clears in $secs s');
      expect(wins, greaterThanOrEqualTo(5), reason: '$id Tier ${tier + 1}');
    }
    // the mini-bosses and bosses from full pools, as D2/D3 (calibrate_m2_test)
    for (final (d, g) in [(d4, 54.0), (d5, 63.0)]) {
      final sim = Sim(refState2(g));
      for (final id in [d.miniBoss, d.boss]) {
        expect(sim.duelWinRate(id, g, fights: 20, hpF: dungeonBossHp, dmgF: dungeonBossDmg), greaterThanOrEqualTo(0.5), reason: id);
      }
      for (final id in d.pool) {
        expect(sim.duelWinRate(id, g, fights: 10, hpF: dungeonMonHp, dmgF: dungeonMonDmg), 1.0, reason: id);
      }
    }
  });

  test('D4 loot: Soul Lotus, Blood Ginseng and seeds of the tier; Star Orchid from Tier III; Nine-Leaf only at Tier V', () {
    final sim = hero(62, 'd4', stars: [3, 3, 3, 3, 3]);
    final m = sim.weeklyModifier.materials;
    for (final (tier, seed) in [(0, 'seed_soul_lotus'), (1, 'seed_soul_lotus'), (2, 'seed_blood_ginseng'), (3, 'seed_blood_ginseng'), (4, 'seed_star_orchid')]) {
      final r = sim.sweepDungeon('d4', tier: tier) ?? (sim..s.daily.clear()).sweepDungeon('d4', tier: tier)!;
      final mult = d4.tiers[tier].rewardMult;
      expect(r.items['soul_lotus'], inInclusiveRange((1 * mult).floor(), (3 * mult * m).ceil()), reason: 'Tier ${tier + 1}');
      expect(r.items['blood_ginseng'], inInclusiveRange((2 * mult).floor(), (4 * mult * m).ceil()));
      expect(r.items[seed], greaterThanOrEqualTo(2), reason: 'Tier ${tier + 1} seeds');
      expect(r.gear, isEmpty, reason: 'the Garden drops no gear');
      expect(r.stones, closeTo(180000 * mult * sim.weeklyModifier.stones, 1e-6));
      sim.s.daily.clear();
    }
    // the table F17 shows
    expect(sim.dungeonTable('d4', 1).map((r) => r.id), isNot(contains('star_orchid')));
    expect(sim.dungeonTable('d4', 2).firstWhere((r) => r.id == 'star_orchid').chance, 0.10);
    expect(sim.dungeonTable('d4', 3).map((r) => r.id), isNot(contains('nine_leaf_grass')));
    expect(sim.dungeonTable('d4', 4).firstWhere((r) => r.id == 'nine_leaf_grass').chance, 0.01);
    // over many Tier II sweeps no Star Orchid; at Tier III about 10%
    var orchid2 = 0, orchid3 = 0;
    for (var k = 0; k < 120; k++) {
      sim.s.daily.clear();
      orchid2 += sim.sweepDungeon('d4', tier: 1)!.items['star_orchid'] ?? 0;
      orchid3 += sim.sweepDungeon('d4', tier: 2)!.items['star_orchid'] ?? 0;
    }
    expect(orchid2, 0);
    expect(orchid3, inInclusiveRange(3, 30));
  });

  test('D4 and D5 first clears: Star Orchid (V: Nine-Leaf), Void Core (V: the Needle, Earth)', () {
    final g = hero(54, 'd4');
    g.s.rng = Rng(5);
    final r = run(g, 'd4', 0);
    expect(r.won, true);
    expect(r.firstClear, true);
    expect(r.jade, 20);
    expect(r.items['star_orchid'], greaterThanOrEqualTo(1));
    final g5 = hero(62, 'd4', stars: [3, 3, 3, 3, 0]);
    g5.s.rng = Rng(6);
    final r5 = run(g5, 'd4', 4);
    expect(r5.won, true);
    expect(r5.jade, 120);
    expect(r5.items['nine_leaf_grass'], greaterThanOrEqualTo(1));

    final v = hero(63, 'd5');
    v.s.rng = Rng(7);
    final rv = run(v, 'd5', 0);
    expect(rv.won, true);
    expect(rv.items['void_core'], greaterThanOrEqualTo(1));
    final v5 = hero(71, 'd5', stars: [3, 3, 3, 3, 0]);
    v5.s.rng = Rng(8);
    final rv5 = run(v5, 'd5', 4);
    expect(rv5.won, true);
    expect(v5.s.bag.any((x) => x.defId == 'void_weavers_needle' && x.rarity == Rarity.earth && x.src.endsWith('First clear')), true);
    expect(rv5.paths, hasLength(2), reason: 'two forks (after waves 3 and 6)');
  });

  test("D5 loot: Dao Pattern Stones, Void Stone, a T6 gear roll; the Needle 8% (V 15%); Void Core only at Tier V", () {
    final sim = hero(71, 'd5', stars: [3, 3, 3, 3, 3]);
    var needles1 = 0, needles5 = 0, cores1 = 0, cores5 = 0;
    for (var k = 0; k < 200; k++) {
      sim.s.daily.clear();
      final r = sim.sweepDungeon('d5', tier: 0)!;
      expect(r.items['dao_pattern_stone'], greaterThanOrEqualTo(1));
      expect(r.items['void_stone'], greaterThanOrEqualTo(5));
      final gear = [for (final uid in r.gear) sim.s.bag.firstWhere((x) => x.uid == uid)];
      expect(gear.where((x) => x.defId != 'void_weavers_needle').every((x) => x.def.tier == 6), true);
      needles1 += gear.where((x) => x.defId == 'void_weavers_needle').length;
      cores1 += r.items['void_core'] ?? 0;
      final r5 = sim.sweepDungeon('d5', tier: 4)!;
      needles5 += r5.gear.where((uid) => sim.s.bag.firstWhere((x) => x.uid == uid).defId == 'void_weavers_needle').length;
      cores5 += r5.items['void_core'] ?? 0;
      sim.s.bag.removeWhere((x) => x.def.kind != ItemKind.material); // keep the bag from filling
    }
    expect(cores1, 0);
    expect(cores5, inInclusiveRange(8, 40)); // ~10%
    expect(needles1, inInclusiveRange(6, 30)); // ~8%
    expect(needles5, inInclusiveRange(16, 48)); // ~15%
    expect(sim.dungeonTable('d5', 4).firstWhere((r) => r.id == 'void_core').chance, 0.10);
  });

  test('D5 paths: auto picks after waves 3 and 6; manual waits (clock stopped), then auto; Rest, Shortcut, Treasure', () {
    // auto: a fork opens after wave 3 and is taken at once
    final sim = hero(63, 'd5');
    sim.s.rng = Rng(11);
    expect(sim.startDungeon('d5', 0), true);
    final r = sim.dungeonRun!;
    var forks = 0;
    var t = 0.0;
    while (sim.inDungeon && t < 400) {
      sim.step(combatTick);
      t += combatTick;
      forks += sim.events.where((e) => e.type == 'dungeonFork').length;
      sim.events.clear();
    }
    expect(forks, 2);
    expect(r.paths, hasLength(2));

    // manual: the run waits at the fork with the clock stopped, a pick resolves it
    final m = hero(63, 'd5')..s.labyrinthManual = true;
    m.s.rng = Rng(12);
    m.startDungeon('d5', 0);
    final mr = m.dungeonRun!;
    var guard = 0;
    while (mr.fork == null && guard++ < 4000) {
      m.step(combatTick);
      m.events.clear();
    }
    expect(mr.cleared, 3);
    final t0 = mr.time;
    for (var i = 0; i < 30; i++) {
      m.step(combatTick); // 3 s: still waiting
    }
    expect(mr.fork, isNotNull);
    expect(mr.time, closeTo(t0, 1e-9), reason: 'the 3-minute clock stops at the fork');
    // Rest: +40% HP and Qi
    m.s.hp = m.hpMaxEff * .3;
    m.s.qi = m.s.qiMax * .2;
    expect(m.chooseLabyrinthPath('rest'), true);
    expect(m.s.hp / m.hpMaxEff, closeTo(.7, 1e-6));
    expect(m.s.qi / m.s.qiMax, closeTo(.6, 1e-6));
    expect(mr.fork, isNull);
    expect(m.chooseLabyrinthPath('rest'), false, reason: 'no fork waits now');
    // the next fork times out into the auto pick
    guard = 0;
    while (mr.fork == null && m.inDungeon && guard++ < 6000) {
      m.step(combatTick);
      m.events.clear();
    }
    expect(mr.cleared, 6);
    for (var i = 0; i < (labyrinthChoiceSeconds / combatTick).ceil() + 2; i++) {
      m.step(combatTick);
    }
    expect(mr.paths, hasLength(2), reason: 'auto-picked after $labyrinthChoiceSeconds s');

    // Shortcut skips the next wave; Treasure makes it harder and pays more
    final s = hero(63, 'd5')..s.labyrinthManual = true;
    s.startDungeon('d5', 0);
    final sr = s.dungeonRun!
      ..wave = 4
      ..cleared = 3
      ..fork = List.of(labyrinthPaths);
    s.enemy = null;
    expect(s.chooseLabyrinthPath('shortcut'), true);
    expect(sr.cleared, 4);
    expect(sr.wave, dungeonEliteWave);
    expect(sr.lootMult, closeTo(pathShortcutLoot, 1e-9));
    sr.fork = List.of(labyrinthPaths);
    final n = sr.queue.length;
    expect(s.chooseLabyrinthPath('treasure'), true);
    expect(sr.queue.length, n + 1);
    expect(sr.hardWave, sr.wave);
    expect(sr.lootMult, closeTo(pathShortcutLoot * pathTreasureLoot, 1e-9));
    // auto: Rest when low, Shortcut when slow, else Treasure
    s.s.hp = s.hpMaxEff * .4;
    expect(s.labyrinthAutoPath(sr), 'rest');
    s.s.hp = s.hpMaxEff;
    s.s.qi = s.s.qiMax;
    sr.time = 20;
    expect(s.labyrinthAutoPath(sr), 'treasure');
    sr.time = 120;
    expect(s.labyrinthAutoPath(sr), 'shortcut');
    // the setting is saved
    expect(GameState.fromJson(s.s.toJson()).labyrinthManual, true);
  });

  test('Herb King: a flower every 10 s heals him 3%/s while it lives; phase 2 Spore Cloud: Poison ×3, −30% healing', () {
    final sim = Sim(refState2(54));
    final e = sim.makeEnemy('herb_king', 54, hpF: dungeonBossHp, dmgF: dungeonBossDmg);
    sim.debugStartFight(e, 54);
    e.hp = e.hpMax * .8;
    for (var i = 0; i < (10 / combatTick).round() + 1; i++) {
      sim.debugBossTick(e, combatTick);
    }
    expect(e.v['sum'], closeTo(0.06 * e.hpMax, 1e-6), reason: 'one flower bloomed');
    final hp0 = e.hp;
    for (var i = 0; i < 10; i++) {
      sim.debugBossTick(e, combatTick); // 1 s with the flower alive
    }
    expect((e.hp - hp0) / e.hpMax, closeTo(0.03, 0.002));
    // blows hit the flower first
    sim.debugHurt(e, e.v['sum']! + 1);
    expect(e.v['sum'], 0);
    final hp1 = e.hp;
    for (var i = 0; i < 10; i++) {
      sim.debugBossTick(e, combatTick);
    }
    expect(e.hp, closeTo(hp1, 1e-6), reason: 'no flower, no healing');
    // phase 2
    e.hp = e.hpMax * .45;
    sim.debugHpTriggers(e);
    expect(e.phase2, true);
    expect(sim.poison.length, 3);
    expect(sim.cr.healCut, closeTo(0.30, 1e-9));
    expect(sim.healFactor, lessThan(0.7 * 0.71));
  });

  test('Void Weaver: blinks every 8 s (untargetable 1 s), swaps your buffs once, phase 2 images take blows for 2 s', () {
    final sim = Sim(refState2(63));
    final e = sim.makeEnemy('void_weaver', 63, hpF: dungeonBossHp, dmgF: dungeonBossDmg);
    sim.debugStartFight(e, 63);
    for (var i = 0; i < (8 / combatTick).round() + 1; i++) {
      sim.debugBossTick(e, combatTick);
    }
    expect(e.v['sub'], greaterThan(0), reason: 'blinked out');
    // Void Swap at 12 s: a shield turns into Armor Break and Slow
    sim.cr.shield = 100;
    sim.cr.pst['shield'] = 5;
    sim.fightTime = 12.5;
    sim.debugBossTick(e, combatTick);
    expect(sim.cr.shield, 0);
    expect(sim.cr.pst['armorBreak'], greaterThan(0));
    expect(sim.cr.pst['slow'], greaterThan(0));
    // phase 2: the images
    e.hp = e.hpMax * .45;
    sim.debugHpTriggers(e);
    expect(e.v['img'], closeTo(2, 1e-9));
    var misses = 0;
    for (var i = 0; i < 60; i++) {
      e.v['img'] = 2;
      e.v['sub'] = 0;
      final before = e.hp;
      sim.debugPlayerAct(e);
      if (e.hp == before) misses++;
    }
    expect(misses, inInclusiveRange(25, 55), reason: 'two images in three take the blow');
  });
}
