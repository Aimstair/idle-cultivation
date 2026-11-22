import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

import 'world_helpers.dart';

/// Steps the sim until [done] or [maxSeconds] of game time; returns the seconds used.
double runUntil(Sim sim, bool Function() done, {double maxSeconds = 4 * 3600}) {
  var t = 0.0;
  while (!done() && t < maxSeconds) {
    sim.step(combatTick);
    t += combatTick;
    sim.events.clear();
  }
  return t;
}

/// A hero comfortably above map [i]'s boss (its power point + [over] levels), with Healing Pills.
Sim strongHero(int i, {double over = 3}) {
  final g = maps[i].bossPower + over;
  final s = refState(g);
  if (g > 44) s.hpMax = refHp(g); // past the M1 ceiling: more body instead of levels
  s.hp = s.hpMax;
  final sim = Sim(s)..clock = () => 1760000000000;
  sim.addItem('healing_pill', count: 50);
  if (g > 44) {
    // map 8 sits past GC 9: an Earth T3 sword stands in for the missing levels
    sim.equip(sim.addGear('thunder_crystal_jian', Rarity.earth, ilvl: 4)!.uid);
  }
  return sim;
}

/// The M1 maps (maps 9-17 are M2: test/core/calibrate_m2_test.dart, world_m2_test.dart).
final maps1to8 = maps.take(8).toList();

void main() {
  test('Maps 1-8: data matches the Registry (names, elements, bosses, 24 zones)', () {
    expect(maps.length, 17, reason: 'v1.0: maps 1-8 (M1) and 9-17 (M2)');
    expect([for (final m in maps1to8) m.name], [
      'Misty Bamboo Grove', 'Bandit Pass', 'Moonlit Lake', 'Ember Hills', 'Old Sect Ruins', 'Thunder Peak', 'Poison Marsh', 'Frozen Abyss',
    ]);
    expect([for (final m in maps1to8) monsters[m.boss]!.name], [
      'Bamboo Viper King', 'Bandit Chief Zhao', 'Lake Serpent', 'Flame Ape', 'Fallen Elder', 'Thunder Hawk', 'Thousand-Year Toad', 'Frost Qilin',
    ]);
    expect([for (final m in maps1to8) m.element],
        [Elem.wood, Elem.metal, Elem.water, Elem.fire, Elem.earth, Elem.metal, Elem.wood, Elem.water]);
    expect(maps1to8.fold<int>(0, (a, m) => a + m.zones.length), 24);
    for (final m in maps1to8) {
      // zones get harder along the map; the boss sits past zone 3
      expect(m.zones[0].power < m.zones[1].power && m.zones[1].power < m.zones[2].power && m.zones[2].power < m.bossPower, true, reason: m.name);
    }
  });

  test('A strong hero clears map 1 by Auto-Advance, beats the boss and unlocks map 2 + the Hermitage', () {
    final sim = strongHero(0);
    final s = sim.s;
    expect(sim.mapUnlocked(1), false);
    expect(sim.travel(0), true);
    final jade0 = s.jade, stones0 = s.stones;
    final sawEvents = <String>{};
    var t = 0.0;
    while (!s.bossesCleared.contains('map01') && t < 3 * 3600) {
      sim.step(combatTick);
      t += combatTick;
      sawEvents.addAll(sim.events.map((e) => e.type));
      sim.events.clear();
    }
    expect(s.bossesCleared, contains('map01'));
    expect(sim.winsOn(0), [20, 20, 20]);
    expect(sawEvents, containsAll(['zoneCleared', 'bossUnlocked', 'firstClear', 'bossDefeated', 'mapUnlocked', 'groundUnlocked']));
    // first clear: 50 Jade, 100 stones, Spirit Iron Jian, Vine Bind (03-Combat-Maps Map 1)
    expect(s.jade - jade0, 50);
    expect(s.stones - stones0, greaterThan(100));
    expect(s.bag.any((i) => i.defId == 'iron_jian' && i.rarity == Rarity.spirit), true);
    expect(s.knownArts, contains('vine_bind'));
    expect(s.artSlots[0], 'vine_bind');
    expect(s.firstClears, ['map01']);
    expect(s.unlockedGrounds, contains('bamboo_hermitage'));
    expect(sim.mapUnlocked(1), true);
    expect(s.zone, 2, reason: 'Boss Farm: stays in zone 3');
    expect(s.bossRespawn, closeTo(bossRespawnSeconds, 1));
    expect(sim.bossReady, false);
    // the boss respawns after 10 min of battling in zone 3 and is auto-fought; first-clear rewards don't repeat
    final kills0 = s.bossKills['map01'] ?? 0;
    final jade1 = s.jade;
    runUntil(sim, () => (s.bossKills['map01'] ?? 0) > kills0 || s.activity != Activity.battle && !s.routineReturnToBattle,
        maxSeconds: 900);
    expect(s.bossKills['map01'], kills0 + 1);
    expect(s.jade, jade1);
  });

  test('Every map 1-8 can be cleared by a hero above its boss, and each boss opens the next map', () {
    for (var i = 0; i < 8; i++) {
      final sim = strongHero(i);
      final s = sim.s;
      // previous bosses cleared (the chain)
      for (var j = 0; j < i; j++) {
        s.bossesCleared.add(maps[j].id);
        s.firstClears.add(maps[j].id);
      }
      expect(sim.mapUnlocked(i), true, reason: maps[i].name);
      expect(sim.travel(i), true);
      runUntil(sim, () => s.bossesCleared.contains(maps[i].id), maxSeconds: 3 * 3600);
      expect(s.bossesCleared, contains(maps[i].id), reason: '${maps[i].name} not cleared');
      if (i + 1 < maps.length) expect(sim.mapUnlocked(i + 1), true);
      expect(s.unlockedGrounds, contains(maps[i].unlockGround));
    }
  });

  test('Death resets the current zone to 0/20; a lost boss fight returns to zone 3 with a 10 s cooldown', () {
    final s = refState(8)
      ..zone = 1
      ..zoneWins = [20, 6, 0];
    final sim = Sim(s);
    sim.advance(1);
    s.hp = -Balance.unit;
    sim.advance(0.1);
    expect(s.zoneWins, [20, 0, 0]);
    expect(s.activity, Activity.meditate, reason: 'a Mortal Body (MO 9) rests on Meditate: Train opens at QC 1');
    expect(s.injuries.where((i) => i.type == InjuryType.internalInjury).length, 1);

    // boss: lose -> zone 3, progress kept, cooldown before the next attempt
    final s2 = refState(10)..zoneWins = [20, 20, 20];
    final sim2 = Sim(s2);
    expect(sim2.challengeBoss(), true);
    sim2.advance(1);
    expect(sim2.enemy?.boss, true);
    s2.hp = -Balance.unit;
    sim2.advance(0.1);
    expect(s2.zone, 2);
    expect(s2.zoneWins, [20, 20, 20]);
    expect(sim2.bossReady, false, reason: '10 s between boss attempts');
    sim2.cr.bossCd = 0;
    s2.activity = Activity.battle;
    expect(sim2.bossReady, true);
  });

  test('Retreat keeps progress; 3 consecutive losses fall back one zone (Auto-Advance only)', () {
    final s = refState(8)
      ..zone = 1
      ..zoneWins = [20, 6, 0];
    final sim = Sim(s);
    sim.advance(1);
    s.hp = s.hpMax * 0.2;
    sim.advance(0.1);
    expect(s.activity, Activity.meditate, reason: 'a Mortal Body (MO 9) rests on Meditate: Train opens at QC 1');
    expect(s.zoneWins, [20, 6, 0]);

    final s2 = refState(8)
      ..zone = 1
      ..zoneWins = [20, 6, 0];
    final sim2 = Sim(s2);
    for (var k = 0; k < 3; k++) {
      s2.activity = Activity.battle;
      s2.hp = s2.hpMax;
      sim2.advance(1.2);
      s2.hp = -Balance.unit;
      sim2.advance(0.1);
    }
    expect(s2.zone, 0, reason: 'fell back to the previous zone');
    expect(sim2.events.any((e) => e.type == 'fallback'), true);

    final s3 = refState(8)
      ..zone = 1
      ..zoneWins = [20, 6, 0]
      ..farmMode = true;
    final sim3 = Sim(s3);
    for (var k = 0; k < 3; k++) {
      s3.activity = Activity.battle;
      s3.hp = s3.hpMax;
      sim3.advance(1.2);
      s3.hp = -Balance.unit;
      sim3.advance(0.1);
    }
    expect(s3.zone, 1, reason: 'Farm mode stays');
  });

  test('Farm mode stays in the chosen zone after 20 wins; travel needs an open zone', () {
    final sim = strongHero(0);
    final s = sim.s;
    expect(sim.travel(0, zone: 1), false, reason: 'zone 2 is closed until zone 1 is cleared');
    expect(sim.travel(0, zone: 0, farm: true), true);
    runUntil(sim, () => sim.winsOn(0)[0] >= 20, maxSeconds: 3600);
    runUntil(sim, () => false, maxSeconds: 120);
    expect(s.zone, 0);
    expect(sim.zoneOpen(0, 1), true);
    expect(sim.travel(5), false, reason: 'map 6 is locked');
  });

  test('Healing Pill auto-use below the F11 threshold (default 40%), restoring 30% Max HP', () {
    final s = refState(8);
    final sim = Sim(s);
    expect(s.healPillPct, 0.40);
    sim.addItem('healing_pill', count: 3);
    sim.advance(1.2); // spawn
    s.hp = s.hpMax * 0.35;
    sim.advance(0.1);
    expect(sim.count('healing_pill'), 2);
    expect(s.hp, greaterThan(s.hpMax * 0.6));
    expect(s.activity, Activity.battle);
    // settings apply to every map and clamp to their ranges
    sim.setCombatSettings(healPill: 0.2, retreat: 0.95, resume: 0.5, qiFloor: 2);
    expect(s.healPillPct, 0.2);
    expect(s.retreatPct, 0.9);
    expect(s.resumePct, greaterThan(s.retreatPct));
    expect(s.qiFloor, 1.0);
  });

  test('Signature drops: bad-luck protection guarantees by kill 2 ÷ rate', () {
    final sim = strongHero(0);
    final s = sim.s
      ..zoneWins = [20, 20, 20]
      ..bossesCleared = ['map01']
      ..firstClears = ['map01'];
    s.pity['viper_blood'] = 6; // 30% -> guaranteed on the 7th kill
    final had = sim.count('viper_blood');
    expect(sim.challengeBoss(), true);
    runUntil(sim, () => (s.bossKills['map01'] ?? 0) > 0, maxSeconds: 300);
    expect(sim.count('viper_blood'), had + 1);
    expect(s.pity['viper_blood'], 0);
  });

  test('Power Check and readouts: kills/min, stones/h, drops/h, retreat ETA', () {
    final sim = Sim(refState(maps[0].zones[0].power));
    final e = sim.combatEstimate(0, 0);
    expect(e.winRate, greaterThan(0.9), reason: 'zone 1 at its intended realm ~95%');
    expect(e.killsPerMin, inInclusiveRange(4, 14), reason: 'A11: roughly 6-12 kills/min');
    expect(e.stonesPerHour, closeTo(e.killsPerMin * 60 * 0.5, 1e-6));
    expect(e.dropsPerHour, greaterThan(0));
    expect(sim.retreatEta, greaterThan(0));
    final weak = Sim(refState(4));
    expect(weak.powerCheckColor(0), 'red');
    final strong = strongHero(0, over: 6);
    expect(strong.powerCheckColor(0), 'green');
  });

  test('Bosses: phase 2 and mechanics fire (Viper King shield, Zhao adds, Qilin channel)', () {
    for (final (i, ev) in [(0, 'phase2'), (1, 'addsDown'), (7, 'bossChannel')]) {
      final sim = strongHero(i, over: 1);
      final s = sim.s..mapIdx = i;
      s.zoneWins = [20, 20, 20];
      for (var j = 0; j < i; j++) {
        s.bossesCleared.add(maps[j].id);
      }
      expect(sim.challengeBoss(), true);
      final seen = <String>{};
      var t = 0.0;
      while (t < 150 && (s.bossKills[maps[i].id] ?? 0) == 0 && s.activity == Activity.battle) {
        sim.step(combatTick);
        t += combatTick;
        seen.addAll(sim.events.map((e) => e.type));
        sim.events.clear();
      }
      expect(seen, contains(ev), reason: maps[i].name);
    }
  });
}
