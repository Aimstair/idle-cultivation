// Achievement bonuses that were recorded but never applied (content/11-Quests-Achievements §4): each one now
// moves the stat it names. Farmer (growth), Alchemist (pill success), Smith (forge quality), Recycler
// (salvage), Dungeon Diver (a stored entry), Secret Realm Conqueror (all stats), Beast Tamer / Menagerie (pet
// stats), Scholar (Comprehension), Pill Encyclopedia (pill effect), Legend Bearer (Crit Dmg) and Patient
// Cultivator (offline combat). The Sect Merit ones wait for the Sect (not in v1.0).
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

  test('every bonus key of an achievement is applied, except the Sect Merit ones (no Sect in v1.0)', () {
    const wired = {
      'growSpeed', 'pillSuccess', 'forgeQuality', 'salvage', 'entryCap', 'all', 'petStats', 'comprehension', 'pillEffect',
      'critDmg', 'offline', //
    };
    expect(honourAppliedKeys.containsAll(wired), true);
    expect(honourAppliedKeys.contains('sectMerit'), false);
  });
}
