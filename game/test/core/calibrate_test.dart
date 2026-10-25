// Calibration helper, skipped in the normal run (run with CALIBRATE=1 flutter test test/core/calibrate_test.dart). Prints, for each
// map, the reference cultivator's win rate and pace per zone, and the boss damage factor that gives the
// ~60% boss win rate of 03-Economy / 03-Combat-Maps A12 (fold it into BossMech.atkScale).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/sim.dart';

import 'world_helpers.dart';

void main() {
  test('calibration table', () {
    for (var i = 0; i < maps.length; i++) {
      final m = maps[i];
      final row = <String>[];
      for (var z = 0; z < 3; z++) {
        final sim = Sim(refState(m.zones[z].power))..s.mapIdx = i;
        final e = sim.combatEstimate(i, z, fights: 30);
        // Battle step (resume 100% -> retreat 30%) vs the Train step that refills it, in minutes
        final train = (sim.s.resumePct - sim.s.retreatPct) * sim.hpMaxEff / (refillBoost * sim.temperNow) / 60; // boosted refill
        row.add('z${z + 1} win ${(e.winRate * 100).round()}% t ${e.fightTime.toStringAsFixed(1)}s dmg ${(e.dmgPerFight / sim.hpMaxEff * 100).toStringAsFixed(2)}% '
            'battle ${(e.retreatSeconds / 60).toStringAsFixed(0)}m/train ${train.toStringAsFixed(0)}m');
      }
      var lo = 0.2, hi = 3.0;
      double wr(double f) {
        final sim = Sim(refState(m.bossPower))..s.mapIdx = i;
        sim.cr.calibBossDmg = f;
        return sim.combatEstimate(i, 3, fights: 40).winRate;
      }
      for (var k = 0; k < 14; k++) {
        final mid = (lo + hi) / 2;
        if (wr(mid) > 0.6) {
          lo = mid;
        } else {
          hi = mid;
        }
      }
      final f = (lo + hi) / 2;
      final scale = monsters[m.boss]!.mech!.atkScale;
      // ignore: avoid_print
      print('${m.name}: ${row.join(' | ')} | boss now ${(wr(1) * 100).round()}% -> atkScale ${(scale * f).toStringAsFixed(3)}');
    }
  }, skip: Platform.environment['CALIBRATE'] == null ? 'calibration helper: set CALIBRATE=1 to run' : false);
}
