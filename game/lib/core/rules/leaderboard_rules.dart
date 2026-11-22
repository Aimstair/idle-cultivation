// The leaderboard plausibility rules (13-Sect-Events §3 "Anti-cheat"), read by the server's `lb_check`
// (tool/supabase/002_leaderboards.sql) from lb_config 'rules'. They are built from the game's own balance
// so the limits move with it:
//   dart run tool/gen_leaderboard_rules.dart
// writes tool/supabase/leaderboard_rules.g.json and 003_leaderboard_rules.g.sql (paste 003 into Supabase
// after every balance change); test/backend/leaderboard_rules_test.dart fails while they are out of date.
//
// What a summary must respect, against the last accepted one and the server clock:
// - realm: a new lifetime best (ladder position) no sooner than the fastest player's route
//   (Balance.realmTargetDayFastest, interpolated by level) × [lbRealmSlack], minus [lbRealmGraceDays];
//   nothing past the content ceiling (VB 9).
// - play time: no faster than the server clock (× [lbPlaySlack] + [lbPlayGraceSeconds]).
// - power: at most [lbPowerSlack] × [lbPowerRef] of the best realm, a gear-less cultivator with the
//   realm's base ATK and the body a stage ahead of that realm.
// - Trial Tower: no floor before the tower unlocks (GC 1), and no floor whose recommended power
//   (sim/tower.dart towerRecommended) is above [lbTowerSlack] × your power.
// Slacks are generous on purpose: an honest player must never be flagged; they catch edited saves.
// Pure Dart (no Flutter): the generator runs it with `dart run`.

import 'dart:convert';
import 'dart:math' as math;
import '../data.dart';
import '../sim.dart';

/// Bump when the meaning of a rule changes (the server ignores it; for review).
const lbRulesVersion = 1;

// ---- policy (the balance parts are computed below)
/// A new best realm may come this much faster than the fastest player's route (0.4 = 2.5× faster).
const lbRealmSlack = 0.4;
/// ... and this many days early on top (covers the first minutes, where the route is coarse).
const lbRealmGraceDays = 0.1;
/// Play time may run this much faster than the server clock ...
const lbPlaySlack = 1.05;
/// ... plus this many seconds (clock jitter, an upload delayed by a minute).
const lbPlayGraceSeconds = 900.0;
/// Combat power may be up to this × [lbPowerRef] of the best realm (gear, arts, pets, mastery, titles).
const lbPowerSlack = 8.0;
/// A tower floor may need up to this × your power (elements, arts, the 30% restore every 10th floor).
const lbTowerSlack = 3.0;
/// Flagged episodes (or hourly hard violations) before the boards hide a player; 0 = never automatic.
const lbAutoBanStrikes = 3;
/// The name rule (F63: letters, space, apostrophe, hyphen, at most 16).
const lbNameMin = 2, lbNameMax = 16;

/// The highest ladder position of this build: VB 9 (realmCeiling).
int get lbMaxLadder => ladderPos(realmCeiling, 9);

/// The fastest player's first day at ladder position [p] (Balancing.xlsx route, interpolated by level).
double lbFrontierDays(int p) {
  final days = Balance.realmTargetDayFastest;
  final r = p ~/ 9, l = p % 9 + 1;
  final a = days[r], b = r + 1 < days.length ? days[r + 1] : days[r];
  return a + (b - a) * (l - 1) / 9;
}

/// The power reference at ladder position [p]: 4·√(ATK × HP) for a gear-less cultivator with the realm's
/// base ATK (sim atk: 10 × 1.12 per level × the realm multiplier) and Max HP at the top of the body stage
/// one past the one that realm usually completes (the body runs ahead: Silver Marrow at GC 9).
/// Measured 2026-11-23 with the typical-player bot to VB (test/playthrough/bot.dart, seeds 3 and 1): honest
/// power stays at 0.03-1.6 × this reference (the peak with the body a stage ahead), so [lbPowerSlack] 8
/// leaves ~5× room for spenders, pets and lucky gear.
double lbPowerRef(int p) {
  final r = p ~/ 9, l = p % 9 + 1;
  final mult = r < realms.length ? realms[r].atkMult : realmBeyond.atkMult;
  final atk = playerBaseAtk * math.pow(1.12, r * 8 + l - 1) * mult;
  final hp = hpCap((r - 2).clamp(0, bodyStages.length - 1), 9);
  return 4 * math.sqrt(atk * hp);
}

double _sig(double v) => double.parse(v.toStringAsPrecision(7));

/// The rules as stored in lb_config 'rules' (read by lb_check, lb_period, lb_period_end).
Map<String, Object> leaderboardRules() => {
      'version': lbRulesVersion,
      'source': 'game/lib/core/rules/leaderboard_rules.dart',
      'levelsPerRealm': 9,
      'maxLadder': lbMaxLadder,
      'frontierDays': [for (var p = 0; p <= lbMaxLadder; p++) _sig(lbFrontierDays(p))],
      'powerRef': [for (var p = 0; p <= lbMaxLadder; p++) _sig(lbPowerRef(p))],
      'towerUnlockLadder': ladderPos(towerRealm, towerLevel),
      'towerRec1': _sig(refCombatPower(towerBasePower)),
      'towerFloorMult': towerFloorMult,
      'seasonWeeks': rankSeasonWeeks,
      'seasonEpochWeek': rankSeasonEpochWeek,
      'autoBanStrikes': lbAutoBanStrikes,
      'name': {'min': lbNameMin, 'max': lbNameMax},
      'slack': {
        'realm': lbRealmSlack,
        'realmGraceDays': lbRealmGraceDays,
        'play': lbPlaySlack,
        'playGraceSeconds': lbPlayGraceSeconds,
        'power': lbPowerSlack,
        'tower': lbTowerSlack,
      },
    };

/// tool/supabase/leaderboard_rules.g.json
String leaderboardRulesJson() => '${const JsonEncoder.withIndent('  ').convert(leaderboardRules())}\n';

/// tool/supabase/003_leaderboard_rules.g.sql
String leaderboardRulesSql() => '''-- GENERATED by game/tool/gen_leaderboard_rules.dart from the game's balance (lib/core/rules/leaderboard_rules.dart).
-- Do not edit: change the Dart, run `dart run tool/gen_leaderboard_rules.dart` in game/, then paste this
-- file into Supabase -> SQL Editor -> Run (after 002_leaderboards.sql). Safe to run again.
insert into public.lb_config (key, value, updated_at) values ('rules', \$rules\$
${leaderboardRulesJson().trimRight()}
\$rules\$::jsonb, now())
on conflict (key) do update set value = excluded.value, updated_at = excluded.updated_at;
''';
