// The integrated balance pass of 2026-11-23 (M2 v1.0): effects that were carried but never applied (Max Qi %,
// the Miner achievements, pets as targets and Earth Wall's Taunt) and the Heart Demon Trial's new rules.
// Pacing itself is checked by test/playthrough/full_playthrough_test.dart; M2 combat by calibrate_m2_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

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

/// Battles zone 1 of map [i] for [seconds]; [taunt] keeps a Taunt up. Returns (hits on you, hits on the pet).
(int, int) _battle(Sim sim, int i, double seconds, {bool taunt = false}) {
  sim.s.mapIdx = i;
  sim.s.zone = 0;
  sim.s.farmMode = true;
  sim.s.activity = Activity.battle;
  var you = 0, pet = 0;
  for (var t = 0.0; t < seconds; t += combatTick) {
    if (taunt) sim.cr.pst['taunt'] = 99;
    sim.s.hp = sim.hpMaxEff; // never retreat
    sim.step(combatTick);
    for (final e in sim.events) {
      if (e.type == 'petHit') pet++;
      if (e.type == 'hit' && e.d['byPlayer'] == false && e.d['dodged'] != true && e.d['mirror'] != true) you++;
    }
    sim.events.clear();
  }
  return (you, pet);
}

void main() {
  test('Max Qi %: Endless Sea raises the stored pool, growth carries it, taking it off lowers Max but keeps current', () {
    final sim = _sim();
    final raw = sim.s.qiMax;
    sim.s.knownMethods.add('endless_sea');
    expect(sim.equipMethod('endless_sea'), true);
    sim.step(combatTick);
    expect(sim.qiMaxBonusMult, closeTo(1.20, 1e-9));
    expect(sim.s.qiMax, closeTo(raw * 1.20, raw * 1e-6));
    // a full pool grows Max at 25% of the rate, x1.2 with the bonus
    sim.s.qi = sim.s.qiMax;
    sim.s.activity = Activity.meditate;
    final m0 = sim.s.qiMax, r = sim.qiRateNow;
    sim.step(1.0);
    expect(sim.s.qiMax - m0, closeTo(growthEfficiency * r * 1.0 * 1.2, r * 1e-3));
    // off again: Max back to the raw pool (current clamped); swapping back and forth gains nothing
    sim.equipMethod('basic_breathing');
    sim.step(combatTick);
    expect(sim.s.qiMaxMult, 1.0);
    expect(sim.s.qi, lessThanOrEqualTo(sim.s.qiMax));
    final rawNow = sim.s.qiMax;
    for (var i = 0; i < 5; i++) {
      sim.equipMethod('endless_sea');
      sim.step(combatTick);
      sim.equipMethod('basic_breathing');
      sim.step(combatTick);
    }
    expect(sim.s.qiMax, lessThan(rawNow * 1.001));
    // saved with the pool
    sim.equipMethod('endless_sea');
    sim.step(combatTick);
    expect(GameState.fromJson(sim.s.toJson()).qiMaxMult, closeTo(1.2, 1e-9));
  });

  test('Miner I-IV speed up Mining jobs (recorded but not applied before)', () {
    final sim = _sim();
    final job = Job('mining', miningNodes.first.id);
    final t0 = sim.jobActionSeconds(job);
    sim.q.achDone.addAll(['miner_1', 'miner_2']);
    sim.claimAchievement('miner_1');
    sim.claimAchievement('miner_2');
    expect(sim.gatherSpeedMult('mining'), closeTo(1.05, 1e-9));
    expect(sim.jobActionSeconds(job), closeTo(t0 / 1.05, 1e-9));
  });

  test('pets are struck by enemies; a Taunt (Earth Wall) draws every hit to you', () {
    final sim = _sim();
    expect(sim.grantPet('p02'), 'new');
    expect(sim.activePet, isNotNull);
    final (you, pet) = _battle(sim, 8, 600);
    expect(pet / (you + pet), closeTo(petTargetChance, 0.08), reason: 'you $you, pet $pet');
    final (you2, pet2) = _battle(sim, 8, 300, taunt: true);
    expect(pet2, 0);
    expect(you2, greaterThan(0));
    expect(tauntArts, contains('earth_wall'));
  });

  test('Heart Demon: the mirror wears your gear, carries half your pills, the Ward cuts its Max HP; F21 simulates the duel', () {
    final sim = _sim(realm: 6, level: 9)
      ..s.bodyStage = 3
      ..s.bodyLayer = 5
      ..s.tribPending = 'trib4';
    sim.addItem(healingPill, count: 7);
    sim.addItem(heartDemonWardPill);
    final p = sim.tribulationPreview()!;
    expect(p.mirror!.hpMax, closeTo(0.9 * sim.hpMaxEff * (1 - heartDemonWardHp), 1e-6));
    expect(p.survival, inInclusiveRange(0.0, 1.0));
    // the estimate is cached and never moves the game's RNG
    final rng0 = sim.s.rng.s;
    expect(sim.tribulationPreview()!.survival, p.survival);
    expect(sim.s.rng.s, rng0);
    expect(sim.startTribulation(), true);
    final m = sim.trib!.mirror!;
    expect(m.v['pill:$healingPill'], 3, reason: 'half of 7, rounded down');
    expect(m.hpMax, closeTo(0.9 * sim.hpMaxEff * (1 - heartDemonWardHp), 1e-6));
    expect(heartDemonFuryStep, Tunables.get('heart_demon_fury'));
  });
}
