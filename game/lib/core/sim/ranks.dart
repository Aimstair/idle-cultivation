// Ranks (board F56, 13-Sect-Events §3): Realm (highest realm + level of this life), Power (combat power)
// and Trial Tower (highest floor). Local only in this build: your own score placed among the offline
// sample from content/quests.dart, every sample row flagged `sample` so the screen labels it. Online
// ranks need cloud-validated saves (13-Sect-Events "Anti-cheat") and arrive with cloud save.
part of '../sim.dart';

class RankRow {
  final int rank;
  final String name, title, sprite;
  final int realm, level;
  final double score;
  final bool you, sample;
  const RankRow(this.rank, this.name, this.title, this.sprite, this.realm, this.level, this.score, {this.you = false, this.sample = false});
}

extension SimRanks on Sim {
  /// Your score on a board: 'realm' (ladder position of this life), 'power', 'tower' (best floor).
  double rankScore(String board) => switch (board) {
        'realm' => ladderPos(s.realm, s.level).toDouble(),
        'power' => combatPower,
        _ => q.c['towerBest'] ?? 0,
      };

  double _sampleScore(RankSample x, String board) => switch (board) {
        'realm' => ladderPos(x.realm, x.level).toDouble(),
        'power' => x.power,
        _ => -1, // no sample floors: the tower board shows only you until online ranks arrive
      };

  /// The rows of [board], best first, with your row among them (sample rows are flagged).
  List<RankRow> ranks(String board) {
    final rows = <(double, RankRow)>[];
    for (final x in rankSamples) {
      final v = _sampleScore(x, board);
      if (v < 0) continue;
      rows.add((v, RankRow(0, x.name, x.title, x.sprite, x.realm, x.level, v, sample: true)));
    }
    final me = rankScore(board);
    final title = equippedTitleName ?? '';
    rows.add((me, RankRow(0, s.name, title, s.female ? 'hero_f_stand' : 'hero_m_stand', s.realm, s.level, me, you: true)));
    // ties: you rank below an equal sample (they got there first)
    rows.sort((a, b) => b.$1 != a.$1 ? b.$1.compareTo(a.$1) : (a.$2.you ? 1 : 0) - (b.$2.you ? 1 : 0));
    return [
      for (final (i, r) in rows.indexed)
        RankRow(i + 1, r.$2.name, r.$2.title, r.$2.sprite, r.$2.realm, r.$2.level, r.$2.score, you: r.$2.you, sample: r.$2.sample),
    ];
  }

  RankRow myRank(String board) => ranks(board).firstWhere((r) => r.you);

  /// Places gained today on [board] (F56 "▲36 today"): your rank at the day's first look vs now.
  int rankGainToday(String board) {
    questRoll();
    final base = q.rank0[board];
    if (base == null) return 0;
    var before = 1, now = 1;
    final me = rankScore(board);
    for (final x in rankSamples) {
      final v = _sampleScore(x, board);
      if (v < 0) continue;
      if (v >= base) before++;
      if (v >= me) now++;
    }
    return math.max(0, before - now);
  }
}
