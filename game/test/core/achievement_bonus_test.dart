// Achievement bonuses that were recorded but never applied (content/11-Quests-Achievements §4): each one now
// moves the stat it names. Farmer (growth), Alchemist (pill success), Smith (forge quality), Recycler
// (salvage), Dungeon Diver (a stored entry), Secret Realm Conqueror (all stats), Beast Tamer / Menagerie (pet
// stats), Scholar (Comprehension), Pill Encyclopedia (pill effect), Legend Bearer (Crit Dmg) and Patient
// Cultivator (offline combat); then Stubborn Heart / Heaven-Defying (breakthrough chance), Bitter Lesson
// (injury recovery), Grandmaster of the Body (mastery 99), Bath Lover (bath time), Perfect Routine (base
// regen), the boss-damage trio, Viper's Bane (Wood resist), Five Phases (element damage), Untouchable
// (Dodge), Thunder Walker and the Thunder-Tempered title (lightning resist), Lucky Find / Immortal's Favor
// (drop rarity), Master Smith (enhance) and Jack of All Trades (worker slot). The Sect Merit ones wait for
// the Sect (not in v1.0).
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

import 'world_helpers.dart';

const _now = 1760000000000;

Sim _sim({int realm = 5, int level = 1}) {
  final s = GameState()
    ..realm = realm
    ..level = level
    ..bodyStage = 2
    ..bodyLayer = 1;
  s.bestLadder = ladderPos(realm, level);
  s.qiMax = s.qi = qiCap(realm, level);
  s.hpMax = s.hp = hpStartMax(2) * 2;
  return Sim(s)..clock = () => _now;
}

/// Completes and claims [ids] (the bonus applies once claimed).
void _claim(Sim sim, List<String> ids) {
  sim.q.achDone.addAll(ids);
  for (final id in ids) {
    sim.claimAchievement(id);
  }
}

/// The first landed blow each way in a fight with the map 1 boss (Bamboo Viper King, Wood) for the reference
/// cultivator, with [ach] claimed: (your blow, its blow, the element factor of your blow). The same seed
/// gives the same rolls, so only the bonus differs.
(double, double, double) _bossBlows(List<String> ach, {String? method}) {
  final s = refState(maps[0].bossPower)..mapWins['map01'] = [20, 20, 20];
  if (method != null) s.equippedMethod = method;
  final sim = Sim(s)..clock = () => _now;
  _claim(sim, ach);
  sim.travel(0, zone: 2, farm: true);
  expect(sim.challengeBoss(), true);
  double? mine, its, elem;
  for (var t = 0.0; t < 120 && (mine == null || its == null); t += combatTick) {
    sim.s.hp = sim.hpMaxEff; // nothing owed for time below Max, no retreat
    sim.step(combatTick);
    for (final e in sim.events) {
      if (e.type != 'hit' || e.d['dodged'] == true || e.d['miss'] == true) continue;
      final a = (e.d['amount'] as num).toDouble();
      if (a <= 0) continue;
      if (e.d['byPlayer'] == true) {
        mine ??= a;
        elem ??= (e.d['elem'] as num).toDouble();
      } else {
        its ??= a;
      }
    }
    sim.events.clear();
  }
  return (mine!, its!, elem!);
}

void main() {
  test('Farmer I-IV: +2-5% growth speed shortens grow time', () {
    final sim = _sim();
    final h = herbs.first;
    final t0 = sim.fieldGrowSeconds(h, 0);
    _claim(sim, ['farmer_1', 'farmer_2']);
    expect(sim.fieldGrowSeconds(h, 0), closeTo(t0 / 1.05, 1e-6));
  });

  test('Alchemist I-IV: +2-5 points of pill success (still under the cap)', () {
    final sim = _sim();
    final gc = alchemyRecipes['golden_core_pill']!; // Lv 20, 60%
    sim.s.skillLv['alchemy'] = 20;
    final c0 = sim.alchemySuccess(gc);
    _claim(sim, ['alchemist_1']);
    expect(sim.alchemySuccess(gc), closeTo(c0 + .02, 1e-9));
    final heal = alchemyRecipes['healing_pill']!;
    sim.s.skillLv['alchemy'] = 20;
    expect(sim.alchemySuccess(heal), alchemySuccessCap, reason: 'the 95% cap still holds');
  });

  test('Smith I-IV: +2-5% forge quality weighs the Spirit/Earth/Heaven bands up', () {
    final sim = _sim();
    final r = forgeRecipe('spirit_steel_jian')!;
    sim.s.skillLv['forging'] = 28;
    final o0 = sim.forgeRarityOdds(r);
    _claim(sim, ['smith_1', 'smith_2', 'smith_3', 'smith_4']); // +14%
    final o = sim.forgeRarityOdds(r);
    expect(o.fold<double>(0, (a, b) => a + b), closeTo(1, 1e-9));
    expect(o[0], lessThan(o0[0]));
    for (var i = 1; i < 4; i++) {
      expect(o[i], greaterThan(o0[i]));
      expect(o[i] / o[0], closeTo(o0[i] / o0[0] * 1.14, 1e-9));
    }
  });

  test('Recycler: +5% salvage yield (Spirit Stones)', () {
    final sim = _sim();
    final it = sim.addItem('spirit_steel_jian', rarity: Rarity.spirit)!;
    final v0 = sim.salvageValue(it).stones;
    _claim(sim, ['recycler']);
    expect(sim.salvageValue(it).stones, closeTo(v0 * 1.05, 1e-9));
    final st = sim.s.stones;
    expect(sim.salvage(it.uid), true);
    expect(sim.s.stones - st, closeTo(v0 * 1.05, 1e-6));
  });

  test("Dungeon Diver: one unused entry per dungeon is stored over the daily reset (cap 1)", () {
    var now = _now;
    final sim = Sim(refState(27))..clock = () => now;
    expect(sim.dungeonEntriesLeft('d1'), 3);
    now += 86400000;
    expect(sim.dungeonEntriesLeft('d1'), 3, reason: "without it unused entries don't stack");
    _claim(sim, ['dungeon_diver']);
    now += 86400000;
    expect(sim.dungeonEntriesLeft('d1'), 4, reason: '3 free + 1 stored');
    now += 86400000;
    expect(sim.dungeonEntriesLeft('d1'), 4, reason: 'the store holds at most 1');
    sim.s.daily['dun.d1.used'] = 4; // spend every entry
    now += 86400000;
    expect(sim.dungeonEntriesLeft('d1'), 3, reason: 'nothing left to store');
  });

  test('Secret Realm Conqueror: +2% all stats (ATK, DEF, Max HP, SPD)', () {
    final sim = _sim();
    final atk = sim.atk, def = sim.def, hp = sim.hpMaxEff, spd = sim.spd;
    _claim(sim, ['secret_realm']);
    expect(sim.atk, closeTo(atk * 1.02, atk * 1e-9));
    expect(sim.def, closeTo(def * 1.02, def * 1e-9));
    expect(sim.hpMaxEff, closeTo(hp * 1.02, hp * 1e-9));
    expect(sim.spd, closeTo(spd * 1.02, spd * 1e-9));
  });

  test('Beast Tamer / Menagerie: +2% / +5% pet stats (passives and assists)', () {
    final sim = _sim();
    sim.grantPet('p08'); // Frost Qilin Cub: +8% Qi, +5% HP
    final p = sim.ownedPet('p08')!;
    final qi0 = sim.petPassive(p)['qi']!, pow0 = sim.petAssistPower(p);
    _claim(sim, ['beast_tamer', 'menagerie']);
    expect(sim.petPassive(p)['qi'], closeTo(qi0 * 1.07, 1e-9));
    expect(sim.petAssistPower(p), closeTo(pow0 * 1.07, pow0 * 1e-9));
  });

  test('Scholar: +2% Comprehension gain (whole points: the fraction is a chance of +1)', () {
    Sim learn(bool scholar) {
      final sim = _sim();
      if (scholar) _claim(sim, ['scholar']);
      final id = arts.keys.first;
      for (var i = 0; i < 501; i++) {
        sim.learnTechnique(id);
      }
      return sim;
    }

    final id = arts.keys.first;
    expect(learn(false).s.comprehension[id], 500 * duplicateComprehension);
    final got = learn(true).s.comprehension[id]!;
    // expected 5,100 (+100); binomial spread ~9 points
    expect(got, inInclusiveRange(5060, 5140));
  });

  test('Pill Encyclopedia: +3% pill effect (buff pills and restoration pills)', () {
    final sim = _sim(realm: 1);
    final base = sim.qiRateNow;
    sim.addItem('qi_gathering_pill', count: 1, stats: {'grade': 1});
    sim.addItem('healing_pill', count: 1, stats: {'grade': 1});
    _claim(sim, ['pill_encyclopedia']);
    expect(sim.useBuffPill('qi_gathering_pill'), true);
    expect(sim.qiRateNow, closeTo(base * (1 + .5 * 1.03), base * 1e-9));
    sim.s.hp = 1;
    expect(sim.usePill('healing_pill'), true);
    expect(sim.s.hp, closeTo(1 + .30 * sim.hpMaxEff * sim.healFactor * 1.03, 1e-6));
  });

  test('Legend Bearer: +3% Crit Dmg', () {
    final sim = _sim();
    final c0 = sim.critDmg;
    _claim(sim, ['legend_bearer']);
    expect(sim.critDmg, closeTo(c0 + .03, 1e-9));
  });

  test('Patient Cultivator: +1% offline combat efficiency (Spirit Stones per offline kill)', () {
    (double, int) battle(bool patient) {
      final sim = _sim();
      if (patient) _claim(sim, ['patient_cultivator']);
      sim.s
        ..mapIdx = 0
        ..zone = 0
        ..farmMode = true
        ..activity = Activity.battle;
      sim.offline = true;
      final st = sim.s.stones, k = sim.s.kills;
      for (var t = 0.0; t < 60; t += combatTick) {
        sim.s.hp = sim.hpMaxEff; // never retreat
        sim.step(combatTick);
        sim.events.clear();
      }
      return (sim.s.stones - st, sim.s.kills - k);
    }

    final (st0, k0) = battle(false);
    final (st1, k1) = battle(true);
    expect(k0, greaterThan(0));
    expect(k1, k0, reason: 'the bonus does not change the fights');
    expect(st1, closeTo(st0 * 1.01, st0 * 1e-9));
  });

  test('Stubborn Heart / Heaven-Defying: +2% / +1% breakthrough chance, each a line of the F03 breakdown', () {
    final s = GameState()
      ..realm = 2
      ..level = 9; // QS 9: the FE gate, base 80%
    s.qiMax = s.qi = qiCap(2, 9) * 1.5;
    final sim = Sim(s)..addItem('foundation_pill');
    expect(sim.gateChance, closeTo(.80, 1e-9));
    _claim(sim, ['stubborn_heart', 'heaven_defying']);
    expect(sim.gateChance, closeTo(.83, 1e-9));
    final parts = {for (final p in sim.gateChanceBreakdown()) if (p.kind == 'honour') p.label: p.value};
    expect(parts, {achById('stubborn_heart').name: .02, achById('heaven_defying').name: .01});
    sim.s.insight = 30; // far past 100%
    expect(sim.gateChance, btChanceCap, reason: 'the cap still holds');
  });

  test('Bitter Lesson: +10% injury recovery speed (every new injury lasts 1 / 1.1 as long)', () {
    final sim = _sim();
    final t0 = sim.injurySeconds;
    _claim(sim, ['bitter_lesson']);
    expect(sim.injurySeconds, closeTo(t0 / 1.1, 1e-9));
    expect(sim.injuryLength(injuryStackSeconds), closeTo(injuryStackSeconds / 1.1, 1e-9), reason: 'Qi Deviation, body and tribulation injuries');
  });

  test('Grandmaster of the Body: +5% to the bonus of an exercise at mastery 99 (others unchanged)', () {
    final sim = _sim();
    sim.s.mastery['stone_lifting'] = 99; // +1% DEF per level
    sim.s.mastery['waterfall_endurance'] = 98; // +1% HP per level
    final def0 = sim.masteryBonus('def'), hp0 = sim.masteryBonus('hp');
    _claim(sim, ['grandmaster_body']);
    expect(sim.masteryBonus('def'), closeTo(def0 * 1.05, 1e-9));
    expect(sim.masteryBonus('hp'), closeTo(hp0, 1e-12), reason: 'mastery 98 is not 99');
  });

  test('Bath Lover: +10% bath duration', () {
    final sim = _sim();
    _claim(sim, ['bath_lover']);
    expect(sim.useBath('medicinal_bath', free: true), true);
    expect(sim.s.bathLeft, closeTo(baths['medicinal_bath']!.seconds * 1.10, 1e-9));
  });

  test('Perfect Routine: +5% base regen (HP while Meditating)', () {
    double gain(bool perfect) {
      final sim = _sim();
      if (perfect) _claim(sim, ['perfect_routine']);
      sim.s.activity = Activity.meditate;
      sim.s.hp = sim.hpMaxEff * .5;
      final h = sim.s.hp;
      sim.step(combatTick);
      return sim.s.hp - h;
    }

    final g0 = gain(false);
    expect(g0, greaterThan(0));
    expect(gain(true), closeTo(g0 * 1.05, g0 * 1e-9));
    final sim = _sim();
    _claim(sim, ['perfect_routine']);
    expect(sim.baseRegenNow, closeTo(baseRegen * 1.05, 1e-12));
  });

  test("Boss Hunter / Bane of Beasts / Heaven's Executioner: +2% / +3% / +5% damage to bosses", () {
    final (b0, _, _) = _bossBlows(const []);
    final (b1, _, _) = _bossBlows(const ['boss_hunter', 'bane_of_beasts', 'heavens_executioner']);
    expect(b1, closeTo(b0 * 1.10, b0 * 1e-9));
  });

  test("Viper's Bane: +1% Wood resist (hits from the Wood boss)", () {
    final (_, h0, _) = _bossBlows(const []);
    final (_, h1, _) = _bossBlows(const ['vipers_bane']);
    expect(h1, closeTo(h0 * .99, h0 * 1e-9));
  });

  test('Five Phases: +2% damage of an elemental blow (none for an element-less method)', () {
    final (b0, _, e0) = _bossBlows(const [], method: 'nine_suns'); // Fire vs Wood: neutral
    final (b1, _, e1) = _bossBlows(const ['five_phases'], method: 'nine_suns');
    expect(e1, closeTo(e0 + .02, 1e-9));
    expect(b1, closeTo(b0 * e1 / e0, b0 * 1e-9));
    final (n0, _, _) = _bossBlows(const []); // Basic Breathing: no element
    final (n1, _, _) = _bossBlows(const ['five_phases']);
    expect(n1, closeTo(n0, n0 * 1e-12));
  });

  test('Untouchable: +1% Dodge (under the 60% cap)', () {
    final sim = _sim();
    final d0 = sim.dodge;
    _claim(sim, ['untouchable']);
    expect(sim.dodge, closeTo(d0 + .01, 1e-12));
    expect(sim.dodge, lessThanOrEqualTo(.60));
  });

  test('Thunder Walker / Thunder-Tempered: +3% lightning resist each, listed by name (cap 90%)', () {
    final sim = _sim(realm: 3, level: 9)..s.tribPending = 'trib1';
    final r0 = sim.tribulationPreview()!.resist;
    _claim(sim, ['thunder_walker']);
    final p = sim.tribulationPreview()!;
    expect(p.resist, closeTo(r0 + .03, 1e-9));
    expect(p.resistParts[achById('thunder_walker').name], .03);
    sim.q.c['tribWon'] = 7;
    expect(sim.equipTitle('Thunder-Tempered'), true);
    expect(sim.tribulationPreview()!.resist, closeTo(r0 + .06, 1e-9));
    expect(sim.tribulationPreview()!.resistParts[titleByName('Thunder-Tempered')!.label], .03);
  });

  test("Lucky Find / Immortal's Favor: +1% / +2% chance a gear drop rolls one rarity up", () {
    final sim = _sim();
    final u0 = sim.dropRarityUp;
    _claim(sim, ['lucky_find', 'immortals_favor']);
    expect(sim.dropRarityUp, closeTo(u0 + .03, 1e-12));
  });

  test('Master Smith: +5 points of enhance success (capped at 100%)', () {
    final sim = _sim();
    final it = sim.addItem('spirit_steel_jian', rarity: Rarity.spirit)!;
    it.enh = 7; // 70%
    final c0 = sim.enhanceQuote(it.uid).chance;
    _claim(sim, ['master_smith']);
    expect(sim.enhanceQuote(it.uid).chance, closeTo(c0 + .05, 1e-9));
    it.enh = 2; // 100%
    expect(sim.enhanceQuote(it.uid).chance, 1.0);
  });

  test('Jack of All Trades: +1 worker slot', () {
    final sim = _sim();
    final n0 = sim.workerSlots;
    _claim(sim, ['jack_of_all']);
    expect(sim.workerSlots, n0 + 1);
    expect(sim.workerViews.where((v) => v.open).length, n0 + 1);
  });

  test('every bonus key of an achievement or title is applied, except the Sect Merit ones (no Sect in v1.0)', () {
    final keys = {for (final a in achievements) ...a.fx.keys, for (final t in titles) ...t.fx.keys};
    expect(keys.difference(honourAppliedKeys), {'sectMerit'});
    expect(honourAppliedKeys.difference(keys), isEmpty, reason: 'no stale keys');
  });
}
