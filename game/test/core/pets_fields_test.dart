// Pets (content/09-Pets) and Spirit Fields + Farming (content/10-Spirit-Fields): unlocks, slots,
// passives, assists in battle, feeding and evolution, eggs, capture pity; plots, planting, growth,
// harvest, seed return, cross-pollination, fertilizer, offline parity and the uncapped real time;
// save round-trip and old saves.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:idle_cultivation/core/state/save_codec.dart';

const _now = 1760000000000;

Sim _sim({int realm = 4, int level = 1, int? best}) {
  final s = GameState()
    ..realm = realm
    ..level = level
    ..bodyStage = 1
    ..bodyLayer = 1;
  s.bestLadder = best ?? ladderPos(realm, level);
  s.qiMax = s.qi = qiCap(realm, level);
  s.hpMax = s.hp = 10000;
  return Sim(s)..clock = () => _now;
}

Sim _petSim() => _sim(best: ladderPos(5, 1));

void main() {
  group('pets', () {
    test('unlock at NS 1 (deepest realm), passive slots at SF 1 and VB 1', () {
      expect(_sim().petsUnlocked, false);
      final sim = _petSim();
      expect(sim.petsUnlocked, true);
      expect([for (var i = 0; i < 4; i++) sim.petSlotOpen(i)], [true, true, false, false]);
      sim.s.bestLadder = ladderPos(7, 1);
      expect(sim.petSlotOpen(3), true);
      expect(pets.length, petRosterSize);
    });

    test('the first pet becomes active; duplicates add Bond up to 5, then Beast Cores', () {
      final sim = _petSim();
      expect(sim.grantPet('p02'), 'new');
      expect(sim.s.pets.active, 'p02');
      for (var i = 0; i < 5; i++) {
        expect(sim.grantPet('p02'), 'bond');
      }
      expect(sim.ownedPet('p02')!.bond, 5);
      final cores = sim.count('beast_core_t1');
      expect(sim.grantPet('p02'), 'cores');
      expect(sim.count('beast_core_t1'), cores + petDuplicateCores);
    });

    test('passive = base × stage × (1 + 1%/level in the stage) × (1 + 10%/Bond); slotted pets raise rates', () {
      final sim = _petSim();
      sim.grantPet('p08'); // Frost Qilin Cub: +8% Qi, +5% HP
      final p = sim.ownedPet('p08')!..level = 24;
      expect(sim.petPassive(p)['qi'], closeTo(.08 * 1.24, 1e-9));
      expect(sim.petPassive(p)['hp'], closeTo(.05 * 1.24, 1e-9));
      p
        ..stage = 2
        ..level = 38
        ..bond = 2;
      expect(sim.petPassive(p)['qi'], closeTo(.08 * 1.5 * 1.08 * 1.2, 1e-9));
      final q0 = sim.qiRateNow;
      sim.setPetRole('p08', 'rest');
      expect(sim.qiRateNow, lessThan(q0));
      expect(sim.qiRateNow * sim.petMult('qi'), closeTo(sim.qiRateNow, 1e-9)); // nothing slotted -> ×1
      sim.setPetRole('p08', 'passive');
      expect(sim.s.pets.passive.first, 'p08');
      expect(sim.qiRateNow, closeTo(q0, 1e-9));
    });

    test('roles: active, passive and rest swap cleanly', () {
      final sim = _petSim();
      sim.grantPet('p02');
      sim.grantPet('p01');
      expect(sim.s.pets.active, 'p02');
      expect(sim.setPetRole('p01', 'passive'), true);
      expect(sim.setPetRole('p01', 'active'), true);
      expect(sim.s.pets.active, 'p01');
      expect(sim.s.pets.passive.first, 'p02'); // the old active pet took the passive slot
      expect(sim.setPetRole('p02', 'rest'), true);
      expect(sim.petRole('p02'), 'rest');
      expect(sim.setPetRole('p02', 'passive', slot: 1), false); // slot 2 opens at SF 1
    });

    test('feeding: food tier bonus, cores at 25% of same-tier food, stage cap, Max picks the next level', () {
      final sim = _petSim();
      sim.grantPet('p02'); // T1
      final p = sim.ownedPet('p02')!;
      expect(sim.petFoodXp(p, 'spirit_beast_feast'), 1500); // T3 food on a T1 pet: +50%
      expect(sim.petFoodXp(p, 'beast_chow'), 100);
      expect(sim.petFoodXp(p, 'beast_core_t3'), 250);
      expect(sim.petFoodXp(p, 'beast_growth_pill'), 2000);
      expect(petXpToNext(28), closeTo(478, .5));
      sim.addItem('beast_chow', count: 50);
      expect(sim.petFeedMaxCount(p, 'beast_chow'), 1); // 1 → 2 needs 22.4 XP
      sim.addItem('beast_growth_pill', count: 20);
      expect(sim.feedPet('p02', 'beast_growth_pill', 20), true);
      expect(p.level, petStageCap[0]); // capped at 30, the rest is lost
      expect(p.xp, 0);
      expect(sim.feedPet('p02', 'beast_chow', 1), false); // at the cap: evolve first
    });

    test('evolution: level, Beast Cores (tier + 1) ×20 and the +5 enhance cost in stones', () {
      final sim = _petSim();
      sim.grantPet('p02');
      final p = sim.ownedPet('p02')!..level = 30;
      final reqs = sim.petEvolveReqs(p);
      expect(reqs.map((r) => r.kind), ['level', 'item', 'stones']);
      expect(reqs[1].item, 'beast_core_t2');
      expect(reqs[1].need, 20);
      expect(reqs[2].need, 420); // enhanceStones[+5] at T1
      expect(sim.evolvePet('p02'), false);
      sim.addItem('beast_core_t2', count: 36);
      sim.s.stones = 48200;
      expect(sim.evolvePet('p02'), true);
      expect(p.stage, 2);
      expect(sim.count('beast_core_t2'), 16);
      expect(sim.s.stones, 48200 - 420);
      expect(sim.petEvolveReqs(p).last.item, 'moon_pearl'); // Stage 3: the signature material ×5
    });

    test('eggs hatch in the Incubator after 1 h × tier into the egg pool', () {
      final sim = _petSim();
      sim.addItem(eggId(3));
      expect(sim.incubate(), true);
      expect(sim.incubatorFree, false);
      sim.advance(3 * 3600 - 10);
      expect(sim.petsOwned, 0);
      sim.advance(20);
      expect(sim.petsOwned, 1);
      expect(sim.eggPool(3).map((p) => p.id), containsAll(['p01', 'p02', 'p06', 'p07']));
      expect(sim.eggPool(3).map((p) => p.id), isNot(contains('p14')));
      expect(sim.eggPool(3).map((p) => sim.ownedPet(p.id) != null).contains(true), true);
    });

    test('capture: Spirit rarity doubles after 50 kills and is guaranteed by 150 (per boss, kept)', () {
      final sim = _petSim();
      sim.s.frng = Rng(1);
      final loot = <Map<String, dynamic>>[];
      var kills = 0;
      while (sim.ownedPet('p03') == null && kills < 200) {
        sim._testCapture('viper_king', loot);
        kills++;
      }
      expect(kills, lessThanOrEqualTo(captureRules[Rarity.spirit]!.guaranteedBy));
      expect(sim.s.pets.pity['p03'], 0);
      // no capture before Pets unlock
      final early = _sim();
      early._testCapture('viper_king', loot);
      expect(early.s.pets.pity, isEmpty);
    });

    test('a healer heals in battle and lengthens the Battle step (pushes back the retreat point)', () {
      double battleSeconds(bool pet) {
        final s = GameState()
          ..realm = 1
          ..level = 6
          ..bodyStage = 0
          ..bodyLayer = 3 // a light body: with the x4 refill boost (2026-10-25) Copper Skin 6 never retreats here
          ..activity = Activity.battle
          ..autoRoutine = false
          ..bestLadder = ladderPos(5, 1);
        s.qiMax = s.qi = qiCap(1, 6);
        s.hpMax = hpCap(0, 3);
        final sim = Sim(s)..clock = () => _now;
        s.hp = sim.hpMaxEff;
        s.mapWins['map01'] = [20, 20, 0];
        s.mapIdx = 0;
        s.zone = 2;
        s.farmMode = true;
        if (pet) {
          sim.grantPet('p02');
          sim.ownedPet('p02')!
            ..stage = 3
            ..level = 60;
        }
        var t = 0.0;
        while (s.activity == Activity.battle && t < 3 * 3600) {
          sim.advance(1);
          t += 1;
        }
        return t;
      }

      final without = battleSeconds(false), withPet = battleSeconds(true);
      expect(withPet, greaterThan(without));
    });

    test('damage assists hurt the enemy on their cooldown', () {
      final sim = _petSim();
      sim.grantPet('p05'); // Flame Ape Youngling: Smash 120% every 6 s
      final e = sim.makeEnemy(maps[0].zones[0].roster.first, maps[0].zones[0].power, field: true)..hp = 1e9;
      e.hpMax = 1e9;
      final hp0 = e.hp;
      sim._testPetTick(e, 5.9);
      expect(e.hp, hp0);
      sim._testPetTick(e, 0.2);
      expect(e.hp, lessThan(hp0));
      expect(sim.petRt.casts, 1);
    });
  });

  group('spirit fields', () {
    test('open at GC 1 with plots 1-2 and the starter seeds', () {
      final early = _sim(realm: 3);
      early.advance(1);
      expect(early.fieldsUnlocked, false);
      expect(early.s.fields.started, false);
      final sim = _sim()..advance(0.1);
      expect(sim.fieldsUnlocked, true);
      expect([for (var i = 0; i < 9; i++) sim.plotState(i)].take(3), ['empty', 'empty', 'locked']);
      expect(sim.count('seed_spirit_grass'), starterSeeds);
      expect(sim.count('seed_spirit_rice'), starterSeeds);
    });

    test('plant, grow 30 min, harvest 4-6 Spirit Grass + 1-2 seeds and Farming XP', () {
      final sim = _sim()..ensureFields();
      expect(sim.plant(0, 'spirit_grass'), true);
      expect(sim.plant(0, 'spirit_grass'), false); // occupied
      expect(sim.plant(1, 'fire_lotus'), false); // Farming 15
      expect(sim.plotState(0), 'growing');
      sim.advance(29 * 60);
      expect(sim.plotState(0), 'growing');
      sim.advance(61);
      expect(sim.plotState(0), 'ready');
      expect(sim.fieldsReadyCount, 1);
      final got = sim.harvest(0)!;
      expect(got['spirit_grass'], inInclusiveRange(4, 6));
      expect(got['seed_spirit_grass'], inInclusiveRange(1, 2));
      expect(sim.plotState(0), 'empty');
      expect(sim.skillXpInto('farming'), 25); // plant 5 + harvest 20
    });

    test('plots cost stones at their Farming level; tend, residue and soil change the cycle', () {
      final sim = _sim()..ensureFields();
      sim.s.stones = 1e6;
      expect(sim.buyPlotBlock(2), 'Needs Farming 5');
      sim.s.skillLv['farming'] = 5;
      expect(sim.buyPlot(2), true);
      expect(sim.s.stones, 1e6 - 150000);
      sim.plant(0, 'spirit_rice');
      final left = sim.s.fields.plots[0].left;
      expect(sim.tend(0), true);
      expect(sim.tend(0), false);
      expect(sim.s.fields.plots[0].left, closeTo(left * .9, 1e-6));
      sim.addItem('pill_residue', count: 2);
      expect(sim.fertilizeAll(), 1);
      expect(sim.s.fields.plots[0].residue, true);
      expect(sim.s.fields.plots[0].total, closeTo(3600 * .9, 1e-6));
    });

    test('cross-pollination drops the next-higher seed from a different neighbour', () {
      final sim = _sim()..ensureFields();
      sim.s.skillLv['farming'] = 15;
      sim.addItem('seed_fire_lotus');
      sim.plant(0, 'spirit_grass');
      sim.plant(1, 'fire_lotus');
      expect(sim.crossHint!.target, 'purple_cloud_grass');
      expect(sim.crossHint!.chance, .03);
      var seeds = 0;
      for (var k = 0; k < 400; k++) {
        sim.s.fields.plots[0]
          ..herb = 'spirit_grass'
          ..left = 0;
        sim.s.fields.plots[1]
          ..herb = 'fire_lotus'
          ..left = 100;
        seeds += sim.harvest(0)!['seed_purple_cloud_grass'] ?? 0;
      }
      expect(seeds, inInclusiveRange(2, 30)); // ~3% of 400
    });

    test('Farming 50 auto-harvests and replants; offline parity (analytic vs replay) and no offline cap', () {
      GameState mk() {
        final sim = _sim()..ensureFields();
        sim.s.skillLv['farming'] = 50;
        sim.s.activity = Activity.meditate;
        sim.addItem('seed_spirit_grass', count: 3);
        sim.plant(0, 'spirit_grass');
        sim.plant(1, 'spirit_rice');
        return sim.s;
      }

      final a = Sim(GameState.fromJson(jsonDecode(jsonEncode(mk().toJson())) as Map<String, dynamic>))..clock = () => _now;
      final b = Sim(GameState.fromJson(jsonDecode(jsonEncode(mk().toJson())) as Map<String, dynamic>))..clock = () => _now;
      final sa = a.simulateOffline(3 * 3600);
      final sb = b.simulateOffline(3 * 3600, fine: true);
      expect(a.count('spirit_grass'), b.count('spirit_grass'));
      expect(a.count('spirit_rice'), b.count('spirit_rice'));
      expect(a.skillXpInto('farming'), closeTo(b.skillXpInto('farming'), 1e-6));
      expect(sa.lifeSkills['farming']!['spirit_grass'], sb.lifeSkills['farming']!['spirit_grass']);
      expect(a.count('spirit_grass'), greaterThan(20)); // ~6 cycles of 4-6
      // 20 h away: workers stop at the 8 h cap, fields keep growing
      final c = Sim(GameState.fromJson(jsonDecode(jsonEncode(mk().toJson())) as Map<String, dynamic>))..clock = () => _now;
      final d = Sim(GameState.fromJson(jsonDecode(jsonEncode(mk().toJson())) as Map<String, dynamic>))..clock = () => _now;
      c.simulateOffline(8 * 3600);
      d.simulateOffline(20 * 3600);
      expect(d.count('spirit_rice'), greaterThan(c.count('spirit_rice')));
    });

    test('ripe crops never wither and Alchemy names the fields as the herb source', () {
      final sim = _sim()..ensureFields();
      sim.plant(0, 'spirit_grass');
      sim.advance(10 * 3600);
      expect(sim.plotState(0), 'ready');
      expect(sim.ingredientSource('spirit_grass'), 'Spirit Fields · Farming 1');
    });
  });

  group('save', () {
    test('pets and fields round-trip in the eternal part of save v2', () {
      final sim = _petSim();
      sim.grantPet('p02');
      sim.grantPet('p08');
      sim.setPetRole('p08', 'passive');
      sim.ownedPet('p02')!
        ..level = 28
        ..xp = 440
        ..bond = 2;
      sim.addItem(eggId(3));
      sim.incubate();
      sim.s.pets.pity['p09'] = 61;
      sim.ensureFields();
      sim.plant(0, 'spirit_grass');
      sim.s.fields.plots[0].tended = true;
      final raw = SaveCodec.encode(sim.s, savedAt: 1);
      final back = SaveCodec.decode(raw);
      expect(back.pets.owned.map((p) => p.id), ['p02', 'p08']);
      expect(back.pets.active, 'p02');
      expect(back.pets.passive.first, 'p08');
      expect(back.pets.pet('p02')!.bond, 2);
      expect(back.pets.pet('p02')!.xp, 440);
      expect(back.pets.incubator.single.tier, 3);
      expect(back.pets.pity['p09'], 61);
      expect(back.fields.plots[0].herb, 'spirit_grass');
      expect(back.fields.plots[0].tended, true);
      expect(back.fields.started, true);
      expect(back.frng.s, sim.s.frng.s);
      final doc = jsonDecode(raw) as Map;
      expect((doc['eternal'] as Map).keys, containsAll(['pets', 'fields', 'frng']));
    });

    test('an M0 save loads with no pets and no fields', () {
      final s = SaveCodec.decode(File('test/fixtures/saves/v1_m0.json').readAsStringSync());
      final sim = Sim(s);
      expect(s.pets.owned, isEmpty);
      expect(s.fields.started, false);
      expect(sim.petsUnlocked, false);
      sim.advance(5);
      expect(sim.petMult('qi'), 1);
    });
  });
}

extension on Sim {
  void _testCapture(String boss, List<Map<String, dynamic>> loot) => debugPetCapture(boss, loot);
  void _testPetTick(Enemy e, double dt) => debugPetTick(e, dt);
}
