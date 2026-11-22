// The server's leaderboard rules (tool/supabase/003_leaderboard_rules.g.sql, read by lb_check in
// 002_leaderboards.sql) must be the ones the game's balance gives today (lib/core/rules/leaderboard_rules.dart).
// If this fails after a balance change: `dart run tool/gen_leaderboard_rules.dart` in game/, commit, and
// paste 003 into Supabase -> SQL Editor -> Run.

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/rules/leaderboard_rules.dart';
import 'package:idle_cultivation/core/sim.dart';

const _regen = 'run `dart run tool/gen_leaderboard_rules.dart` in game/ and paste 003_leaderboard_rules.g.sql into Supabase';

void main() {
  test('the generated JSON and SQL are up to date with the balance', () {
    final json = File('tool/supabase/leaderboard_rules.g.json').readAsStringSync().replaceAll('\r\n', '\n');
    expect(json, leaderboardRulesJson(), reason: _regen);
    final sql = File('tool/supabase/003_leaderboard_rules.g.sql').readAsStringSync().replaceAll('\r\n', '\n');
    expect(sql, leaderboardRulesSql(), reason: _regen);
    final m = RegExp(r'\$rules\$\n([\s\S]*)\n\$rules\$').firstMatch(sql);
    expect(jsonDecode(m!.group(1)!), jsonDecode(json), reason: 'the SQL carries the same rules');
  });

  test('rules shape: one entry per ladder position up to the VB 9 ceiling, growing', () {
    final r = leaderboardRules();
    expect(r['maxLadder'], ladderPos(realmCeiling, 9));
    expect(r['maxLadder'], 71, reason: 'VB 9 in v1.0; when Mahayana ships, regenerate');
    for (final k in ['frontierDays', 'powerRef']) {
      final xs = (r[k] as List).cast<double>();
      expect(xs.length, lbMaxLadder + 1, reason: k);
      for (var i = 1; i < xs.length; i++) {
        expect(xs[i], greaterThanOrEqualTo(xs[i - 1]), reason: '$k[$i]');
      }
    }
    expect(lbFrontierDays(ladderPos(7, 1)), Balance.realmTargetDayFastest[7], reason: 'VB 1 on the fastest route');
    expect(r['towerUnlockLadder'], ladderPos(towerRealm, towerLevel));
    expect(r['towerRec1'], closeTo(refCombatPower(towerBasePower), refCombatPower(towerBasePower) * 1e-6));
    expect(r['seasonWeeks'], rankSeasonWeeks);
  });

  test('the season epoch week is the SQL test fixture (Monday 2026-11-23 = week 2969)', () {
    // tool/supabase/tests/leaderboards_test.sql asserts lb_week('2026-11-23') = 2969, the Dart weekIndex
    expect(weekIndex(DateTime.utc(2026, 11, 23).millisecondsSinceEpoch), 2969);
    expect(weekIndex(DateTime.utc(2026, 11, 29, 23, 59, 59).millisecondsSinceEpoch), 2969);
    expect(weekIndex(DateTime.utc(2026, 11, 30).millisecondsSinceEpoch), 2970);
  });

  test('honest players stay under the power cap (typical-player bot to VB, measured 2026-11-23)', () {
    // (best ladder position, combat power) at the bot's highest power/reference points, seeds 3 and 1
    // (test/playthrough/bot.dart on the recommended route): the body a stage ahead at GC 9, Jade Flesh at SF 9.
    const measured = [(35, 2.66e6), (44, 1.53e7), (44, 9.02e7), (53, 2.86e8), (62, 4.43e9), (65, 8.05e9)];
    for (final (p, power) in measured) {
      final cap = lbPowerRef(p) * lbPowerSlack;
      expect(power, lessThan(cap / 3), reason: 'ladder $p: ${power.toStringAsExponential(2)} vs cap ${cap.toStringAsExponential(2)}');
    }
  });

  test('a gear-less cultivator at each realm, body at the realm\'s usual stage, is far under the cap', () {
    for (var p = 9; p <= lbMaxLadder; p += 4) {
      final r = p ~/ 9, l = p % 9 + 1;
      final st = GameState()
        ..realm = r
        ..level = l
        ..bestLadder = p
        ..bodyStage = (r - 3).clamp(0, bodyStages.length - 1)
        ..bodyLayer = 9;
      st.hpMax = hpCap(st.bodyStage, 9);
      st.hp = st.hpMax;
      st.qiMax = qiCap(r, l);
      final power = Sim(st).combatPower;
      expect(power, lessThan(lbPowerRef(p) * lbPowerSlack / 4), reason: 'ladder $p');
      expect(power, greaterThan(lbPowerRef(p) * .02), reason: 'ladder $p: the reference tracks the real formula');
    }
  });

  test('tower: the recommended floor for a power is always allowed', () {
    for (final power in [2e6, 2e7, 5e8, 8e9]) {
      // the highest floor whose recommendation the power meets (F19 "Safe")
      var f = 1;
      while (refCombatPower(towerBasePower) * math.pow(towerFloorMult, f) <= power) {
        f++;
      }
      final maxFloor = 1 + math.log(power * lbTowerSlack / refCombatPower(towerBasePower)) / math.log(towerFloorMult);
      expect(f, lessThan(maxFloor), reason: 'power $power');
      expect(maxFloor - f, greaterThan(10), reason: 'room for elements and arts');
    }
  });

  test('realm: the fastest route itself (and 2.5x faster) is never flagged', () {
    for (var p = 1; p <= lbMaxLadder; p++) {
      final days = lbFrontierDays(p);
      expect(days * lbRealmSlack - lbRealmGraceDays, lessThanOrEqualTo(days), reason: 'ladder $p');
    }
    // the typical bot reached VB 1 on day ~24 with ~12 days of play (offline nights beyond the cap don't count)
    expect(lbFrontierDays(ladderPos(7, 1)) * lbRealmSlack, lessThan(12));
  });
}
