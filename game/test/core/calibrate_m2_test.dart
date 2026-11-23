// M2 world calibration (maps 9-17, D2, D3). The reference cultivator's fights are scale-free: monster HP,
// DEF and hits are fixed multiples of the reference ATK, HP and DEF at the power point, so a fight at any
// point plays out the same. These maps sit past the realms this build may model (NS/SF/VB come with the
// M2 progression work), so the reference fights them at GC 9 (power 44, where both ladders agree) through
// CombatRt.calibPower, and the boss mechanics decide the outcome.
//
// The calibration helper (CALIBRATE=1) prints each boss's atkScale for the ~60% win rate; the checks below
// keep the shipped values in band.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/sim.dart';

import 'world_helpers.dart';

const _g = 44.0;

Sim _ref(int i) => Sim(refState(_g))
  ..s.mapIdx = i
  ..cr.calibPower = _g;

void main() {
  final m2 = [for (var i = 0; i < maps.length; i++) if (maps[i].n >= 9) i];

  test('calibration table (M2 bosses)', () {
    for (final i in m2) {
      final m = maps[i];
      double wr(double f) {
        final sim = _ref(i)..cr.calibBossDmg = f;
        return sim.combatEstimate(i, 3, fights: 60).winRate;
      }

      var lo = 0.1, hi = 4.0;
      for (var k = 0; k < 16; k++) {
        final mid = (lo + hi) / 2;
        if (wr(mid) > 0.6) {
          lo = mid;
        } else {
          hi = mid;
        }
      }
      final f = (lo + hi) / 2;
      final scale = monsters[m.boss]!.mech!.atkScale;
      final zones = [for (var z = 0; z < 3; z++) '${(_ref(i).combatEstimate(i, z, fights: 30).winRate * 100).round()}%'];
      // ignore: avoid_print
      print('${m.name}: zones ${zones.join(' / ')} | boss now ${(wr(1) * 100).round()}% -> atkScale ${(scale * f).toStringAsFixed(3)}');
    }
  }, skip: Platform.environment['CALIBRATE'] == null ? 'calibration helper: set CALIBRATE=1 to run' : false);

  test('M2 bosses sit near the ~60% win rate of their intended realm (A12), zones are farmable', () {
    for (final i in m2) {
      final m = maps[i];
      final boss = _ref(i).combatEstimate(i, 3, fights: 60).winRate;
      expect(boss, inInclusiveRange(0.40, 0.80), reason: '${m.name}: boss win ${(boss * 100).round()}%');
      final z1 = _ref(i).combatEstimate(i, 0, fights: 30).winRate;
      expect(z1, greaterThanOrEqualTo(0.85), reason: '${m.name}: zone 1 win ${(z1 * 100).round()}%');
    }
  });

  test('The M2 ladder matches the M1 reference up to GC 9 and climbs with the realm ATK × past it', () {
    for (final g in [0.0, 12.5, 31.0, 44.0]) {
      expect(refAtk2(g), refAtk(g));
      expect(refHp2(g), refHp(g));
      expect(refDef2(g), refDef(g));
    }
    // NS 1 hits 2.5× GC 9 (01-Realms: ×2.5 per major realm from FE), and HP rises through Silver Marrow
    expect(refAtk2(45) / refAtk2(44), closeTo(15.6 / 6.25, 1e-9));
    for (var g = 45.0; g < 72; g++) {
      expect(refAtk2(g + 1) > refAtk2(g), true, reason: 'ATK g $g');
      expect(refHp2(g + 1) > refHp2(g), true, reason: 'HP g $g');
    }
    expect(refBody2(53), (2, 9));
    expect(refBody2(62), (3, 9));
    expect(refBody2(71), (4, 9));
    // every M2 zone and boss climbs in power (zone 1 < zone 2 < zone 3 < boss) and maps climb in order
    for (final i in m2) {
      final m = maps[i];
      expect(m.zones[0].power < m.zones[1].power && m.zones[1].power < m.zones[2].power && m.zones[2].power < m.bossPower, true);
      expect(m.zones[0].power, powerIndex(m.minRealm, m.minLevel), reason: '${m.name} starts at its range');
    }
  });

  test('M2 zones (balance pass 2026-11-23): Battle steps about an hour on every map, hits sized to the body, the kit factor', () {
    for (final i in m2) {
      final m = maps[i];
      for (var z = 0; z < 3; z++) {
        final g = m.zones[z].power;
        final sim = Sim(refState2(g))..s.mapIdx = i;
        final e = sim.combatEstimate(i, z, fights: 24);
        // the reference (no gear) at the zone's own power point: winnable, and a Battle step from full HP to the
        // 30% retreat point of roughly an hour (it ran from ~50 min on map 9 to ~80 h on map 17 with hits sized
        // to the Tempering rate)
        expect(e.winRate, 1.0, reason: '${m.name} z${z + 1}');
        expect(e.retreatSeconds / 60, inInclusiveRange(35, 110), reason: '${m.name} z${z + 1}: ${(e.retreatSeconds / 60).round()} min');
      }
    }
    // hits keep the GC 9 share of the reference Max HP; zone monsters carry the kit factor, bosses don't
    expect(fieldHitScale2(60), fieldHitScale(44));
    expect(m2KitHp(44), 1.0);
    expect(m2KitHp(45), closeTo(3.0, 1e-9));
    expect(m2KitHp(63), closeTo(4.5, 1e-9));
    final boss = monsters[maps[11].boss]!, mob = monsters[maps[11].zones[0].roster.first]!;
    expect(monsterStats(boss, 57).hp / (monHpK * refAtk2(57) * archetypes[boss.statArchetype]!.hp), closeTo(1, 1e-9));
    expect(monsterStats(mob, 57, field: true).hp / (monHpK * refAtk2(57) * archetypes[mob.statArchetype]!.hp), closeTo(m2KitHp(57), 1e-9));
    // the reference Max HP is the body's: a stage starts at its own base (Silver Marrow 1 at NS 1)
    expect(refHp2(45), greaterThan(hpStartMax(2)));
    expect(refHp2(53), closeTo(refHpCap2(2, 9), 1));
    // boots: SPD x2.5 a tier to T3, x1.2 a tier after
    expect(bootSpdTierScale(3), closeTo(6.25, 1e-9));
    expect(bootSpdTierScale(6), closeTo(6.25 * 1.728, 1e-9));
  });

  test('M2 enemies charge back the boosted regen of the M2 reference body (A2 refill-boost compensation)', () {
    final sim = Sim(refState(44));
    for (final i in m2) {
      final m = maps[i];
      for (final g in [for (final z in m.zones) z.power, m.bossPower]) {
        final want = (refillBoost - 1) * baseRegen * refBodyTemper2(g);
        expect(sim.makeEnemy(m.boss, g).regenComp, closeTo(want, want * 1e-9), reason: '${m.name} g $g');
        expect(sim.makeEnemy(m.zones[0].roster.first, g, field: true).regenComp, closeTo(want, want * 1e-9));
      }
    }
  });

  test('Dungeon bosses: D2-D5 are beatable at their Tier I recommended level', () {
    for (final d in [d2, d3, d4, d5]) {
      final t = d.tiers[0];
      // scale-free: D3-D5 (NS, SF, VB) are checked at the GC 9 point like the maps
      final g = t.power > 44 ? _g : t.power;
      final sim = Sim(refState(g));
      for (final id in [d.miniBoss, d.boss]) {
        final w = sim.duelWinRate(id, g, fights: 30, hpF: dungeonBossHp, dmgF: dungeonBossDmg);
        expect(w, greaterThanOrEqualTo(0.5), reason: '${d.name}: $id from full HP (${(w * 100).round()}%)');
      }
    }
  });
}
