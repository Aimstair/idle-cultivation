// Saved state of the M2 long-arc systems: Karma and the Past-Life perks (content/12-Rebirth), the
// Trial Tower's weekly record (content/04-Dungeons) and the Memory Fragments journal (01-GDD).
// Pure Dart; JSON round-trip with defaults, so older saves load. Save keys (GameState.toJson):
// 'km' (eternal), 'tw' (eternal: the week, its best and checkpoint, the best ever), 'twF' (life: the
// floor this life has cleared this week; 12-Rebirth "Left behind: tower floor").

class KarmaState {
  int karma; // available
  int earned; // lifetime total earned (F24 "Karma · earned 11 · spent 7")
  /// Perk id -> rank, in the order they were first learned (the F24 footer lists them in that order).
  Map<String, int> perks;
  int respecs; // respecs done (the first is free)
  /// The newest Memory Fragment opened in the journal (F65); newer ones show the Menu's badge.
  int memSeen;
  KarmaState({this.karma = 0, this.earned = 0, Map<String, int>? perks, this.respecs = 0, this.memSeen = 0}) : perks = perks ?? {};

  int rank(String id) => perks[id] ?? 0;
  int get spent => earned - karma;

  Map<String, dynamic> toJson() => {'k': karma, 'e': earned, 'p': perks, 'r': respecs, 'm': memSeen};
  factory KarmaState.fromJson(Map<String, dynamic> j) => KarmaState(
      karma: (j['k'] as num?)?.toInt() ?? 0,
      earned: (j['e'] as num?)?.toInt() ?? 0,
      perks: (j['p'] as Map? ?? const {}).map((k, v) => MapEntry(k as String, (v as num).toInt())),
      respecs: (j['r'] as num?)?.toInt() ?? 0,
      memSeen: (j['m'] as num?)?.toInt() ?? 0);
}

class TowerState {
  int week; // the Monday-based week these numbers belong to (-1 = never visited)
  int weekBest; // highest floor cleared this week (any life): the weekly chest and the leaderboard
  int checkpoint; // where this week started (the weekly reset's checkpoint)
  int bestEver; // highest floor ever cleared: first-clear rewards are paid once
  TowerState({this.week = -1, this.weekBest = 0, this.checkpoint = 0, this.bestEver = 0});

  Map<String, dynamic> toJson() => {'w': week, 'b': weekBest, 'c': checkpoint, 'e': bestEver};
  factory TowerState.fromJson(Map<String, dynamic> j) => TowerState(
      week: (j['w'] as num?)?.toInt() ?? -1,
      weekBest: (j['b'] as num?)?.toInt() ?? 0,
      checkpoint: (j['c'] as num?)?.toInt() ?? 0,
      bestEver: (j['e'] as num?)?.toInt() ?? 0);
}
