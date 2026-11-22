// Ranks (board F56, 13-Sect-Events §3): Realm (highest realm + level), Power (combat power) and Trial
// Tower (highest floor this week). The boards themselves live on the server (app/services/leaderboard.dart,
// tool/supabase/002_leaderboards.sql), fed by the summary of each cloud save; this is your own score,
// shown on F56 while the boards load or the server can't be reached.
part of '../sim.dart';

extension SimRanks on Sim {
  /// Your score on a board: 'realm' (lifetime best ladder position), 'power', 'tower' (best floor this week).
  double rankScore(String board) => switch (board) {
        'realm' => math.max(s.bestLadder, ladderPos(s.realm, s.level)).toDouble(),
        'power' => combatPower,
        _ => s.tw.week == weekIndex(clock()) ? s.tw.weekBest.toDouble() : 0,
      };
}
