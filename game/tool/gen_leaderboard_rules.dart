// Writes the server's leaderboard rules from the game's balance (lib/core/rules/leaderboard_rules.dart):
//   tool/supabase/leaderboard_rules.g.json   (for review / diffs)
//   tool/supabase/003_leaderboard_rules.g.sql (paste into Supabase -> SQL Editor -> Run)
// Run from game/:  dart run tool/gen_leaderboard_rules.dart
// test/backend/leaderboard_rules_test.dart fails until this has been run after a balance change.
import 'dart:io';
import 'package:idle_cultivation/core/rules/leaderboard_rules.dart';

void main() {
  File('tool/supabase/leaderboard_rules.g.json').writeAsStringSync(leaderboardRulesJson());
  File('tool/supabase/003_leaderboard_rules.g.sql').writeAsStringSync(leaderboardRulesSql());
  stdout.writeln('wrote tool/supabase/leaderboard_rules.g.json and 003_leaderboard_rules.g.sql');
}
